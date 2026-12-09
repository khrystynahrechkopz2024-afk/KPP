import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/analytics_service.dart';
import '../../data/models/user_profile.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../safe_emit.dart';
import 'auth_state.dart';

/// Керує входом, реєстрацією, відновленням пароля та виходом.
class AuthCubit extends Cubit<AuthState> with SafeEmit<AuthState> {
  AuthCubit({
    required AuthRepository authRepository,
    required UserRepository userRepository,
  })  : _auth = authRepository,
        _users = userRepository,
        super(const AuthState()) {
    // Firebase зберігає сеанс між запусками; потік повідомляє про його стан.
    _subscription = _auth.authStateChanges.listen(_handleUser);
  }

  final AuthRepository _auth;
  final UserRepository _users;
  late final StreamSubscription<User?> _subscription;

  // Дані, введені під час реєстрації, поки Firebase створює акаунт.
  UserRole? _pendingRole;
  String? _pendingName;

  // Події обробляються по черзі, щоб паралельні виклики не перезаписували
  // стан один одного.
  Future<void> _queue = Future.value();

  Future<void> _handleUser(User? user) =>
      _queue = _queue.then((_) => _onUserChanged(user));

  Future<void> _onUserChanged(User? user) async {
    try {
      await _resolveSession(user);
    } catch (error, stack) {
      // Помилка фіксується в Crashlytics, щоб її можна було проаналізувати.
      unawaited(FirebaseCrashlytics.instance.recordError(error, stack));
      emit(const AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Не вдалося завантажити дані профілю. Перевірте '
            'з\'єднання та спробуйте ще раз.',
      ));
    }
  }

  Future<void> _resolveSession(User? user) async {
    if (user == null) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
      return;
    }

    // Профіль (зокрема роль) зберігається в Firestore: users/{uid}.
    var profile = await _users.get(user.uid);
    if (profile == null && _pendingRole != null) {
      profile = UserProfile(
        uid: user.uid,
        email: user.email ?? '',
        role: _pendingRole!,
        name: _pendingName ?? '',
      );
      await _users.create(profile);
    }

    if (profile == null) {
      emit(AuthState(
        status: AuthStatus.needsRole,
        pendingEmail: user.email,
      ));
      return;
    }

    emit(AuthState(
      status: AuthStatus.authenticated,
      profile: profile.copyWith(photoUrl: profile.photoUrl ?? user.photoURL),
    ));
    _pendingRole = null;
    _pendingName = null;
  }

  Future<void> signIn(String email, String password) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final user = await _auth.signIn(email: email, password: password);
      unawaited(AnalyticsService.logLogin());
      await _ensureSession(user);
    } on AuthFailure catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.message));
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    emit(state.copyWith(isSubmitting: true));
    _pendingRole = role;
    _pendingName = name.trim();
    try {
      final user =
          await _auth.signUp(name: name, email: email, password: password);
      unawaited(AnalyticsService.logSignUp(role.name));
      await _ensureSession(user);
    } on AuthFailure catch (e) {
      _pendingRole = null;
      _pendingName = null;
      emit(state.copyWith(isSubmitting: false, errorMessage: e.message));
    }
  }

  /// Зазвичай перехід виконує потік authStateChanges; якщо його подія ще не
  /// оброблена, сеанс визначається напряму, щоб екран не чекав.
  Future<void> _ensureSession(User user) async {
    await _queue;
    if (state.status != AuthStatus.authenticated &&
        state.status != AuthStatus.needsRole) {
      await _handleUser(user);
    }
  }

  /// Завершення налаштування, якщо акаунт створено на іншому пристрої.
  Future<void> completeRoleSetup(UserRole role) async {
    final user = _auth.currentUser;
    if (user == null) return;
    emit(state.copyWith(isSubmitting: true));
    try {
      await _users.create(UserProfile(
        uid: user.uid,
        email: user.email ?? '',
        role: role,
        name: user.displayName ?? '',
      ));
    } catch (_) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Не вдалося зберегти роль. Перевірте з\'єднання.',
      ));
      return;
    }
    await _handleUser(user);
  }

  Future<void> sendPasswordReset(String email) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      await _auth.sendPasswordResetEmail(email);
      emit(state.copyWith(
        isSubmitting: false,
        infoMessage: 'Якщо акаунт із цим email існує, ми надіслали на нього '
            'лист із посиланням для зміни пароля.',
      ));
    } on AuthFailure catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.message));
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on AuthFailure catch (e) {
      emit(state.copyWith(errorMessage: e.message));
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

import 'package:firebase_auth/firebase_auth.dart';

/// Помилка автентифікації з повідомленням, зрозумілим користувачу.
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Контракт репозиторію автентифікації.
abstract interface class AuthRepository {
  Stream<User?> get authStateChanges;
  User? get currentUser;

  Future<User> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<User> signIn({required String email, required String password});
  Future<void> signOut();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> updateDisplayName(String name);
  Future<void> updatePhotoUrl(String? url);
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

/// Реалізація репозиторію на основі Firebase Authentication.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? firebaseAuth})
      : _auth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Future<User> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user!;
      await user.updateDisplayName(name.trim());
      return user;
    });
  }

  @override
  Future<User> signIn({required String email, required String password}) {
    return _guard(() async {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user!;
    });
  }

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> updateDisplayName(String name) {
    return _guard(() async {
      final user = _requireUser();
      await user.updateDisplayName(name.trim());
      await user.reload();
    });
  }

  @override
  Future<void> updatePhotoUrl(String? url) {
    return _guard(() async {
      final user = _requireUser();
      await user.updatePhotoURL(url);
      await user.reload();
    });
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _guard(() async {
      final user = _requireUser();
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      // Повторне підтвердження особи запобігає помилці requires-recent-login.
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    }, wrongPasswordMessage: 'Поточний пароль введено неправильно.');
  }

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Сеанс завершено. Увійдіть знову.');
    }
    return user;
  }

  Future<T> _guard<T>(
    Future<T> Function() action, {
    String? wrongPasswordMessage,
  }) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      final isWrongPassword =
          e.code == 'wrong-password' || e.code == 'invalid-credential';
      if (wrongPasswordMessage != null && isWrongPassword) {
        throw AuthFailure(wrongPasswordMessage, code: e.code);
      }
      throw AuthFailure(_messageFor(e.code), code: e.code);
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure('Сталася непередбачена помилка. Спробуйте ще раз.');
    }
  }

  static String _messageFor(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Не вдалося увійти. Перевірте email і пароль.';
      case 'invalid-email':
        return 'Некоректний формат email.';
      case 'email-already-in-use':
        return 'Акаунт із таким email уже існує.';
      case 'weak-password':
        return 'Пароль надто простий.';
      case 'too-many-requests':
        return 'Забагато спроб. Спробуйте через кілька хвилин.';
      case 'network-request-failed':
        return 'Немає з\'єднання з інтернетом.';
      case 'requires-recent-login':
        return 'З міркувань безпеки увійдіть повторно та повторіть дію.';
      case 'user-disabled':
        return 'Обліковий запис заблоковано.';
      default:
        return 'Помилка автентифікації. Спробуйте ще раз.';
    }
  }
}

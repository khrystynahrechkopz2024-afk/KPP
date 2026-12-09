import '../../data/models/user_profile.dart';

/// Стан сеансу користувача.
enum AuthStatus {
  /// Перевірка збереженого сеансу під час запуску.
  unknown,
  unauthenticated,

  /// Користувач увійшов, але роль на цьому пристрої ще не обрано.
  needsRole,
  authenticated,
}

class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.profile,
    this.pendingEmail,
    this.isSubmitting = false,
    this.errorMessage,
    this.infoMessage,
  });

  final AuthStatus status;

  /// Профіль авторизованого користувача (status == authenticated).
  final UserProfile? profile;

  /// Email користувача, який має обрати роль (status == needsRole).
  final String? pendingEmail;

  /// Виконується запит до Firebase — кнопки форм заблоковані.
  final bool isSubmitting;
  final String? errorMessage;
  final String? infoMessage;

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? profile,
    String? pendingEmail,
    bool? isSubmitting,
    String? errorMessage,
    String? infoMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      pendingEmail: pendingEmail ?? this.pendingEmail,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      // Повідомлення одноразові: якщо не передані — скидаються.
      errorMessage: errorMessage,
      infoMessage: infoMessage,
    );
  }
}

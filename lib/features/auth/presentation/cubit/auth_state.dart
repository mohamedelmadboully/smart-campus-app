import '../../data/services/auth_service.dart';

sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthAuthenticated extends AuthState {
  final AuthUser user;

  const AuthAuthenticated(this.user);
}

final class AuthUnauthenticated extends AuthState {
  final bool isSubmitting;
  final String? errorMessage;

  const AuthUnauthenticated({
    this.isSubmitting = false,
    this.errorMessage,
  });
}

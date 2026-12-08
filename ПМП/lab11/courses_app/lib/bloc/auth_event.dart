import 'package:firebase_auth/firebase_auth.dart';

sealed class AuthEvent {
  const AuthEvent();
}

final class AuthSessionChanged extends AuthEvent {
  const AuthSessionChanged(this.user);

  final User? user;
}

final class AuthSessionFailed extends AuthEvent {
  const AuthSessionFailed(this.error);

  final Object error;
}

final class SignInRequested extends AuthEvent {
  const SignInRequested({required this.email, required this.password});

  final String email;
  final String password;
}

final class RegistrationRequested extends AuthEvent {
  const RegistrationRequested({required this.email, required this.password});

  final String email;
  final String password;
}

final class GoogleSignInRequested extends AuthEvent {
  const GoogleSignInRequested();
}

final class PasswordResetRequested extends AuthEvent {
  const PasswordResetRequested(this.email);

  final String email;
}

final class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}

final class AuthFeedbackCleared extends AuthEvent {
  const AuthFeedbackCleared();
}

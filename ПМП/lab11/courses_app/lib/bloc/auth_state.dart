import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthState extends Equatable {
  const AuthState({
    this.user,
    this.initialized = false,
    this.busy = false,
    this.error,
    this.notice,
  });

  final User? user;
  final bool initialized;
  final bool busy;
  final String? error;
  final String? notice;

  @override
  List<Object?> get props => [user, initialized, busy, error, notice];
}

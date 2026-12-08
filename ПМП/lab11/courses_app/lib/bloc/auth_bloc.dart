import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

export 'auth_event.dart';
export 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this._repository, this._beforeSignOut})
    : super(const AuthState()) {
    on<AuthSessionChanged>((event, emit) {
      emit(AuthState(user: event.user, initialized: true, busy: state.busy));
    });
    on<AuthSessionFailed>((event, emit) {
      emit(AuthState(initialized: true, error: _errorMessage(event.error)));
    });
    on<SignInRequested>(
      (event, emit) => _run(
        emit,
        () => _repository.signIn(event.email.trim(), event.password),
      ),
    );
    on<RegistrationRequested>(
      (event, emit) => _run(
        emit,
        () => _repository.register(event.email.trim(), event.password),
      ),
    );
    on<GoogleSignInRequested>(
      (event, emit) => _run(emit, _repository.signInWithGoogle),
    );
    on<PasswordResetRequested>(
      (event, emit) => _run(
        emit,
        () => _repository.resetPassword(event.email.trim()),
        notice:
            'Если аккаунт с этим email существует, на него отправлено письмо '
            'со ссылкой для сброса пароля. Проверьте также папку «Спам».',
      ),
    );
    on<SignOutRequested>(
      (event, emit) => _run(emit, () async {
        await _beforeSignOut?.call();
        await _repository.signOut();
      }),
    );
    on<AuthFeedbackCleared>((event, emit) {
      if (state.busy) return;
      emit(AuthState(user: state.user, initialized: state.initialized));
    });
    _subscription = _repository.authStateChanges.listen(
      (user) => add(AuthSessionChanged(user)),
      onError: (Object error) => add(AuthSessionFailed(error)),
    );
  }

  final AuthRepository _repository;
  final Future<void> Function()? _beforeSignOut;
  late final StreamSubscription<User?> _subscription;

  Future<void> _run(
    Emitter<AuthState> emit,
    Future<void> Function() action, {
    String? notice,
  }) async {
    if (state.busy) return;
    emit(AuthState(user: state.user, initialized: true, busy: true));
    try {
      await action();
      if (!emit.isDone) {
        emit(AuthState(user: state.user, initialized: true, notice: notice));
      }
    } catch (error) {
      if (!emit.isDone) {
        emit(
          AuthState(
            user: state.user,
            initialized: true,
            error: _errorMessage(error),
          ),
        );
      }
    }
  }

  static String? _errorMessage(Object error) {
    if (error is GoogleSignInException) {
      return switch (error.code) {
        GoogleSignInExceptionCode.canceled => null,
        GoogleSignInExceptionCode.clientConfigurationError => 'Проверьте SHA-1 и Google OAuth в настройках Android-приложения Firebase.',
        GoogleSignInExceptionCode.providerConfigurationError => 'Не удалось запустить вход через Google. Проверьте настройки провайдера.',
        GoogleSignInExceptionCode.interrupted =>
          'Вход через Google прерван. Повторите попытку.',
        _ => 'Не удалось войти через Google. Повторите попытку.',
      };
    }
    if (error is! FirebaseAuthException) {
      return 'Не удалось выполнить запрос. Попробуйте ещё раз.';
    }
    return switch (error.code) {
      'invalid-email' => 'Введите корректный email.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Неверный email или пароль.',
      'email-already-in-use' =>
        'Этот email уже зарегистрирован. Войдите или сбросьте пароль.',
      'weak-password' || 'password-does-not-meet-requirements' => 'Пароль не соответствует требованиям. Используйте более сложный пароль.',
      'network-request-failed' => 'Проверьте подключение к интернету.',
      'too-many-requests' => 'Слишком много попыток. Повторите позже.',
      'user-disabled' => 'Этот аккаунт отключён.',
      'operation-not-allowed' || 'configuration-not-found' =>
        'Выбранный способ входа ещё не включён в Firebase Console.',
      'popup-closed-by-user' || 'cancelled-popup-request' => null,
      'account-exists-with-different-credential' => 'Этот email уже зарегистрирован. Войдите ранее использованным способом.',
      'google-sign-in-unsupported' =>
        'Вход через Google недоступен на этой платформе.',
      'invalid-google-token' =>
        'Google не вернул данные для входа. Повторите попытку.',
      _ => 'Не удалось выполнить запрос. Попробуйте ещё раз.',
    };
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';

import '../models/push_message.dart';
import '../repositories/messaging_repository.dart';

class MessagingState extends Equatable {
  const MessagingState({
    this.supported = true,
    this.busy = false,
    this.enabled = false,
    this.installationId,
    this.message,
    this.error,
  });
  final bool supported;
  final bool busy;
  final bool enabled;
  final String? installationId;
  final PushMessage? message;
  final String? error;

  MessagingState copyWith({
    bool? busy,
    bool? enabled,
    String? installationId,
    PushMessage? message,
    String? error,
  }) => MessagingState(
    supported: supported,
    busy: busy ?? this.busy,
    enabled: enabled ?? this.enabled,
    installationId: installationId ?? this.installationId,
    message: message ?? this.message,
    error: error,
  );

  @override
  List<Object?> get props => [
    supported,
    busy,
    enabled,
    installationId,
    message,
    error,
  ];
}

sealed class MessagingEvent {
  const MessagingEvent();
}

final class MessagingPermissionRequested extends MessagingEvent {
  const MessagingPermissionRequested();
}

final class MessagingRefreshed extends MessagingEvent {
  const MessagingRefreshed();
}

final class MessagingRegistered extends MessagingEvent {
  const MessagingRegistered(this.id);
  final String id;
}

final class MessagingReceived extends MessagingEvent {
  const MessagingReceived(this.message);
  final PushMessage message;
}

final class MessagingFailed extends MessagingEvent {
  const MessagingFailed();
}

class MessagingBloc extends Bloc<MessagingEvent, MessagingState> {
  MessagingBloc({required this._repository})
    : super(MessagingState(supported: _repository.supported)) {
    on<MessagingPermissionRequested>(
      (event, emit) => _configure(emit, request: true),
    );
    on<MessagingRefreshed>((event, emit) => _configure(emit));
    on<MessagingRegistered>(
      (event, emit) => emit(state.copyWith(installationId: event.id)),
    );
    on<MessagingReceived>(
      (event, emit) => emit(state.copyWith(message: event.message)),
    );
    on<MessagingFailed>(
      (event, emit) => emit(state.copyWith(error: _errorMessage)),
    );
    _messages = _repository.messages.listen(
      (message) => add(MessagingReceived(message)),
      onError: (Object _) => add(const MessagingFailed()),
    );
    _registrations = _repository.registrations.listen(
      (id) => add(MessagingRegistered(id)),
      onError: (Object _) => add(const MessagingFailed()),
    );
    add(const MessagingRefreshed());
  }

  static const _errorMessage =
      'Не удалось настроить уведомления. Проверьте интернет, сервисы Google Play и настройки Firebase.';
  final MessagingRepository _repository;
  late final StreamSubscription<PushMessage> _messages;
  late final StreamSubscription<String> _registrations;

  Future<void> _configure(
    Emitter<MessagingState> emit, {
    bool request = false,
  }) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    try {
      await _repository.initialize();
      final enabled = await _repository.configure(requestPermission: request);
      if (!emit.isDone) {
        emit(state.copyWith(busy: false, enabled: enabled));
      }
    } catch (error) {
      if (kDebugMode) debugPrint('Firebase Messaging setup failed: $error');
      if (!emit.isDone) {
        emit(
          state.copyWith(
            busy: false,
            enabled: _repository.enabled,
            error: _errorMessage,
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    await _messages.cancel();
    await _registrations.cancel();
    await _repository.dispose();
    return super.close();
  }
}

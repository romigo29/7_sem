import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/admin_panel_config.dart';
import '../repositories/remote_config_repository.dart';

class RemoteConfigState extends Equatable {
  const RemoteConfigState({
    this.config = const AdminPanelConfig(),
    this.loading = false,
    this.error,
  });
  final AdminPanelConfig config;
  final bool loading;
  final String? error;
  @override
  List<Object?> get props => [config, loading, error];
}

sealed class RemoteConfigEvent {
  const RemoteConfigEvent();
}

final class _RemoteConfigStarted extends RemoteConfigEvent {
  const _RemoteConfigStarted();
}

final class RemoteConfigReceived extends RemoteConfigEvent {
  const RemoteConfigReceived(this.config);
  final AdminPanelConfig config;
}

final class RemoteConfigFailed extends RemoteConfigEvent {
  const RemoteConfigFailed();
}

class RemoteConfigBloc extends Bloc<RemoteConfigEvent, RemoteConfigState> {
  RemoteConfigBloc({required this._repository})
    : super(RemoteConfigState(config: _repository.current)) {
    on<RemoteConfigReceived>(
      (event, emit) =>
          emit(RemoteConfigState(config: event.config, loading: state.loading)),
    );
    on<RemoteConfigFailed>(
      (event, emit) =>
          emit(RemoteConfigState(config: state.config, error: _errorMessage)),
    );
    on<_RemoteConfigStarted>((event, emit) async {
      emit(RemoteConfigState(config: state.config, loading: true));
      try {
        await _repository.start();
        if (!emit.isDone) emit(RemoteConfigState(config: _repository.current));
      } catch (_) {
        if (!emit.isDone) {
          emit(
            RemoteConfigState(
              config: _repository.current,
              error: _errorMessage,
            ),
          );
        }
      }
    });
    _subscription = _repository.changes.listen(
      (config) => add(RemoteConfigReceived(config)),
      onError: (Object _) => add(const RemoteConfigFailed()),
    );
    add(const _RemoteConfigStarted());
  }

  static const _errorMessage =
      'Не удалось загрузить настройки. Используются сохранённые значения.';
  final RemoteConfigRepository _repository;
  late final StreamSubscription<AdminPanelConfig> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await _repository.dispose();
    return super.close();
  }
}

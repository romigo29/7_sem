import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/user_presence.dart';
import '../repositories/presence_repository.dart';
import 'auth_bloc.dart';

export '../models/user_presence.dart';

sealed class PresenceEvent {
  const PresenceEvent();
}

final class PresenceUserChanged extends PresenceEvent {
  const PresenceUserChanged(this.uid);

  final String? uid;
}

final class PresenceForegroundChanged extends PresenceEvent {
  const PresenceForegroundChanged(this.foreground);

  final bool foreground;
}

final class PresenceUpdated extends PresenceEvent {
  const PresenceUpdated(this.presence);

  final UserPresence presence;
}

class PresenceBloc extends Bloc<PresenceEvent, UserPresence> {
  PresenceBloc({required AuthBloc authBloc, required this._repository})
    : super(const UserPresence()) {
    on<PresenceUserChanged>((event, emit) async {
      if (event.uid == _uid) return;
      _uid = event.uid;
      emit(const UserPresence());
      if (event.uid == null) {
        await _repository.stop();
      } else {
        await _repository.start(event.uid!);
      }
    }, transformer: (events, mapper) => events.asyncExpand(mapper));
    on<PresenceForegroundChanged>(
      (event, emit) => _repository.setForeground(event.foreground),
    );
    on<PresenceUpdated>((event, emit) => emit(event.presence));
    _presenceSubscription = _repository.stream.listen(
      (value) => add(PresenceUpdated(value)),
    );
    _authSubscription = authBloc.stream
        .map((state) => state.user?.uid)
        .distinct()
        .listen((uid) => add(PresenceUserChanged(uid)));
    add(PresenceUserChanged(authBloc.state.user?.uid));
  }

  final PresenceRepository _repository;
  late final StreamSubscription<String?> _authSubscription;
  late final StreamSubscription<UserPresence> _presenceSubscription;
  String? _uid;

  @override
  Future<void> close() async {
    await _authSubscription.cancel();
    await _presenceSubscription.cancel();
    await _repository.dispose();
    await super.close();
  }
}

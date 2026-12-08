import 'package:equatable/equatable.dart';

class UserPresence extends Equatable {
  const UserPresence({
    this.online = false,
    this.lastSeen,
    this.loading = true,
    this.error,
  });

  final bool online;
  final DateTime? lastSeen;
  final bool loading;
  final String? error;

  factory UserPresence.fromData(
    Object? value, {
    required bool connected,
    required bool foreground,
    String? error,
  }) {
    final data = value is Map ? value : const {};
    final connections = data['connections'];
    final sessions = connections is Map
        ? connections.values.whereType<Map>()
        : const <Map>[];
    var online = false;
    var lastSeen = 0;
    for (final session in sessions) {
      online = online || session['online'] == true;
      final timestamp = session['lastSeen'];
      if (timestamp is num && timestamp > lastSeen) {
        lastSeen = timestamp.toInt();
      }
    }
    return UserPresence(
      online: connected && foreground && online,
      lastSeen: lastSeen > 0
          ? DateTime.fromMillisecondsSinceEpoch(lastSeen)
          : null,
      loading: false,
      error: error,
    );
  }

  @override
  List<Object?> get props => [online, lastSeen, loading, error];
}

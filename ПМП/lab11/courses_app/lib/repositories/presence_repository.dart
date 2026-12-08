import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/user_presence.dart';

class PresenceRepository {
  PresenceRepository({this._database});

  FirebaseDatabase? _database;
  final _states = StreamController<UserPresence>.broadcast();
  StreamSubscription<DatabaseEvent>? _connectionSubscription;
  StreamSubscription<DatabaseEvent>? _presenceSubscription;
  DatabaseReference? _session;
  Future<void> _writes = Future.value();
  String? _uid;
  Object? _remoteValue;
  String? _error;
  bool _connected = false;
  bool _foreground = true;
  bool _disconnectArmed = false;
  int _revision = 0;
  bool _disposed = false;

  Stream<UserPresence> get stream => _states.stream;

  FirebaseDatabase get _db {
    if (_database != null) return _database!;
    const configuredUrl = String.fromEnvironment('FIREBASE_DATABASE_URL');
    final url = configuredUrl.isNotEmpty
        ? configuredUrl
        : Firebase.app().options.databaseURL;
    if (url == null || url.isEmpty) {
      throw StateError(
        'Создайте Realtime Database и обновите конфигурацию FlutterFire. '
        'Также можно передать её URL через --dart-define=FIREBASE_DATABASE_URL=...',
      );
    }
    return _database = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: url,
    );
  }

  Future<void> start(String uid) async {
    if (_uid == uid) return;
    await stop();
    if (_disposed) return;
    _uid = uid;
    _remoteValue = null;
    _error = null;
    _writes = Future.value();
    final revision = _revision;
    try {
      final root = _db.ref('presence/$uid');
      _session = root.child('connections').push();
      _presenceSubscription = root.onValue.listen(
        (event) {
          if (revision != _revision) return;
          _remoteValue = event.snapshot.value;
          _error = null;
          _publish();
        },
        onError: (Object error) {
          if (revision == _revision) _reportError(error);
        },
      );
      _connectionSubscription = _db
          .ref('.info/connected')
          .onValue
          .listen(
            (event) {
              if (revision != _revision) return;
              _connected = event.snapshot.value == true;
              if (!_connected) _disconnectArmed = false;
              _publish();
              if (_connected) _scheduleWrite();
            },
            onError: (Object error) {
              if (revision == _revision) _reportError(error);
            },
          );
      await _db.goOnline();
    } catch (error) {
      if (revision == _revision) _reportError(error);
    }
  }

  void setForeground(bool foreground) {
    if (_foreground == foreground) return;
    _foreground = foreground;
    if (_uid == null) return;
    _publish();
    if (_connected) _scheduleWrite();
  }

  void _scheduleWrite() {
    final revision = _revision;
    _writes = _writes.then((_) => _writePresence(revision));
  }

  Map<String, Object> _presenceData(bool online) => {
    'online': online,
    'lastSeen': ServerValue.timestamp,
  };

  Future<void> _writePresence(int revision) async {
    final session = _session;
    if (revision != _revision || !_connected || session == null) return;
    try {
      if (!_disconnectArmed) {
        await session
            .onDisconnect()
            .update(_presenceData(false))
            .timeout(const Duration(seconds: 5));
        if (revision != _revision || !_connected) return;
        _disconnectArmed = true;
      }
      await session
          .update(_presenceData(_foreground))
          .timeout(const Duration(seconds: 5));
      if (revision != _revision || !_connected) return;
      _error = null;
    } catch (error) {
      if (revision == _revision) _reportError(error);
    }
  }

  void _publish() {
    if (_disposed) return;
    _states.add(
      UserPresence.fromData(
        _remoteValue,
        connected: _connected,
        foreground: _foreground,
        error: _error,
      ),
    );
  }

  void _reportError(Object error) {
    _error = error is FirebaseException && error.code == 'permission-denied'
        ? 'Доступ к статусу запрещён. Проверьте правила Realtime Database.'
        : error is StateError
        ? error.message.toString()
        : 'Не удалось обновить статус. Проверьте соединение и настройки Realtime Database.';
    _publish();
  }

  Future<void> stop() async {
    final session = _session;
    final wasConnected = _connected;
    _revision++;
    _uid = null;
    _session = null;
    _connected = false;
    _disconnectArmed = false;
    await _connectionSubscription?.cancel();
    await _presenceSubscription?.cancel();
    _connectionSubscription = null;
    _presenceSubscription = null;
    if (session != null) {
      try {
        if (wasConnected) {
          await session
              .update(_presenceData(false))
              .timeout(const Duration(seconds: 2));
        }
      } catch (error) {
        _reportError(error);
      } finally {

        try {
          await _database?.goOffline();
        } catch (error) {
          _reportError(error);
        }
      }
    }
    if (!_disposed) _states.add(const UserPresence(loading: false));
  }

  Future<void> dispose() async {
    await stop();
    _disposed = true;
    await _states.close();
  }
}

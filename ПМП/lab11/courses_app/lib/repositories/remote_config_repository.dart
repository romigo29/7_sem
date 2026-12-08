import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

import '../models/admin_panel_config.dart';

class RemoteConfigRepository {
  RemoteConfigRepository({this._remoteConfig, bool? listenRealtime})
    : _listenRealtime =
          listenRealtime ??
          (!kIsWeb &&
              (defaultTargetPlatform == TargetPlatform.android ||
                  defaultTargetPlatform == TargetPlatform.iOS));

  FirebaseRemoteConfig? _remoteConfig;
  final bool _listenRealtime;
  final _changes = StreamController<AdminPanelConfig>.broadcast();
  StreamSubscription<RemoteConfigUpdate>? _subscription;
  AdminPanelConfig _current = const AdminPanelConfig();
  bool _disposed = false;

  FirebaseRemoteConfig get _client =>
      _remoteConfig ??= FirebaseRemoteConfig.instance;
  Stream<AdminPanelConfig> get changes => _changes.stream;
  AdminPanelConfig get current => _current;

  Future<void> start() async {
    await _client.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 15),
        minimumFetchInterval: kDebugMode
            ? Duration.zero
            : const Duration(hours: 1),
      ),
    );
    await _client.setDefaults(AdminPanelConfig.defaults);
    await _client.ensureInitialized();
    if (_disposed) return;
    _publish();
    if (_listenRealtime) {
      _subscription = _client.onConfigUpdated.listen(
        (_) => unawaited(_activate()),
        onError: (Object error) {
          if (!_disposed) _changes.addError(error);
        },
      );
    }
    await _client.fetchAndActivate();
    _publish();
  }

  Future<void> _activate() async {
    try {
      await _client.activate();
      _publish();
    } catch (error) {
      if (!_disposed) _changes.addError(error);
    }
  }

  void _publish() {
    if (_disposed) return;
    _current = AdminPanelConfig.fromValues(
      deleteEnabled: _client.getBool(AdminPanelConfig.deleteEnabledKey),
      panelColor: _client.getString(AdminPanelConfig.panelColorKey),
    );
    _changes.add(_current);
  }

  Future<void> dispose() async {
    _disposed = true;
    await _subscription?.cancel();
    await _changes.close();
  }
}

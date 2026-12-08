import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../models/push_message.dart';

class MessagingRepository {
  MessagingRepository({
    this._messaging,
    bool? supported,
    this._foregroundMessages,
    this._openedMessages,
  }) : supported =
           supported ??
           (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  final bool supported;
  FirebaseMessaging? _messaging;
  final Stream<RemoteMessage>? _foregroundMessages;
  final Stream<RemoteMessage>? _openedMessages;
  final _messages = StreamController<PushMessage>.broadcast();
  final _registrations = StreamController<String>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];
  bool _initialized = false;
  bool _disposed = false;
  bool enabled = false;

  FirebaseMessaging get _client => _messaging ??= FirebaseMessaging.instance;

  Stream<PushMessage> get messages => _messages.stream;

  Stream<String> get registrations => _registrations.stream;

  void _receive(RemoteMessage message) {
    if (!_disposed && message.notification != null) {
      _messages.add(PushMessage.fromRemote(message));
    }
  }

  Future<void> initialize() async {
    if (!supported) return;
    if (!_initialized) {
      _subscriptions.add(
        (_foregroundMessages ?? FirebaseMessaging.onMessage).listen(
          _receive,
          onError: _messages.addError,
        ),
      );
      _subscriptions.add(
        (_openedMessages ?? FirebaseMessaging.onMessageOpenedApp).listen(
          _receive,
          onError: _messages.addError,
        ),
      );
      _subscriptions.add(
        _client.onRegistered.listen(
          _registrations.add,
          onError: _registrations.addError,
        ),
      );
      _initialized = true;
      final initial = await _client.getInitialMessage();
      if (initial != null) _receive(initial);
    }
  }

  Future<bool> configure({bool requestPermission = false}) async {
    if (!supported) return false;
    final settings = requestPermission
        ? await _client.requestPermission(alert: true, badge: true, sound: true)
        : await _client.getNotificationSettings();
    enabled =
        settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
    if (enabled) await _client.register().timeout(const Duration(seconds: 15));
    return enabled;
  }

  Future<void> dispose() async {
    _disposed = true;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _messages.close();
    await _registrations.close();
  }
}

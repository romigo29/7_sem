import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

class AnalyticsService {
  AnalyticsService({this._analytics, bool? supported})
    : _supported =
          supported ??
          (kIsWeb ||
              defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS);

  FirebaseAnalytics? _analytics;
  final bool _supported;

  FirebaseAnalytics get _client => _analytics ??= FirebaseAnalytics.instance;

  Future<void> initialize() =>
      _attempt(() => _client.setAnalyticsCollectionEnabled(true));

  void record(String name, {Map<String, Object>? parameters}) {
    unawaited(
      _attempt(() => _client.logEvent(name: name, parameters: parameters)),
    );
  }

  Future<void> _attempt(Future<void> Function() action) async {
    if (!_supported) return;
    try {
      await action().timeout(const Duration(seconds: 5));
    } catch (error) {
      // Telemetry must not interrupt authentication or database operations.
      if (kDebugMode) debugPrint('Analytics event could not be sent: $error');
    }
  }
}

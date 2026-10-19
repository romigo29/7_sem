import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PlatformService {
  static const _chargingChannel = MethodChannel('com.example.courses/charging');

  static const _alarmChannel = MethodChannel('com.example.courses/alarm');

  static const _androidBatteryChannel = MethodChannel(
    'com.example.courses/battery/android',
  );

  static const _iosBatteryChannel = MethodChannel(
    'com.example.courses/battery/ios',
  );

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static bool get supportsBattery => isAndroid || isIOS;

  static String get batteryPlatformName {
    if (isAndroid) return 'Android – BatteryManager';
    if (isIOS) return 'iOS – UIDevice';

    return 'Платформа не поддерживается этой реализацией';
  }

  static Future<bool> isCharging() async {
    if (!isAndroid) {
      throw UnsupportedError('Проверка зарядки реализована для Android');
    }

    final value = await _chargingChannel.invokeMethod<bool>('isCharging');

    if (value == null) {
      throw PlatformException(
        code: 'EMPTY_RESULT',
        message: 'Не получено состояние зарядки',
      );
    }

    return value;
  }

  static Future<int> getBatteryLevel() async {
    if (!supportsBattery) {
      throw UnsupportedError('Получение заряда реализовано для Android и iOS');
    }

    final channel = isAndroid ? _androidBatteryChannel : _iosBatteryChannel;

    final value = await channel.invokeMethod<int>('getBatteryLevel');

    if (value == null || value < 0 || value > 100) {
      throw PlatformException(
        code: 'UNAVAILABLE',
        message: 'Уровень заряда недоступен',
      );
    }

    return value;
  }

  static Future<void> openAlarm({
    required int hour,
    required int minute,
    required String label,
  }) async {
    if (!isAndroid) {
      throw UnsupportedError('Запуск приложения часов реализован для Android');
    }

    await _alarmChannel.invokeMethod<void>('openAlarm', {
      'hour': hour,
      'minute': minute,
      'label': label,
    });
  }
}

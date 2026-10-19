import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'platform_service.dart';

class PlatformChannelsPage extends StatefulWidget {
  const PlatformChannelsPage({super.key});

  @override
  State<PlatformChannelsPage> createState() => _PlatformChannelsPageState();
}

class _PlatformChannelsPageState extends State<PlatformChannelsPage> {
  final _formKey = GlobalKey<FormState>();

  final _hourController = TextEditingController(text: '7');
  final _minuteController = TextEditingController(text: '30');
  final _labelController = TextEditingController(text: 'Напоминание о курсе');

  String _chargingText = 'Состояние ещё не получено';
  String _batteryText = 'Уровень заряда ещё не получен';
  String _alarmText = '';

  bool _busy = false;

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _labelController.dispose();

    super.dispose();
  }

  Future<void> _perform(
    Future<String> Function() action,
    void Function(String) update,
  ) async {
    setState(() {
      _busy = true;
    });

    String message;

    try {
      message = await action();
    } on PlatformException catch (e) {
      message = 'Ошибка ${e.code}: ${e.message ?? ''}';
    } on MissingPluginException {
      message =
          'Нативный обработчик не найден. '
          'Полностью останови приложение и запусти заново.';
    } on UnsupportedError catch (e) {
      message = e.toString();
    }

    if (!mounted) return;

    setState(() {
      update(message);
      _busy = false;
    });
  }

  Future<void> _checkCharging() async {
    await _perform(
      () async {
        final charging = await PlatformService.isCharging();

        return charging ? 'Заряжается' : 'Не заряжается';
      },
      (message) {
        _chargingText = message;
      },
    );
  }

  Future<void> _getBatteryLevel() async {
    await _perform(
      () async {
        final level = await PlatformService.getBatteryLevel();

        return 'Заряд батареи: $level%';
      },
      (message) {
        _batteryText = message;
      },
    );
  }

  void _openAlarm() {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final hour = int.parse(_hourController.text);
    final minute = int.parse(_minuteController.text);
    final label = _labelController.text.trim();

    _perform(
      () async {
        await PlatformService.openAlarm(
          hour: hour,
          minute: minute,
          label: label,
        );

        final time =
            '${hour.toString().padLeft(2, '0')}:'
            '${minute.toString().padLeft(2, '0')}';

        return 'Запрос на будильник $time передан приложению часов';
      },
      (message) {
        _alarmText = message;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Platform Channels')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Состояние зарядки',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(_chargingText),

            const SizedBox(height: 8),

            FilledButton(
              onPressed: !_busy && PlatformService.isAndroid
                  ? _checkCharging
                  : null,
              child: const Text('Проверить зарядку'),
            ),

            const SizedBox(height: 24),

            const Text(
              'Уровень заряда батареи',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(PlatformService.batteryPlatformName),

            const SizedBox(height: 8),

            Text(_batteryText),

            const SizedBox(height: 8),

            FilledButton(
              onPressed: !_busy && PlatformService.supportsBattery
                  ? _getBatteryLevel
                  : null,
              child: const Text('Получить заряд батареи'),
            ),

            const SizedBox(height: 24),

            const Text(
              'Будильник',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Form(
              key: _formKey,

              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _hourController,
                          enabled: !_busy,
                          keyboardType: TextInputType.number,

                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(2),
                          ],

                          decoration: const InputDecoration(
                            labelText: 'Часы',
                            border: OutlineInputBorder(),
                          ),

                          validator: (value) {
                            final hour = int.tryParse(value ?? '');

                            if (hour == null || hour < 0 || hour > 23) {
                              return 'От 0 до 23';
                            }

                            return null;
                          },
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: TextFormField(
                          controller: _minuteController,
                          enabled: !_busy,
                          keyboardType: TextInputType.number,

                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(2),
                          ],

                          decoration: const InputDecoration(
                            labelText: 'Минуты',
                            border: OutlineInputBorder(),
                          ),

                          validator: (value) {
                            final minute = int.tryParse(value ?? '');

                            if (minute == null || minute < 0 || minute > 59) {
                              return 'От 0 до 59';
                            }

                            return null;
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _labelController,
                    enabled: !_busy,

                    decoration: const InputDecoration(
                      labelText: 'Название будильника',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            FilledButton(
              onPressed: !_busy && PlatformService.isAndroid
                  ? _openAlarm
                  : null,
              child: const Text('Открыть установку будильника'),
            ),

            const SizedBox(height: 8),

            Text(_alarmText),

            if (_busy) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
            ],

            if (!PlatformService.isAndroid) ...[
              const SizedBox(height: 16),
              const Text(
                'Проверка зарядки и запуск часов '
                'на этой странице реализованы для Android.',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

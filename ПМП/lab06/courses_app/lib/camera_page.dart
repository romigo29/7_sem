import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';


class CameraPhotoStore {
  static Uint8List? photo;
  static String? recoveryError;


  static Future<void> restoreLostPhoto() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    try {
      final response = await ImagePicker().retrieveLostData();

      if (response.isEmpty) {
        return;
      }

      final files = response.files;

      if (files != null && files.isNotEmpty) {
        photo = await files.first.readAsBytes();
      } else if (response.exception != null) {
        recoveryError =
            'Не удалось восстановить фотографию: '
            '${response.exception!.message ?? response.exception!.code}';
      }
    } catch (error) {
      recoveryError = 'Ошибка восстановления фотографии: $error';
    }
  }
}

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  final ImagePicker _picker = ImagePicker();

  Uint8List? _photo;
  String? _error;
  bool _isBusy = false;

  bool get _supportsCamera =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();

    _photo = CameraPhotoStore.photo;
    _error = CameraPhotoStore.recoveryError;
  }

  Future<void> _takePhoto() async {
    if (_isBusy || !_supportsCamera) {
      return;
    }

    setState(() {
      _isBusy = true;
      _error = null;
    });

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        maxWidth: 1600,
        imageQuality: 85,
      );

      if (image == null) {
        return;
      }

      final bytes = await image.readAsBytes();

      CameraPhotoStore.photo = bytes;
      CameraPhotoStore.recoveryError = null;

      if (!mounted) {
        return;
      }

      setState(() {
        _photo = bytes;
      });
    } on PlatformException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _error =
            'Не удалось получить фотографию: '
            '${error.message ?? error.code}';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _error = 'Ошибка получения фотографии: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FF),
      appBar: AppBar(
        title: const Text('Фото с камеры'),
        backgroundColor: const Color(0xFFF7F6FF),
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 360,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2DDEE)),
                ),
                child: _photo == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined,
                            size: 64,
                            color: Color(0xFF81749C),
                          ),
                          SizedBox(height: 16),
                          Text('Фотография ещё не сделана'),
                        ],
                      )
                    : Image.memory(
                        _photo!,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Text('Не удалось показать фотографию'),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _isBusy || !_supportsCamera ? null : _takePhoto,
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(
                  _isBusy
                      ? 'Получение фотографии…'
                      : _photo == null
                      ? 'Сделать фотографию'
                      : 'Сделать новое фото',
                ),
              ),
              if (_isBusy) ...[
                const SizedBox(height: 16),
                const Center(child: CircularProgressIndicator()),
              ],
              if (!_supportsCamera) ...[
                const SizedBox(height: 16),
                const Text(
                  'Эта демонстрация камеры рассчитана на Android и iOS.',
                  textAlign: TextAlign.center,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

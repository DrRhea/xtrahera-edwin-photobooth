import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class BoothProvider extends ChangeNotifier {
  BoothProvider({required List<CameraDescription> cameras})
      : _cameras = cameras;

  final List<CameraDescription> _cameras;

  CameraController? _controller;
  bool _isInitializing = false;
  bool _isCountingDown = false;
  int _countdown = 0;
  XFile? _lastCapture;
  List<XFile> _capturedPhotos = [];
  bool _flashEnabled = false;
  int _currentPhotoIndex = 0;
  static const int _totalPhotos = 3;

  CameraController? get controller => _controller;
  bool get isInitializing => _isInitializing;
  bool get isCountingDown => _isCountingDown;
  int get countdown => _countdown;
  XFile? get lastCapture => _lastCapture;
  List<XFile> get capturedPhotos => List.unmodifiable(_capturedPhotos);
  bool get flashEnabled => _flashEnabled;
  int get currentPhotoIndex => _currentPhotoIndex;
  int get totalPhotos => _totalPhotos;
  bool get isMultiPhotoMode => _capturedPhotos.isNotEmpty;
  bool get isMultiPhotoComplete => _capturedPhotos.length >= _totalPhotos;

  Future<bool> ensureInitialized() async {
    if (_controller != null && _controller!.value.isInitialized) {
      return true;
    }
    if (_cameras.isEmpty) return false;

    final status = await Permission.camera.request();
    if (!status.isGranted) return false;

    _isInitializing = true;
    notifyListeners();
    _controller = CameraController(
      _cameras.first,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    try {
      await _controller!.initialize();
      await _updateFlashMode();
      return true;
    } catch (_) {
      return false;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> toggleFlash() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    _flashEnabled = !_flashEnabled;
    await _updateFlashMode();
    notifyListeners();
  }

  Future<void> _updateFlashMode() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    try {
      await _controller!.setFlashMode(
        _flashEnabled ? FlashMode.torch : FlashMode.off,
      );
    } catch (_) {
      // Ignore jika flash tidak tersedia
    }
  }

  void resetMultiPhoto() {
    _capturedPhotos.clear();
    _currentPhotoIndex = 0;
    _lastCapture = null;
    notifyListeners();
  }

  Future<XFile?> startCountdownAndCapture({Function(int)? onCountdown}) async {
    if (_isCountingDown) return null;
    if (!await ensureInitialized()) return null;

    _isCountingDown = true;
    _countdown = 3;
    notifyListeners();

    final completer = Completer<XFile?>();
    Timer.periodic(const Duration(seconds: 1), (timer) async {
      _countdown -= 1;
      onCountdown?.call(_countdown);
      notifyListeners();
      if (_countdown <= 0) {
        timer.cancel();
        try {
          _lastCapture = await _controller?.takePicture();
          completer.complete(_lastCapture);
        } catch (e) {
          completer.completeError(e);
        } finally {
          _isCountingDown = false;
          notifyListeners();
        }
      }
    });
    return completer.future;
  }

  Future<List<XFile>> startMultiPhotoCapture({
    Function(int)? onCountdown,
    Function(int, int)? onPhotoTaken,
  }) async {
    if (_isCountingDown) return [];
    if (!await ensureInitialized()) return [];

    _capturedPhotos.clear();
    _currentPhotoIndex = 0;

    for (int i = 0; i < _totalPhotos; i++) {
      _currentPhotoIndex = i + 1;
      notifyListeners();

      final photo = await startCountdownAndCapture(onCountdown: onCountdown);
      if (photo == null) {
        break;
      }

      _capturedPhotos.add(photo);
      onPhotoTaken?.call(_capturedPhotos.length, _totalPhotos);
      notifyListeners();

      // Delay antar foto (kecuali foto terakhir)
      if (i < _totalPhotos - 1) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }

    return List.from(_capturedPhotos);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}


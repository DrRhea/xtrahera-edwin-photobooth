import 'package:audioplayers/audioplayers.dart';

class SoundService {
  SoundService() {
    _player = AudioPlayer();
  }

  late final AudioPlayer _player;

  // Play beep untuk countdown (3, 2, 1)
  Future<void> playBeep() async {
    try {
      // Generate beep tone sederhana
      // Menggunakan system notification sound sebagai fallback
      await _player.play(AssetSource('sounds/beep.mp3'));
    } catch (_) {
      // Jika asset tidak ada, gunakan system sound
      try {
        await _player.play(AssetSource('sounds/notification.mp3'));
      } catch (_) {
        // Silent fallback jika tidak ada sound
      }
    }
  }

  // Play sound untuk capture (lebih panjang)
  Future<void> playCaptureSound() async {
    try {
      await _player.play(AssetSource('sounds/capture.mp3'));
    } catch (_) {
      try {
        // Fallback ke beep panjang
        await _player.play(AssetSource('sounds/beep_long.mp3'));
      } catch (_) {
        // Silent fallback
      }
    }
  }

  void dispose() {
    _player.dispose();
  }
}


import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AppSoundService {
  AppSoundService._() {
    _player.setPlayerMode(PlayerMode.lowLatency);
  }

  static final AppSoundService instance = AppSoundService._();

  final AudioPlayer _player = AudioPlayer();

  final ValueNotifier<bool> isSoundEnabled = ValueNotifier<bool>(true);

  void setSoundEnabled(bool enabled) {
    isSoundEnabled.value = enabled;
    if (!enabled) {
      _player.stop();
    }
  }

  Future<void> play(String assetPath) async {
    if (!isSoundEnabled.value) return;

    try {
      final cleanPath = assetPath.replaceFirst('assets/', '');
      await _player.stop();
      await _player.play(AssetSource(cleanPath));
    } catch (_) {}
  }
}

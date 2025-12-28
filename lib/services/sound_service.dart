import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

// Define the enum outside the class for easier access
enum SoundEffect {
  dotSelect,
  chainComplete,
  chainBreak,
  comboMultiplier,
  gameComplete,
  buttonTap,
}

class SoundService extends ChangeNotifier {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  double _volume = 0.7;

  // Sound file mappings for MP3 files
  final Map<SoundEffect, String> _soundFiles = {
    SoundEffect.dotSelect: 'sounds/dot_select.mp3',
    SoundEffect.chainComplete: 'sounds/chain_complete.mp3',
    SoundEffect.chainBreak: 'sounds/chain_break.mp3',
    SoundEffect.comboMultiplier: 'sounds/combo.mp3',
    SoundEffect.gameComplete: 'sounds/game_complete.mp3',
    SoundEffect.buttonTap: 'sounds/button_tap.mp3',
  };

  // Initialize sound service
  Future<void> initialize() async {
    await _audioPlayer.setVolume(_volume);
  }

  // Play sound effect
  Future<void> playSound(SoundEffect effect, {double? volume}) async {
    if (!_soundEnabled) return;
    
    try {
      final soundFile = _soundFiles[effect];
      if (soundFile != null) {
        await _audioPlayer.play(AssetSource(soundFile));
        if (volume != null) {
          await _audioPlayer.setVolume(volume);
        }
      }
    } catch (e) {
      // Fallback to system sound or haptic feedback
      await HapticFeedback.lightImpact();
    }
  }

  // Play chain completion sound with dynamic pitch based on chain length
  Future<void> playChainSound(int chainLength) async {
    if (!_soundEnabled) return;
    
    // Adjust volume based on chain length
    double volume = (_volume * (0.5 + (chainLength * 0.1))).clamp(0.0, 1.0);
    
    if (chainLength >= 5) {
      // Special combo sound for longer chains
      await playSound(SoundEffect.comboMultiplier, volume: volume);
    } else {
      await playSound(SoundEffect.chainComplete, volume: volume);
    }
  }

  // Getters
  bool get isSoundEnabled => _soundEnabled;
  bool get isMusicEnabled => _musicEnabled;
  bool get soundEnabled => _soundEnabled;
  double get volume => _volume;

  // Setters
  set soundEnabled(bool enabled) {
    _soundEnabled = enabled;
    notifyListeners();
  }

  set volume(double vol) {
    _volume = vol.clamp(0.0, 1.0);
    _audioPlayer.setVolume(_volume);
    notifyListeners();
  }

  // Toggle methods for Settings screen
  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    notifyListeners();
  }

  void toggleMusic() {
    _musicEnabled = !_musicEnabled;
    notifyListeners();
  }

  // Dispose resources
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Service audio complet et réglable (0 F, hors ligne via assets WAV).
/// Configure le flux audio Android en mode Jeu (Media) pour garantir un son
/// clairement audible, avec réglage du volume de 0 % à 100 %.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  bool soundEnabled = true;
  bool hapticsEnabled = true;
  double volume = 1.0; // Volume à 100 % par défaut

  bool _contextConfigured = false;
  AudioPlayer? _dicePlayer;
  AudioPlayer? _stepPlayer;
  AudioPlayer? _fxPlayer;

  Future<void> _ensureAudioContext() async {
    if (_contextConfigured) return;
    _contextConfigured = true;
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.ambient,
            options: const {AVAudioSessionOptions.mixWithOthers},
          ),
        ),
      );
    } catch (_) {}
  }

  AudioPlayer _getDicePlayer() => _dicePlayer ??= AudioPlayer();
  AudioPlayer _getStepPlayer() => _stepPlayer ??= AudioPlayer();
  AudioPlayer _getFxPlayer() => _fxPlayer ??= AudioPlayer();

  Future<void> setVolume(double newVolume) async {
    volume = newVolume.clamp(0.0, 1.0);
    if (volume == 0.0) {
      soundEnabled = false;
    } else if (!soundEnabled) {
      soundEnabled = true;
    }
    try {
      await _dicePlayer?.setVolume(volume);
      await _stepPlayer?.setVolume(volume);
      await _fxPlayer?.setVolume(volume);
    } catch (_) {}
  }

  Future<void> _playAsset(AudioPlayer player, String fileName) async {
    if (!soundEnabled || volume <= 0.0) return;
    try {
      await _ensureAudioContext();
      await player.play(
        AssetSource('sounds/$fileName'),
        volume: volume,
      );
    } catch (_) {
      // Fallback système si le canal audio natif échoue.
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }

  /// Son du lancer et du roulement des dés.
  Future<void> playDiceRoll() async {
    await _playAsset(_getDicePlayer(), 'dice_roll.wav');
    if (hapticsEnabled) {
      try {
        await HapticFeedback.mediumImpact();
      } catch (_) {}
    }
  }

  /// Son des dés qui retombent et se posent sur le plateau.
  Future<void> playDiceLand() async {
    await _playAsset(_getDicePlayer(), 'dice_land.wav');
    if (hapticsEnabled) {
      try {
        await HapticFeedback.lightImpact();
      } catch (_) {}
    }
  }

  /// Son de chaque pas du pion sur le plateau.
  Future<void> playPawnStep() async {
    await _playAsset(_getStepPlayer(), 'pawn_step.wav');
    if (hapticsEnabled) {
      try {
        await HapticFeedback.selectionClick();
      } catch (_) {}
    }
  }

  Future<void> playCorrectAnswer() async {
    await _playAsset(_getFxPlayer(), 'correct.wav');
    if (hapticsEnabled) {
      try {
        await HapticFeedback.lightImpact();
      } catch (_) {}
    }
  }

  Future<void> playWrongAnswer() async {
    await _playAsset(_getFxPlayer(), 'wrong.wav');
    if (hapticsEnabled) {
      try {
        await HapticFeedback.heavyImpact();
      } catch (_) {}
    }
  }

  Future<void> playAcquireTerritory() async {
    await _playAsset(_getFxPlayer(), 'acquire.wav');
    if (hapticsEnabled) {
      try {
        await HapticFeedback.mediumImpact();
      } catch (_) {}
    }
  }

  Future<void> playMasteryUpgrade() async {
    await _playAsset(_getFxPlayer(), 'acquire.wav');
    if (hapticsEnabled) {
      try {
        await HapticFeedback.mediumImpact();
      } catch (_) {}
    }
  }

  Future<void> playVictory() async {
    await _playAsset(_getFxPlayer(), 'victory.wav');
    if (hapticsEnabled) {
      try {
        await HapticFeedback.heavyImpact();
      } catch (_) {}
    }
  }
}

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Service audio complet et réglable (0 F, hors ligne via assets WAV).
/// Gère les bruitages des dés (roulement + chute), des pions (pas par case),
/// des réponses, acquisitions et victoires, avec réglage du volume.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  bool soundEnabled = true;
  bool hapticsEnabled = true;
  double volume = 0.85; // 0.0 à 1.0

  AudioPlayer? _dicePlayer;
  AudioPlayer? _stepPlayer;
  AudioPlayer? _fxPlayer;

  AudioPlayer _getDicePlayer() => _dicePlayer ??= AudioPlayer();

  AudioPlayer _getStepPlayer() =>
      _stepPlayer ??= AudioPlayer()..setPlayerMode(PlayerMode.lowLatency);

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
      await player.stop();
      await player.setVolume(volume);
      await player.play(AssetSource('sounds/$fileName'));
    } catch (_) {
      // Fallback silencieux si canal plateforme indisponible (ex: tests unitaires).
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

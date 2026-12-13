import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Service audio complet et réglable (0 F, hors ligne via assets).
/// Gère la musique de fond en boucle (signature sonore) et les bruitages
/// sur des lecteurs séparés afin qu'ils se complètent sans jamais se couper.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  bool soundEnabled = true;
  bool hapticsEnabled = true;
  double volume = 1.0; // Volume des bruitages à 100 % par défaut

  bool musicEnabled = true;
  double musicVolume = 0.25; // Volume doux de la musique de fond (25 %)

  bool _contextConfigured = false;
  bool _bgmStarted = false;
  AudioPlayer? _bgmPlayer;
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

  AudioPlayer _getBgmPlayer() => _bgmPlayer ??= AudioPlayer();
  AudioPlayer _getDicePlayer() => _dicePlayer ??= AudioPlayer();
  AudioPlayer _getStepPlayer() => _stepPlayer ??= AudioPlayer();
  AudioPlayer _getFxPlayer() => _fxPlayer ??= AudioPlayer();

  /// Lance la musique de fond en boucle dès l'ouverture de l'application.
  Future<void> startBackgroundMusic() async {
    if (!musicEnabled || musicVolume <= 0.0) return;
    try {
      await _ensureAudioContext();
      final player = _getBgmPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(musicVolume);
      await player.play(
        AssetSource('sounds/theme_fond.mp3'),
        volume: musicVolume,
      );
      _bgmStarted = true;
    } catch (_) {}
  }

  /// Active ou coupe (mute) la musique de fond.
  Future<void> setMusicEnabled(bool enabled) async {
    musicEnabled = enabled;
    try {
      if (!enabled) {
        await _bgmPlayer?.pause();
      } else {
        if (musicVolume <= 0.0) {
          musicVolume = 0.25;
        }
        if (_bgmStarted) {
          await _bgmPlayer?.setVolume(musicVolume);
          await _bgmPlayer?.resume();
        } else {
          await startBackgroundMusic();
        }
      }
    } catch (_) {}
  }

  /// Règle le volume de la musique de fond de 0 % à 100 %.
  Future<void> setMusicVolume(double newVolume) async {
    musicVolume = newVolume.clamp(0.0, 1.0);
    if (musicVolume == 0.0) {
      musicEnabled = false;
      try {
        await _bgmPlayer?.pause();
      } catch (_) {}
      return;
    }

    musicEnabled = true;
    try {
      if (_bgmStarted) {
        await _bgmPlayer?.setVolume(musicVolume);
        await _bgmPlayer?.resume();
      } else {
        await startBackgroundMusic();
      }
    } catch (_) {}
  }

  /// Met la musique en pause quand l'application passe en arrière-plan.
  Future<void> setAppBackgrounded(bool isBackground) async {
    if (!musicEnabled || !_bgmStarted) return;
    try {
      if (isBackground) {
        await _bgmPlayer?.pause();
      } else {
        await _bgmPlayer?.resume();
      }
    } catch (_) {}
  }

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

import 'package:flutter/services.dart';

/// Service d'ambiance sonore discrète (0 F, natif Flutter sans dépendance).
/// Gère les retours sonores et haptiques avec option d'activation/désactivation.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  bool soundEnabled = true;
  bool hapticsEnabled = true;

  Future<void> playDiceRoll() async {
    if (soundEnabled) await SystemSound.play(SystemSoundType.click);
    if (hapticsEnabled) await HapticFeedback.mediumImpact();
  }

  Future<void> playPawnStep() async {
    if (soundEnabled) await SystemSound.play(SystemSoundType.click);
    if (hapticsEnabled) await HapticFeedback.selectionClick();
  }

  Future<void> playCorrectAnswer() async {
    if (soundEnabled) await SystemSound.play(SystemSoundType.click);
    if (hapticsEnabled) await HapticFeedback.lightImpact();
  }

  Future<void> playWrongAnswer() async {
    if (hapticsEnabled) await HapticFeedback.heavyImpact();
  }

  Future<void> playAcquireTerritory() async {
    if (soundEnabled) await SystemSound.play(SystemSoundType.click);
    if (hapticsEnabled) await HapticFeedback.mediumImpact();
  }

  Future<void> playMasteryUpgrade() async {
    if (soundEnabled) await SystemSound.play(SystemSoundType.click);
    if (hapticsEnabled) await HapticFeedback.mediumImpact();
  }

  Future<void> playVictory() async {
    if (soundEnabled) await SystemSound.play(SystemSoundType.click);
    if (hapticsEnabled) await HapticFeedback.heavyImpact();
  }
}

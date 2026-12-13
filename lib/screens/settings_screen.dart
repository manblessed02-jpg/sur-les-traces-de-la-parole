import 'package:flutter/material.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

/// Écran Paramètres (musique de fond, effets sonores, volume, vibrations, objectif).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _sound = SoundService.instance;
  final _storage = StorageService.instance;

  @override
  Widget build(BuildContext context) {
    final volumePct = (_sound.volume * 100).round();
    final musicPct = (_sound.musicVolume * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Musique de fond'),
                  subtitle: const Text(
                    'Signature sonore douce en boucle pendant toute la session',
                  ),
                  value: _sound.musicEnabled,
                  activeColor: AppTheme.vertProfond,
                  onChanged: (val) async {
                    await _sound.setMusicEnabled(val);
                    if (mounted) setState(() {});
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Volume de la musique',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.vertProfond,
                            ),
                          ),
                          Text(
                            '$musicPct %',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.boisTable,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.music_off,
                              size: 20, color: AppTheme.texteDoux),
                          Expanded(
                            child: Slider(
                              value: _sound.musicVolume,
                              min: 0.0,
                              max: 1.0,
                              divisions: 20,
                              activeColor: AppTheme.vertProfond,
                              onChanged: (v) async {
                                await _sound.setMusicVolume(v);
                                if (mounted) setState(() {});
                              },
                            ),
                          ),
                          const Icon(Icons.music_note,
                              size: 20, color: AppTheme.vertProfond),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Effets sonores'),
                  subtitle: const Text(
                    'Dés qui roulent et retombent, pas des pions, cartes et victoires',
                  ),
                  value: _sound.soundEnabled,
                  activeColor: AppTheme.vertProfond,
                  onChanged: (val) => setState(() => _sound.soundEnabled = val),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Volume des bruitages',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.vertProfond,
                            ),
                          ),
                          Text(
                            '$volumePct %',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.boisTable,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.volume_mute,
                              size: 20, color: AppTheme.texteDoux),
                          Expanded(
                            child: Slider(
                              value: _sound.volume,
                              min: 0.0,
                              max: 1.0,
                              divisions: 10,
                              activeColor: AppTheme.vertProfond,
                              onChanged: (v) {
                                setState(() {
                                  _sound.setVolume(v);
                                });
                              },
                            ),
                          ),
                          const Icon(Icons.volume_up,
                              size: 20, color: AppTheme.vertProfond),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: _sound.soundEnabled
                              ? () async {
                                  await _sound.playDiceRoll();
                                  await Future.delayed(
                                      const Duration(milliseconds: 520));
                                  await _sound.playDiceLand();
                                }
                              : null,
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: const Text('Tester le son des dés'),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Vibrations tactiles'),
                  subtitle: const Text('Retour haptique sur mobile'),
                  value: _sound.hapticsEnabled,
                  activeColor: AppTheme.vertProfond,
                  onChanged: (val) =>
                      setState(() => _sound.hapticsEnabled = val),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Objectif de points pour gagner une partie',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.vertProfond,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 60, label: Text('60 pts (Rapide)')),
                      ButtonSegment(value: 80, label: Text('80 pts (Standard)')),
                      ButtonSegment(value: 100, label: Text('100 pts (Longue)')),
                    ],
                    selected: {_storage.defaultVictoryTarget},
                    onSelectionChanged: (val) {
                      setState(() => _storage.defaultVictoryTarget = val.first);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

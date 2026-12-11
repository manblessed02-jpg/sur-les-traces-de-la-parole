import 'package:flutter/material.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

/// Écran Paramètres (sons, vibrations, objectif de points) — Phase 6.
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
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Sons discrets'),
                  subtitle: const Text('Lancer de dés, réponses et victoires'),
                  value: _sound.soundEnabled,
                  activeColor: AppTheme.vertProfond,
                  onChanged: (val) => setState(() => _sound.soundEnabled = val),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Vibrations tactiles'),
                  subtitle: const Text('Retour haptique discret sur mobile'),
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

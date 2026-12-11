import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

/// Écran d'historique des parties terminées (Phase 6).
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = StorageService.instance.history;

    return Scaffold(
      appBar: AppBar(title: const Text('Historique des parties')),
      body: entries.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Aucune partie terminée pour le moment.\nLance une partie pour enregistrer ton parcours !',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: AppTheme.texteDoux),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: entries.length,
              itemBuilder: (context, idx) {
                final e = entries[idx];
                final dateStr =
                    '${e.date.day.toString().padLeft(2, '0')}/${e.date.month.toString().padLeft(2, '0')}/${e.date.year}';
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppTheme.vertProfond,
                      foregroundColor: AppTheme.orClair,
                      child: Icon(Icons.emoji_events),
                    ),
                    title: Text(
                      'Vainqueur : ${e.winnerName} (${e.winnerPoints} pts)',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '$dateStr • Participants : ${e.playerNames.join(', ')}',
                    ),
                  ),
                );
              },
            ),
    );
  }
}

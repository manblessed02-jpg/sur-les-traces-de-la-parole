import 'package:flutter/material.dart';
import '../data/cards_data.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

/// Écran Profil, Statistiques personnelles, Versets mémorisés et Badges symboliques.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService.instance;
    final badges = storage.getBadges();

    return Scaffold(
      appBar: AppBar(title: const Text('Progression & Badges')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Statistiques ludiques',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.vertProfond,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _statRow('Parties terminées', '${storage.totalGamesPlayed}'),
                  _statRow(
                    'Cartes découvertes',
                    '${storage.discoveredCardIds.length} / ${CardsData.initialCards.length}',
                  ),
                  _statRow(
                    'Bonnes réponses',
                    '${storage.totalCorrectAnswers}',
                  ),
                  _statRow(
                    'Versets mémorisés',
                    '${storage.memorizedVerseRefs.length}',
                  ),
                  _statRow(
                    'Thèmes explorés',
                    '${storage.exploredFamilies.length} / 8',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Badges symboliques de progression',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.vertProfond,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ces badges récompensent uniquement ta progression dans le jeu.',
            style: TextStyle(fontSize: 12, color: AppTheme.texteDoux),
          ),
          const SizedBox(height: 8),
          ...badges.map(
            (b) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      b.unlocked ? AppTheme.orDoux : Colors.grey.shade300,
                  foregroundColor:
                      b.unlocked ? AppTheme.vertProfond : Colors.grey.shade600,
                  child: Icon(b.unlocked ? Icons.verified : Icons.lock_outline),
                ),
                title: Text(
                  b.titre,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: b.unlocked ? AppTheme.vertProfond : AppTheme.texteDoux,
                  ),
                ),
                subtitle: Text(b.description),
              ),
            ),
          ),
          if (storage.memorizedVerseRefs.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Versets déjà validés (Mémoire vivante)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.vertProfond,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: storage.memorizedVerseRefs
                  .map((ref) => Chip(
                        label: Text(ref),
                        backgroundColor: AppTheme.orClair,
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: AppTheme.bleuRoyal,
            ),
          ),
        ],
      ),
    );
  }
}

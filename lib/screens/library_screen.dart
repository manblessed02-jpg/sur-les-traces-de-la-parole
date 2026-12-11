import 'package:flutter/material.dart';
import '../data/cards_data.dart';
import '../models/biblical_card.dart';
import '../theme/app_theme.dart';

/// Écran de consultation de la Bibliothèque biblique (204 cartes, 6 catégories, 3 niveaux).
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  CardCategory? _selectedCategory;
  DifficultyLevel? _selectedDifficulty;
  String _searchQuery = '';

  List<BiblicalCard> get _filteredCards {
    return CardsData.initialCards.where((c) {
      if (_selectedCategory != null && c.category != _selectedCategory) {
        return false;
      }
      if (_selectedDifficulty != null && c.difficulty != _selectedDifficulty) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return c.question.toLowerCase().contains(q) ||
            c.referenceBiblique.toLowerCase().contains(q) ||
            c.id.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cards = _filteredCards;

    return Scaffold(
      appBar: AppBar(
        title: Text('Bibliothèque (${cards.length}/${CardsData.initialCards.length})'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher une référence (ex. Psaume 23) ou un mot...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Toutes catégories'),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 6),
                for (final cat in CardCategory.values) ...[
                  FilterChip(
                    label: Text(cat.label),
                    selected: _selectedCategory == cat,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Tous niveaux'),
                  selected: _selectedDifficulty == null,
                  onSelected: (_) => setState(() => _selectedDifficulty = null),
                ),
                const SizedBox(width: 6),
                for (final diff in DifficultyLevel.values) ...[
                  ChoiceChip(
                    label: Text(diff.label),
                    selected: _selectedDifficulty == diff,
                    onSelected: (_) =>
                        setState(() => _selectedDifficulty = diff),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const Divider(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: cards.length,
              itemBuilder: (context, idx) {
                final card = cards[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    title: Text(
                      card.question,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppTheme.texteSombre,
                      ),
                    ),
                    subtitle: Text(
                      '${card.id} • ${card.category.label} • ${card.difficulty.label} • ${card.referenceBiblique}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.bleuRoyal,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Réponse : ${card.correctAnswer}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.vertProfond,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              card.explication,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

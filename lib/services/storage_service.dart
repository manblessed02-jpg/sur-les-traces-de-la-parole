import '../models/biblical_card.dart';

class GameHistoryEntry {
  final DateTime date;
  final String winnerName;
  final int winnerPoints;
  final List<String> playerNames;

  const GameHistoryEntry({
    required this.date,
    required this.winnerName,
    required this.winnerPoints,
    required this.playerNames,
  });
}

class SymbolicBadge {
  final String id;
  final String titre;
  final String description;
  final bool unlocked;

  const SymbolicBadge({
    required this.id,
    required this.titre,
    required this.description,
    required this.unlocked,
  });
}

/// Service de sauvegarde et de progression locale (Phase 6).
/// Conserve l'historique des parties, les cartes découvertes, les versets
/// mémorisés, les thèmes explorés et des badges symboliques de progression
/// (sans jamais prétendre mesurer la foi ou la valeur spirituelle).
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  final List<GameHistoryEntry> history = [];
  final Set<String> discoveredCardIds = {};
  final Set<String> memorizedVerseRefs = {};
  final Set<String> exploredFamilies = {};

  int totalGamesPlayed = 0;
  int totalCorrectAnswers = 0;
  int totalTerritoriesAcquired = 0;
  int defaultVictoryTarget = 80;

  void recordCardAnswered({
    required BiblicalCard card,
    required bool isCorrect,
  }) {
    discoveredCardIds.add(card.id);
    if (isCorrect) {
      totalCorrectAnswers += 1;
      if (card.category == CardCategory.memoireVivante) {
        memorizedVerseRefs.add(card.referenceBiblique);
      }
    }
  }

  void recordTerritoryExplored(String familyName) {
    totalTerritoriesAcquired += 1;
    exploredFamilies.add(familyName);
  }

  void recordGameFinished({
    required String winnerName,
    required int winnerPoints,
    required List<String> playerNames,
  }) {
    totalGamesPlayed += 1;
    history.insert(
      0,
      GameHistoryEntry(
        date: DateTime.now(),
        winnerName: winnerName,
        winnerPoints: winnerPoints,
        playerNames: playerNames,
      ),
    );
  }

  List<SymbolicBadge> getBadges() {
    return [
      SymbolicBadge(
        id: 'first_game',
        titre: 'Premier parcours',
        description: 'Terminer une première partie complète.',
        unlocked: totalGamesPlayed >= 1,
      ),
      SymbolicBadge(
        id: 'curious_reader',
        titre: 'Lecteur curieux',
        description: 'Découvrir au moins 10 cartes bibliques.',
        unlocked: discoveredCardIds.length >= 10,
      ),
      SymbolicBadge(
        id: 'living_memory',
        titre: 'Mémoire fidèle',
        description: 'Réussir au moins 5 cartes de Mémoire vivante.',
        unlocked: memorizedVerseRefs.length >= 5,
      ),
      SymbolicBadge(
        id: 'explorer',
        titre: 'Explorateur des Écritures',
        description: 'Explorer au moins 3 thèmes bibliques différents.',
        unlocked: exploredFamilies.length >= 3,
      ),
      SymbolicBadge(
        id: 'perseverant',
        titre: 'Persévérant',
        description: 'Donner 20 bonnes réponses cumulées.',
        unlocked: totalCorrectAnswers >= 20,
      ),
    ];
  }

  void resetForTest() {
    history.clear();
    discoveredCardIds.clear();
    memorizedVerseRefs.clear();
    exploredFamilies.clear();
    totalGamesPlayed = 0;
    totalCorrectAnswers = 0;
    totalTerritoriesAcquired = 0;
    defaultVictoryTarget = 80;
  }
}

import 'dart:convert';
import 'dart:io';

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

/// Service de sauvegarde et de progression locale (Phase 6 + reprise de partie).
/// Conserve l'historique des parties, les cartes découvertes, les versets
/// mémorisés, les thèmes explorés, les badges symboliques et la partie en cours.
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

  Map<String, dynamic>? _activeSaveJson;

  File get _saveFile =>
      File('${Directory.systemTemp.path}/sur_les_traces_parole_save.json');

  void saveActiveGame(Map<String, dynamic> engineJson) {
    _activeSaveJson = Map<String, dynamic>.from(engineJson);
    try {
      _saveFile.writeAsStringSync(jsonEncode(engineJson));
    } catch (_) {
      // Fallback silencieux en mémoire si le système de fichiers est restreint.
    }
  }

  Map<String, dynamic>? loadActiveGame() {
    if (_activeSaveJson != null) return _activeSaveJson;
    try {
      if (_saveFile.existsSync()) {
        final raw = _saveFile.readAsStringSync();
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          _activeSaveJson = decoded;
          return decoded;
        }
      }
    } catch (_) {
      // Lecture ignorée en cas d'erreur disque.
    }
    return null;
  }

  bool hasSavedGame() => loadActiveGame() != null;

  void clearActiveGame() {
    _activeSaveJson = null;
    try {
      if (_saveFile.existsSync()) {
        _saveFile.deleteSync();
      }
    } catch (_) {}
  }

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
    clearActiveGame();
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
    clearActiveGame();
  }
}

import 'pawn.dart';

/// Niveaux de maîtrise sur un territoire biblique (remplacent maisons/hôtels).
enum MasteryLevel {
  aucun(0, 'Aucun'),
  decouverte(1, 'Découverte'),
  comprehension(2, 'Compréhension'),
  maitrise(3, 'Maîtrise'),
  approfondissement(4, 'Approfondissement'),
  expertise(5, 'Expertise');

  final int level;
  final String label;
  const MasteryLevel(this.level, this.label);
}

/// Niveaux de difficulté de l'adversaire virtuel (Phase 4).
enum AiDifficulty {
  debutant('Débutant'),
  intermediaire('Intermédiaire'),
  expert('Expert');

  final String label;
  const AiDifficulty(this.label);
}

class Player {
  final String id;
  final String nom;
  final GamePawn pawn;
  final bool isAi;
  final AiDifficulty? aiDifficulty;
  int position; // 0 à 39
  int knowledgePoints; // Points de connaissance (jamais un achat de grâce/salut)
  final List<int> ownedTileIndices;
  final Map<int, int> tileMasteryLevels; // tileIndex -> 1..5
  bool skipNextTurn;
  int consecutiveDoubles;
  int questionsAnsweredCorrectly;

  Player({
    required this.id,
    required this.nom,
    required this.pawn,
    this.isAi = false,
    this.aiDifficulty,
    this.position = 0,
    this.knowledgePoints = 30,
    List<int>? ownedTileIndices,
    Map<int, int>? tileMasteryLevels,
    this.skipNextTurn = false,
    this.consecutiveDoubles = 0,
    this.questionsAnsweredCorrectly = 0,
  })  : ownedTileIndices = ownedTileIndices ?? [],
        tileMasteryLevels = tileMasteryLevels ?? {};
}

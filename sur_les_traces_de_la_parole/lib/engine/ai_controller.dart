import 'dart:math';

import '../models/biblical_card.dart';
import '../models/board_tile.dart';
import '../models/player.dart';
import 'game_engine.dart';

/// Contrôleur stratégique de l'intelligence artificielle (Phase 4).
/// L'IA respecte exactement les mêmes règles que les joueurs humains.
class AiController {
  final Random _random;

  AiController({Random? random}) : _random = random ?? Random();

  /// Réserve minimale de points que l'IA souhaite conserver selon son niveau.
  int _safetyReserve(AiDifficulty diff) {
    switch (diff) {
      case AiDifficulty.debutant:
        return 2;
      case AiDifficulty.intermediaire:
        return 5;
      case AiDifficulty.expert:
        return 8;
    }
  }

  /// Compte combien de territoires d'une famille donnée l'IA possède déjà.
  int _ownedInFamily(GameEngine engine, Player ai, TileFamily family) {
    return engine.board
        .where((t) =>
            t.isTerritoire &&
            t.family == family &&
            ai.ownedTileIndices.contains(t.index))
        .length;
  }

  /// Nombre total de territoires dans une famille donnée.
  int _totalInFamily(GameEngine engine, TileFamily family) {
    return engine.board
        .where((t) => t.isTerritoire && t.family == family)
        .length;
  }

  /// Décide si l'IA acquiert un domaine libre en respectant les règles.
  bool shouldAcquireTile(GameEngine engine, Player ai, BoardTile tile) {
    if (!tile.isTerritoire || engine.ownerOfTile(tile.index) != null) {
      return false;
    }
    if (ai.knowledgePoints < tile.acquisitionCost) return false;

    final diff = ai.aiDifficulty ?? AiDifficulty.intermediaire;
    final remaining = ai.knowledgePoints - tile.acquisitionCost;
    final ownedSameFamily = _ownedInFamily(engine, ai, tile.family);
    final totalSameFamily = _totalInFamily(engine, tile.family);
    final completesFamily =
        totalSameFamily > 0 && ownedSameFamily == totalSameFamily - 1;

    switch (diff) {
      case AiDifficulty.debutant:
        // Achète presque toujours si elle a les points (75% de chance)
        return _random.nextDouble() < 0.75;
      case AiDifficulty.intermediaire:
        // Achète si cela complète une famille ou laisse une réserve >= 5
        return completesFamily || remaining >= _safetyReserve(diff);
      case AiDifficulty.expert:
        // Priorise fortement la complétion de famille, sinon garde sa réserve
        if (completesFamily) return true;
        if (ownedSameFamily > 0 && remaining >= 4) return true;
        return remaining >= _safetyReserve(diff);
    }
  }

  /// Calcule l'enchère maximale que l'IA est prête à miser sur un domaine.
  int computeMaxAuctionBid(GameEngine engine, Player ai, BoardTile tile) {
    if (ai.knowledgePoints <= 1) return 0;
    final diff = ai.aiDifficulty ?? AiDifficulty.intermediaire;
    final ownedSameFamily = _ownedInFamily(engine, ai, tile.family);
    final totalSameFamily = _totalInFamily(engine, tile.family);
    final completesFamily =
        totalSameFamily > 0 && ownedSameFamily == totalSameFamily - 1;

    double multiplier;
    switch (diff) {
      case AiDifficulty.debutant:
        multiplier = 0.7;
        break;
      case AiDifficulty.intermediaire:
        multiplier = completesFamily ? 1.2 : 0.85;
        break;
      case AiDifficulty.expert:
        multiplier = completesFamily ? 1.35 : 0.9;
        break;
    }

    final maxDesired = (tile.acquisitionCost * multiplier).round();
    final maxAffordable = ai.knowledgePoints - (completesFamily ? 1 : 3);
    return max(0, min(maxDesired, maxAffordable));
  }

  /// Simule la réponse de l'IA à une carte biblique selon son niveau.
  bool answerQuestion(Player ai, BiblicalCard card) {
    final diff = ai.aiDifficulty ?? AiDifficulty.intermediaire;
    double baseRate;
    switch (diff) {
      case AiDifficulty.debutant:
        baseRate = 0.55;
        break;
      case AiDifficulty.intermediaire:
        baseRate = 0.75;
        break;
      case AiDifficulty.expert:
        baseRate = 0.92;
        break;
    }

    // Ajustement léger selon la difficulté de la carte
    if (card.difficulty == DifficultyLevel.profondeur) {
      baseRate -= 0.08;
    } else if (card.difficulty == DifficultyLevel.decouverte) {
      baseRate += 0.05;
    }

    return _random.nextDouble() < baseRate.clamp(0.25, 0.96);
  }

  /// Décide et exécute les élévations de maîtrise stratégiques de l'IA.
  List<int> performMasteryUpgrades(GameEngine engine, Player ai) {
    final diff = ai.aiDifficulty ?? AiDifficulty.intermediaire;
    if (diff == AiDifficulty.debutant && _random.nextDouble() < 0.5) {
      return [];
    }

    final upgradedTiles = <int>[];
    final reserve = _safetyReserve(diff);

    // Trier les domaines : priorité aux familles complètes et aux niveaux les plus bas
    final candidates = List<int>.from(ai.ownedTileIndices);
    candidates.sort((a, b) {
      final famA = engine.hasCompleteFamily(ai, engine.board[a].family) ? 0 : 1;
      final famB = engine.hasCompleteFamily(ai, engine.board[b].family) ? 0 : 1;
      if (famA != famB) return famA.compareTo(famB);
      final lvlA = ai.tileMasteryLevels[a] ?? 1;
      final lvlB = ai.tileMasteryLevels[b] ?? 1;
      return lvlA.compareTo(lvlB);
    });

    for (final tileIndex in candidates) {
      if (!engine.canUpgradeMastery(tileIndex)) continue;
      final currentLvl = ai.tileMasteryLevels[tileIndex] ?? 1;
      final cost = engine.upgradeCostForTile(engine.board[tileIndex], currentLvl);
      if (ai.knowledgePoints - cost >= reserve) {
        if (engine.upgradeMastery(tileIndex)) {
          upgradedTiles.add(tileIndex);
          // Limiter à 1 ou 2 améliorations par tour pour garder un rythme équilibré
          if (upgradedTiles.length >= (diff == AiDifficulty.expert ? 2 : 1)) {
            break;
          }
        }
      }
    }

    return upgradedTiles;
  }
}

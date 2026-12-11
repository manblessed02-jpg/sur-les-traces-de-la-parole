import 'dart:math';

import '../data/board_data.dart';
import '../data/cards_data.dart';
import '../data/events_data.dart';
import '../models/biblical_card.dart';
import '../models/board_tile.dart';
import '../models/event_card.dart';
import '../models/player.dart';

class DiceRollResult {
  final int die1;
  final int die2;
  final bool isDouble;
  final int total;

  const DiceRollResult({
    required this.die1,
    required this.die2,
  })  : isDouble = die1 == die2,
        total = die1 + die2;
}

class MoveOutcome {
  final int previousPosition;
  final int newPosition;
  final bool passedStart;
  final bool sentToReflection;
  final BoardTile landedTile;

  const MoveOutcome({
    required this.previousPosition,
    required this.newPosition,
    required this.passedStart,
    required this.sentToReflection,
    required this.landedTile,
  });
}

/// Moteur de jeu complet (Phase 2) :
/// - Déplacements, doubles, passage par DÉPART
/// - Acquisition de territoires et Enchères
/// - Construction des 5 niveaux de maîtrise
/// - Bonus de famille biblique complète
/// - Cartes Événement, Récompenses, Défis et Rattrapage sans élimination
/// - Conditions de victoire (Points de connaissance ou 2 familles complètes)
class GameEngine {
  final List<Player> players;
  final List<BoardTile> board;
  final List<BiblicalCard> deck;
  final List<GameEventCard> eventsDeck;
  final Random _random;
  final int victoryTargetPoints;

  int currentPlayerIndex = 0;
  int _cardCursor = 0;
  int _eventCursor = 0;
  DiceRollResult? lastRoll;
  bool hasRolledThisTurn = false;
  Player? winner;
  final List<String> actionLog = [];

  GameEngine({
    required this.players,
    List<BoardTile>? board,
    List<BiblicalCard>? deck,
    List<GameEventCard>? eventsDeck,
    Random? random,
    this.victoryTargetPoints = 80,
  })  : assert(players.length >= 2 && players.length <= 4,
            'Le jeu nécessite entre 2 et 4 joueurs locaux.'),
        board = board ?? BoardData.tiles,
        deck = List<BiblicalCard>.from(deck ?? CardsData.initialCards),
        eventsDeck = List<GameEventCard>.from(eventsDeck ?? EventsData.events),
        _random = random ?? Random() {
    this.deck.shuffle(_random);
    this.eventsDeck.shuffle(_random);
    _log(
        'Nouvelle partie démarrée avec ${players.length} joueurs. Objectif : $victoryTargetPoints pts ou 2 familles complètes.');
  }

  Player get currentPlayer => players[currentPlayerIndex];

  bool get isGameOver => winner != null;

  void _log(String message) {
    actionLog.insert(0, message);
    if (actionLog.length > 40) {
      actionLog.removeLast();
    }
  }

  /// Lance deux dés numériques (1 à 6).
  DiceRollResult rollDice() {
    final d1 = _random.nextInt(6) + 1;
    final d2 = _random.nextInt(6) + 1;
    final result = DiceRollResult(die1: d1, die2: d2);
    lastRoll = result;
    hasRolledThisTurn = true;
    _log('${currentPlayer.nom} lance les dés : $d1 + $d2 = ${result.total}'
        '${result.isDouble ? ' (Double !)' : ''}');
    return result;
  }

  /// Déplace le joueur actif selon le résultat des dés.
  MoveOutcome moveCurrentPlayer(DiceRollResult roll) {
    final player = currentPlayer;
    final prevPos = player.position;

    if (roll.isDouble) {
      player.consecutiveDoubles += 1;
    } else {
      player.consecutiveDoubles = 0;
    }

    // 3 doubles consécutifs -> Temps de réflexion (case 10)
    if (player.consecutiveDoubles >= 3) {
      player.consecutiveDoubles = 0;
      player.position = 10;
      player.skipNextTurn = true;
      final tile = board[10];
      _log('${player.nom} a fait 3 doubles : pause sur ${tile.nom}.');
      return MoveOutcome(
        previousPosition: prevPos,
        newPosition: 10,
        passedStart: false,
        sentToReflection: true,
        landedTile: tile,
      );
    }

    final rawNewPos = prevPos + roll.total;
    final passedStart = rawNewPos >= board.length;
    final newPos = rawNewPos % board.length;
    player.position = newPos;

    if (passedStart) {
      player.knowledgePoints += 5;
      _log('${player.nom} passe par DÉPART et reçoit +5 pts !');
    }

    final tile = board[newPos];
    _log('${player.nom} arrive sur « ${tile.nom} » (case ${newPos + 1}).');

    _checkVictory(player);

    return MoveOutcome(
      previousPosition: prevPos,
      newPosition: newPos,
      passedStart: passedStart,
      sentToReflection: false,
      landedTile: tile,
    );
  }

  /// Retourne le propriétaire d'un territoire, ou null s'il est libre.
  Player? ownerOfTile(int tileIndex) {
    for (final p in players) {
      if (p.ownedTileIndices.contains(tileIndex)) {
        return p;
      }
    }
    return null;
  }

  /// Retourne le niveau de maîtrise (0 si libre, 1..5 si possédé).
  int masteryLevelOfTile(int tileIndex) {
    final owner = ownerOfTile(tileIndex);
    if (owner == null) return 0;
    return owner.tileMasteryLevels[tileIndex] ?? 1;
  }

  /// Vérifie si [player] possède tous les territoires d'une famille biblique.
  bool hasCompleteFamily(Player player, TileFamily family) {
    if (family == TileFamily.speciale) return false;
    final familyTiles =
        board.where((t) => t.isTerritoire && t.family == family).toList();
    if (familyTiles.isEmpty) return false;
    return familyTiles.every((t) => player.ownedTileIndices.contains(t.index));
  }

  /// Nombre de familles bibliques complètes détenues par [player].
  int completeFamilyCount(Player player) {
    int count = 0;
    for (final family in TileFamily.values) {
      if (hasCompleteFamily(player, family)) {
        count += 1;
      }
    }
    return count;
  }

  /// Permet au joueur actif d'acquérir un domaine de connaissance biblique libre.
  bool acquireTile(BoardTile tile) {
    final player = currentPlayer;
    if (!tile.isTerritoire) return false;
    if (ownerOfTile(tile.index) != null) return false;
    if (player.knowledgePoints < tile.acquisitionCost) return false;

    player.knowledgePoints -= tile.acquisitionCost;
    player.ownedTileIndices.add(tile.index);
    player.tileMasteryLevels[tile.index] = 1; // Niveau 1 : Découverte
    _log(
        '${player.nom} explore le domaine « ${tile.nom} » (-${tile.acquisitionCost} pts).');
    _applyCatchUpIfNeeded(player);
    _checkVictory(player);
    return true;
  }

  /// Résout une enchère locale sur un domaine libre.
  bool resolveAuction({
    required BoardTile tile,
    required Player? winnerPlayer,
    required int bidAmount,
  }) {
    if (!tile.isTerritoire || ownerOfTile(tile.index) != null) return false;
    if (winnerPlayer == null || bidAmount <= 0) {
      _log('Enchère sur « ${tile.nom} » clôturée sans acquéreur.');
      return false;
    }
    if (winnerPlayer.knowledgePoints < bidAmount) return false;

    winnerPlayer.knowledgePoints -= bidAmount;
    winnerPlayer.ownedTileIndices.add(tile.index);
    winnerPlayer.tileMasteryLevels[tile.index] = 1;
    _log(
        '${winnerPlayer.nom} remporte l\'enchère sur « ${tile.nom} » pour $bidAmount pts !');
    _applyCatchUpIfNeeded(winnerPlayer);
    _checkVictory(winnerPlayer);
    return true;
  }

  /// Coût pour passer au niveau de maîtrise suivant (niveaux 2 à 5).
  int upgradeCostForTile(BoardTile tile, int currentLevel) {
    return (tile.acquisitionCost * 0.5).ceil() + currentLevel;
  }

  /// Vérifie si le joueur actif peut élever le niveau de maîtrise d'une case.
  bool canUpgradeMastery(int tileIndex) {
    final player = currentPlayer;
    if (!player.ownedTileIndices.contains(tileIndex)) return false;
    final currentLevel = player.tileMasteryLevels[tileIndex] ?? 1;
    if (currentLevel >= 5) return false;
    final tile = board[tileIndex];
    final cost = upgradeCostForTile(tile, currentLevel);
    return player.knowledgePoints >= cost;
  }

  /// Élève le niveau de maîtrise d'un territoire (1 -> 5 : Découverte -> Expertise).
  bool upgradeMastery(int tileIndex) {
    if (!canUpgradeMastery(tileIndex)) return false;
    final player = currentPlayer;
    final tile = board[tileIndex];
    final currentLevel = player.tileMasteryLevels[tileIndex] ?? 1;
    final cost = upgradeCostForTile(tile, currentLevel);
    final newLevel = currentLevel + 1;

    player.knowledgePoints -= cost;
    player.tileMasteryLevels[tileIndex] = newLevel;
    final label = MasteryLevel.values
        .firstWhere((m) => m.level == newLevel)
        .label;
    _log(
        '${player.nom} élève « ${tile.nom} » au niveau $newLevel ($label) pour -$cost pts.');
    _applyCatchUpIfNeeded(player);
    return true;
  }

  /// Calcule les points en jeu lors d'un défi biblique sur un territoire possédé.
  int challengePenaltyForTile(BoardTile tile, Player owner) {
    final level = owner.tileMasteryLevels[tile.index] ?? 1;
    final base = tile.challengeReward + (level - 1);
    return hasCompleteFamily(owner, tile.family) ? base + 2 : base;
  }

  /// Tire la prochaine carte biblique (optionnellement filtrée par catégorie).
  BiblicalCard drawCard({CardCategory? preferredCategory}) {
    if (preferredCategory != null) {
      final matching =
          deck.where((c) => c.category == preferredCategory).toList();
      if (matching.isNotEmpty) {
        return matching[_random.nextInt(matching.length)];
      }
    }
    final card = deck[_cardCursor % deck.length];
    _cardCursor += 1;
    return card;
  }

  /// Tire la prochaine carte Événement.
  GameEventCard drawEventCard() {
    final event = eventsDeck[_eventCursor % eventsDeck.length];
    _eventCursor += 1;
    return event;
  }

  /// Applique l'effet d'une carte Événement sur le joueur actif.
  void applyEventCard(GameEventCard event) {
    final player = currentPlayer;
    switch (event.effectType) {
      case EventEffectType.gainPoints:
        player.knowledgePoints += event.value;
        _log('${player.nom} — ${event.titre} : +${event.value} pts.');
        break;
      case EventEffectType.shareWithAll:
        for (final p in players) {
          if (p.id != player.id) {
            p.knowledgePoints += event.value;
            _checkVictory(p);
          }
        }
        _log('${player.nom} — ${event.titre} : +${event.value} pt pour chaque autre joueur.');
        break;
      case EventEffectType.receiveFromAll:
        int totalReceived = 0;
        for (final p in players) {
          if (p.id != player.id) {
            final transfer = min(event.value, p.knowledgePoints);
            p.knowledgePoints -= transfer;
            totalReceived += transfer;
            _applyCatchUpIfNeeded(p);
          }
        }
        player.knowledgePoints += totalReceived;
        _log('${player.nom} — ${event.titre} : +$totalReceived pts reçus.');
        break;
      case EventEffectType.moveToTile:
        final prev = player.position;
        final target = event.value % board.length;
        if (target < prev || target == 0) {
          player.knowledgePoints += 5;
          _log('${player.nom} passe par DÉPART (+5 pts) vers ${board[target].nom}.');
        } else {
          _log('${player.nom} avance vers ${board[target].nom}.');
        }
        player.position = target;
        break;
    }
    _checkVictory(player);
  }

  /// Résout la réponse à une carte biblique.
  void resolveCardAnswer({
    required BiblicalCard card,
    required bool isCorrect,
    BoardTile? challengeTile,
    Player? challengeOwner,
  }) {
    final player = currentPlayer;
    if (isCorrect) {
      player.knowledgePoints += card.points;
      player.questionsAnsweredCorrectly += 1;
      _log(
          '${player.nom} répond juste (${card.referenceBiblique}) : +${card.points} pts !');
    } else if (challengeOwner != null && challengeOwner.id != player.id) {
      final penalty = challengeTile != null
          ? challengePenaltyForTile(challengeTile, challengeOwner)
          : 2;
      final transfer = min(penalty, player.knowledgePoints);
      player.knowledgePoints -= transfer;
      challengeOwner.knowledgePoints += transfer;
      _log(
          '${player.nom} cède $transfer pt(s) à ${challengeOwner.nom} suite au défi.');
      _applyCatchUpIfNeeded(player);
      _checkVictory(challengeOwner);
    } else {
      _log('${player.nom} découvre la réponse (${card.referenceBiblique}).');
    }
    _checkVictory(player);
  }

  /// Applique l'effet d'une case spéciale sans carte (Récompense, Temps de réflexion).
  void applySimpleSpecialTile(BoardTile tile) {
    final player = currentPlayer;
    if (tile.type == TileType.recompense) {
      player.knowledgePoints += tile.challengeReward;
      _log('${player.nom} reçoit une récompense : +${tile.challengeReward} pts !');
      _checkVictory(player);
    } else if (tile.type == TileType.tempsReflexion) {
      player.knowledgePoints += 1;
      _log('${player.nom} médite paisiblement (+1 pt).');
      _checkVictory(player);
    }
  }

  /// Termine la partie manuellement en désignant le joueur en tête.
  Player finishGameManually() {
    final sorted = List<Player>.from(players)
      ..sort((a, b) => b.knowledgePoints.compareTo(a.knowledgePoints));
    winner = sorted.first;
    _log('Fin de partie : ${winner!.nom} termine en tête avec ${winner!.knowledgePoints} pts.');
    return winner!;
  }

  /// Mécanisme de rattrapage : aucune élimination définitive.
  void _applyCatchUpIfNeeded(Player player) {
    if (player.knowledgePoints <= 0) {
      player.knowledgePoints = 5;
      _log(
          'Entraide fraternelle : ${player.nom} reçoit +5 pts de soutien pour continuer !');
    }
  }

  void _checkVictory(Player player) {
    if (winner != null) return;
    if (player.knowledgePoints >= victoryTargetPoints) {
      winner = player;
      _log(
          '🎉 ${player.nom} atteint ${player.knowledgePoints} pts et remporte la partie !');
    } else if (completeFamilyCount(player) >= 2) {
      winner = player;
      _log(
          '🎉 ${player.nom} maîtrise 2 familles bibliques complètes et remporte la partie !');
    }
  }

  /// Passe automatiquement au joueur suivant (sauf double valide).
  void nextTurn() {
    if (isGameOver) return;

    final keepTurnForDouble = lastRoll != null &&
        lastRoll!.isDouble &&
        currentPlayer.consecutiveDoubles > 0 &&
        !currentPlayer.skipNextTurn;

    if (keepTurnForDouble) {
      hasRolledThisTurn = false;
      _log('${currentPlayer.nom} rejoue grâce à son double !');
      return;
    }

    currentPlayer.consecutiveDoubles = 0;
    hasRolledThisTurn = false;
    lastRoll = null;

    int attempts = 0;
    do {
      currentPlayerIndex = (currentPlayerIndex + 1) % players.length;
      if (currentPlayer.skipNextTurn) {
        _log('${currentPlayer.nom} termine son temps de réflexion et passe ce tour.');
        currentPlayer.skipNextTurn = false;
        attempts += 1;
      } else {
        break;
      }
    } while (attempts < players.length);
  }
}

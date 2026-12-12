import 'dart:math';

import '../data/board_data.dart';
import '../data/cards_data.dart';
import '../data/events_data.dart';
import '../models/biblical_card.dart';
import '../models/board_tile.dart';
import '../models/event_card.dart';
import '../models/pawn.dart';
import '../models/player.dart';

enum GameRuleMode {
  competition('Compétition'),
  cooperation('Coopération');

  final String label;
  const GameRuleMode(this.label);
}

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

/// Moteur de jeu complet (2 à 6 joueurs, Compétition ou Coopération,
/// filtre de difficulté et sérialisation pour sauvegarde/reprise).
class GameEngine {
  final List<Player> players;
  final List<BoardTile> board;
  final List<BiblicalCard> deck;
  final List<GameEventCard> eventsDeck;
  final Random _random;
  final int victoryTargetPoints;
  final GameRuleMode ruleMode;
  final DifficultyLevel? difficultyFilter;

  int currentPlayerIndex = 0;
  int _eventCursor = 0;
  final Set<String> _usedCardIds = {};
  DiceRollResult? lastRoll;
  bool hasRolledThisTurn = false;
  Player? winner;
  bool collectiveVictory = false;
  final List<String> actionLog = [];

  GameEngine({
    required this.players,
    List<BoardTile>? board,
    List<BiblicalCard>? deck,
    List<GameEventCard>? eventsDeck,
    Random? random,
    this.victoryTargetPoints = 80,
    this.ruleMode = GameRuleMode.competition,
    this.difficultyFilter,
  })  : assert(players.length >= 2 && players.length <= 6,
            'Le jeu nécessite entre 2 et 6 joueurs.'),
        board = board ?? BoardData.tiles,
        deck = List<BiblicalCard>.from(
          deck ?? CardsData.byDifficulty(difficultyFilter),
        ),
        eventsDeck = List<GameEventCard>.from(eventsDeck ?? EventsData.events),
        _random = random ?? Random() {
    this.deck.shuffle(_random);
    this.eventsDeck.shuffle(_random);
    _log(
        'Nouvelle partie (${ruleMode.label}) avec ${players.length} joueurs. Objectif : $victoryTargetPoints pts.');
  }

  Player get currentPlayer => players[currentPlayerIndex];

  bool get isGameOver => winner != null || collectiveVictory;

  int get totalCollectivePoints =>
      players.fold(0, (sum, p) => sum + p.knowledgePoints);

  void _log(String message) {
    actionLog.insert(0, message);
    if (actionLog.length > 40) {
      actionLog.removeLast();
    }
  }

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

  MoveOutcome moveCurrentPlayer(DiceRollResult roll) {
    final player = currentPlayer;
    final prevPos = player.position;

    if (roll.isDouble) {
      player.consecutiveDoubles += 1;
    } else {
      player.consecutiveDoubles = 0;
    }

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

  Player? ownerOfTile(int tileIndex) {
    for (final p in players) {
      if (p.ownedTileIndices.contains(tileIndex)) {
        return p;
      }
    }
    return null;
  }

  int masteryLevelOfTile(int tileIndex) {
    final owner = ownerOfTile(tileIndex);
    if (owner == null) return 0;
    return owner.tileMasteryLevels[tileIndex] ?? 1;
  }

  bool hasCompleteFamily(Player player, TileFamily family) {
    if (family == TileFamily.speciale) return false;
    final familyTiles =
        board.where((t) => t.isTerritoire && t.family == family).toList();
    if (familyTiles.isEmpty) return false;
    return familyTiles.every((t) => player.ownedTileIndices.contains(t.index));
  }

  int completeFamilyCount(Player player) {
    int count = 0;
    for (final family in TileFamily.values) {
      if (hasCompleteFamily(player, family)) {
        count += 1;
      }
    }
    return count;
  }

  bool acquireTile(BoardTile tile) {
    final player = currentPlayer;
    if (!tile.isTerritoire) return false;
    if (ownerOfTile(tile.index) != null) return false;
    if (player.knowledgePoints < tile.acquisitionCost) return false;

    player.knowledgePoints -= tile.acquisitionCost;
    player.ownedTileIndices.add(tile.index);
    player.tileMasteryLevels[tile.index] = 1;
    _log(
        '${player.nom} explore le domaine « ${tile.nom} » (-${tile.acquisitionCost} pts).');
    _applyCatchUpIfNeeded(player);
    _checkVictory(player);
    return true;
  }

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

  int upgradeCostForTile(BoardTile tile, int currentLevel) {
    return (tile.acquisitionCost * 0.5).ceil() + currentLevel;
  }

  bool canUpgradeMastery(int tileIndex) {
    final player = currentPlayer;
    if (!player.ownedTileIndices.contains(tileIndex)) return false;
    final currentLevel = player.tileMasteryLevels[tileIndex] ?? 1;
    if (currentLevel >= 5) return false;
    final tile = board[tileIndex];
    final cost = upgradeCostForTile(tile, currentLevel);
    return player.knowledgePoints >= cost;
  }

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

  int challengePenaltyForTile(BoardTile tile, Player owner) {
    final level = owner.tileMasteryLevels[tile.index] ?? 1;
    final base = tile.challengeReward + (level - 1);
    return hasCompleteFamily(owner, tile.family) ? base + 2 : base;
  }

  BiblicalCard drawCard({CardCategory? preferredCategory}) {
    final pool = preferredCategory != null
        ? deck.where((c) => c.category == preferredCategory).toList()
        : deck;
    final effectivePool = pool.isNotEmpty ? pool : deck;

    var available =
        effectivePool.where((c) => !_usedCardIds.contains(c.id)).toList();
    if (available.isEmpty) {
      for (final c in effectivePool) {
        _usedCardIds.remove(c.id);
      }
      available = List<BiblicalCard>.from(effectivePool)..shuffle(_random);
    }

    final card = available[_random.nextInt(available.length)];
    _usedCardIds.add(card.id);
    return card;
  }

  GameEventCard drawEventCard() {
    final event = eventsDeck[_eventCursor % eventsDeck.length];
    _eventCursor += 1;
    return event;
  }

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

  Player finishGameManually() {
    final sorted = List<Player>.from(players)
      ..sort((a, b) => b.knowledgePoints.compareTo(a.knowledgePoints));
    winner = sorted.first;
    _log('Fin de partie : ${winner!.nom} termine en tête avec ${winner!.knowledgePoints} pts.');
    return winner!;
  }

  void _applyCatchUpIfNeeded(Player player) {
    if (player.knowledgePoints <= 0) {
      player.knowledgePoints = 5;
      _log(
          'Entraide fraternelle : ${player.nom} reçoit +5 pts de soutien pour continuer !');
    }
  }

  void _checkVictory(Player player) {
    if (isGameOver) return;
    if (ruleMode == GameRuleMode.cooperation) {
      final collectiveGoal = victoryTargetPoints * players.length;
      if (totalCollectivePoints >= collectiveGoal) {
        collectiveVictory = true;
        winner = players.first;
        _log(
            '🎉 Victoire collective ! L\'équipe atteint $totalCollectivePoints pts ensemble !');
      }
      return;
    }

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

  /// Sérialisation complète pour sauvegarde locale et reprise (« Continuer »).
  Map<String, dynamic> toJson() => {
        'currentPlayerIndex': currentPlayerIndex,
        'victoryTargetPoints': victoryTargetPoints,
        'ruleMode': ruleMode.name,
        'difficultyFilter': difficultyFilter?.name,
        'usedCardIds': _usedCardIds.toList(),
        'players': players
            .map((p) => {
                  'id': p.id,
                  'nom': p.nom,
                  'pawn': p.pawn.type.name,
                  'isAi': p.isAi,
                  'aiDifficulty': p.aiDifficulty?.name,
                  'position': p.position,
                  'knowledgePoints': p.knowledgePoints,
                  'ownedTileIndices': p.ownedTileIndices,
                  'tileMasteryLevels': p.tileMasteryLevels
                      .map((k, v) => MapEntry(k.toString(), v)),
                  'skipNextTurn': p.skipNextTurn,
                  'questionsAnsweredCorrectly': p.questionsAnsweredCorrectly,
                })
            .toList(),
      };

  static GameEngine fromJson(Map<String, dynamic> json) {
    final modeName = json['ruleMode'] as String? ?? 'competition';
    final diffName = json['difficultyFilter'] as String?;
    final restoredPlayers = ((json['players'] as List?) ?? []).map((raw) {
      final m = Map<String, dynamic>.from(raw as Map);
      final pawnType = PawnType.values.firstWhere(
        (pt) => pt.name == (m['pawn'] as String? ?? 'lampe'),
        orElse: () => PawnType.lampe,
      );
      final aiDiffName = m['aiDifficulty'] as String?;
      final aiDiff = aiDiffName == null
          ? null
          : AiDifficulty.values.firstWhere(
              (d) => d.name == aiDiffName,
              orElse: () => AiDifficulty.intermediaire,
            );
      final mastery =
          (m['tileMasteryLevels'] as Map<String, dynamic>? ?? {}).map(
        (k, v) => MapEntry(int.parse(k), (v as num).toInt()),
      );
      return Player(
        id: m['id'] as String,
        nom: m['nom'] as String,
        pawn: GamePawn.fromType(pawnType),
        isAi: m['isAi'] as bool? ?? false,
        aiDifficulty: aiDiff,
        position: (m['position'] as num?)?.toInt() ?? 0,
        knowledgePoints: (m['knowledgePoints'] as num?)?.toInt() ?? 30,
        ownedTileIndices: ((m['ownedTileIndices'] as List?) ?? [])
            .map((e) => (e as num).toInt())
            .toList(),
        tileMasteryLevels: mastery,
        skipNextTurn: m['skipNextTurn'] as bool? ?? false,
        questionsAnsweredCorrectly:
            (m['questionsAnsweredCorrectly'] as num?)?.toInt() ?? 0,
      );
    }).toList();

    final engine = GameEngine(
      players: restoredPlayers,
      victoryTargetPoints:
          (json['victoryTargetPoints'] as num?)?.toInt() ?? 80,
      ruleMode: GameRuleMode.values.firstWhere(
        (rm) => rm.name == modeName,
        orElse: () => GameRuleMode.competition,
      ),
      difficultyFilter: diffName == null
          ? null
          : DifficultyLevel.values.firstWhere(
              (d) => d.name == diffName,
              orElse: () => DifficultyLevel.decouverte,
            ),
    );
    engine.currentPlayerIndex =
        (json['currentPlayerIndex'] as num?)?.toInt() ?? 0;
    final used = (json['usedCardIds'] as List?) ?? [];
    engine._usedCardIds.addAll(used.map((e) => e.toString()));
    return engine;
  }
}

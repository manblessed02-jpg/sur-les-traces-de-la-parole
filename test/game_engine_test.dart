import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:sur_les_traces_de_la_parole/data/board_data.dart';
import 'package:sur_les_traces_de_la_parole/data/cards_data.dart';
import 'package:sur_les_traces_de_la_parole/data/events_data.dart';
import 'package:sur_les_traces_de_la_parole/engine/ai_controller.dart';
import 'package:sur_les_traces_de_la_parole/engine/game_engine.dart';
import 'package:sur_les_traces_de_la_parole/models/biblical_card.dart';
import 'package:sur_les_traces_de_la_parole/models/board_tile.dart';
import 'package:sur_les_traces_de_la_parole/models/player.dart';
import 'package:sur_les_traces_de_la_parole/models/pawn.dart';

void main() {
  List<Player> createPlayers() => [
        Player(
          id: 'p1',
          nom: 'Esther',
          pawn: GamePawn.fromType(PawnType.lampe),
        ),
        Player(
          id: 'p2',
          nom: 'Samuel',
          pawn: GamePawn.fromType(PawnType.livre),
        ),
      ];

  group('Données du plateau et des 204 cartes', () {
    test('Le plateau comporte exactement 40 cases indexées de 0 à 39', () {
      expect(BoardData.tiles.length, 40);
      for (int i = 0; i < 40; i++) {
        expect(BoardData.tiles[i].index, i);
      }
    });

    test('La bibliothèque contient au moins 200 cartes couvrant les 6 catégories et 3 niveaux', () {
      expect(CardsData.initialCards.length, greaterThanOrEqualTo(200));
      for (final card in CardsData.initialCards) {
        expect(card.options.length, greaterThanOrEqualTo(2));
        expect(card.correctOptionIndex, inInclusiveRange(0, card.options.length - 1));
        expect(card.referenceBiblique.isNotEmpty, true);
      }
      expect(
        CardsData.initialCards.map((c) => c.category).toSet().length,
        CardCategory.values.length,
      );
      expect(
        CardsData.initialCards.map((c) => c.difficulty).toSet().length,
        DifficultyLevel.values.length,
      );
    });
  });

  group('Moteur de jeu (Phase 1 & Phase 2)', () {
    test('Le lancer de dés produit des valeurs entre 1 et 6', () {
      final engine = GameEngine(players: createPlayers(), random: Random(42));
      for (int i = 0; i < 50; i++) {
        final roll = engine.rollDice();
        expect(roll.die1, inInclusiveRange(1, 6));
        expect(roll.die2, inInclusiveRange(1, 6));
        expect(roll.total, roll.die1 + roll.die2);
      }
    });

    test('Passer par la case DÉPART ajoute +5 points de connaissance', () {
      final players = createPlayers();
      players[0].position = 37;
      final engine = GameEngine(players: players, random: Random(1));

      final outcome = engine.moveCurrentPlayer(
        const DiceRollResult(die1: 3, die2: 2),
      );

      expect(outcome.passedStart, true);
      expect(outcome.newPosition, 2);
      expect(players[0].knowledgePoints, 35);
    });

    test('Trois doubles consécutifs envoient en Temps de réflexion (case 10)', () {
      final players = createPlayers();
      final engine = GameEngine(players: players, random: Random(1));

      engine.moveCurrentPlayer(const DiceRollResult(die1: 2, die2: 2));
      engine.moveCurrentPlayer(const DiceRollResult(die1: 3, die2: 3));
      final third = engine.moveCurrentPlayer(const DiceRollResult(die1: 4, die2: 4));

      expect(third.sentToReflection, true);
      expect(players[0].position, 10);
      expect(players[0].skipNextTurn, true);
    });

    test('Mécanisme de rattrapage : un joueur tombé à 0 pt reçoit +5 pts', () {
      final players = createPlayers();
      players[0].knowledgePoints = 6;
      final engine = GameEngine(players: players, random: Random(1));

      final tile1 = BoardData.tiles[1]; // coût = 6
      final acquired = engine.acquireTile(tile1);

      expect(acquired, true);
      expect(players[0].knowledgePoints, 5); // Rattrapage déclenché
    });

    test('Enchère : le plus offrant acquiert le domaine et paie son enchère', () {
      final players = createPlayers();
      final engine = GameEngine(players: players, random: Random(1));
      final tile = BoardData.tiles[6]; // Abraham

      final ok = engine.resolveAuction(
        tile: tile,
        winnerPlayer: players[1],
        bidAmount: 5,
      );

      expect(ok, true);
      expect(engine.ownerOfTile(6)?.id, 'p2');
      expect(players[1].knowledgePoints, 25);
    });

    test('Niveaux de maîtrise : élévation de 1 (Découverte) jusqu\'à 5 (Expertise)', () {
      final players = createPlayers();
      players[0].knowledgePoints = 100;
      final engine = GameEngine(players: players, random: Random(1));
      final tile = BoardData.tiles[1];

      expect(engine.acquireTile(tile), true);
      expect(engine.masteryLevelOfTile(1), 1);

      for (int expected = 2; expected <= 5; expected++) {
        expect(engine.upgradeMastery(1), true);
        expect(engine.masteryLevelOfTile(1), expected);
      }
      expect(engine.canUpgradeMastery(1), false);
    });

    test('Famille complète : déclenche la victoire à 2 familles', () {
      final players = createPlayers();
      players[0].knowledgePoints = 200;
      final engine = GameEngine(
        players: players,
        random: Random(1),
        victoryTargetPoints: 500,
      );

      engine.acquireTile(BoardData.tiles[1]);
      engine.acquireTile(BoardData.tiles[3]);
      engine.acquireTile(BoardData.tiles[4]);
      expect(engine.hasCompleteFamily(players[0], TileFamily.origines), true);

      engine.acquireTile(BoardData.tiles[6]);
      engine.acquireTile(BoardData.tiles[8]);
      engine.acquireTile(BoardData.tiles[9]);
      expect(engine.completeFamilyCount(players[0]), 2);
      expect(engine.winner?.id, 'p1');
    });

    test('Carte Événement gainPoints crédite le joueur actif', () {
      final players = createPlayers();
      final engine = GameEngine(players: players, random: Random(1));
      final ev = EventsData.events.first; // +4 pts

      engine.applyEventCard(ev);
      expect(players[0].knowledgePoints, 34);
    });
  });

  group('Intelligence artificielle (Phase 4)', () {
    test('IA Expert priorise l\'acquisition qui complète une famille', () {
      final aiPlayer = Player(
        id: 'ai',
        nom: 'IA Expert',
        pawn: GamePawn.fromType(PawnType.colombe),
        isAi: true,
        aiDifficulty: AiDifficulty.expert,
        knowledgePoints: 10,
      );
      final human = Player(
        id: 'h1',
        nom: 'Humain',
        pawn: GamePawn.fromType(PawnType.lampe),
      );
      final engine = GameEngine(players: [aiPlayer, human], random: Random(1));
      engine.acquireTile(BoardData.tiles[1]); // Origines
      engine.acquireTile(BoardData.tiles[3]); // Origines
      // Il ne reste que case 4 (coût 7) : reste 10 - 7 = 3 pts (< réserve 8),
      // mais elle complète la famille Origines -> l'IA Expert doit acheter !
      final ai = AiController(random: Random(1));
      expect(ai.shouldAcquireTile(engine, aiPlayer, BoardData.tiles[4]), true);
    });

    test('IA respecte ses points lors des élévations de maîtrise', () {
      final aiPlayer = Player(
        id: 'ai',
        nom: 'IA Intermédiaire',
        pawn: GamePawn.fromType(PawnType.ancre),
        isAi: true,
        aiDifficulty: AiDifficulty.intermediaire,
        knowledgePoints: 40,
      );
      final human = Player(
        id: 'h1',
        nom: 'Humain',
        pawn: GamePawn.fromType(PawnType.lampe),
      );
      final engine = GameEngine(players: [aiPlayer, human], random: Random(1));
      engine.acquireTile(BoardData.tiles[1]);
      final ai = AiController(random: Random(1));
      final upgraded = ai.performMasteryUpgrades(engine, aiPlayer);

      expect(upgraded.isNotEmpty, true);
      expect(aiPlayer.knowledgePoints, greaterThanOrEqualTo(5));
    });
  });
}

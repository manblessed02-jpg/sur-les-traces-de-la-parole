import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:sur_les_traces_de_la_parole/data/bible_data.dart';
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

    test('Support de 6 joueurs, mode Coopération, filtre difficulté et sérialisation JSON', () {
      final sixPlayers = List.generate(
        6,
        (i) => Player(
          id: 'p$i',
          nom: 'Joueur ${i + 1}',
          pawn: GamePawn.fromType(PawnType.values[i]),
          knowledgePoints: 20,
        ),
      );
      final engine = GameEngine(
        players: sixPlayers,
        victoryTargetPoints: 25,
        ruleMode: GameRuleMode.cooperation,
        difficultyFilter: DifficultyLevel.decouverte,
        random: Random(7),
      );

      expect(engine.players.length, 6);
      expect(
        engine.deck.every((c) => c.difficulty == DifficultyLevel.decouverte),
        true,
      );

      // Sérialisation et restauration
      sixPlayers[0].position = 12;
      final restored = GameEngine.fromJson(engine.toJson());
      expect(restored.players.length, 6);
      expect(restored.players[0].position, 12);
      expect(restored.ruleMode, GameRuleMode.cooperation);
      expect(restored.difficultyFilter, DifficultyLevel.decouverte);

      // Victoire collective (6 * 25 = 150 pts)
      for (final p in restored.players) {
        p.knowledgePoints = 25;
      }
      restored.applySimpleSpecialTile(BoardData.tiles[7]);
      expect(restored.collectiveVictory, true);
      expect(restored.isGameOver, true);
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
        knowledgePoints: 22,
      );
      final human = Player(
        id: 'h1',
        nom: 'Humain',
        pawn: GamePawn.fromType(PawnType.lampe),
      );
      final engine = GameEngine(players: [aiPlayer, human], random: Random(1));
      engine.acquireTile(BoardData.tiles[1]); // Origines (coût 6)
      engine.acquireTile(BoardData.tiles[3]); // Origines (coût 6)
      // Il reste 10 pts ; case 4 (coût 7) laisse 3 pts (< réserve 8),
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

  group('Nouveautés v0.3.0 : Anti-répétition, 324 cartes et Bible LSG 1910', () {
    test('La bibliothèque contient au moins 324 cartes uniques', () {
      expect(CardsData.initialCards.length, greaterThanOrEqualTo(324));
      final ids = CardsData.initialCards.map((c) => c.id).toSet();
      expect(ids.length, CardsData.initialCards.length);
    });

    test('drawCard ne répète aucune carte tant que la catégorie n\'est pas épuisée', () {
      final engine = GameEngine(players: createPlayers(), random: Random(99));
      final catACount = engine.deck
          .where((c) => c.category == CardCategory.connaisTuLaBible)
          .length;
      final drawnIds = <String>{};
      for (int i = 0; i < catACount; i++) {
        final card = engine.drawCard(
          preferredCategory: CardCategory.connaisTuLaBible,
        );
        expect(drawnIds.contains(card.id), false);
        drawnIds.add(card.id);
      }
      expect(drawnIds.length, catACount);
    });

    test('BibleData contient les 66 livres et retourne verset, contexte et commentaire', () {
      expect(BibleData.allBooks.length, 66);
      final passage = BibleData.findPassage('Jean 3:16');
      expect(passage, isNotNull);
      expect(passage!.texteVerset.isNotEmpty, true);
      expect(passage.contextePassage.isNotEmpty, true);
      expect(passage.commentaire.isNotEmpty, true);
    });
  });
}

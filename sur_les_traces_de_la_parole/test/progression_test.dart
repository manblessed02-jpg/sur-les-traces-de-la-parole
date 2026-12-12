import 'package:flutter_test/flutter_test.dart';
import 'package:sur_les_traces_de_la_parole/data/cards_data.dart';
import 'package:sur_les_traces_de_la_parole/models/biblical_card.dart';
import 'package:sur_les_traces_de_la_parole/services/sound_service.dart';
import 'package:sur_les_traces_de_la_parole/services/storage_service.dart';

void main() {
  group('Progression, historique et paramètres (Phase 6)', () {
    setUp(() {
      StorageService.instance.resetForTest();
    });

    test('Enregistrement d\'une partie dans l\'historique et déblocage du badge', () {
      final storage = StorageService.instance;
      expect(storage.history.isEmpty, true);

      storage.recordGameFinished(
        winnerName: 'Esther',
        winnerPoints: 82,
        playerNames: ['Esther', 'Samuel'],
      );

      expect(storage.history.length, 1);
      expect(storage.totalGamesPlayed, 1);

      final firstGameBadge =
          storage.getBadges().firstWhere((b) => b.id == 'first_game');
      expect(firstGameBadge.unlocked, true);
    });

    test('Suivi des cartes découvertes et versets mémorisés (Mémoire vivante)', () {
      final storage = StorageService.instance;
      final memCards = CardsData.initialCards
          .where((c) => c.category == CardCategory.memoireVivante)
          .take(5)
          .toList();

      for (final card in memCards) {
        storage.recordCardAnswered(card: card, isCorrect: true);
      }

      expect(storage.memorizedVerseRefs.length, 5);
      final memBadge =
          storage.getBadges().firstWhere((b) => b.id == 'living_memory');
      expect(memBadge.unlocked, true);
    });

    test('Option de désactivation des sons dans SoundService', () {
      final sound = SoundService.instance;
      sound.soundEnabled = false;
      expect(sound.soundEnabled, false);
      sound.soundEnabled = true;
      expect(sound.soundEnabled, true);
    });
  });
}

import '../models/biblical_card.dart';
import 'cards/cards_cat_a.dart';
import 'cards/cards_cat_b.dart';
import 'cards/cards_cat_c.dart';
import 'cards/cards_cat_d.dart';
import 'cards/cards_cat_e.dart';
import 'cards/cards_cat_f.dart';
import 'cards/cards_extra.dart';

/// Bibliothèque complète de 324 cartes bibliques vérifiées
/// (Bible Louis Segond 1910), réparties sur les 6 catégories et 3 niveaux.
class CardsData {
  static final List<BiblicalCard> initialCards = List.unmodifiable([
    ...cardsCategoryA,
    ...cardsCategoryB,
    ...cardsCategoryC,
    ...cardsCategoryD,
    ...cardsCategoryE,
    ...cardsCategoryF,
    ...cardsExtra,
  ]);

  static List<BiblicalCard> byDifficulty(DifficultyLevel? level) {
    if (level == null) return initialCards;
    return initialCards.where((c) => c.difficulty == level).toList();
  }
}

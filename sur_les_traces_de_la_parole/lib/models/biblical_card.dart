/// Catégories officielles des cartes bibliques.
enum CardCategory {
  connaisTuLaBible('A. Connais-tu la Bible ?'),
  ouvreTaBible('B. Ouvre ta Bible !'),
  metsEnPratique('C. Mets en pratique'),
  memoireVivante('D. Mémoire vivante'),
  missionBiblique('E. Mission biblique'),
  graceEtEncouragement('F. Grâce et encouragement');

  final String label;
  const CardCategory(this.label);
}

enum DifficultyLevel {
  decouverte('Découverte'),
  exploration('Exploration'),
  profondeur('Profondeur');

  final String label;
  const DifficultyLevel(this.label);
}

class BiblicalCard {
  final String id;
  final CardCategory category;
  final DifficultyLevel difficulty;
  final String question;
  final List<String> options;
  final int correctOptionIndex;
  final String referenceBiblique; // Priorité Louis Segond 1910
  final String explication;
  final int points;

  const BiblicalCard({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.question,
    required this.options,
    required this.correctOptionIndex,
    required this.referenceBiblique,
    required this.explication,
    required this.points,
  });

  String get correctAnswer => options[correctOptionIndex];
}

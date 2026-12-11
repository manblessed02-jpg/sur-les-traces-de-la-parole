/// Effets possibles d'une carte Événement sur le plateau.
enum EventEffectType {
  gainPoints,
  shareWithAll,
  receiveFromAll,
  moveToTile,
}

class GameEventCard {
  final String id;
  final String titre;
  final String description;
  final String referenceBiblique; // Louis Segond 1910
  final EventEffectType effectType;
  final int value; // Points ou index de case cible

  const GameEventCard({
    required this.id,
    required this.titre,
    required this.description,
    required this.referenceBiblique,
    required this.effectType,
    required this.value,
  });
}

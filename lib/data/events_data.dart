import '../models/event_card.dart';

/// Cartes Événement bibliques pour la Phase 2.
class EventsData {
  static const List<GameEventCard> events = [
    GameEventCard(
      id: 'EV01',
      titre: 'Lumière sur le sentier',
      description: 'Une lecture matinale t\'éclaire : tu reçois +4 points de connaissance.',
      referenceBiblique: 'Psaume 119:105',
      effectType: EventEffectType.gainPoints,
      value: 4,
    ),
    GameEventCard(
      id: 'EV02',
      titre: 'Entraide fraternelle',
      description: 'Tu partages tes notes d\'étude avec chaque participant (+1 pt pour chacun).',
      referenceBiblique: 'Galates 6:2',
      effectType: EventEffectType.shareWithAll,
      value: 1,
    ),
    GameEventCard(
      id: 'EV03',
      titre: 'Encouragement mutuel',
      description: 'Chaque joueur t\'encourage dans ton parcours (+2 pts reçus de chacun).',
      referenceBiblique: '1 Thessaloniciens 5:11',
      effectType: EventEffectType.receiveFromAll,
      value: 2,
    ),
    GameEventCard(
      id: 'EV04',
      titre: 'Cap sur DÉPART',
      description: 'Tu reprends ton élan vers la case DÉPART et reçois +5 points de connaissance.',
      referenceBiblique: 'Philippiens 3:14',
      effectType: EventEffectType.moveToTile,
      value: 0,
    ),
    GameEventCard(
      id: 'EV05',
      titre: 'Sagesse de Salomon',
      description: 'Tu approfondis un proverbe avec discernement (+5 pts).',
      referenceBiblique: 'Proverbes 4:7',
      effectType: EventEffectType.gainPoints,
      value: 5,
    ),
    GameEventCard(
      id: 'EV06',
      titre: 'Cap sur Bethléem',
      description: 'Tu te rends directement à Bethléem (case 22) pour méditer les Évangiles.',
      referenceBiblique: 'Luc 2:11',
      effectType: EventEffectType.moveToTile,
      value: 21,
    ),
    GameEventCard(
      id: 'EV07',
      titre: 'Joie du service',
      description: 'Ton engagement auprès de ton groupe est salué (+3 pts).',
      referenceBiblique: '1 Pierre 4:10',
      effectType: EventEffectType.gainPoints,
      value: 3,
    ),
    GameEventCard(
      id: 'EV08',
      titre: 'Cap sur la Pentecôte',
      description: 'Tu rejoins la case La Pentecôte (case 32) pour découvrir l\'Église primitive.',
      referenceBiblique: 'Actes 2:4',
      effectType: EventEffectType.moveToTile,
      value: 31,
    ),
  ];
}

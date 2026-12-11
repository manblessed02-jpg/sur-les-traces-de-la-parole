import 'package:flutter/material.dart';

/// Familles thématiques bibliques couvrant l'ensemble du plateau.
enum TileFamily {
  origines,
  patriarches,
  delivrance,
  roisEtProphetes,
  evangiles,
  apotres,
  eglisePrimitive,
  vieChretienne,
  speciale,
}

/// Type fonctionnel d'une case sur le plateau de 40 cases.
enum TileType {
  territoire,
  depart,
  tempsReflexion,
  missionBiblique,
  evenement,
  recompense,
  defiConnaissance,
  entraide,
}

class BoardTile {
  final int index; // 0 à 39
  final String nom;
  final String sousTitre;
  final TileFamily family;
  final TileType type;
  final Color familyColor;
  final String referenceBiblique;
  final int acquisitionCost;
  final int challengeReward;

  const BoardTile({
    required this.index,
    required this.nom,
    required this.sousTitre,
    required this.family,
    required this.type,
    required this.familyColor,
    required this.referenceBiblique,
    this.acquisitionCost = 0,
    this.challengeReward = 2,
  });

  bool get isTerritoire => type == TileType.territoire;
  bool get isCorner =>
      index == 0 || index == 10 || index == 20 || index == 30;
}

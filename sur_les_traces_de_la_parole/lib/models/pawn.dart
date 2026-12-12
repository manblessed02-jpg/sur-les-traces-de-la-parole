import 'package:flutter/material.dart';

/// Les six pions originaux du jeu.
enum PawnType {
  lampe,
  livre,
  colombe,
  couronne,
  ancre,
  olivier,
}

class GamePawn {
  final PawnType type;
  final String nom;
  final String symbolique;
  final IconData icon;
  final Color color;

  const GamePawn({
    required this.type,
    required this.nom,
    required this.symbolique,
    required this.icon,
    required this.color,
  });

  static const List<GamePawn> allPawns = [
    GamePawn(
      type: PawnType.lampe,
      nom: 'Lampe',
      symbolique: 'Ta parole est une lampe à mes pieds (Psaume 119:105)',
      icon: Icons.lightbulb_outline,
      color: Color(0xFFD4AF37), // Or doux
    ),
    GamePawn(
      type: PawnType.livre,
      nom: 'Livre',
      symbolique: 'Les Écritures qui éclairent et instruisent',
      icon: Icons.menu_book_rounded,
      color: Color(0xFF1E3A8A), // Bleu royal
    ),
    GamePawn(
      type: PawnType.colombe,
      nom: 'Colombe',
      symbolique: 'La paix et le souffle de l\'Esprit',
      icon: Icons.flutter_dash,
      color: Color(0xFF2D6A4F), // Vert profond clair
    ),
    GamePawn(
      type: PawnType.couronne,
      nom: 'Couronne',
      symbolique: 'La persévérance et la fidélité',
      icon: Icons.workspace_premium,
      color: Color(0xFF722F37), // Bordeaux
    ),
    GamePawn(
      type: PawnType.ancre,
      nom: 'Ancre',
      symbolique: 'Une espérance ferme et assurée (Hébreux 6:19)',
      icon: Icons.anchor,
      color: Color(0xFF0F766E), // Bleu-vert
    ),
    GamePawn(
      type: PawnType.olivier,
      nom: 'Branche d\'olivier',
      symbolique: 'La réconciliation et le renouveau',
      icon: Icons.eco,
      color: Color(0xFFC25E3E), // Terracotta
    ),
  ];

  static GamePawn fromType(PawnType type) {
    return allPawns.firstWhere((p) => p.type == type);
  }
}

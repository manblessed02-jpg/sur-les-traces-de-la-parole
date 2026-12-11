import 'pawn.dart';

/// Profil utilisateur pour les parties locales et en ligne (Phase 5).
class UserProfile {
  final String uid;
  String pseudo;
  PawnType favoritePawn;

  UserProfile({
    required this.uid,
    required this.pseudo,
    this.favoritePawn = PawnType.lampe,
  });

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'pseudo': pseudo,
        'favoritePawn': favoritePawn.name,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final pawnName = json['favoritePawn'] as String? ?? 'lampe';
    final pawn = PawnType.values.firstWhere(
      (p) => p.name == pawnName,
      orElse: () => PawnType.lampe,
    );
    return UserProfile(
      uid: json['uid'] as String,
      pseudo: json['pseudo'] as String? ?? 'Joueur',
      favoritePawn: pawn,
    );
  }
}

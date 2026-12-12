/// Modèles pour la Bible intégrée (Louis Segond 1910) et le contexte des passages.
class BibleBookInfo {
  final String nom;
  final String testament; // 'Ancien Testament' ou 'Nouveau Testament'
  final int chapitres;
  final String themePrincipal;

  const BibleBookInfo({
    required this.nom,
    required this.testament,
    required this.chapitres,
    required this.themePrincipal,
  });
}

class BiblePassageEntry {
  final String reference;
  final String livre;
  final String texteVerset;
  final String contextePassage;
  final String commentaire;

  const BiblePassageEntry({
    required this.reference,
    required this.livre,
    required this.texteVerset,
    required this.contextePassage,
    required this.commentaire,
  });
}

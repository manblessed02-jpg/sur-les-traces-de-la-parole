import 'package:flutter/material.dart';
import '../data/bible_data.dart';
import '../models/bible_passage.dart';
import '../theme/app_theme.dart';

/// Feuille modale affichant le verset (Louis Segond 1910), le contexte
/// environnant du passage, les repères du livre et le commentaire explicatif.
class BiblePassageSheet extends StatelessWidget {
  final String reference;
  final String? fallbackExplication;

  const BiblePassageSheet({
    super.key,
    required this.reference,
    this.fallbackExplication,
  });

  static Future<void> show(
    BuildContext context, {
    required String reference,
    String? fallbackExplication,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.ivoire,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BiblePassageSheet(
        reference: reference,
        fallbackExplication: fallbackExplication,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BiblePassageEntry? entry = BibleData.findPassage(reference);
    final BibleBookInfo? book = BibleData.findBook(reference);

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.boisClair.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.vertProfond,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: AppTheme.orClair,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reference,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.vertProfond,
                          ),
                        ),
                        const Text(
                          'Bible Louis Segond 1910 (Hors ligne)',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.bleuRoyal,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fermer',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              if (book != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.orClair.withOpacity(0.32),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.orDoux.withOpacity(0.7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${book.nom} • ${book.testament} (${book.chapitres} chapitres)',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppTheme.boisTable,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.themePrincipal,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.texteSombre,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (entry != null) ...[
                _SectionCard(
                  icon: Icons.format_quote_rounded,
                  title: 'Texte du passage (${entry.reference})',
                  accentColor: AppTheme.vertProfond,
                  backgroundColor: AppTheme.blancCasse,
                  child: Text(
                    entry.texteVerset,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.texteSombre,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  icon: Icons.layers_outlined,
                  title: 'Contexte du passage',
                  accentColor: AppTheme.bleuRoyal,
                  backgroundColor: AppTheme.ivoire,
                  child: Text(
                    entry.contextePassage,
                    style: const TextStyle(
                      fontSize: 13.8,
                      height: 1.45,
                      color: AppTheme.texteSombre,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  icon: Icons.lightbulb_outline_rounded,
                  title: 'Commentaire & éclairage biblique',
                  accentColor: AppTheme.bordeaux,
                  backgroundColor: AppTheme.orClair.withOpacity(0.22),
                  child: Text(
                    entry.commentaire,
                    style: const TextStyle(
                      fontSize: 13.8,
                      height: 1.45,
                      color: AppTheme.texteSombre,
                    ),
                  ),
                ),
              ] else ...[
                _SectionCard(
                  icon: Icons.auto_stories_outlined,
                  title: 'Éclairage sur $reference',
                  accentColor: AppTheme.vertProfond,
                  backgroundColor: AppTheme.blancCasse,
                  child: Text(
                    fallbackExplication != null &&
                            fallbackExplication!.trim().isNotEmpty
                        ? fallbackExplication!
                        : 'Ouvre ta Bible Louis Segond 1910 à la référence $reference pour lire le chapitre complet et méditer le contexte.',
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.45,
                      color: AppTheme.texteSombre,
                    ),
                  ),
                ),
                if (book != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Astuce : tu peux aussi consulter les autres passages commentés du livre de ${book.nom} dans « Bible & Commentaires » depuis l\'accueil.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontStyle: FontStyle.italic,
                      color: AppTheme.texteSombre.withOpacity(0.75),
                    ),
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color accentColor;
  final Color backgroundColor;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.accentColor,
    required this.backgroundColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withOpacity(0.35), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: accentColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

import 'dart:math';
import 'package:flutter/material.dart';
import '../models/biblical_card.dart';
import '../theme/app_theme.dart';
import 'bible_passage_sheet.dart';

/// Boîte de dialogue interactive pour afficher une carte biblique,
/// mélanger aléatoirement l'ordre des propositions (A/B/C/D),
/// laisser au joueur le temps de chercher dans sa Bible (catégorie B),
/// puis afficher la correction, l'explication et l'accès au verset + contexte.
class BiblicalCardDialog extends StatefulWidget {
  final BiblicalCard card;
  final String playerName;
  final String? challengerOwnerName;

  const BiblicalCardDialog({
    super.key,
    required this.card,
    required this.playerName,
    this.challengerOwnerName,
  });

  @override
  State<BiblicalCardDialog> createState() => _BiblicalCardDialogState();
}

class _BiblicalCardDialogState extends State<BiblicalCardDialog> {
  int? _selectedDisplayIndex;
  bool _answered = false;
  late bool _showOptions;
  late final List<int> _shuffledIndices;

  @override
  void initState() {
    super.initState();
    // Pour « Ouvre ta Bible ! », on laisse le joueur chercher le passage avant de révéler les choix
    _showOptions = widget.card.category != CardCategory.ouvreTaBible;
    // Mélange aléatoire de l'ordre des réponses à chaque tirage
    _shuffledIndices = List<int>.generate(widget.card.options.length, (i) => i)
      ..shuffle(Random());
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final isCorrect = _selectedDisplayIndex != null &&
        _shuffledIndices[_selectedDisplayIndex!] == card.correctOptionIndex;

    return AlertDialog(
      backgroundColor: AppTheme.ivoire,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppTheme.orDoux, width: 2),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.vertProfond,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  card.category.label,
                  style: const TextStyle(
                    color: AppTheme.ivoire,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '+${card.points} pts',
                style: const TextStyle(
                  color: AppTheme.bordeaux,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.challengerOwnerName != null
                ? 'Défi de ${widget.challengerOwnerName} pour ${widget.playerName}'
                : 'Carte pour ${widget.playerName}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.bleuRoyal,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              card.question,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.texteSombre,
              ),
            ),
            const SizedBox(height: 10),
            if (card.category == CardCategory.ouvreTaBible && !_showOptions) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.orClair.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Prends le temps de chercher ${card.referenceBiblique} dans ta Bible (Louis Segond 1910), puis affiche les propositions.',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () => setState(() => _showOptions = true),
                icon: const Icon(Icons.visibility),
                label: const Text('Afficher les propositions'),
              ),
            ],
            if (_showOptions) ...[
              const SizedBox(height: 6),
              for (int displayIdx = 0;
                  displayIdx < _shuffledIndices.length;
                  displayIdx++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildOptionTile(displayIdx),
                ),
            ],
            if (_answered) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isCorrect
                      ? AppTheme.vertMoyen.withOpacity(0.14)
                      : AppTheme.terracotta.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isCorrect ? AppTheme.vertMoyen : AppTheme.terracotta,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCorrect
                          ? 'Bonne réponse ! (+${card.points} pts)'
                          : 'Ce n\'est pas tout à fait cela.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isCorrect
                            ? AppTheme.vertProfond
                            : AppTheme.bordeaux,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Référence : ${card.referenceBiblique} (LSG 1910)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                        color: AppTheme.bleuRoyal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      card.explication,
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => BiblePassageSheet.show(
                        context,
                        reference: card.referenceBiblique,
                        fallbackExplication: card.explication,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.vertProfond,
                        side: const BorderSide(color: AppTheme.vertProfond),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.menu_book_rounded, size: 18),
                      label: const Text(
                        'Lire le verset et le contexte (LSG 1910)',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (_answered)
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(isCorrect),
            child: const Text('Continuer'),
          ),
      ],
    );
  }

  Widget _buildOptionTile(int displayIndex) {
    final originalIndex = _shuffledIndices[displayIndex];
    final isSelected = _selectedDisplayIndex == displayIndex;
    final isCorrectOption = originalIndex == widget.card.correctOptionIndex;

    Color bgColor = AppTheme.blancCasse;
    Color borderColor = AppTheme.orDoux.withOpacity(0.6);

    if (_answered) {
      if (isCorrectOption) {
        bgColor = AppTheme.vertMoyen.withOpacity(0.2);
        borderColor = AppTheme.vertProfond;
      } else if (isSelected) {
        bgColor = AppTheme.terracotta.withOpacity(0.2);
        borderColor = AppTheme.bordeaux;
      }
    }

    return InkWell(
      onTap: _answered
          ? null
          : () {
              setState(() {
                _selectedDisplayIndex = displayIndex;
                _answered = true;
              });
            },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: 1.3),
        ),
        child: Text(
          widget.card.options[originalIndex],
          style: const TextStyle(fontSize: 14, color: AppTheme.texteSombre),
        ),
      ),
    );
  }
}

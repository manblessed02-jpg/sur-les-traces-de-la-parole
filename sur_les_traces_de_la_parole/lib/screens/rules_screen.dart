import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Règles du jeu')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _RuleCard(
            title: 'Objectif de la partie',
            body:
                'Lance les dés, parcours les 40 cases du plateau biblique et réponds aux cartes pour accumuler des « Points de connaissance ». Le premier joueur à atteindre 60 points remporte la partie.',
          ),
          _RuleCard(
            title: 'Points de connaissance',
            body:
                'Les points mesurent uniquement la progression dans le jeu. Ils ne représentent jamais une valeur spirituelle et ne permettent jamais d\'acheter la foi ou la grâce.',
          ),
          _RuleCard(
            title: 'Territoires et Défis',
            body:
                'Quand tu arrives sur un domaine biblique libre, tu peux l\'explorer avec tes points ou tirer une carte. Si un autre joueur l\'a déjà exploré, tu relèves un défi biblique !',
          ),
          _RuleCard(
            title: 'Entraide et Rattrapage',
            body:
                'Aucun joueur n\'est jamais éliminé. Si tes points tombent à 0, un soutien d\'entraide te redonne immédiatement +5 points pour poursuivre l\'aventure.',
          ),
        ],
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  final String title;
  final String body;

  const _RuleCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.vertProfond,
              ),
            ),
            const SizedBox(height: 6),
            Text(body, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

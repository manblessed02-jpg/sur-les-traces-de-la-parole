import 'package:flutter/material.dart';
import '../engine/game_engine.dart';
import '../models/player.dart';
import '../theme/app_theme.dart';

/// Modale permettant au joueur actif d'élever le niveau de maîtrise (1 à 5)
/// de ses domaines bibliques : Découverte -> Compréhension -> Maîtrise ->
/// Approfondissement -> Expertise.
class MasterySheet extends StatefulWidget {
  final GameEngine engine;
  final VoidCallback onChanged;

  const MasterySheet({
    super.key,
    required this.engine,
    required this.onChanged,
  });

  @override
  State<MasterySheet> createState() => _MasterySheetState();
}

class _MasterySheetState extends State<MasterySheet> {
  @override
  Widget build(BuildContext context) {
    final player = widget.engine.currentPlayer;
    final owned = player.ownedTileIndices;

    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(player.pawn.icon, color: player.pawn.color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Domaines de ${player.nom} (${player.knowledgePoints} pts)',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.vertProfond,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (owned.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Tu n\'as pas encore exploré de domaine biblique.',
                textAlign: TextAlign.center,
              ),
            )
          else
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: owned.length,
                itemBuilder: (context, idx) {
                  final tileIndex = owned[idx];
                  final tile = widget.engine.board[tileIndex];
                  final level = player.tileMasteryLevels[tileIndex] ?? 1;
                  final label = MasteryLevel.values
                      .firstWhere((m) => m.level == level)
                      .label;
                  final isMax = level >= 5;
                  final cost = widget.engine.upgradeCostForTile(tile, level);
                  final canUpgrade = widget.engine.canUpgradeMastery(tileIndex);
                  final completeFam =
                      widget.engine.hasCompleteFamily(player, tile.family);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: tile.familyColor,
                        foregroundColor: Colors.white,
                        child: Text('$level'),
                      ),
                      title: Text(
                        tile.nom,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Niveau $level/5 : $label'
                        '${completeFam ? ' • Famille complète !' : ''}',
                      ),
                      trailing: isMax
                          ? const Chip(
                              label: Text('Expertise max'),
                              backgroundColor: AppTheme.orClair,
                            )
                          : ElevatedButton(
                              onPressed: canUpgrade
                                  ? () {
                                      setState(() {
                                        widget.engine.upgradeMastery(tileIndex);
                                      });
                                      widget.onChanged();
                                    }
                                  : null,
                              child: Text('+1 ($cost pts)'),
                            ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

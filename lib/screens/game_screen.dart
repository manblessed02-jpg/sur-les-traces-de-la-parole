import 'package:flutter/material.dart';
import '../engine/ai_controller.dart';
import '../engine/game_engine.dart';
import '../models/biblical_card.dart';
import '../models/board_tile.dart';
import '../models/player.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auction_dialog.dart';
import '../widgets/board_widget.dart';
import '../widgets/card_dialog.dart';
import '../widgets/dice_widget.dart';
import '../widgets/mastery_sheet.dart';

class GameScreen extends StatefulWidget {
  final List<Player> players;

  const GameScreen({super.key, required this.players});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameEngine _engine;
  final AiController _aiController = AiController();
  final _sound = SoundService.instance;
  final _storage = StorageService.instance;
  bool _isRolling = false;
  bool _isAiBusy = false;
  int _displayDie1 = 1;
  int _displayDie2 = 1;

  @override
  void initState() {
    super.initState();
    _engine = GameEngine(
      players: widget.players,
      victoryTargetPoints: _storage.defaultVictoryTarget,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAiTurn());
  }

  void _checkAiTurn() {
    if (!mounted || _engine.isGameOver) return;
    if (_engine.currentPlayer.isAi && !_isAiBusy) {
      _runAiTurn();
    }
  }

  Future<void> _runAiTurn() async {
    if (_isAiBusy || _engine.isGameOver || !_engine.currentPlayer.isAi) return;
    setState(() => _isAiBusy = true);

    await Future.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    _sound.playDiceRoll();
    setState(() => _isRolling = true);
    await Future.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    final roll = _engine.rollDice();
    setState(() {
      _displayDie1 = roll.die1;
      _displayDie2 = roll.die2;
      _isRolling = false;
    });

    _sound.playPawnStep();
    final outcome = _engine.moveCurrentPlayer(roll);
    setState(() {});
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    final ai = _engine.currentPlayer;
    if (!outcome.sentToReflection) {
      final tile = outcome.landedTile;
      if (tile.isTerritoire) {
        final owner = _engine.ownerOfTile(tile.index);
        if (owner == null) {
          if (_aiController.shouldAcquireTile(_engine, ai, tile)) {
            setState(() => _engine.acquireTile(tile));
          } else {
            final auctionResult = await showDialog<AuctionResult>(
              context: context,
              barrierDismissible: false,
              builder: (_) => AuctionDialog(
                engine: _engine,
                tile: tile,
                players: _engine.players,
                aiController: _aiController,
              ),
            );
            if (auctionResult != null) {
              setState(() {
                _engine.resolveAuction(
                  tile: tile,
                  winnerPlayer: auctionResult.winner,
                  bidAmount: auctionResult.bidAmount,
                );
              });
            }
          }
        } else if (owner.id != ai.id) {
          final card = _engine.drawCard();
          final correct = _aiController.answerQuestion(ai, card);
          _engine.resolveCardAnswer(
            card: card,
            isCorrect: correct,
            challengeTile: tile,
            challengeOwner: owner,
          );
        }
      } else {
        switch (tile.type) {
          case TileType.recompense:
          case TileType.tempsReflexion:
            _engine.applySimpleSpecialTile(tile);
            break;
          case TileType.evenement:
            final ev = _engine.drawEventCard();
            _engine.applyEventCard(ev);
            break;
          case TileType.missionBiblique:
            final card =
                _engine.drawCard(preferredCategory: CardCategory.missionBiblique);
            _engine.resolveCardAnswer(
              card: card,
              isCorrect: _aiController.answerQuestion(ai, card),
            );
            break;
          case TileType.entraide:
            final card = _engine.drawCard(
                preferredCategory: CardCategory.graceEtEncouragement);
            _engine.resolveCardAnswer(
              card: card,
              isCorrect: _aiController.answerQuestion(ai, card),
            );
            break;
          case TileType.defiConnaissance:
            final card = _engine.drawCard(
                preferredCategory: CardCategory.connaisTuLaBible);
            _engine.resolveCardAnswer(
              card: card,
              isCorrect: _aiController.answerQuestion(ai, card),
            );
            break;
          case TileType.depart:
          case TileType.territoire:
            break;
        }
      }
    }

    if (!_engine.isGameOver) {
      _aiController.performMasteryUpgrades(_engine, ai);
    }

    if (!mounted) return;
    if (_engine.isGameOver) {
      setState(() => _isAiBusy = false);
      await _showVictoryDialog();
      return;
    }

    setState(() {
      _engine.nextTurn();
      _isAiBusy = false;
    });
    _checkAiTurn();
  }

  Future<void> _onRollDice() async {
    if (_isRolling || _isAiBusy || _engine.isGameOver) return;
    if (_engine.currentPlayer.isAi) return;

    _sound.playDiceRoll();
    setState(() => _isRolling = true);
    await Future.delayed(const Duration(milliseconds: 650));

    final roll = _engine.rollDice();
    setState(() {
      _displayDie1 = roll.die1;
      _displayDie2 = roll.die2;
      _isRolling = false;
    });

    _sound.playPawnStep();
    final outcome = _engine.moveCurrentPlayer(roll);
    setState(() {});

    if (outcome.passedStart && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_engine.currentPlayer.nom} passe par DÉPART : +5 pts de connaissance !',
          ),
          backgroundColor: AppTheme.vertProfond,
          duration: const Duration(seconds: 2),
        ),
      );
    }

    if (!outcome.sentToReflection) {
      await _resolveLanding(outcome.landedTile);
    }

    if (!mounted) return;
    if (_engine.isGameOver) {
      await _showVictoryDialog();
      return;
    }

    setState(() {
      _engine.nextTurn();
    });
    _checkAiTurn();
  }

  Future<void> _resolveLanding(BoardTile tile) async {
    final active = _engine.currentPlayer;

    if (tile.isTerritoire) {
      final owner = _engine.ownerOfTile(tile.index);
      if (owner == null) {
        await _showFreeTerritoryDialog(tile);
      } else if (owner.id != active.id) {
        final penalty = _engine.challengePenaltyForTile(tile, owner);
        final card = _engine.drawCard();
        final isCorrect = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => BiblicalCardDialog(
            card: card,
            playerName: active.nom,
            challengerOwnerName: '${owner.nom} (enjeu : $penalty pts)',
          ),
        );
        final ok = isCorrect ?? false;
        if (ok) {
          _sound.playCorrectAnswer();
        } else {
          _sound.playWrongAnswer();
        }
        _storage.recordCardAnswered(card: card, isCorrect: ok);
        _engine.resolveCardAnswer(
          card: card,
          isCorrect: ok,
          challengeTile: tile,
          challengeOwner: owner,
        );
      } else if (_engine.canUpgradeMastery(tile.index)) {
        await _showMasteryModal();
      }
      return;
    }

    switch (tile.type) {
      case TileType.recompense:
      case TileType.tempsReflexion:
        _engine.applySimpleSpecialTile(tile);
        break;
      case TileType.evenement:
        await _showEventDialog();
        break;
      case TileType.missionBiblique:
        await _askCard(preferredCategory: CardCategory.missionBiblique);
        break;
      case TileType.entraide:
        await _askCard(preferredCategory: CardCategory.graceEtEncouragement);
        break;
      case TileType.defiConnaissance:
        await _askCard(preferredCategory: CardCategory.connaisTuLaBible);
        break;
      case TileType.depart:
      case TileType.territoire:
        break;
    }
  }

  Future<void> _showEventDialog() async {
    final event = _engine.drawEventCard();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.ivoire,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppTheme.orDoux, width: 2),
        ),
        title: Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppTheme.orDoux),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Événement : ${event.titre}',
                style: const TextStyle(
                  color: AppTheme.vertProfond,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(event.description, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 10),
            Text(
              'Référence : ${event.referenceBiblique} (LSG 1910)',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.bleuRoyal,
                fontSize: 13,
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Appliquer'),
          ),
        ],
      ),
    );
    setState(() {
      _engine.applyEventCard(event);
    });
  }

  Future<void> _askCard({CardCategory? preferredCategory}) async {
    final card = _engine.drawCard(preferredCategory: preferredCategory);
    final isCorrect = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BiblicalCardDialog(
        card: card,
        playerName: _engine.currentPlayer.nom,
      ),
    );
    final ok = isCorrect ?? false;
    if (ok) {
      _sound.playCorrectAnswer();
    } else {
      _sound.playWrongAnswer();
    }
    _storage.recordCardAnswered(card: card, isCorrect: ok);
    _engine.resolveCardAnswer(
      card: card,
      isCorrect: ok,
    );
  }

  Future<void> _showFreeTerritoryDialog(BoardTile tile) async {
    final player = _engine.currentPlayer;
    final canAfford = player.knowledgePoints >= tile.acquisitionCost;

    final wantAcquire = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.ivoire,
        title: Text(
          tile.nom,
          style: const TextStyle(
            color: AppTheme.vertProfond,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Famille : ${tile.sousTitre}'),
            Text('Référence : ${tile.referenceBiblique} (LSG 1910)'),
            const SizedBox(height: 10),
            Text(
              'Ce domaine de connaissance biblique est disponible.\n'
              'Coût d\'exploration : ${tile.acquisitionCost} pts\n'
              'Tes points actuels : ${player.knowledgePoints} pts\n\n'
              'Si tu ne l\'explores pas, il sera proposé aux enchères !',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Mettre aux enchères'),
          ),
          ElevatedButton(
            onPressed: canAfford ? () => Navigator.of(context).pop(true) : null,
            child: Text('Explorer (${tile.acquisitionCost} pts)'),
          ),
        ],
      ),
    );

    if (wantAcquire == true) {
      setState(() {
        if (_engine.acquireTile(tile)) {
          _sound.playAcquireTerritory();
          _storage.recordTerritoryExplored(tile.sousTitre);
        }
      });
    } else {
      if (!mounted) return;
      final auctionResult = await showDialog<AuctionResult>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AuctionDialog(
          engine: _engine,
          tile: tile,
          players: _engine.players,
          aiController: _aiController,
        ),
      );
      if (auctionResult != null) {
        setState(() {
          if (_engine.resolveAuction(
            tile: tile,
            winnerPlayer: auctionResult.winner,
            bidAmount: auctionResult.bidAmount,
          )) {
            _sound.playAcquireTerritory();
            if (auctionResult.winner != null && !auctionResult.winner!.isAi) {
              _storage.recordTerritoryExplored(tile.sousTitre);
            }
          }
        });
      }
    }
  }

  Future<void> _showMasteryModal() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.ivoire,
      isScrollControlled: true,
      builder: (_) => MasterySheet(
        engine: _engine,
        onChanged: () {
          _sound.playMasteryUpgrade();
          setState(() {});
        },
      ),
    );
  }

  Future<void> _showVictoryDialog() async {
    final winner = _engine.winner;
    if (winner == null) return;

    _sound.playVictory();
    _storage.recordGameFinished(
      winnerName: winner.nom,
      winnerPoints: winner.knowledgePoints,
      playerNames: _engine.players.map((p) => p.nom).toList(),
    );

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.ivoire,
        title: const Text(
          'Partie terminée !',
          style: TextStyle(
            color: AppTheme.vertProfond,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(winner.pawn.icon, size: 48, color: winner.pawn.color),
            const SizedBox(height: 10),
            Text(
              '${winner.nom} remporte la partie (${winner.knowledgePoints} pts, ${_engine.completeFamilyCount(winner)} famille(s) complète(s)) !',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._engine.players.map(
              (p) => ListTile(
                dense: true,
                leading: Icon(p.pawn.icon, color: p.pawn.color),
                title: Text(p.nom),
                subtitle: Text(
                  '${p.ownedTileIndices.length} domaines • ${p.questionsAnsweredCorrectly} bonnes rép.',
                ),
                trailing: Text(
                  '${p.knowledgePoints} pts',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Retour à l\'accueil'),
          ),
        ],
      ),
    );
  }

  void _showTileDetails(BoardTile tile) {
    final owner = _engine.ownerOfTile(tile.index);
    final level = _engine.masteryLevelOfTile(tile.index);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.ivoire,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: tile.familyColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Case ${tile.index + 1} — ${tile.nom}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.vertProfond,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Thème : ${tile.sousTitre}'),
            Text('Référence : ${tile.referenceBiblique} (LSG 1910)'),
            if (tile.isTerritoire) ...[
              const SizedBox(height: 6),
              Text('Coût d\'exploration : ${tile.acquisitionCost} pts'),
              Text(
                owner != null
                    ? 'Exploré par : ${owner.nom} (Niveau $level/5)'
                    : 'Domaine encore libre',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = _engine.currentPlayer;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sur les traces de la Parole'),
        actions: [
          IconButton(
            tooltip: 'Mes domaines & Maîtrise',
            icon: const Icon(Icons.layers),
            onPressed: active.isAi ? null : _showMasteryModal,
          ),
          IconButton(
            tooltip: 'Journal de partie',
            icon: const Icon(Icons.history),
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                backgroundColor: AppTheme.ivoire,
                builder: (_) => ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _engine.actionLog.length,
                  itemBuilder: (_, idx) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('• ${_engine.actionLog[idx]}'),
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Terminer la partie',
            icon: const Icon(Icons.flag),
            onPressed: () async {
              _engine.finishGameManually();
              await _showVictoryDialog();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildScoreHeader(active),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: GameBoardWidget(
                  tiles: _engine.board,
                  players: _engine.players,
                  currentPlayerId: active.id,
                  ownerOfTile: _engine.ownerOfTile,
                  onTileTap: _showTileDetails,
                ),
              ),
            ),
            _buildControlsBar(active),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreHeader(Player active) {
    return Container(
      color: AppTheme.blancCasse,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Icon(active.pawn.icon, color: active.pawn.color, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tour de ${active.nom}${active.isAi ? ' (IA)' : ''}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppTheme.vertProfond,
                  ),
                ),
              ),
              Text(
                'Objectif : ${_engine.victoryTargetPoints} pts',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.bordeaux,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _engine.players.map((p) {
                final isCurrent = p.id == active.id;
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isCurrent ? AppTheme.vertProfond : AppTheme.ivoire,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isCurrent ? AppTheme.orDoux : p.pawn.color,
                      width: 1.4,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        p.pawn.icon,
                        size: 15,
                        color: isCurrent ? AppTheme.orClair : p.pawn.color,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${p.nom}: ${p.knowledgePoints} pts (${p.ownedTileIndices.length})',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isCurrent
                              ? AppTheme.ivoire
                              : AppTheme.texteSombre,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsBar(Player active) {
    final disabled = _isRolling || _isAiBusy || active.isAi;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.blancCasse,
        border: Border(
          top: BorderSide(color: AppTheme.orDoux.withOpacity(0.7), width: 1.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AnimatedDicePair(
            die1: _displayDie1,
            die2: _displayDie2,
            isRolling: _isRolling,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: disabled ? null : _onRollDice,
              icon: const Icon(Icons.casino),
              label: Text(
                active.isAi
                    ? 'Tour de l\'IA...'
                    : (_isRolling ? 'Lancer...' : 'LANCER LES DÉS'),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

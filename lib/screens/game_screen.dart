import 'dart:async';

import 'package:flutter/material.dart';
import '../engine/ai_controller.dart';
import '../engine/game_engine.dart';
import '../models/biblical_card.dart';
import '../models/board_tile.dart';
import '../models/game_room.dart';
import '../models/player.dart';
import '../services/agora_video_service.dart';
import '../services/multiplayer_service.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auction_dialog.dart';
import '../widgets/board_widget.dart';
import '../widgets/bible_passage_sheet.dart';
import '../widgets/card_dialog.dart';
import '../widgets/dice_widget.dart';
import '../widgets/mastery_sheet.dart';

class GameScreen extends StatefulWidget {
  final List<Player> players;
  final GameRuleMode ruleMode;
  final DifficultyLevel? difficultyFilter;
  final Map<String, dynamic>? savedEngineJson;
  final String? onlineRoomCode;
  final String? localUserId;
  final MultiplayerService? multiplayerService;
  final int? onlineEndsAtMs;

  const GameScreen({
    super.key,
    this.players = const [],
    this.ruleMode = GameRuleMode.competition,
    this.difficultyFilter,
    this.savedEngineJson,
    this.onlineRoomCode,
    this.localUserId,
    this.multiplayerService,
    this.onlineEndsAtMs,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameEngine _engine;
  final AiController _aiController = AiController();
  final _sound = SoundService.instance;
  final _storage = StorageService.instance;
  bool _isRolling = false;
  bool _isAnimatingMove = false;
  bool _isAiBusy = false;
  bool _isPaused = false;
  int _displayDie1 = 1;
  int _displayDie2 = 1;

  // Mode en ligne (vidéo Agora + limite 30 min)
  AgoraVideoService? _videoService;
  StreamSubscription<GameRoom>? _roomSub;
  Timer? _countdownTimer;
  int? _endsAtMs;
  int _remainingSeconds = GameRoom.maxOnlineDurationMinutes * 60;
  bool _fiveMinAlertShown = false;
  bool _onlineEndedByTimeout = false;
  int _lastSyncedVersion = 0;

  bool get _isOnline =>
      widget.onlineRoomCode != null && widget.multiplayerService != null;

  bool get _isMyOnlineTurn =>
      !_isOnline || _engine.currentPlayer.id == widget.localUserId;

  @override
  void initState() {
    super.initState();
    if (widget.savedEngineJson != null) {
      _engine = GameEngine.fromJson(widget.savedEngineJson!);
    } else {
      _engine = GameEngine(
        players: widget.players,
        victoryTargetPoints: _storage.defaultVictoryTarget,
        ruleMode: widget.ruleMode,
        difficultyFilter: widget.difficultyFilter,
      );
      if (!_isOnline) {
        _storage.saveActiveGame(_engine.toJson());
      }
    }

    if (_isOnline) {
      _initOnlineSession();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkAiTurn());
    }
  }

  void _initOnlineSession() {
    _endsAtMs = widget.onlineEndsAtMs ??
        (DateTime.now().millisecondsSinceEpoch +
            GameRoom.maxOnlineDurationMinutes * 60 * 1000);

    _videoService = AgoraVideoService()..joinChannel(widget.onlineRoomCode!);

    _roomSub = widget.multiplayerService!
        .watchRoom(widget.onlineRoomCode!)
        .listen((room) {
      if (!mounted) return;
      if (room.endsAtMs != null) {
        _endsAtMs = room.endsAtMs;
      }
      if (room.engineStateJson != null && room.version > _lastSyncedVersion) {
        _lastSyncedVersion = room.version;
        setState(() {
          _engine = GameEngine.fromJson(room.engineStateJson!);
          if (room.lastDie1 != null) _displayDie1 = room.lastDie1!;
          if (room.lastDie2 != null) _displayDie2 = room.lastDie2!;
        });
      }
      if (room.status == RoomStatus.finished && !_onlineEndedByTimeout) {
        _handleOnlineTimeoutEnd(alreadyFinishedInRoom: true);
      }
    });

    _countdownTimer =
        Timer.periodic(const Duration(seconds: 1), (_) => _tickOnlineTimer());
  }

  void _tickOnlineTimer() {
    if (!mounted || _endsAtMs == null || _onlineEndedByTimeout) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final rem = ((_endsAtMs! - now) / 1000).ceil().clamp(0, 3600);
    setState(() => _remainingSeconds = rem);

    // Signal à 5 minutes de la fin (300 secondes)
    if (rem <= 300 && rem > 0 && !_fiveMinAlertShown) {
      _fiveMinAlertShown = true;
      _sound.playDiceLand();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Attention : il reste 5 minutes avant la fin de la session en ligne !',
          ),
          backgroundColor: AppTheme.bordeaux,
          duration: Duration(seconds: 4),
        ),
      );
    }

    // Fin de session à 00:00 -> le joueur le plus proche de l'objectif gagne
    if (rem <= 0) {
      _handleOnlineTimeoutEnd();
    }
  }

  Future<void> _handleOnlineTimeoutEnd({
    bool alreadyFinishedInRoom = false,
  }) async {
    if (_onlineEndedByTimeout) return;
    _onlineEndedByTimeout = true;
    _countdownTimer?.cancel();
    await _videoService?.leaveAndDispose();

    final sorted = List<Player>.from(_engine.players)
      ..sort((a, b) {
        final cmpPts = b.knowledgePoints.compareTo(a.knowledgePoints);
        if (cmpPts != 0) return cmpPts;
        return b.ownedTileIndices.length.compareTo(a.ownedTileIndices.length);
      });
    final closestWinner = sorted.first;

    if (!alreadyFinishedInRoom && _isOnline) {
      await widget.multiplayerService!.finishRoomByTimeout(
        roomCode: widget.onlineRoomCode!,
        winnerUid: closestWinner.id,
        message:
            'Temps écoulé (30 min) ! ${closestWinner.nom} gagne avec ${closestWinner.knowledgePoints} pts.',
      );
    }

    if (!mounted) return;
    _sound.playVictory();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.ivoire,
        title: const Text(
          'Fin de session (30 min)',
          style: TextStyle(
            color: AppTheme.vertProfond,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(closestWinner.pawn.icon,
                size: 48, color: closestWinner.pawn.color),
            const SizedBox(height: 10),
            Text(
              '${closestWinner.nom} est le plus proche de l\'objectif (${closestWinner.knowledgePoints} / ${_engine.victoryTargetPoints} pts) et remporte la partie !',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...sorted.map(
              (p) => ListTile(
                dense: true,
                leading: Icon(p.pawn.icon, color: p.pawn.color),
                title: Text(p.nom),
                subtitle: Text('${p.ownedTileIndices.length} domaines'),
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
            child: const Text('Quitter la salle'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _roomSub?.cancel();
    _videoService?.leaveAndDispose();
    super.dispose();
  }

  String _formatMmSs(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _autoSave() {
    if (_isOnline) {
      widget.multiplayerService!.syncEngineState(
        roomCode: widget.onlineRoomCode!,
        engineJson: _engine.toJson(),
        die1: _displayDie1,
        die2: _displayDie2,
        nextTurnIndex: _engine.currentPlayerIndex,
      );
      return;
    }
    if (!_engine.isGameOver) {
      _storage.saveActiveGame(_engine.toJson());
    }
  }

  void _checkAiTurn() {
    if (_isOnline || !mounted || _engine.isGameOver || _isPaused) return;
    if (_engine.currentPlayer.isAi && !_isAiBusy) {
      _runAiTurn();
    }
  }

  Future<void> _animatePawnStepByStep(
    Player player,
    MoveOutcome outcome,
    int totalSteps,
  ) async {
    if (outcome.sentToReflection || totalSteps <= 0) {
      if (mounted) setState(() {});
      return;
    }

    setState(() => _isAnimatingMove = true);
    final startPos = outcome.previousPosition;
    player.position = startPos;
    if (mounted) setState(() {});

    for (int step = 1; step <= totalSteps; step++) {
      await Future.delayed(const Duration(milliseconds: 140));
      if (!mounted) return;
      _sound.playPawnStep();
      setState(() {
        player.position = (startPos + step) % _engine.board.length;
      });
    }

    player.position = outcome.newPosition;
    if (mounted) {
      setState(() => _isAnimatingMove = false);
    }
  }

  Future<void> _runAiTurn() async {
    if (_isAiBusy || _engine.isGameOver || _isPaused || !_engine.currentPlayer.isAi) {
      return;
    }
    setState(() => _isAiBusy = true);

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted || _isPaused) {
      if (mounted) setState(() => _isAiBusy = false);
      return;
    }

    _sound.playDiceRoll();
    setState(() => _isRolling = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    final roll = _engine.rollDice();
    _sound.playDiceLand();
    setState(() {
      _displayDie1 = roll.die1;
      _displayDie2 = roll.die2;
      _isRolling = false;
    });

    final ai = _engine.currentPlayer;
    final outcome = _engine.moveCurrentPlayer(roll);
    await _animatePawnStepByStep(ai, outcome, roll.total);
    if (!mounted) return;

    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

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
    _autoSave();
    _checkAiTurn();
  }

  Future<void> _onRollDice() async {
    if (_isRolling ||
        _isAnimatingMove ||
        _isAiBusy ||
        _isPaused ||
        _engine.isGameOver ||
        !_isMyOnlineTurn) {
      return;
    }
    if (_engine.currentPlayer.isAi) return;

    _sound.playDiceRoll();
    setState(() => _isRolling = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    final roll = _engine.rollDice();
    _sound.playDiceLand();
    setState(() {
      _displayDie1 = roll.die1;
      _displayDie2 = roll.die2;
      _isRolling = false;
    });

    final player = _engine.currentPlayer;
    final outcome = _engine.moveCurrentPlayer(roll);
    await _animatePawnStepByStep(player, outcome, roll.total);
    if (!mounted) return;

    if (outcome.passedStart && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${player.nom} passe par DÉPART : +5 pts de connaissance !',
          ),
          backgroundColor: AppTheme.vertProfond,
          duration: const Duration(seconds: 2),
        ),
      );
    }

    if (!outcome.sentToReflection) {
      await _resolveLanding(outcome.landedTile);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${player.nom} a fait 3 doubles : pause sur Temps de réflexion.',
          ),
          backgroundColor: AppTheme.bordeaux,
        ),
      );
    }

    if (!mounted) return;
    if (_engine.isGameOver) {
      _autoSave();
      await _showVictoryDialog();
      return;
    }

    setState(() {
      _engine.nextTurn();
    });
    _autoSave();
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

  Future<void> _showVolumeDialog() async {
    await showDialog<void>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final pct = (_sound.volume * 100).round();
          return AlertDialog(
            backgroundColor: AppTheme.ivoire,
            title: const Row(
              children: [
                Icon(Icons.volume_up, color: AppTheme.vertProfond),
                SizedBox(width: 8),
                Text(
                  'Son et Volume',
                  style: TextStyle(
                    color: AppTheme.vertProfond,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Effets sonores'),
                  value: _sound.soundEnabled,
                  activeColor: AppTheme.vertProfond,
                  onChanged: (val) {
                    setDialogState(() => _sound.soundEnabled = val);
                    setState(() {});
                  },
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Volume'),
                    Text(
                      '$pct %',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Slider(
                  value: _sound.volume,
                  min: 0.0,
                  max: 1.0,
                  divisions: 10,
                  activeColor: AppTheme.vertProfond,
                  onChanged: (v) {
                    setDialogState(() {
                      _sound.setVolume(v);
                    });
                    setState(() {});
                  },
                ),
                OutlinedButton.icon(
                  onPressed: _sound.soundEnabled
                      ? () async {
                          await _sound.playDiceRoll();
                          await Future.delayed(
                              const Duration(milliseconds: 520));
                          await _sound.playDiceLand();
                        }
                      : null,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Tester le son'),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Fermer'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showPauseMenu() async {
    setState(() => _isPaused = true);
    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.ivoire,
        title: const Row(
          children: [
            Icon(Icons.pause_circle_filled, color: AppTheme.vertProfond),
            SizedBox(width: 8),
            Text(
              'Partie en pause',
              style: TextStyle(
                color: AppTheme.vertProfond,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          'Mode : ${_engine.ruleMode.label}\n'
          'Joueurs : ${_engine.players.length}\n'
          'Tu peux sauvegarder ta progression et reprendre plus tard depuis l\'accueil.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop('finish'),
            child: const Text('Terminer maintenant'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop('save_quit'),
            child: const Text('Sauvegarder et quitter'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop('resume'),
            child: const Text('Continuer'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    setState(() => _isPaused = false);

    if (action == 'save_quit') {
      _autoSave();
      Navigator.of(context).pop();
    } else if (action == 'finish') {
      _engine.finishGameManually();
      await _showVictoryDialog();
    } else {
      _checkAiTurn();
    }
  }

  Future<void> _showVictoryDialog() async {
    final winner = _engine.winner;
    if (winner == null) return;

    await _videoService?.leaveAndDispose();
    _countdownTimer?.cancel();

    _sound.playVictory();
    final isCoop = _engine.collectiveVictory;
    _storage.recordGameFinished(
      winnerName: isCoop
          ? 'Équipe (${_engine.players.map((p) => p.nom).join(', ')})'
          : winner.nom,
      winnerPoints: isCoop ? _engine.totalCollectivePoints : winner.knowledgePoints,
      playerNames: _engine.players.map((p) => p.nom).toList(),
    );

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.ivoire,
        title: Text(
          isCoop ? 'Victoire collective !' : 'Partie terminée !',
          style: const TextStyle(
            color: AppTheme.vertProfond,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCoop ? Icons.groups_rounded : winner.pawn.icon,
              size: 48,
              color: isCoop ? AppTheme.vertProfond : winner.pawn.color,
            ),
            const SizedBox(height: 10),
            Text(
              isCoop
                  ? 'Bravo à toute l\'équipe ! Vous avez réuni ${_engine.totalCollectivePoints} pts ensemble !'
                  : '${winner.nom} remporte la partie (${winner.knowledgePoints} pts, ${_engine.completeFamilyCount(winner)} famille(s) complète(s)) !',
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
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  BiblePassageSheet.show(
                    context,
                    reference: tile.referenceBiblique,
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.vertProfond,
                  side: const BorderSide(color: AppTheme.vertProfond),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: const Text('Lire le passage et le contexte (LSG 1910)'),
              ),
            ),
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
            tooltip: 'Réglage du son et volume',
            icon: Icon(
              _sound.soundEnabled && _sound.volume > 0
                  ? Icons.volume_up
                  : Icons.volume_off,
            ),
            onPressed: _showVolumeDialog,
          ),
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
            tooltip: 'Pause / Sauvegarder',
            icon: const Icon(Icons.pause_circle_outline),
            onPressed: _showPauseMenu,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildScoreHeader(active),
            if (_isOnline && _videoService != null)
              AgoraVideoStrip(videoService: _videoService!),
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
    final isCoop = _engine.ruleMode == GameRuleMode.cooperation;
    final collectiveGoal = _engine.victoryTargetPoints * _engine.players.length;
    final showProminentCountdown = _isOnline && _remainingSeconds <= 120;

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
              if (_isOnline)
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: showProminentCountdown
                        ? AppTheme.bordeaux
                        : (_remainingSeconds <= 300
                            ? Colors.orange.shade800
                            : AppTheme.vertProfond),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer, size: 13, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        _formatMmSs(_remainingSeconds),
                        style: TextStyle(
                          fontSize: showProminentCountdown ? 14 : 12,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              Text(
                isCoop
                    ? 'Équipe : ${_engine.totalCollectivePoints}/$collectiveGoal pts'
                    : 'Objectif : ${_engine.victoryTargetPoints} pts',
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
    final disabled = _isRolling ||
        _isAnimatingMove ||
        _isAiBusy ||
        _isPaused ||
        active.isAi ||
        !_isMyOnlineTurn;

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
                    : (!_isMyOnlineTurn
                        ? 'Tour de ${active.nom}...'
                        : (_isRolling
                            ? 'Lancer...'
                            : (_isAnimatingMove
                                ? 'Déplacement...'
                                : 'LANCER LES DÉS'))),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

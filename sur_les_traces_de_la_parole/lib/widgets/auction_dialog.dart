import 'package:flutter/material.dart';
import '../engine/ai_controller.dart';
import '../engine/game_engine.dart';
import '../models/board_tile.dart';
import '../models/player.dart';
import '../theme/app_theme.dart';

class AuctionResult {
  final Player? winner;
  final int bidAmount;

  const AuctionResult({required this.winner, required this.bidAmount});
}

/// Boîte de dialogue interactive d'enchères locales (humains et IA).
class AuctionDialog extends StatefulWidget {
  final GameEngine engine;
  final BoardTile tile;
  final List<Player> players;
  final AiController? aiController;

  const AuctionDialog({
    super.key,
    required this.engine,
    required this.tile,
    required this.players,
    this.aiController,
  });

  @override
  State<AuctionDialog> createState() => _AuctionDialogState();
}

class _AuctionDialogState extends State<AuctionDialog> {
  late final List<bool> _activeInAuction;
  int _turnIndex = 0;
  int _currentBid = 0;
  Player? _highestBidder;

  @override
  void initState() {
    super.initState();
    _activeInAuction = widget.players
        .map((p) => p.knowledgePoints >= 1)
        .toList();
    if (!_activeInAuction.any((e) => e)) {
      _turnIndex = -1;
    } else {
      _turnIndex = _activeInAuction.indexWhere((e) => e);
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkAiTurn());
    }
  }

  int get _activeCount => _activeInAuction.where((e) => e).length;

  void _checkAiTurn() {
    if (!mounted || _turnIndex < 0) return;
    final current = widget.players[_turnIndex];
    if (!current.isAi) return;

    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted || _turnIndex < 0) return;
      final ai = widget.aiController ?? AiController();
      final maxBid = ai.computeMaxAuctionBid(widget.engine, current, widget.tile);
      if (_highestBidder?.id != current.id &&
          _currentBid + 1 <= maxBid &&
          current.knowledgePoints >= _currentBid + 1) {
        _placeBid(1);
      } else {
        _pass();
      }
    });
  }

  void _advanceTurn() {
    if (_activeCount == 0 ||
        (_activeCount == 1 && _highestBidder != null)) {
      Navigator.of(context).pop(
        AuctionResult(winner: _highestBidder, bidAmount: _currentBid),
      );
      return;
    }

    int next = (_turnIndex + 1) % widget.players.length;
    while (!_activeInAuction[next]) {
      next = (next + 1) % widget.players.length;
    }
    setState(() => _turnIndex = next);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAiTurn());
  }

  void _placeBid(int increment) {
    final bidder = widget.players[_turnIndex];
    final newBid = _currentBid + increment;
    if (bidder.knowledgePoints < newBid) return;
    setState(() {
      _currentBid = newBid;
      _highestBidder = bidder;
    });
    _advanceTurn();
  }

  void _pass() {
    setState(() {
      _activeInAuction[_turnIndex] = false;
    });
    _advanceTurn();
  }

  @override
  Widget build(BuildContext context) {
    if (_turnIndex < 0) {
      return AlertDialog(
        backgroundColor: AppTheme.ivoire,
        title: Text('Enchère — ${widget.tile.nom}'),
        content: const Text('Aucun joueur ne dispose de points pour enchérir.'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(
              const AuctionResult(winner: null, bidAmount: 0),
            ),
            child: const Text('Fermer'),
          ),
        ],
      );
    }

    final currentBidder = widget.players[_turnIndex];
    final canBid1 = !currentBidder.isAi &&
        currentBidder.knowledgePoints >= _currentBid + 1;
    final canBid2 = !currentBidder.isAi &&
        currentBidder.knowledgePoints >= _currentBid + 2;

    return AlertDialog(
      backgroundColor: AppTheme.ivoire,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppTheme.orDoux, width: 2),
      ),
      title: Text(
        'Enchère : ${widget.tile.nom}',
        style: const TextStyle(
          color: AppTheme.vertProfond,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Famille : ${widget.tile.sousTitre}'),
          Text('Valeur initiale : ${widget.tile.acquisitionCost} pts'),
          const Divider(height: 18),
          Text(
            _highestBidder == null
                ? 'Aucune offre pour le moment.'
                : 'Meilleure offre : $_currentBid pts par ${_highestBidder!.nom}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.bleuRoyal,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(currentBidder.pawn.icon, color: currentBidder.pawn.color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  currentBidder.isAi
                      ? '${currentBidder.nom} (IA) réfléchit...'
                      : 'Au tour de ${currentBidder.nom} (${currentBidder.knowledgePoints} pts dispo)',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        if (!currentBidder.isAi) ...[
          TextButton(
            onPressed: _pass,
            child: const Text('Passer'),
          ),
          ElevatedButton(
            onPressed: canBid1 ? () => _placeBid(1) : null,
            child: Text('+1 (${_currentBid + 1} pts)'),
          ),
          ElevatedButton(
            onPressed: canBid2 ? () => _placeBid(2) : null,
            child: Text('+2 (${_currentBid + 2} pts)'),
          ),
        ],
      ],
    );
  }
}

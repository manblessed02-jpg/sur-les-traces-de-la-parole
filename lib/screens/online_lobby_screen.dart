import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/game_room.dart';
import '../models/pawn.dart';
import '../models/player.dart';
import '../models/user_profile.dart';
import '../services/multiplayer_service.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';

class OnlineLobbyScreen extends StatefulWidget {
  const OnlineLobbyScreen({super.key});

  @override
  State<OnlineLobbyScreen> createState() => _OnlineLobbyScreenState();
}

class _OnlineLobbyScreenState extends State<OnlineLobbyScreen> {
  late final MultiplayerService _service;
  late final bool _isCloudActive;
  final TextEditingController _pseudoController =
      TextEditingController(text: 'Jean-Vic');
  final TextEditingController _codeController = TextEditingController();

  late final UserProfile _me;
  GameRoom? _currentRoom;
  StreamSubscription<GameRoom>? _roomSub;
  String? _statusNote;
  bool _launchedGame = false;

  @override
  void initState() {
    super.initState();
    _isCloudActive = Firebase.apps.isNotEmpty;
    _service = _isCloudActive
        ? FirestoreMultiplayerService()
        : LocalLoopbackMultiplayerService();
    _me = UserProfile(
      uid: 'uid_${DateTime.now().millisecondsSinceEpoch}',
      pseudo: _pseudoController.text,
      favoritePawn: PawnType.lampe,
    );
  }

  @override
  void dispose() {
    _roomSub?.cancel();
    _pseudoController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _listenRoom(String roomCode) {
    _roomSub?.cancel();
    _roomSub = _service.watchRoom(roomCode).listen((room) {
      if (!mounted) return;
      setState(() => _currentRoom = room);
      if (room.status == RoomStatus.playing && !_launchedGame) {
        _launchedGame = true;
        _openOnlineGame(room);
      }
    }, onError: (e) {
      if (mounted) setState(() => _statusNote = e.toString());
    });
  }

  void _openOnlineGame(GameRoom room) {
    final gamePlayers = room.players
        .map(
          (rp) => Player(
            id: rp.uid,
            nom: rp.pseudo,
            pawn: GamePawn.fromType(rp.pawn),
            isAi: false,
            position: rp.position,
            knowledgePoints: rp.knowledgePoints,
          ),
        )
        .toList();

    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => GameScreen(
              players: gamePlayers,
              onlineRoomCode: room.roomCode,
              localUserId: _me.uid,
              multiplayerService: _service,
              onlineEndsAtMs: room.endsAtMs,
            ),
          ),
        )
        .then((_) {
      if (mounted) {
        setState(() => _launchedGame = false);
      }
    });
  }

  Future<void> _createRoom() async {
    try {
      _me.pseudo = _pseudoController.text.trim().isEmpty
          ? 'Hôte'
          : _pseudoController.text.trim();
      final room = await _service.createRoom(_me);
      setState(() {
        _currentRoom = room;
        _statusNote = 'Salle créée ! Partage le code ${room.roomCode}.';
      });
      _listenRoom(room.roomCode);
    } catch (e) {
      setState(() => _statusNote = e.toString());
    }
  }

  Future<void> _joinRoom() async {
    try {
      _me.pseudo = _pseudoController.text.trim().isEmpty
          ? 'Invité'
          : _pseudoController.text.trim();
      final room = await _service.joinRoom(_codeController.text, _me);
      setState(() {
        _currentRoom = room;
        _statusNote = 'Connecté à la salle ${room.roomCode}.';
      });
      _listenRoom(room.roomCode);
    } catch (e) {
      setState(() => _statusNote = e.toString());
    }
  }

  Future<void> _startOnlineGame() async {
    if (_currentRoom == null) return;
    try {
      await _service.startGame(_currentRoom!.roomCode, _me.uid);
    } catch (e) {
      setState(() => _statusNote = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final room = _currentRoom;

    return Scaffold(
      appBar: AppBar(title: const Text('Jouer avec des amis (En ligne)')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isCloudActive
                              ? 'En ligne connecté (Firebase + Vidéo Agora)'
                              : 'Mode hors-ligne (Firebase non connecté)',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.vertProfond,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Session en ligne : 30 min max, vidéo en direct des concurrents, alerte à 05:00 et décompte à partir de 02:00. Le joueur le plus proche de l\'objectif gagne.',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (room == null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _pseudoController,
                            decoration: const InputDecoration(
                              labelText: 'Ton pseudonyme',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _createRoom,
                            icon: const Icon(Icons.add_circle_outline),
                            label: const Text('Créer une salle'),
                          ),
                          const Divider(height: 24),
                          TextField(
                            controller: _codeController,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                              labelText: 'Code d\'invitation (ex. TR7K4P)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: _joinRoom,
                            icon: const Icon(Icons.login),
                            label: const Text('Rejoindre avec un code'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Salle : ${room.roomCode}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.vertProfond,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Copier le code',
                                icon: const Icon(Icons.copy),
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(text: room.roomCode),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Code copié !'),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          Text(
                            room.lastActionMessage,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.bleuRoyal,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Divider(height: 18),
                          ...room.players.map(
                            (p) => ListTile(
                              dense: true,
                              leading: Icon(
                                GamePawn.fromType(p.pawn).icon,
                                color: GamePawn.fromType(p.pawn).color,
                              ),
                              title: Text(
                                '${p.pseudo}${p.uid == room.hostUid ? ' (Hôte)' : ''}',
                              ),
                              subtitle: Text(
                                p.connected ? 'Connecté' : 'Déconnecté',
                              ),
                              trailing: Text(
                                '${p.knowledgePoints} pts',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (room.hostUid == _me.uid &&
                              room.status == RoomStatus.waiting)
                            ElevatedButton.icon(
                              onPressed: room.players.length >= 2
                                  ? _startOnlineGame
                                  : null,
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Démarrer la partie (30 min)'),
                            )
                          else if (room.status == RoomStatus.waiting)
                            const Text(
                              'En attente que l\'hôte démarre la partie...',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontStyle: FontStyle.italic),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (_statusNote != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _statusNote!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.bordeaux),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

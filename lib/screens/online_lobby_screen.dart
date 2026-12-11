import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_room.dart';
import '../models/pawn.dart';
import '../models/user_profile.dart';
import '../services/multiplayer_service.dart';
import '../theme/app_theme.dart';
import '../widgets/dice_widget.dart';

/// Écran Multijoueur en ligne (Phase 5) :
/// Création de salle, code d'invitation, reconnexion et partie synchronisée.
/// Fonctionne en mode local synchronisé (0 F) et prêt pour Firebase.
class OnlineLobbyScreen extends StatefulWidget {
  const OnlineLobbyScreen({super.key});

  @override
  State<OnlineLobbyScreen> createState() => _OnlineLobbyScreenState();
}

class _OnlineLobbyScreenState extends State<OnlineLobbyScreen> {
  final MultiplayerService _service = LocalLoopbackMultiplayerService();
  final TextEditingController _pseudoController =
      TextEditingController(text: 'Jean-Vic');
  final TextEditingController _codeController = TextEditingController();

  late final UserProfile _me;
  GameRoom? _currentRoom;
  String? _statusNote;

  @override
  void initState() {
    super.initState();
    _me = UserProfile(
      uid: 'uid_host_${DateTime.now().millisecondsSinceEpoch}',
      pseudo: _pseudoController.text,
      favoritePawn: PawnType.lampe,
    );
  }

  @override
  void dispose() {
    _pseudoController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _createRoom() async {
    _me.pseudo = _pseudoController.text.trim().isEmpty
        ? 'Hôte'
        : _pseudoController.text.trim();
    final room = await _service.createRoom(_me);
    setState(() {
      _currentRoom = room;
      _statusNote = 'Salle créée ! Partage le code ${room.roomCode}.';
    });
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
    } catch (e) {
      setState(() => _statusNote = e.toString());
    }
  }

  Future<void> _simulateFriendJoin() async {
    if (_currentRoom == null) return;
    try {
      final friend = UserProfile(
        uid: 'uid_ami_${_currentRoom!.players.length + 1}',
        pseudo: 'Ami ${_currentRoom!.players.length}',
        favoritePawn: PawnType.colombe,
      );
      final updated =
          await _service.joinRoom(_currentRoom!.roomCode, friend);
      setState(() => _currentRoom = updated);
    } catch (e) {
      setState(() => _statusNote = e.toString());
    }
  }

  Future<void> _startOnlineGame() async {
    if (_currentRoom == null) return;
    try {
      await _service.startGame(_currentRoom!.roomCode, _me.uid);
      setState(() {});
    } catch (e) {
      setState(() => _statusNote = e.toString());
    }
  }

  Future<void> _rollOnlineDice() async {
    final room = _currentRoom;
    if (room == null || room.currentTurnPlayer == null) return;
    try {
      final updated = await _service.submitServerRoll(
        roomCode: room.roomCode,
        uid: room.currentTurnPlayer!.uid,
        expectedVersion: room.version,
      );
      setState(() => _currentRoom = updated);
    } catch (e) {
      setState(() => _statusNote = e.toString());
    }
  }

  Future<void> _testDisconnectReconnect() async {
    final room = _currentRoom;
    if (room == null) return;
    await _service.markDisconnected(room.roomCode, _me.uid);
    setState(() {});
    await Future.delayed(const Duration(milliseconds: 500));
    final reconnected = await _service.reconnectToRoom(room.roomCode, _me.uid);
    setState(() => _currentRoom = reconnected);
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
                        const Text(
                          'Architecture Cloud prête (Budget 0 F)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.vertProfond,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Mode démonstration synchronisée actif hors-ligne. '
                          'Les règles Firestore et Cloud Functions sont incluses dans firebase/ pour le déploiement Firebase gratuit.',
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
                        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                'Case ${p.position + 1} • ${p.connected ? 'Connecté' : 'Déconnecté'}',
                              ),
                              trailing: Text(
                                '${p.knowledgePoints} pts',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (room.status == RoomStatus.waiting) ...[
                            OutlinedButton.icon(
                              onPressed: _simulateFriendJoin,
                              icon: const Icon(Icons.person_add_alt_1),
                              label: const Text('Simuler l\'arrivée d\'un ami'),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: room.players.length >= 2
                                  ? _startOnlineGame
                                  : null,
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Démarrer la partie en ligne'),
                            ),
                          ] else ...[
                            Center(
                              child: AnimatedDicePair(
                                die1: room.lastDie1 ?? 1,
                                die2: room.lastDie2 ?? 1,
                                isRolling: false,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: _rollOnlineDice,
                              icon: const Icon(Icons.casino),
                              label: Text(
                                'Lancer pour ${room.currentTurnPlayer?.pseudo ?? ''}',
                              ),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: _testDisconnectReconnect,
                              icon: const Icon(Icons.sync_problem),
                              label: const Text(
                                  'Tester déconnexion / reconnexion'),
                            ),
                          ],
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

import 'dart:async';
import 'dart:math';

import '../models/game_room.dart';
import '../models/pawn.dart';
import '../models/user_profile.dart';

/// Contrat abstrait pour le service multijoueur en ligne.
/// Permet de basculer entre le mode hors-ligne/émulé et Firebase Firestore
/// sans modifier l'interface utilisateur.
abstract class MultiplayerService {
  Future<GameRoom> createRoom(UserProfile host);
  Future<GameRoom> joinRoom(String roomCode, UserProfile player);
  Future<GameRoom> reconnectToRoom(String roomCode, String uid);
  Future<void> markDisconnected(String roomCode, String uid);
  Future<void> startGame(String roomCode, String hostUid);
  Future<GameRoom> submitServerRoll({
    required String roomCode,
    required String uid,
    required int expectedVersion,
  });
  Stream<GameRoom> watchRoom(String roomCode);
}

/// Implémentation locale en mémoire (0 F, sans connexion requise) permettant
/// de créer des salles, tester les codes d'invitation, la synchronisation
/// de tour/dés/déplacements et la reconnexion avant le branchement Firebase.
class LocalLoopbackMultiplayerService implements MultiplayerService {
  final Map<String, GameRoom> _rooms = {};
  final Map<String, StreamController<GameRoom>> _controllers = {};
  final Random _random;

  LocalLoopbackMultiplayerService({Random? random})
      : _random = random ?? Random();

  static const _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  String _generateCode() {
    return List.generate(
      6,
      (_) => _codeChars[_random.nextInt(_codeChars.length)],
    ).join();
  }

  void _emit(GameRoom room) {
    _controllers[room.roomCode]?.add(room);
  }

  @override
  Future<GameRoom> createRoom(UserProfile host) async {
    final code = _generateCode();
    final room = GameRoom(
      roomCode: code,
      hostUid: host.uid,
      players: [
        RoomPlayer(
          uid: host.uid,
          pseudo: host.pseudo,
          pawn: host.favoritePawn,
        ),
      ],
    );
    _rooms[code] = room;
    _controllers[code] = StreamController<GameRoom>.broadcast();
    _emit(room);
    return room;
  }

  @override
  Future<GameRoom> joinRoom(String roomCode, UserProfile player) async {
    final normalized = roomCode.trim().toUpperCase();
    final room = _rooms[normalized];
    if (room == null) {
      throw StateError('Salle introuvable pour le code $normalized.');
    }
    if (room.status != RoomStatus.waiting) {
      throw StateError('La partie a déjà commencé.');
    }
    if (room.players.length >= 4) {
      throw StateError('La salle est complète (4 joueurs maximum).');
    }
    if (room.players.any((p) => p.uid == player.uid)) {
      return reconnectToRoom(normalized, player.uid);
    }

    // Attribuer un pion disponible si le pion favori est déjà pris
    final takenPawns = room.players.map((p) => p.pawn).toSet();
    final assignedPawn = takenPawns.contains(player.favoritePawn)
        ? PawnType.values.firstWhere((p) => !takenPawns.contains(p))
        : player.favoritePawn;

    room.players.add(
      RoomPlayer(
        uid: player.uid,
        pseudo: player.pseudo,
        pawn: assignedPawn,
      ),
    );
    room.version += 1;
    room.lastActionMessage = '${player.pseudo} a rejoint la salle.';
    _emit(room);
    return room;
  }

  @override
  Future<GameRoom> reconnectToRoom(String roomCode, String uid) async {
    final normalized = roomCode.trim().toUpperCase();
    final room = _rooms[normalized];
    if (room == null) {
      throw StateError('Impossible de retrouver la salle $normalized.');
    }
    final idx = room.players.indexWhere((p) => p.uid == uid);
    if (idx < 0) {
      throw StateError('Joueur non inscrit dans cette salle.');
    }
    room.players[idx].connected = true;
    room.version += 1;
    room.lastActionMessage = '${room.players[idx].pseudo} s\'est reconnecté.';
    _emit(room);
    return room;
  }

  @override
  Future<void> markDisconnected(String roomCode, String uid) async {
    final room = _rooms[roomCode.trim().toUpperCase()];
    if (room == null) return;
    final idx = room.players.indexWhere((p) => p.uid == uid);
    if (idx >= 0) {
      room.players[idx].connected = false;
      room.version += 1;
      room.lastActionMessage =
          '${room.players[idx].pseudo} est momentanément déconnecté.';
      _emit(room);
    }
  }

  @override
  Future<void> startGame(String roomCode, String hostUid) async {
    final room = _rooms[roomCode.trim().toUpperCase()];
    if (room == null) throw StateError('Salle introuvable.');
    if (room.hostUid != hostUid) {
      throw StateError('Seul l\'hôte peut démarrer la partie.');
    }
    if (room.players.length < 2) {
      throw StateError('Il faut au moins 2 joueurs pour démarrer.');
    }
    room.status = RoomStatus.playing;
    room.currentTurnIndex = 0;
    room.version += 1;
    room.lastActionMessage =
        'Partie démarrée ! Tour de ${room.currentTurnPlayer?.pseudo}.';
    _emit(room);
  }

  @override
  Future<GameRoom> submitServerRoll({
    required String roomCode,
    required String uid,
    required int expectedVersion,
  }) async {
    final room = _rooms[roomCode.trim().toUpperCase()];
    if (room == null) throw StateError('Salle introuvable.');
    if (room.status != RoomStatus.playing) {
      throw StateError('La partie n\'est pas en cours.');
    }
    if (room.version != expectedVersion) {
      throw StateError('Conflit de synchronisation : veuillez actualiser.');
    }
    final active = room.currentTurnPlayer;
    if (active == null || active.uid != uid) {
      throw StateError('Ce n\'est pas votre tour de jouer.');
    }

    final d1 = _random.nextInt(6) + 1;
    final d2 = _random.nextInt(6) + 1;
    final total = d1 + d2;
    final prevPos = active.position;
    final rawNewPos = prevPos + total;
    final passedStart = rawNewPos >= 40;
    active.position = rawNewPos % 40;
    if (passedStart) {
      active.knowledgePoints += 5;
    }

    room.lastDie1 = d1;
    room.lastDie2 = d2;
    room.currentTurnIndex = (room.currentTurnIndex + 1) % room.players.length;
    room.version += 1;
    room.lastActionMessage =
        '${active.pseudo} lance $d1+$d2 ($total) -> case ${active.position + 1}'
        '${passedStart ? ' (+5 pts DÉPART)' : ''}.';
    _emit(room);
    return room;
  }

  @override
  Stream<GameRoom> watchRoom(String roomCode) {
    final normalized = roomCode.trim().toUpperCase();
    final controller = _controllers[normalized];
    if (controller == null) {
      throw StateError('Salle introuvable.');
    }
    return controller.stream;
  }
}

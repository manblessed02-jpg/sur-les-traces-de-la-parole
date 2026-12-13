import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/game_room.dart';
import '../models/pawn.dart';
import '../models/user_profile.dart';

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

  Future<void> syncEngineState({
    required String roomCode,
    required Map<String, dynamic> engineJson,
    required int die1,
    required int die2,
    required int nextTurnIndex,
    String? actionMessage,
  }) async {}

  Future<void> finishRoomByTimeout({
    required String roomCode,
    required String winnerUid,
    required String message,
  }) async {}
}

/// Implémentation Firebase Firestore en temps réel (Budget 0 F).
class FirestoreMultiplayerService implements MultiplayerService {
  final FirebaseFirestore _db;
  final Random _random = Random();

  FirestoreMultiplayerService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  static const _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  String _generateCode() {
    return List.generate(
      6,
      (_) => _codeChars[_random.nextInt(_codeChars.length)],
    ).join();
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
    await _db.collection('rooms').doc(code).set(room.toJson());
    return room;
  }

  @override
  Future<GameRoom> joinRoom(String roomCode, UserProfile player) async {
    final normalized = roomCode.trim().toUpperCase();
    final docRef = _db.collection('rooms').doc(normalized);

    return _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists || snap.data() == null) {
        throw StateError('Salle introuvable pour le code $normalized.');
      }
      final room = GameRoom.fromJson(snap.data()!);
      if (room.players.any((p) => p.uid == player.uid)) {
        final idx = room.players.indexWhere((p) => p.uid == player.uid);
        room.players[idx].connected = true;
        room.version += 1;
        room.lastActionMessage = '${room.players[idx].pseudo} s\'est reconnecté.';
        tx.set(docRef, room.toJson());
        return room;
      }
      if (room.status != RoomStatus.waiting) {
        throw StateError('La partie a déjà commencé.');
      }
      if (room.players.length >= 6) {
        throw StateError('La salle est complète (6 joueurs maximum).');
      }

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
      tx.set(docRef, room.toJson());
      return room;
    });
  }

  @override
  Future<GameRoom> reconnectToRoom(String roomCode, String uid) async {
    final normalized = roomCode.trim().toUpperCase();
    final docRef = _db.collection('rooms').doc(normalized);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists || snap.data() == null) {
        throw StateError('Impossible de retrouver la salle $normalized.');
      }
      final room = GameRoom.fromJson(snap.data()!);
      final idx = room.players.indexWhere((p) => p.uid == uid);
      if (idx < 0) {
        throw StateError('Joueur non inscrit dans cette salle.');
      }
      room.players[idx].connected = true;
      room.version += 1;
      room.lastActionMessage = '${room.players[idx].pseudo} s\'est reconnecté.';
      tx.set(docRef, room.toJson());
      return room;
    });
  }

  @override
  Future<void> markDisconnected(String roomCode, String uid) async {
    final docRef = _db.collection('rooms').doc(roomCode.trim().toUpperCase());
    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists || snap.data() == null) return;
      final room = GameRoom.fromJson(snap.data()!);
      final idx = room.players.indexWhere((p) => p.uid == uid);
      if (idx >= 0) {
        room.players[idx].connected = false;
        room.version += 1;
        room.lastActionMessage =
            '${room.players[idx].pseudo} est momentanément déconnecté.';
        tx.set(docRef, room.toJson());
      }
    });
  }

  @override
  Future<void> startGame(String roomCode, String hostUid) async {
    final docRef = _db.collection('rooms').doc(roomCode.trim().toUpperCase());
    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists || snap.data() == null) {
        throw StateError('Salle introuvable.');
      }
      final room = GameRoom.fromJson(snap.data()!);
      if (room.hostUid != hostUid) {
        throw StateError('Seul l\'hôte peut démarrer la partie.');
      }
      if (room.players.length < 2) {
        throw StateError('Il faut au moins 2 joueurs pour démarrer.');
      }
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      room.status = RoomStatus.playing;
      room.currentTurnIndex = 0;
      room.startedAtMs = nowMs;
      room.endsAtMs =
          nowMs + GameRoom.maxOnlineDurationMinutes * 60 * 1000;
      room.version += 1;
      room.lastActionMessage =
          'Partie démarrée (30 min max) ! Tour de ${room.currentTurnPlayer?.pseudo}.';
      tx.set(docRef, room.toJson());
    });
  }

  @override
  Future<GameRoom> submitServerRoll({
    required String roomCode,
    required String uid,
    required int expectedVersion,
  }) async {
    final docRef = _db.collection('rooms').doc(roomCode.trim().toUpperCase());
    return _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists || snap.data() == null) {
        throw StateError('Salle introuvable.');
      }
      final room = GameRoom.fromJson(snap.data()!);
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
      final rawNewPos = active.position + total;
      final passedStart = rawNewPos >= 40;
      active.position = rawNewPos % 40;
      if (passedStart) active.knowledgePoints += 5;

      room.lastDie1 = d1;
      room.lastDie2 = d2;
      room.currentTurnIndex = (room.currentTurnIndex + 1) % room.players.length;
      room.version += 1;
      room.lastActionMessage =
          '${active.pseudo} lance $d1+$d2 ($total) -> case ${active.position + 1}.';
      tx.set(docRef, room.toJson());
      return room;
    });
  }

  @override
  Future<void> syncEngineState({
    required String roomCode,
    required Map<String, dynamic> engineJson,
    required int die1,
    required int die2,
    required int nextTurnIndex,
    String? actionMessage,
  }) async {
    final docRef = _db.collection('rooms').doc(roomCode.trim().toUpperCase());
    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists || snap.data() == null) return;
      final room = GameRoom.fromJson(snap.data()!);
      room.engineStateJson = engineJson;
      room.lastDie1 = die1;
      room.lastDie2 = die2;
      room.currentTurnIndex = nextTurnIndex;
      room.version += 1;
      if (actionMessage != null) {
        room.lastActionMessage = actionMessage;
      }
      tx.set(docRef, room.toJson());
    });
  }

  @override
  Future<void> finishRoomByTimeout({
    required String roomCode,
    required String winnerUid,
    required String message,
  }) async {
    final docRef = _db.collection('rooms').doc(roomCode.trim().toUpperCase());
    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists || snap.data() == null) return;
      final room = GameRoom.fromJson(snap.data()!);
      if (room.status == RoomStatus.finished) return;
      room.status = RoomStatus.finished;
      room.winnerUid = winnerUid;
      room.version += 1;
      room.lastActionMessage = message;
      tx.set(docRef, room.toJson());
    });
  }

  @override
  Stream<GameRoom> watchRoom(String roomCode) {
    return _db
        .collection('rooms')
        .doc(roomCode.trim().toUpperCase())
        .snapshots()
        .map((snap) {
      if (!snap.exists || snap.data() == null) {
        throw StateError('Salle introuvable.');
      }
      return GameRoom.fromJson(snap.data()!);
    });
  }
}

/// Implémentation locale en mémoire (mode démo hors-ligne).
class LocalLoopbackMultiplayerService extends MultiplayerService {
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
    if (room.players.length >= 6) {
      throw StateError('La salle est complète (6 joueurs maximum).');
    }
    if (room.players.any((p) => p.uid == player.uid)) {
      return reconnectToRoom(normalized, player.uid);
    }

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
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    room.status = RoomStatus.playing;
    room.currentTurnIndex = 0;
    room.startedAtMs = nowMs;
    room.endsAtMs = nowMs + GameRoom.maxOnlineDurationMinutes * 60 * 1000;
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
    final rawNewPos = active.position + total;
    final passedStart = rawNewPos >= 40;
    active.position = rawNewPos % 40;
    if (passedStart) active.knowledgePoints += 5;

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

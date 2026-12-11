import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:sur_les_traces_de_la_parole/models/game_room.dart';
import 'package:sur_les_traces_de_la_parole/models/pawn.dart';
import 'package:sur_les_traces_de_la_parole/models/user_profile.dart';
import 'package:sur_les_traces_de_la_parole/services/multiplayer_service.dart';

void main() {
  group('Synchronisation multijoueur en ligne (Phase 5)', () {
    test('Création de salle et jonction par code d\'invitation', () async {
      final service = LocalLoopbackMultiplayerService(random: Random(7));
      final host = UserProfile(uid: 'u1', pseudo: 'Esther', favoritePawn: PawnType.lampe);
      final guest = UserProfile(uid: 'u2', pseudo: 'Samuel', favoritePawn: PawnType.lampe);

      final room = await service.createRoom(host);
      expect(room.roomCode.length, 6);
      expect(room.players.length, 1);

      final updated = await service.joinRoom(room.roomCode, guest);
      expect(updated.players.length, 2);
      // Pion automatiquement réattribué s'il était déjà pris
      expect(updated.players[1].pawn, isNot(PawnType.lampe));
    });

    test('Validation serveur : interdit de jouer hors de son tour ou avec une version obsolète', () async {
      final service = LocalLoopbackMultiplayerService(random: Random(7));
      final host = UserProfile(uid: 'u1', pseudo: 'Esther');
      final guest = UserProfile(uid: 'u2', pseudo: 'Samuel');

      final room = await service.createRoom(host);
      await service.joinRoom(room.roomCode, guest);
      await service.startGame(room.roomCode, 'u1');

      // u2 essaie de jouer pendant le tour de u1
      expect(
        () => service.submitServerRoll(
          roomCode: room.roomCode,
          uid: 'u2',
          expectedVersion: room.version,
        ),
        throwsStateError,
      );

      // u1 joue avec la bonne version
      final afterRoll = await service.submitServerRoll(
        roomCode: room.roomCode,
        uid: 'u1',
        expectedVersion: room.version,
      );
      expect(afterRoll.lastDie1, inInclusiveRange(1, 6));
      expect(afterRoll.lastDie2, inInclusiveRange(1, 6));
      expect(afterRoll.currentTurnPlayer?.uid, 'u2');

      // Rejouer avec l'ancienne version échoue (anti-désynchronisation)
      expect(
        () => service.submitServerRoll(
          roomCode: room.roomCode,
          uid: 'u2',
          expectedVersion: afterRoll.version - 1,
        ),
        throwsStateError,
      );
    });

    test('Gestion des déconnexions et reconnexion à la salle', () async {
      final service = LocalLoopbackMultiplayerService(random: Random(7));
      final host = UserProfile(uid: 'u1', pseudo: 'Esther');
      final room = await service.createRoom(host);

      await service.markDisconnected(room.roomCode, 'u1');
      expect(room.players[0].connected, false);

      final reconnected = await service.reconnectToRoom(room.roomCode, 'u1');
      expect(reconnected.players[0].connected, true);
    });

    test('Sérialisation JSON complète de GameRoom', () {
      final room = GameRoom(
        roomCode: 'TR7K4P',
        hostUid: 'u1',
        status: RoomStatus.playing,
        players: [
          RoomPlayer(uid: 'u1', pseudo: 'Esther', pawn: PawnType.couronne, position: 12),
        ],
        version: 4,
      );
      final restored = GameRoom.fromJson(room.toJson());
      expect(restored.roomCode, 'TR7K4P');
      expect(restored.status, RoomStatus.playing);
      expect(restored.players.first.position, 12);
      expect(restored.version, 4);
    });
  });
}

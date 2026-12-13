import 'pawn.dart';

enum RoomStatus {
  waiting,
  playing,
  finished,
}

class RoomPlayer {
  final String uid;
  final String pseudo;
  final PawnType pawn;
  int position;
  int knowledgePoints;
  List<int> ownedTileIndices;
  Map<int, int> masteryLevels;
  bool connected;

  RoomPlayer({
    required this.uid,
    required this.pseudo,
    required this.pawn,
    this.position = 0,
    this.knowledgePoints = 30,
    List<int>? ownedTileIndices,
    Map<int, int>? masteryLevels,
    this.connected = true,
  })  : ownedTileIndices = ownedTileIndices ?? [],
        masteryLevels = masteryLevels ?? {};

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'pseudo': pseudo,
        'pawn': pawn.name,
        'position': position,
        'knowledgePoints': knowledgePoints,
        'ownedTileIndices': ownedTileIndices,
        'masteryLevels':
            masteryLevels.map((k, v) => MapEntry(k.toString(), v)),
        'connected': connected,
      };

  factory RoomPlayer.fromJson(Map<String, dynamic> json) {
    final pawnName = json['pawn'] as String? ?? 'lampe';
    final rawMastery =
        (json['masteryLevels'] as Map<String, dynamic>?) ?? {};
    return RoomPlayer(
      uid: json['uid'] as String,
      pseudo: json['pseudo'] as String? ?? 'Joueur',
      pawn: PawnType.values.firstWhere(
        (p) => p.name == pawnName,
        orElse: () => PawnType.lampe,
      ),
      position: (json['position'] as num?)?.toInt() ?? 0,
      knowledgePoints: (json['knowledgePoints'] as num?)?.toInt() ?? 30,
      ownedTileIndices: ((json['ownedTileIndices'] as List?) ?? [])
          .map((e) => (e as num).toInt())
          .toList(),
      masteryLevels: rawMastery.map(
        (k, v) => MapEntry(int.parse(k), (v as num).toInt()),
      ),
      connected: json['connected'] as bool? ?? true,
    );
  }
}

/// Représente une salle de jeu multijoueur synchronisée (Firestore / Serveur).
class GameRoom {
  static const int maxOnlineDurationMinutes = 30;

  final String roomCode;
  final String hostUid;
  RoomStatus status;
  final List<RoomPlayer> players;
  int currentTurnIndex;
  int? lastDie1;
  int? lastDie2;
  int version;
  String lastActionMessage;
  int? startedAtMs;
  int? endsAtMs;
  String? winnerUid;
  Map<String, dynamic>? engineStateJson;

  GameRoom({
    required this.roomCode,
    required this.hostUid,
    this.status = RoomStatus.waiting,
    List<RoomPlayer>? players,
    this.currentTurnIndex = 0,
    this.lastDie1,
    this.lastDie2,
    this.version = 1,
    this.lastActionMessage = 'Salle créée. En attente de joueurs...',
    this.startedAtMs,
    this.endsAtMs,
    this.winnerUid,
    this.engineStateJson,
  }) : players = players ?? [];

  RoomPlayer? get currentTurnPlayer =>
      players.isEmpty ? null : players[currentTurnIndex % players.length];

  RoomPlayer? get closestToObjectiveWinner {
    if (players.isEmpty) return null;
    final sorted = List<RoomPlayer>.from(players)
      ..sort((a, b) {
        final cmpPts = b.knowledgePoints.compareTo(a.knowledgePoints);
        if (cmpPts != 0) return cmpPts;
        return b.ownedTileIndices.length.compareTo(a.ownedTileIndices.length);
      });
    return sorted.first;
  }

  Map<String, dynamic> toJson() => {
        'roomCode': roomCode,
        'hostUid': hostUid,
        'status': status.name,
        'players': players.map((p) => p.toJson()).toList(),
        'currentTurnIndex': currentTurnIndex,
        'lastDie1': lastDie1,
        'lastDie2': lastDie2,
        'version': version,
        'lastActionMessage': lastActionMessage,
        'startedAtMs': startedAtMs,
        'endsAtMs': endsAtMs,
        'winnerUid': winnerUid,
        'engineStateJson': engineStateJson,
      };

  factory GameRoom.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status'] as String? ?? 'waiting';
    final rawEngine = json['engineStateJson'];
    return GameRoom(
      roomCode: json['roomCode'] as String,
      hostUid: json['hostUid'] as String,
      status: RoomStatus.values.firstWhere(
        (s) => s.name == statusStr,
        orElse: () => RoomStatus.waiting,
      ),
      players: ((json['players'] as List?) ?? [])
          .map((e) => RoomPlayer.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      currentTurnIndex: (json['currentTurnIndex'] as num?)?.toInt() ?? 0,
      lastDie1: (json['lastDie1'] as num?)?.toInt(),
      lastDie2: (json['lastDie2'] as num?)?.toInt(),
      version: (json['version'] as num?)?.toInt() ?? 1,
      lastActionMessage: json['lastActionMessage'] as String? ?? '',
      startedAtMs: (json['startedAtMs'] as num?)?.toInt(),
      endsAtMs: (json['endsAtMs'] as num?)?.toInt(),
      winnerUid: json['winnerUid'] as String?,
      engineStateJson: rawEngine is Map
          ? Map<String, dynamic>.from(rawEngine)
          : null,
    );
  }
}

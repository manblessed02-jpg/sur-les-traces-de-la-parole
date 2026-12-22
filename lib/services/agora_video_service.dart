import 'dart:async';
import 'dart:convert';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';

import '../theme/app_theme.dart';

class AgoraVideoService {
  static const String agoraAppId = 'f899a22d0deb47d398f5a0d3bbd4522c';
  static const String tokenWorkerUrl =
      'https://agora-token.manblessed02.workers.dev';

  RtcEngine? _engine;
  String? _channelName;
  bool _joined = false;
  bool _joining = false;

  final ValueNotifier<List<int>> remoteUids = ValueNotifier<List<int>>([]);
  final ValueNotifier<bool> isJoined = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isReconnecting = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isMicMuted = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isCameraOff = ValueNotifier<bool>(false);
  final ValueNotifier<String?> errorMessage = ValueNotifier<String?>(null);

  RtcEngine? get engine => _engine;
  String? get channelName => _channelName;

  Future<void> joinChannel(String roomCode) async {
    if (_joined || _joining) return;
    _joining = true;
    _channelName = roomCode.trim().toUpperCase();
    errorMessage.value = null;
    isReconnecting.value = false;

    try {
      final statuses = await [
        Permission.camera,
        Permission.microphone,
      ].request();

      if (statuses[Permission.camera] != PermissionStatus.granted ||
          statuses[Permission.microphone] != PermissionStatus.granted) {
        errorMessage.value =
            'Autorisation caméra/micro refusée. La partie continue sans vidéo.';
        return;
      }

      final tokenRes = await http
          .get(Uri.parse('$tokenWorkerUrl/?channel=$_channelName&uid=0'))
          .timeout(const Duration(seconds: 10));
      if (tokenRes.statusCode != 200) {
        errorMessage.value =
            'Serveur vidéo temporairement indisponible. La partie continue sans vidéo.';
        return;
      }

      final data = jsonDecode(tokenRes.body) as Map<String, dynamic>;
      final token = (data['token'] as String?) ?? '';
      if (token.isEmpty) {
        errorMessage.value = 'Jeton vidéo invalide. Réessayez plus tard.';
        return;
      }

      final engine = createAgoraRtcEngine();
      _engine = engine;
      await engine.initialize(const RtcEngineContext(
        appId: agoraAppId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ));

      engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            _joined = true;
            isJoined.value = true;
            isReconnecting.value = false;
            errorMessage.value = null;
          },
          onUserJoined: (connection, remoteUid, elapsed) {
            final current = List<int>.from(remoteUids.value);
            if (!current.contains(remoteUid)) {
              current.add(remoteUid);
              remoteUids.value = current;
            }
          },
          onUserOffline: (connection, remoteUid, reason) {
            final current = List<int>.from(remoteUids.value)
              ..remove(remoteUid);
            remoteUids.value = current;
          },
          onConnectionLost: (connection) {
            isReconnecting.value = true;
            errorMessage.value =
                'Connexion vidéo interrompue. Reconnexion en cours…';
          },
          onConnectionStateChanged: (connection, state, reason) {
            if (state == ConnectionStateType.connectionStateReconnecting) {
              isReconnecting.value = true;
              errorMessage.value =
                  'Réseau instable : reconnexion vidéo en cours…';
            } else if (state == ConnectionStateType.connectionStateConnected) {
              isReconnecting.value = false;
              errorMessage.value = null;
            } else if (state == ConnectionStateType.connectionStateFailed) {
              isReconnecting.value = false;
              errorMessage.value =
                  'Connexion vidéo perdue. La partie continue normalement.';
            }
          },
          onError: (err, msg) {
            if (err == ErrorCodeType.errInvalidToken ||
                err == ErrorCodeType.errTokenExpired) {
              isReconnecting.value = false;
              errorMessage.value =
                  'Session vidéo expirée. Appuyez sur Réessayer.';
            }
          },
        ),
      );

      // Résolution compacte (240x180 @ 15fps) pour économiser 4G et quota 10k min
      await engine.setVideoEncoderConfiguration(
        const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 240, height: 180),
          frameRate: 15,
          bitrate: standardBitrate,
        ),
      );

      await engine.enableVideo();
      await engine.startPreview();

      await engine.joinChannel(
        token: token,
        channelId: _channelName!,
        uid: 0,
        options: const ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          channelProfile: ChannelProfileType.channelProfileCommunication,
          publishCameraTrack: true,
          publishMicrophoneTrack: true,
        ),
      );
    } on TimeoutException {
      errorMessage.value =
          'Réseau trop lent pour la vidéo. La partie continue sans vidéo.';
      await _releaseEngineQuietly();
    } catch (_) {
      errorMessage.value =
          'Connexion vidéo impossible pour le moment. La partie continue sans vidéo.';
      await _releaseEngineQuietly();
    } finally {
      _joining = false;
    }
  }

  /// Réessaie proprement la connexion vidéo après une coupure réseau.
  Future<void> retryJoin() async {
    final code = _channelName;
    if (code == null || code.isEmpty) return;
    await leaveAndDispose();
    await joinChannel(code);
  }

  Future<void> _releaseEngineQuietly() async {
    try {
      await _engine?.leaveChannel();
      await _engine?.release();
    } catch (_) {}
    _engine = null;
    _joined = false;
    isJoined.value = false;
  }

  Future<void> toggleMic() async {
    final next = !isMicMuted.value;
    await _engine?.muteLocalAudioStream(next);
    isMicMuted.value = next;
  }

  Future<void> toggleCamera() async {
    final next = !isCameraOff.value;
    await _engine?.muteLocalVideoStream(next);
    isCameraOff.value = next;
  }

  Future<void> leaveAndDispose() async {
    await _releaseEngineQuietly();
    isReconnecting.value = false;
    remoteUids.value = [];
    errorMessage.value = null;
  }
}

/// Bandeau compact affichant les vignettes vidéo en direct des joueurs
/// ainsi que les alertes de coupure réseau avec bouton Réessayer.
class AgoraVideoStrip extends StatelessWidget {
  final AgoraVideoService videoService;

  const AgoraVideoStrip({super.key, required this.videoService});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: videoService.isReconnecting,
      builder: (context, reconnecting, _) {
        return ValueListenableBuilder<String?>(
          valueListenable: videoService.errorMessage,
          builder: (context, err, _) {
            if (err != null) {
              return Container(
                width: double.infinity,
                color: reconnecting
                    ? const Color(0xFFFFF4DC)
                    : AppTheme.ivoire,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  children: [
                    Icon(
                      reconnecting ? Icons.wifi_find : Icons.wifi_off_rounded,
                      size: 16,
                      color: reconnecting
                          ? const Color(0xFF9E6E10)
                          : AppTheme.bordeaux,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        err,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: reconnecting
                              ? const Color(0xFF7A5208)
                              : AppTheme.bordeaux,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!reconnecting) ...[
                      const SizedBox(width: 6),
                      TextButton(
                        onPressed: videoService.retryJoin,
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.vertProfond,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Réessayer',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }

            return ValueListenableBuilder<bool>(
              valueListenable: videoService.isJoined,
              builder: (context, joined, _) {
                if (!joined || videoService.engine == null) {
                  return const SizedBox.shrink();
                }
                return Container(
                  height: 82,
                  color: AppTheme.blancCasse,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: ValueListenableBuilder<List<int>>(
                          valueListenable: videoService.remoteUids,
                          builder: (context, remotes, _) {
                            return ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                _VideoTile(
                                  label: 'Moi',
                                  child: ValueListenableBuilder<bool>(
                                    valueListenable: videoService.isCameraOff,
                                    builder: (_, camOff, __) {
                                      if (camOff) {
                                        return const Center(
                                          child: Icon(
                                            Icons.videocam_off,
                                            color: Colors.white70,
                                            size: 22,
                                          ),
                                        );
                                      }
                                      return AgoraVideoView(
                                        controller: VideoViewController(
                                          rtcEngine: videoService.engine!,
                                          canvas: const VideoCanvas(uid: 0),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                ...remotes.map(
                                  (uid) => _VideoTile(
                                    label: 'Joueur',
                                    child: AgoraVideoView(
                                      controller: VideoViewController.remote(
                                        rtcEngine: videoService.engine!,
                                        canvas: VideoCanvas(uid: uid),
                                        connection: RtcConnection(
                                          channelId:
                                              videoService.channelName ?? '',
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ValueListenableBuilder<bool>(
                            valueListenable: videoService.isMicMuted,
                            builder: (_, muted, __) => InkWell(
                              onTap: videoService.toggleMic,
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: muted
                                    ? AppTheme.bordeaux
                                    : AppTheme.vertProfond,
                                child: Icon(
                                  muted ? Icons.mic_off : Icons.mic,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          ValueListenableBuilder<bool>(
                            valueListenable: videoService.isCameraOff,
                            builder: (_, off, __) => InkWell(
                              onTap: videoService.toggleCamera,
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: off
                                    ? AppTheme.bordeaux
                                    : AppTheme.vertProfond,
                                child: Icon(
                                  off ? Icons.videocam_off : Icons.videocam,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _VideoTile extends StatelessWidget {
  final String label;
  final Widget child;

  const _VideoTile({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.orDoux, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: Colors.black54,
              padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 4),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 9.5),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

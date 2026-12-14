library tendrilmesh_shared.video.video_room;

import 'package:web/web.dart' as web;

/// A participant in a video room, as reported by the node's roster.
class VideoPeer {
  final int userId;
  final String name;

  const VideoPeer({required this.userId, required this.name});

  /// Stable signaling address used in offer/answer/ICE routing.
  String get signalAddress => 'u$userId';

  factory VideoPeer.fromJson(Map<String, dynamic> json) => VideoPeer(
        userId: (json['user_id'] as num?)?.toInt() ?? 0,
        name: '${json['name'] ?? ''}',
      );
}

/// Room metadata returned by POST/GET /api/video/rooms/{slug}*.
class VideoRoomInfo {
  final String slug;
  final String name;
  final String channel;
  final List<VideoPeer> members;

  const VideoRoomInfo({
    required this.slug,
    required this.name,
    required this.channel,
    required this.members,
  });

  factory VideoRoomInfo.fromJson(Map<String, dynamic> json) => VideoRoomInfo(
        slug: '${json['slug'] ?? ''}',
        name: '${json['name'] ?? 'Call'}',
        channel: '${json['channel'] ?? ''}',
        members: ((json['members'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => VideoPeer.fromJson(e.cast<String, dynamic>()))
            .toList(),
      );
}

enum VideoRoomEventType {
  /// A peer joined the roster (WebRTC mesh may still be negotiating).
  peerJoined,

  /// A peer left or closed their connection.
  peerLeft,

  /// A remote MediaStream is available for a peer.
  remoteStream,

  /// The local camera/mic stream is ready.
  localStream,

  /// Non-fatal problem (camera denied, peer error, etc.).
  error,

  /// The room was closed by its creator/admin.
  closed,
}

class VideoRoomEvent {
  final VideoRoomEventType type;
  final VideoPeer? peer;
  final web.MediaStream? stream;
  final String? message;

  const VideoRoomEvent(this.type, {this.peer, this.stream, this.message});
}

/// Transport seam for video calls.
///
/// Implementations: [MeshVideoRoom] (WebRTC peer-to-peer, signaling
/// relayed through the node's Reverb channel) now; a future SFU-backed
/// implementation (LiveKit etc.) can satisfy the same interface
/// without callers changing.
abstract class VideoRoom {
  /// Local camera+mic stream once the call is up. Null until joined.
  web.MediaStream? get localStream;

  /// Events stream — roster changes, remote streams, errors.
  Stream<VideoRoomEvent> get events;

  /// Whether a call is currently joined.
  bool get inCall;

  /// Join (or create+join) a room by slug and start local media.
  Future<VideoRoomInfo> join(String roomSlug);

  /// Leave the room and release all peer connections and tracks.
  Future<void> leave();

  /// Mute/unmute the local microphone.
  void setMicEnabled(bool enabled);

  /// Enable/disable the local camera.
  void setCameraEnabled(bool enabled);
}

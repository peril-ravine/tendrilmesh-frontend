library tendrilmesh_shared.video.mesh_video_room;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:web/web.dart' show RTCIceServer;
import '../infrastructure/api_client.dart';
import '../infrastructure/logger.dart';
import '../infrastructure/websocket_client.dart';
import 'video_room.dart';
import 'call_sas.dart';

final _log = TendrilMeshLogger.scope('video');

/// WebRTC mesh video room.
///
/// Signaling is relayed by the node: joins/leaves persist the roster via
/// REST (`/api/video/rooms/{slug}/join|leave`) and broadcast presence
/// events on `video.room.{slug}`; SDP offers/answers and ICE candidates
/// are POSTed to `/signal` and rebroadcast as `video-signal` events.
/// Media flows directly peer-to-peer — the node never sees it.
///
/// Negotiation follows the standard polite/impolite pattern: the peer
/// with the lower user id offers; the higher id is "polite" and rolls
/// back on glare. Suitable for small boards (the API caps rooms at 8).
class MeshVideoRoom implements VideoRoom {
  final ApiClient _api;
  final WebSocketClient _ws;
  final int _selfUserId;

  final _events = StreamController<VideoRoomEvent>.broadcast();
  final Map<int, _MeshPeer> _peers = {};

  /// peer userId → DTLS safety code, filled once the remote SDP arrives.
  /// Shown in-call so participants can verify the channel out-of-band.
  final Map<int, String> peerSafetyCodes = {};
  StreamSubscription<Map<String, dynamic>>? _wsSub;

  VideoRoomInfo? _room;
  web.MediaStream? _local;
  bool _joined = false;
  bool _sawRemote = false;
  Timer? _pollTimer;
  Timer? _rosterTimer;
  int _lastSeq = 0;
  final Set<int> _seenSignalSeqs = {};

  MeshVideoRoom({
    required ApiClient api,
    required WebSocketClient ws,
    required int selfUserId,
    this.iceServers = const [],
  })  : _api = api,
        _ws = ws,
        _selfUserId = selfUserId;

  /// STUN/TURN servers for ICE, e.g. from site-config
  /// `video.iceServers`. Empty → host candidates only (LAN/direct).
  final List<Map<String, dynamic>> iceServers;

  @override
  web.MediaStream? get localStream => _local;

  @override
  Stream<VideoRoomEvent> get events => _events.stream;

  @override
  bool get inCall => _joined;

  VideoRoomInfo? get room => _room;

  /// Remote streams keyed by peer user id.
  Map<int, web.MediaStream> get remoteStreams => {
        for (final e in _peers.entries)
          if (e.value.stream != null) e.key: e.value.stream!,
      };

  @override
  Future<VideoRoomInfo> join(String roomSlug) async {
    if (_joined) {
      await leave();
    }

    final data = await _api.postJson('/video/rooms/$roomSlug/join');
    final roomMap =
        (data['room'] as Map?)?.cast<String, dynamic>() ?? const {};
    final room = VideoRoomInfo.fromJson(roomMap);
    _room = room;
    // Inbox cursor starts at join-time seq — older entries are stale
    // signals from previous sessions, not for this call.
    _lastSeq = (roomMap['signal_seq'] as num?)?.toInt() ?? 0;
    _seenSignalSeqs.clear();

    // Local media with graceful degradation: camera busy (NotReadable)
    // or denied shouldn't kill the join — drop to audio-only, then to
    // receive-only. Peers are created after this, so whatever tracks we
    // end up with are what gets offered.
    _local = await _acquireLocalMedia();
    _events.add(const VideoRoomEvent(VideoRoomEventType.localStream));

    _ws.subscribe(room.channel);
    _wsSub = _ws.configUpdates.listen(_onWsEvent);
    _joined = true;
    // Poll fallbacks mirror the Flutter room: a silently dead socket
    // can't starve roster or signal delivery, and seq dedupe absorbs
    // double-delivery when both transports are live.
    _pollTimer = Timer.periodic(
        const Duration(seconds: 1), (_) => _pollSignals());
    _rosterTimer = Timer.periodic(
        const Duration(seconds: 3), (_) => _refreshRoster());

    // Deterministic offerer: lower user id initiates to higher.
    for (final peer in room.members) {
      if (peer.userId == _selfUserId) continue;
      _sawRemote = true;
      _ensurePeer(peer);
      if (_selfUserId < peer.userId) {
        await _createOffer(peer.userId);
      }
    }

    return room;
  }

  @override
  Future<void> leave() async {
    if (!_joined) return;
    _joined = false;
    _sawRemote = false;
    final slug = _room?.slug;

    for (final peer in _peers.values) {
      peer.pc.close();
    }
    _peers.clear();
    peerSafetyCodes.clear();

    for (final track in _local?.getTracks().toDart ?? <web.MediaStreamTrack>[]) {
      track.stop();
    }
    _local = null;

    _pollTimer?.cancel();
    _pollTimer = null;
    _rosterTimer?.cancel();
    _rosterTimer = null;
    _seenSignalSeqs.clear();

    await _wsSub?.cancel();
    _wsSub = null;

    if (slug != null) {
      try {
        await _api.postJson('/video/rooms/$slug/leave');
      } catch (e) {
        _log.debug('MeshVideoRoom: leave failed: $e');
      }
    }
    _room = null;
    _events.add(const VideoRoomEvent(VideoRoomEventType.closed));
  }

  @override
  void setMicEnabled(bool enabled) {
    for (final track in _local?.getAudioTracks().toDart ?? <web.MediaStreamTrack>[]) {
      track.enabled = enabled;
    }
  }

  @override
  void setCameraEnabled(bool enabled) {
    for (final track in _local?.getVideoTracks().toDart ?? <web.MediaStreamTrack>[]) {
      track.enabled = enabled;
    }
  }

  /// Try camera+mic, then mic-only, then nothing. Returns null when
  /// even audio is unavailable — the call still joins receive-only.
  Future<web.MediaStream?> _acquireLocalMedia() async {
    final constraints = [
      web.MediaStreamConstraints(video: true.toJS, audio: true.toJS),
      web.MediaStreamConstraints(video: false.toJS, audio: true.toJS),
    ];
    for (var i = 0; i < constraints.length; i++) {
      try {
        return await web.window.navigator.mediaDevices
            .getUserMedia(constraints[i])
            .toDart;
      } catch (e) {
        _log.warn('MeshVideoRoom: getUserMedia attempt ${i + 1} failed: $e');
        if (i == 0) {
          _events.add(const VideoRoomEvent(VideoRoomEventType.error,
              message: 'Camera unavailable — joining audio-only.'));
        }
      }
    }
    _events.add(const VideoRoomEvent(VideoRoomEventType.error,
        message: 'No camera or microphone — joining to watch/listen.'));
    return null;
  }

  web.RTCConfiguration _rtcConfig() {
    final servers = iceServers
        .map((s) {
          final urls = s['urls'];
          final list = urls is List ? urls : [urls];
          return RTCIceServer(
            urls: list.map((u) => '$u'.toJS).toList().toJS,
            username: '${s['username'] ?? ''}',
            credential: '${s['credential'] ?? ''}',
          );
        })
        .toList();
    return web.RTCConfiguration(iceServers: servers.toJS);
  }

  // ---------- peers ----------

  _MeshPeer _ensurePeer(VideoPeer peer) {
    return _peers.putIfAbsent(peer.userId, () {
      final pc = web.RTCPeerConnection(_rtcConfig());
      final mesh = _MeshPeer(peer, pc);
      mesh.polite = _selfUserId > peer.userId;

      for (final track in _local?.getTracks().toDart ?? <web.MediaStreamTrack>[]) {
        pc.addTrack(track, _local!);
      }

      pc.onicecandidate = ((web.RTCPeerConnectionIceEvent e) {
        final candidate = e.candidate;
        if (candidate == null) return;
        // toJSON() returns a JS object that jsonEncode can't serialize —
        // the signal POST would throw and ICE would never leave the
        // browser. Send the plain fields the receiver expects instead.
        _sendSignal(peer.userId, 'ice', {
          'candidate': {
            'candidate': candidate.candidate,
            'sdpMid': candidate.sdpMid,
            'sdpMLineIndex': candidate.sdpMLineIndex,
          }
        });
      }).toJS;

      pc.ontrack = ((web.RTCTrackEvent e) {
        final streams = e.streams.toDart;
        final stream = streams.isNotEmpty ? streams.first : null;
        if (stream != null) {
          mesh.stream = stream;
          _events.add(VideoRoomEvent(VideoRoomEventType.remoteStream,
              peer: peer, stream: stream));
        }
      }).toJS;

      pc.onconnectionstatechange = ((web.Event e) {
        final state = '${pc.connectionState}';
        if (state == 'failed' || state == 'closed' || state == 'disconnected') {
          _log.warn('MeshVideoRoom: pc ${peer.userId} $state');
        }
      }).toJS;

      return mesh;
    });
  }

  Future<void> _createOffer(int peerId) async {
    final mesh = _peers[peerId];
    if (mesh == null) return;
    try {
      mesh.makingOffer = true;
      final offer = await mesh.pc.createOffer().toDart;
      if (offer == null) return;
      await mesh.pc
          .setLocalDescription(web.RTCLocalSessionDescriptionInit(
              type: offer.type, sdp: offer.sdp))
          .toDart;
      await _sendSignal(
          peerId, 'offer', {'sdp': {'type': offer.type, 'sdp': offer.sdp}});
    } catch (e) {
      _log.warn('MeshVideoRoom: offer to $peerId failed: $e');
    } finally {
      mesh.makingOffer = false;
    }
  }

  // ---------- signaling ----------

  Future<void> _sendSignal(int toUserId, String type, Map<String, dynamic> data) async {
    final slug = _room?.slug;
    if (slug == null || !_joined) return;
    try {
      await _api.postJson('/video/rooms/$slug/signal', body: {
        'type': type,
        'to': 'u$toUserId',
        'data': data,
      });
    } catch (e) {
      // Signal failures silently kill calls (e.g. unserializable ICE
      // payloads) — warn, don't debug.
      _log.warn('MeshVideoRoom: signal $type to $toUserId failed: $e');
    }
  }

  void _onWsEvent(Map<String, dynamic> event) {
    if (!_joined || _room == null) return;
    if ('${event['channel']}' != _room!.channel) return;
    final name = '${event['event'] ?? ''}';

    if (name == 'video-signal') {
      // Reverb only carries a seq hint (payloads stay on the
      // member-gated inbox) — fetching immediately is the fast path;
      // the 1s poll remains the fallback.
      unawaited(_pollSignals());
    } else if (name == 'member-joined' || name == 'member-left') {
      _refreshRoster();
    } else if (name == 'room-closed') {
      _events.add(const VideoRoomEvent(VideoRoomEventType.closed));
      unawaited(leave());
    }
  }

  Future<void> _refreshRoster() async {
    final slug = _room?.slug;
    if (slug == null) return;
    try {
      final data = await _api.getJson('/video/rooms/$slug');
      final room = VideoRoomInfo.fromJson(
          (data['room'] as Map?)?.cast<String, dynamic>() ?? const {});
      final seen = <int>{};
      for (final peer in room.members) {
        if (peer.userId == _selfUserId) continue;
        seen.add(peer.userId);
        final isNew = !_peers.containsKey(peer.userId);
        _ensurePeer(peer);
        if (isNew) {
          _events.add(VideoRoomEvent(VideoRoomEventType.peerJoined, peer: peer));
          // Lower id offers — without this a late joiner waits forever
          // for an offer that never comes (polite peers never offer).
          if (_selfUserId < peer.userId) {
            unawaited(_createOffer(peer.userId));
          }
        }
      }
      // Drop peers that left.
      for (final id in _peers.keys.toList()) {
        if (!seen.contains(id)) {
          _peers.remove(id)?.pc.close();
          peerSafetyCodes.remove(id);
          _events.add(VideoRoomEvent(VideoRoomEventType.peerLeft,
              peer: VideoPeer(userId: id, name: '')));
        }
      }
      // Last one standing: once a remote peer has been seen, an empty
      // remote roster means the call is over — leave rather than sit
      // alone in a dead room.
      if (_sawRemote && seen.isEmpty) {
        unawaited(leave());
        return;
      }
      if (seen.isNotEmpty) _sawRemote = true;
    } catch (e) {
      _log.debug('MeshVideoRoom: roster refresh failed: $e');
    }
  }

  Future<void> _recordSafetyCode(int peerId, String sdp) async {
    final code = await callSafetyCode(sdp);
    if (code != null) peerSafetyCodes[peerId] = code;
  }

  /// Inbox poll — the socket may be silently dead (isOpen stays true
  /// until TCP notices), so polling always runs; seq dedupe makes
  /// double-delivery harmless.
  Future<void> _pollSignals() async {
    final slug = _room?.slug;
    if (!_joined || slug == null) return;
    try {
      final data = await _api.getJson(
          '/video/rooms/$slug/signals?after=$_lastSeq');
      final signals = ((data['signals'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      for (final s in signals) {
        final seq = (s['seq'] as num?)?.toInt() ?? 0;
        if (seq > _lastSeq) _lastSeq = seq;
        // One malformed/poisoned signal must not abort the batch —
        // the cursor has already advanced past it.
        try {
          await _handlePayload(s);
        } catch (e) {
          _log.warn('MeshVideoRoom: signal seq=$seq handling failed: $e');
        }
      }
      final latest = (data['latest'] as num?)?.toInt() ?? 0;
      if (latest > _lastSeq) _lastSeq = latest;
    } catch (e) {
      _log.debug('MeshVideoRoom: signal poll failed: $e');
    }
  }

  Future<void> _handlePayload(Map<String, dynamic> payload) async {
    // Validate before dedupe: Reverb delivers seq-only hints for every
    // signal, and routing those through here used to burn the seq in
    // _seenSignalSeqs so the real payload was dropped as a "duplicate".
    final from = (payload['from'] as Map?)?.cast<String, dynamic>() ?? {};
    final peerId = (from['user_id'] as num?)?.toInt() ?? 0;
    if (peerId == 0 || peerId == _selfUserId) return;

    // Signals are broadcast room-wide; ignore ones addressed elsewhere.
    final to = '${payload['to'] ?? ''}';
    if (to.isNotEmpty && to != 'u$_selfUserId') return;

    final type = '${payload['type'] ?? ''}';
    if (type.isEmpty) return;

    // Dedupe across transports: the same signal arrives via the socket
    // hint and the inbox poll; seq identifies it.
    final seq = (payload['seq'] as num?)?.toInt() ?? 0;
    if (seq > 0) {
      if (!_seenSignalSeqs.add(seq)) return;
      if (_seenSignalSeqs.length > 4000) _seenSignalSeqs.clear();
    }

    final peer = VideoPeer(
        userId: peerId, name: '${from['name'] ?? ''}');
    final mesh = _ensurePeer(peer);
    final data = (payload['data'] as Map?)?.cast<String, dynamic>() ?? {};

    try {
      switch (type) {
        case 'offer':
          final sdp = (data['sdp'] as Map?)?.cast<String, dynamic>() ?? {};
          final offer = web.RTCSessionDescriptionInit(
            type: '${sdp['type'] ?? 'offer'}',
            sdp: '${sdp['sdp'] ?? ''}',
          );
          final collision = mesh.makingOffer ||
              mesh.pc.signalingState == 'have-local-offer';
          mesh.polite = _selfUserId > peerId;
          if (collision && !mesh.polite) return; // impolite peer rolls back
          if (collision && mesh.polite) {
            await mesh.pc.setLocalDescription().toDart; // rollback
          }
          await mesh.pc.setRemoteDescription(offer).toDart;
          unawaited(_recordSafetyCode(peerId, '${sdp['sdp'] ?? ''}'));
          final answer = await mesh.pc.createAnswer().toDart;
          if (answer == null) return;
          await mesh.pc
              .setLocalDescription(web.RTCLocalSessionDescriptionInit(
                  type: answer.type, sdp: answer.sdp))
              .toDart;
          await _sendSignal(
              peerId, 'answer', {'sdp': {'type': answer.type, 'sdp': answer.sdp}});
        case 'answer':
          final sdp = (data['sdp'] as Map?)?.cast<String, dynamic>() ?? {};
          await mesh.pc.setRemoteDescription(web.RTCSessionDescriptionInit(
            type: '${sdp['type'] ?? 'answer'}',
            sdp: '${sdp['sdp'] ?? ''}',
          )).toDart;
          unawaited(_recordSafetyCode(peerId, '${sdp['sdp'] ?? ''}'));
        case 'ice':
          final c = (data['candidate'] as Map?)?.cast<String, dynamic>();
          if (c == null) return;
          await mesh.pc
              .addIceCandidate(web.RTCIceCandidateInit(
                candidate: '${c['candidate'] ?? ''}',
                sdpMid: c['sdpMid'] as String?,
                sdpMLineIndex: (c['sdpMLineIndex'] as num?)?.toInt(),
              ))
              .toDart;
        case 'bye':
          mesh.pc.close();
          _peers.remove(peerId);
          peerSafetyCodes.remove(peerId);
          _events.add(VideoRoomEvent(VideoRoomEventType.peerLeft,
              peer: mesh.peer));
      }
    } catch (e) {
      _log.warn('MeshVideoRoom: signal $type from $peerId failed: $e');
    }
  }
}

class _MeshPeer {
  final VideoPeer peer;
  final web.RTCPeerConnection pc;
  web.MediaStream? stream;
  bool makingOffer = false;
  bool polite = false;

  _MeshPeer(this.peer, this.pc);
}

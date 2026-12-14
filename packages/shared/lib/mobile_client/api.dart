import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../e2ee/e2ee.dart';
import 'models.dart';

/// Minimal REST client for a TendrilMesh node — same JSON contract the WASM
/// apps use. Pure Dart so it runs on Flutter without package:web.
class TendrilMeshApi {
  TendrilMeshApi({required String baseUrl})
      : baseUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

  final String baseUrl;
  String? token;
  Map<String, dynamic>? user;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Uri _u(String path) => Uri.parse('$baseUrl$path');

  Never _fail(http.Response res) {
    String message = 'HTTP ${res.statusCode}';
    try {
      final body = jsonDecode(res.body);
      if (body is Map && body['error'] != null) message = '${body['error']}';
    } catch (_) {}
    throw TendrilMeshApiException(res.statusCode, message);
  }

  Map<String, dynamic> _decode(http.Response res) {
    if (res.statusCode >= 400) _fail(res);
    final body = jsonDecode(res.body);
    return body is Map<String, dynamic> ? body : {'data': body};
  }

  /// POST /api/auth/login → persists token + user on success.
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(_u('/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}));
    final body = _decode(res);
    token = body['token'] as String?;
    user = (body['user'] as Map?)?.cast<String, dynamic>();
    return body;
  }

  Future<void> logout() async {
    token = null;
    user = null;
  }

  /// GET /api/members — id/name/role directory for new conversations.
  Future<List<Member>> members() async {
    final res = await http.get(_u('/api/members'), headers: _headers);
    final body = _decode(res);
    return ((body['data'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => Member.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  /// GET /api/conversations?status=all
  Future<List<Conversation>> conversations() async {
    final res =
        await http.get(_u('/api/conversations?status=all'), headers: _headers);
    final body = _decode(res);
    return ((body['data'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => Conversation.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  /// GET /api/conversations/{id} → detail incl. messages + participants.
  Future<Map<String, dynamic>> conversation(int id) async {
    final res = await http.get(_u('/api/conversations/$id'), headers: _headers);
    return _decode(res);
  }

  /// POST /api/conversations — direct (1 id) or group (2+ ids).
  /// Pass [e2ee] + [keyEnvelopes] + [e2eeDeviceId] for encrypted chats;
  /// see package:tendrilmesh_shared/e2ee/e2ee.dart for the wrap protocol.
  Future<int> createConversation(List<int> participantIds,
      {String? subject,
      bool e2ee = false,
      Map<String, String>? keyEnvelopes,
      String? e2eeDeviceId}) async {
    final res = await http.post(_u('/api/conversations'),
        headers: _headers,
        body: jsonEncode({
          'type': participantIds.length > 1 ? 'group' : 'direct',
          'participant_ids': participantIds,
          'subject': participantIds.length > 1 ? (subject ?? 'Group chat') : null,
          if (e2ee) ...{
            'e2ee': true,
            'key_envelopes': keyEnvelopes,
            'e2ee_device_id': e2eeDeviceId,
          },
        }));
    final body = _decode(res);
    final conv = (body['conversation'] as Map?)?.cast<String, dynamic>();
    return (conv?['id'] as num?)?.toInt() ?? 0;
  }

  /// PUT /api/conversations/{id} — rename the conversation.
  /// Empty [subject] clears it back to the member-derived title.
  Future<void> updateConversationSubject(int conversationId, String subject) async {
    final res = await http.put(_u('/api/conversations/$conversationId'),
        headers: _headers,
        body: jsonEncode({'subject': subject}));
    _decode(res);
  }

  // ------------------------------------------------------------------
  // E2EE key directory
  // ------------------------------------------------------------------

  /// PUT /api/e2ee/key — register/rotate this device's X25519 public key.
  Future<void> registerE2eeKey(String deviceId, String publicKeyB64) async {
    final res = await http.put(_u('/api/e2ee/key'),
        headers: _headers,
        body: jsonEncode({'device_id': deviceId, 'public_key': publicKeyB64}));
    _decode(res);
  }

  /// PUT /api/conversations/{id}/key-envelopes — upload wrapped
  /// conversation keys after creation (wrap AAD binds the conv id).
  /// [keyEnvelopes] maps "{user_id}:{device_id}" => base64url blob.
  Future<void> putKeyEnvelopes(int conversationId,
      Map<String, String> keyEnvelopes,
      {String? e2eeDeviceId, int epoch = 0}) async {
    final res = await http.put(
        _u('/api/conversations/$conversationId/key-envelopes'),
        headers: _headers,
        body: jsonEncode({
          'key_envelopes': keyEnvelopes,
          if (e2eeDeviceId != null) 'e2ee_device_id': e2eeDeviceId,
          'epoch': epoch,
        }));
    _decode(res);
  }

  /// GET /api/e2ee/keys?user_ids=1,2 — public device keys for users.
  Future<List<E2eeDeviceKey>> e2eeKeys(List<int> userIds) async {
    if (userIds.isEmpty) return const [];
    final res = await http.get(
        _u('/api/e2ee/keys?user_ids=${userIds.join(',')}'),
        headers: _headers);
    final body = _decode(res);
    return ((body['keys'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => E2eeDeviceKey.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  /// POST /api/conversations/{id}/messages
  /// [messageType] defaults to text; image/video require [attachmentUrl]
  /// (an uploaded user-asset path like /wasm/user-assets/x.jpg).
  Future<ChatMessage> sendMessage(int conversationId, String body,
      {String? messageType,
      String? attachmentUrl,
      int? replyToId,
      List<String>? pollOptions}) async {
    final payload = <String, dynamic>{'body': body};
    if (messageType != null) payload['message_type'] = messageType;
    if (attachmentUrl != null) payload['attachment_url'] = attachmentUrl;
    if (replyToId != null) payload['reply_to_id'] = replyToId;
    if (pollOptions != null) payload['poll_options'] = pollOptions;
    final res = await http.post(_u('/api/conversations/$conversationId/messages'),
        headers: _headers, body: jsonEncode(payload));
    final data = _decode(res);
    final msg = (data['message'] as Map?)?.cast<String, dynamic>() ?? const {};
    return ChatMessage.fromJson(msg);
  }

  /// POST /api/conversations/{cid}/messages/{mid}/react — toggles [emoji];
  /// returns true when the reaction was added, false when removed.
  Future<bool> reactToMessage(
      int conversationId, int messageId, String emoji) async {
    final res = await http.post(
        _u('/api/conversations/$conversationId/messages/$messageId/react'),
        headers: _headers,
        body: jsonEncode({'emoji': emoji}));
    final data = _decode(res);
    return data['reacted'] == true;
  }

  /// POST /api/conversations/{cid}/messages/{mid}/vote — {option_id}
  /// to vote/change, {option_id: null} to retract.
  Future<void> votePoll(
      int conversationId, int messageId, int? optionId) async {
    final res = await http.post(
        _u('/api/conversations/$conversationId/messages/$messageId/vote'),
        headers: _headers,
        body: jsonEncode({'option_id': optionId}));
    _decode(res);
  }

  /// PUT /api/auth/profile — name/email/password/bio/preferences.
  /// preferences merge server-side; chat_name is the chat nickname.
  /// Returns the updated user record.
  Future<Map<String, dynamic>> updateProfile(
      Map<String, dynamic> body) async {
    final res = await http.put(_u('/api/auth/profile'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    user = data;
    return data;
  }

  /// POST /api/profile/avatar — multipart image; sets avatar_path.
  /// Returns the new avatar URL path (/wasm/user-assets/…).
  Future<String> uploadAvatar(
      Uint8List bytes, String filename, String mime) async {
    final req = http.MultipartRequest('POST', _u('/api/profile/avatar'));
    req.headers.addAll(_headers..remove('Content-Type'));
    req.files.add(http.MultipartFile.fromBytes('avatar', bytes,
        filename: filename, contentType: MediaType.parse(mime)));
    final res = await http.Response.fromStream(await req.send());
    final data = _decode(res);
    return '${data['avatar_url'] ?? ''}';
  }

  /// DELETE /api/profile/avatar — clears avatar_path.
  Future<void> deleteAvatar() async {
    final res = await http.delete(_u('/api/profile/avatar'),
        headers: _headers);
    _decode(res);
  }

  /// POST /api/presence/ping — bumps last_activity so other clients
  /// show us online. Call every ~45s while the app is in use.
  Future<void> presencePing() async {
    final res = await http.post(_u('/api/presence/ping'),
        headers: _headers, body: '{}');
    _decode(res);
  }

  /// POST /api/assets/user — multipart upload; returns {id, name, url}
  /// where url is a /wasm/user-assets/… path usable as attachment_url.
  Future<Map<String, dynamic>> uploadUserAsset(Uint8List bytes,
      String filename, String mime) async {
    final req = http.MultipartRequest('POST', _u('/api/assets/user'));
    req.headers.addAll(_headers);
    req.files.add(http.MultipartFile.fromBytes('file', bytes,
        filename: filename, contentType: MediaType.parse(mime)));
    final res = await http.Response.fromStream(await req.send());
    final data = _decode(res);
    return (data['asset'] as Map?)?.cast<String, dynamic>() ??
        data.cast<String, dynamic>();
  }

  /// GET /api/realtime → {ws_url, site_domain}; ws_url empty = poll only.
  Future<Map<String, dynamic>> realtimeInfo() async {
    try {
      final res = await http.get(_u('/api/realtime'));
      return _decode(res);
    } catch (_) {
      return const {};
    }
  }

  /// GET /api/site-config — public; carries site title + brand colors.
  Future<Map<String, dynamic>> siteConfig() async {
    try {
      final res = await http.get(_u('/api/site-config'));
      return _decode(res);
    } catch (_) {
      return const {};
    }
  }

  // ---------------- video rooms (/api/video) ----------------

  /// GET /api/video/rooms
  Future<List<Map<String, dynamic>>> videoRooms() async {
    final res = await http.get(_u('/api/video/rooms'), headers: _headers);
    final body = _decode(res);
    return ((body['rooms'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  /// POST /api/video/rooms {name?, ref?} — ref makes it idempotent.
  Future<Map<String, dynamic>> createVideoRoom({String? name, String? ref}) async {
    final res = await http.post(_u('/api/video/rooms'),
        headers: _headers,
        body: jsonEncode({'name': name, 'ref': ref}));
    final body = _decode(res);
    return (body['room'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// GET /api/video/rooms/{slug} → room + members (roster refresh).
  Future<Map<String, dynamic>> videoRoom(String slug) async {
    final res = await http.get(_u('/api/video/rooms/$slug'), headers: _headers);
    final body = _decode(res);
    return (body['room'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// POST /api/video/rooms/{slug}/join → room + channel + members.
  Future<Map<String, dynamic>> joinVideoRoom(String slug) async {
    final res = await http.post(_u('/api/video/rooms/$slug/join'),
        headers: _headers);
    final body = _decode(res);
    return (body['room'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// POST /api/video/rooms/{slug}/leave
  Future<void> leaveVideoRoom(String slug) async {
    final res = await http.post(_u('/api/video/rooms/$slug/leave'),
        headers: _headers);
    if (res.statusCode >= 400) _fail(res);
  }

  /// POST /api/video/rooms/{slug}/signal {type,to,data}
  Future<void> videoSignal(String slug,
      {required String type, String? to, Map<String, dynamic>? data}) async {
    final res = await http.post(_u('/api/video/rooms/$slug/signal'),
        headers: _headers,
        body: jsonEncode({'type': type, 'to': to, 'data': data}));
    if (res.statusCode >= 400) _fail(res);
  }

  /// GET /api/video/rooms/{slug}/signals?after=N — polling fallback.
  Future<Map<String, dynamic>> videoSignals(String slug, int after) async {
    final res = await http.get(_u('/api/video/rooms/$slug/signals?after=$after'),
        headers: _headers);
    return _decode(res);
  }

  /// POST /api/video/rooms/{slug}/ring — broadcast call.incoming on the
  /// social-updates channel so other clients pop an incoming-call UI.
  Future<void> ringVideoRoom(String slug, {int? conversationId}) async {
    final res = await http.post(_u('/api/video/rooms/$slug/ring'),
        headers: _headers,
        body: jsonEncode({'conversation_id': conversationId}));
    if (res.statusCode >= 400) _fail(res);
  }

  /// POST /api/video/rooms/{slug}/end — broadcast call.ended so ringing
  /// clients dismiss their incoming-call prompt.
  Future<void> endVideoRoomRing(String slug) async {
    final res = await http.post(_u('/api/video/rooms/$slug/end'),
        headers: _headers);
    if (res.statusCode >= 400) _fail(res);
  }

  /// POST /api/conversations/{id}/read
  Future<void> markRead(int conversationId) async {
    final res = await http.post(_u('/api/conversations/$conversationId/read'),
        headers: _headers);
    if (res.statusCode >= 400) _fail(res);
  }

  // ---------------- studio meetings ----------------

  /// GET /api/studio/meetings?scope=active|past|all
  Future<List<Map<String, dynamic>>> studioMeetings(
      {String scope = 'active'}) async {
    final res = await http.get(_u('/api/studio/meetings?scope=$scope'),
        headers: _headers);
    final data = _decode(res);
    return ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  /// POST /api/studio/meetings {title, slots?, scheduled_start?}
  Future<Map<String, dynamic>> studioMeetingCreate(
      Map<String, dynamic> body) async {
    final res = await http.post(_u('/api/studio/meetings'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['meeting'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// GET /api/studio/meetings/{slug}
  Future<Map<String, dynamic>> studioMeeting(String slug) async {
    final res = await http.get(_u('/api/studio/meetings/$slug'),
        headers: _headers);
    final data = _decode(res);
    return (data['meeting'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// POST /api/studio/meetings/{slug}/respond {slot, response}
  /// response: yes|no|maybe — answering the same value again clears it.
  Future<Map<String, dynamic>> meetingRespond(
      String slug, int slot, String response) async {
    final res = await http.post(_u('/api/studio/meetings/$slug/respond'),
        headers: _headers,
        body: jsonEncode({'slot': slot, 'response': response}));
    final data = _decode(res);
    return (data['meeting'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// PUT /api/studio/meetings/{slug} — {title?, status?,
  /// scheduled_start?, agenda?, minutes?, absent?}. Status:
  /// planning|scheduled|held|cancelled.
  Future<Map<String, dynamic>> studioMeetingUpdate(
      String slug, Map<String, dynamic> body) async {
    final res = await http.put(_u('/api/studio/meetings/$slug'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['meeting'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  // ---------------- studio tasks ----------------

  /// GET /api/studio/tasks?scope=all|today|upcoming|done
  Future<List<Map<String, dynamic>>> studioTasks(
      {String scope = 'all'}) async {
    final res = await http.get(_u('/api/studio/tasks?scope=$scope'),
        headers: _headers);
    final data = _decode(res);
    return ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  /// POST /api/studio/tasks {text, due?, list?}
  Future<Map<String, dynamic>> studioTaskCreate(
      Map<String, dynamic> body) async {
    final res = await http.post(_u('/api/studio/tasks'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['task'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// PUT /api/studio/tasks/{slug} {text?, done?, due?, list?}
  Future<Map<String, dynamic>> studioTaskUpdate(
      String slug, Map<String, dynamic> body) async {
    final res = await http.put(_u('/api/studio/tasks/$slug'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['task'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// DELETE /api/studio/tasks/{slug}
  Future<void> studioTaskDelete(String slug) async {
    final res = await http.delete(_u('/api/studio/tasks/$slug'),
        headers: _headers);
    if (res.statusCode >= 400) _fail(res);
  }

  // ---------------- studio notes ----------------

  /// GET /api/studio/notes
  Future<List<Map<String, dynamic>>> studioNotes() async {
    final res = await http.get(_u('/api/studio/notes'), headers: _headers);
    final data = _decode(res);
    return ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  /// GET /api/studio/notes/{slug}
  Future<Map<String, dynamic>> studioNote(String slug) async {
    final res = await http.get(_u('/api/studio/notes/$slug'),
        headers: _headers);
    final data = _decode(res);
    return (data['note'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// POST /api/studio/notes {title?, body?, pinned?} — body must be
  /// non-empty (the API rejects blank notes).
  Future<Map<String, dynamic>> studioNoteCreate(
      Map<String, dynamic> body) async {
    final res = await http.post(_u('/api/studio/notes'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['note'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// PUT /api/studio/notes/{slug} {title?, body?, pinned?}
  Future<Map<String, dynamic>> studioNoteUpdate(
      String slug, Map<String, dynamic> body) async {
    final res = await http.put(_u('/api/studio/notes/$slug'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['note'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// DELETE /api/studio/notes/{slug}
  Future<void> studioNoteDelete(String slug) async {
    final res = await http.delete(_u('/api/studio/notes/$slug'),
        headers: _headers);
    if (res.statusCode >= 400) _fail(res);
  }

  // ---------------- studio ledger ----------------

  /// GET /api/studio/ledger/summary — totals + by_category + inventory.
  Future<Map<String, dynamic>> studioLedgerSummary() async {
    final res = await http.get(_u('/api/studio/ledger/summary'),
        headers: _headers);
    final data = _decode(res);
    return data;
  }

  /// GET /api/studio/ledger/entries?kind=&from=&to=
  Future<List<Map<String, dynamic>>> studioLedgerEntries({
    String kind = '',
    String from = '',
    String to = '',
  }) async {
    final params = <String>[
      if (kind.isNotEmpty) 'kind=$kind',
      if (from.isNotEmpty) 'from=$from',
      if (to.isNotEmpty) 'to=$to',
    ];
    final q = params.isEmpty ? '' : '?${params.join('&')}';
    final res = await http.get(_u('/api/studio/ledger/entries$q'),
        headers: _headers);
    final data = _decode(res);
    return ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  /// POST /api/studio/ledger/entries — record a ledger entry.
  /// kind: income|expense|contribution|inventory_in|inventory_out|inventory_adjust
  Future<Map<String, dynamic>> studioLedgerEntryCreate(
      Map<String, dynamic> body) async {
    final res = await http.post(_u('/api/studio/ledger/entries'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['entry'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// PUT /api/studio/ledger/entries/{slug} — edit own entry (or admin).
  Future<Map<String, dynamic>> studioLedgerEntryUpdate(
      String slug, Map<String, dynamic> body) async {
    final res = await http.put(_u('/api/studio/ledger/entries/$slug'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['entry'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// DELETE /api/studio/ledger/entries/{slug} — creator or admin.
  Future<void> studioLedgerEntryDelete(String slug) async {
    final res = await http.delete(_u('/api/studio/ledger/entries/$slug'),
        headers: _headers);
    _decode(res);
  }

  // ---------------- studio shipments ----------------

  /// POST /api/studio/shipments {title, orders?: [label…],
  /// consumables?: [{item, qty, unit}], include_subscribers?: bool}
  Future<Map<String, dynamic>> studioShipmentCreate(
      Map<String, dynamic> body) async {
    final res = await http.post(_u('/api/studio/shipments'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['shipment'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// GET /api/studio/shipments?status=open|done|all
  Future<List<Map<String, dynamic>>> studioShipments(
      {String scope = 'open'}) async {
    final res = await http.get(_u('/api/studio/shipments?status=$scope'),
        headers: _headers);
    final data = _decode(res);
    return ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  /// GET /api/studio/shipments/{slug}
  Future<Map<String, dynamic>> studioShipment(String slug) async {
    final res = await http.get(_u('/api/studio/shipments/$slug'),
        headers: _headers);
    final data = _decode(res);
    return (data['shipment'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// POST /api/studio/shipments/{slug}/orders/{oid}/transition {to}
  /// to: pending | packed | shipped
  Future<Map<String, dynamic>> studioShipmentTransition(
      String slug, String orderId, String to) async {
    final res = await http.post(
        _u('/api/studio/shipments/$slug/orders/$orderId/transition'),
        headers: _headers,
        body: jsonEncode({'to': to}));
    final data = _decode(res);
    return (data['shipment'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  // ---------------- studio events + projects ----------------

  /// GET /api/studio/events?scope=upcoming|past|all
  Future<List<Map<String, dynamic>>> studioEvents(
      {String scope = 'upcoming'}) async {
    final res = await http.get(_u('/api/studio/events?scope=$scope'),
        headers: _headers);
    final data = _decode(res);
    return ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  /// GET /api/studio/projects?scope=active|all
  Future<List<Map<String, dynamic>>> studioProjects(
      {String scope = 'active'}) async {
    final res = await http.get(_u('/api/studio/projects?scope=$scope'),
        headers: _headers);
    final data = _decode(res);
    return ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  /// POST /api/studio/events {title, event_date, start_time?, …}
  Future<Map<String, dynamic>> studioEventCreate(
      Map<String, dynamic> body) async {
    final res = await http.post(_u('/api/studio/events'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['event'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// PUT /api/studio/events/{slug} — any member may edit.
  Future<Map<String, dynamic>> studioEventUpdate(
      String slug, Map<String, dynamic> body) async {
    final res = await http.put(_u('/api/studio/events/$slug'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['event'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// DELETE /api/studio/events/{slug} — creator or admin.
  Future<void> studioEventDelete(String slug) async {
    final res = await http.delete(_u('/api/studio/events/$slug'),
        headers: _headers);
    _decode(res);
  }

  /// POST /api/studio/projects {title, body?, stage?, series?, due_date?, links?}
  Future<Map<String, dynamic>> studioProjectCreate(
      Map<String, dynamic> body) async {
    final res = await http.post(_u('/api/studio/projects'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['project'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// PUT /api/studio/projects/{slug} — owner or admin.
  Future<Map<String, dynamic>> studioProjectUpdate(
      String slug, Map<String, dynamic> body) async {
    final res = await http.put(_u('/api/studio/projects/$slug'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['project'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// DELETE /api/studio/projects/{slug} — owner or admin.
  Future<void> studioProjectDelete(String slug) async {
    final res = await http.delete(_u('/api/studio/projects/$slug'),
        headers: _headers);
    _decode(res);
  }

  // ---------------- studio subscribers ----------------

  /// GET /api/studio/subscribers?status=active|lapsed
  Future<List<Map<String, dynamic>>> studioSubscribers(
      {String status = ''}) async {
    final q = status.isEmpty ? '' : '?status=$status';
    final res = await http.get(_u('/api/studio/subscribers$q'),
        headers: _headers);
    final data = _decode(res);
    return ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  /// POST /api/studio/subscribers {name, email?, addr1?, …}
  Future<Map<String, dynamic>> studioSubscriberCreate(
      Map<String, dynamic> body) async {
    final res = await http.post(_u('/api/studio/subscribers'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['subscriber'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// PUT /api/studio/subscribers/{slug} — any member may edit.
  Future<Map<String, dynamic>> studioSubscriberUpdate(
      String slug, Map<String, dynamic> body) async {
    final res = await http.put(_u('/api/studio/subscribers/$slug'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['subscriber'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// DELETE /api/studio/subscribers/{slug} — creator or admin.
  Future<void> studioSubscriberDelete(String slug) async {
    final res = await http.delete(_u('/api/studio/subscribers/$slug'),
        headers: _headers);
    _decode(res);
  }

  // ---------------- pencraft docs (articles/writing) ----------------

  /// GET /api/pencraft/docs?status=&kind=&q=
  Future<List<Map<String, dynamic>>> pencraftDocs({
    String status = '',
    String kind = '',
    String q = '',
  }) async {
    final params = <String>[
      if (status.isNotEmpty) 'status=$status',
      if (kind.isNotEmpty) 'kind=$kind',
      if (q.isNotEmpty) 'q=${Uri.encodeQueryComponent(q)}',
    ];
    final qs = params.isEmpty ? '' : '?${params.join('&')}';
    final res = await http.get(_u('/api/pencraft/docs$qs'),
        headers: _headers);
    final data = _decode(res);
    return ((data['docs'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  /// GET /api/pencraft/docs/{slug}
  Future<Map<String, dynamic>> pencraftDoc(String slug) async {
    final res = await http.get(_u('/api/pencraft/docs/$slug'),
        headers: _headers);
    final data = _decode(res);
    return (data['doc'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// POST /api/pencraft/docs {title, kind?, body?, assigned_to?}
  Future<Map<String, dynamic>> pencraftDocCreate(
      Map<String, dynamic> body) async {
    final res = await http.post(_u('/api/pencraft/docs'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['doc'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// PUT /api/pencraft/docs/{slug} — edit fields (not status).
  Future<Map<String, dynamic>> pencraftDocUpdate(
      String slug, Map<String, dynamic> body) async {
    final res = await http.put(_u('/api/pencraft/docs/$slug'),
        headers: _headers, body: jsonEncode(body));
    final data = _decode(res);
    return (data['doc'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// DELETE /api/pencraft/docs/{slug} — author while draft, admin any.
  Future<void> pencraftDocDelete(String slug) async {
    final res = await http.delete(_u('/api/pencraft/docs/$slug'),
        headers: _headers);
    _decode(res);
  }

  /// POST /api/pencraft/docs/{slug}/{action}
  /// action: submit | approve | publish | request-changes
  /// (request-changes takes {note}).
  Future<Map<String, dynamic>> pencraftDocTransition(
      String slug, String action,
      [Map<String, dynamic>? body]) async {
    final res = await http.post(
        _u('/api/pencraft/docs/$slug/$action'),
        headers: _headers,
        body: jsonEncode(body ?? const {}));
    final data = _decode(res);
    return (data['doc'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  // ---------------- studio calendar ----------------

  /// GET /api/studio/calendar — merged agenda: task dues, scheduled
  /// meetings, and subscribed iCal feed events.
  /// Each item: {kind: task|meeting|feed, slug, title, start, all_day}.
  Future<List<Map<String, dynamic>>> studioCalendar() async {
    final res = await http.get(_u('/api/studio/calendar'),
        headers: _headers);
    final data = _decode(res);
    return ((data['events'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }
}

class TendrilMeshApiException implements Exception {
  final int statusCode;
  final String message;
  const TendrilMeshApiException(this.statusCode, this.message);

  @override
  String toString() => 'TendrilMeshApiException($statusCode): $message';
}

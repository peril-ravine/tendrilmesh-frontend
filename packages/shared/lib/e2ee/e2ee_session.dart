/// Stateful E2EE session: identity lifecycle, key registration,
/// conversation-key cache, and the create/open conversation flows.
///
/// Platform storage is injected so the same code runs on Flutter
/// (flutter_secure_storage) and web (localStorage/IndexedDB):
///
library tendrilmesh_shared.e2ee.e2ee_session;

import 'dart:convert';
import 'dart:typed_data';

import '../mobile_client/api.dart';
import 'e2ee.dart';

/// Minimal transport the session needs — kept abstract so both the
/// Flutter [TendrilMeshApi] client and the web-only ApiClient can drive it
/// (ApiClient can't be imported here: it uses dart:js_interop).
abstract class E2eeApi {
  /// PUT /api/e2ee/key
  Future<void> registerE2eeKey(String deviceId, String publicKeyB64);

  /// GET /api/e2ee/keys?user_ids=…
  Future<List<E2eeDeviceKey>> e2eeKeys(List<int> userIds);

  /// POST /api/conversations with e2ee:true (no envelopes — they are
  /// uploaded separately once the conv id exists).
  Future<int> createE2eeConversation(List<int> participantIds,
      {String? subject, required String deviceId});

  /// PUT /api/conversations/{id}/key-envelopes — [epoch] selects which
  /// key generation the wraps protect (0 = initial key).
  Future<void> putKeyEnvelopes(int conversationId,
      Map<String, String> keyEnvelopes, String deviceId,
      {int epoch = 0});

  /// GET /api/conversations/{id} — used to pull fresh key envelopes
  /// when a message arrives under an epoch this device hasn't seen.
  Future<Map<String, dynamic>> conversationDetail(int conversationId);
}

/// [E2eeApi] over the pure-Dart [TendrilMeshApi] (Flutter toolbox).
class TendrilMeshApiE2ee implements E2eeApi {
  TendrilMeshApiE2ee(this.api);
  final TendrilMeshApi api;

  @override
  Future<void> registerE2eeKey(String deviceId, String publicKeyB64) =>
      api.registerE2eeKey(deviceId, publicKeyB64);

  @override
  Future<List<E2eeDeviceKey>> e2eeKeys(List<int> userIds) =>
      api.e2eeKeys(userIds);

  @override
  Future<int> createE2eeConversation(List<int> participantIds,
          {String? subject, required String deviceId}) =>
      api.createConversation(participantIds,
          subject: subject, e2ee: true, e2eeDeviceId: deviceId);

  @override
  Future<void> putKeyEnvelopes(int conversationId,
          Map<String, String> keyEnvelopes, String deviceId,
          {int epoch = 0}) =>
      api.putKeyEnvelopes(conversationId, keyEnvelopes,
          e2eeDeviceId: deviceId, epoch: epoch);

  @override
  Future<Map<String, dynamic>> conversationDetail(int conversationId) =>
      api.conversation(conversationId);
}

/// Thrown when an E2EE operation can't complete (missing peer keys,
/// undecryptable envelope, …). Message is user-presentable.
class E2eeException implements Exception {
  E2eeException(this.message);
  final String message;
  @override
  String toString() => 'E2eeException: $message';
}

/// One key envelope row as returned inside conversation detail
/// (`key_envelopes`), addressed to the requesting user.
class KeyEnvelope {
  const KeyEnvelope({
    required this.deviceId,
    required this.wrappedByUserId,
    required this.wrappedByDeviceId,
    required this.wrappedKey,
    this.epoch = 0,
  });

  final String deviceId;
  final int wrappedByUserId;
  final String? wrappedByDeviceId;
  final String wrappedKey;

  /// Key generation this envelope protects (0 = initial key).
  final int epoch;

  factory KeyEnvelope.fromJson(Map<String, dynamic> json) => KeyEnvelope(
        deviceId: '${json['device_id'] ?? ''}',
        wrappedByUserId: (json['wrapped_by_user_id'] as num?)?.toInt() ?? 0,
        wrappedByDeviceId: json['wrapped_by_device_id'] as String?,
        wrappedKey: '${json['wrapped_key'] ?? ''}',
        epoch: (json['epoch'] as num?)?.toInt() ?? 0,
      );
}

/// Manages this device's E2EE identity and per-conversation keys.
///
/// Storage contract: a single JSON blob {"device_id","seed"} persisted
/// via [loadState]/[saveState] (secure storage on mobile, web storage
/// on desktop). The seed is the only secret — it never leaves the
/// device and is never sent to the node.
class E2eeSession {
  E2eeSession({
    required Future<String?> Function() loadState,
    required Future<void> Function(String state) saveState,
    String? deviceId,
  })  : _loadState = loadState,
        _saveState = saveState,
        _deviceIdOverride = deviceId;

  final Future<String?> Function() _loadState;
  final Future<void> Function(String state) _saveState;
  final String? _deviceIdOverride;

  E2eeIdentity? _identity;
  bool _registered = false;
  E2eeApi? _api;

  /// convId → epoch → conversation key. Epoch 0 is the initial key;
  /// the sender rotates every [_rotateEvery] messages so a compromised
  /// device exposes at most that many messages per conversation.
  final Map<int, Map<int, ConversationKey>> _convKeys = {};
  final Map<int, int> _convEpoch = {}; // convId → current send epoch
  final Map<int, Set<int>> _convMembers = {}; // convId → member user ids
  final Map<int, int> _convCreator = {}; // convId → creator user id
  final Map<int, int> _sentCount = {};

  /// Messages per epoch before the conversation key rotates.
  static const int rotateEvery = 64;
  /// Epochs kept for decrypting late-arriving messages.
  static const int keepEpochs = 3;

  E2eeIdentity? get identity => _identity;
  String? get deviceId => _identity?.deviceId ?? _deviceIdOverride;

  int _userId = 0;

  /// Bind the logged-in user id (from api.user['id']). Call once after
  /// login / token restore, before any E2EE operation.
  void bind(int userId) => _userId = userId;

  /// Load or create the device identity and register its public key
  /// on the node. Idempotent — safe to call on every app start.
  Future<E2eeIdentity> ensureReady(E2eeApi api) async {
    if (_identity != null) return _identity!;

    String? deviceId = _deviceIdOverride;
    String? seedB64;
    final raw = await _loadState();
    if (raw != null && raw.isNotEmpty) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        deviceId ??= j['device_id'] as String?;
        seedB64 = j['seed'] as String?;
      } catch (_) {/* corrupt state → regenerate */}
    }
    deviceId ??= 'dev-${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}';

    _identity = seedB64 != null && seedB64.isNotEmpty
        ? await E2eeIdentity.fromSeed(deviceId, seedB64)
        : await E2eeIdentity.generate(deviceId);
    _api = api;

    if (seedB64 == null || seedB64.isEmpty) {
      await _saveState(jsonEncode({
        'device_id': deviceId,
        'seed': _b64urlEncode(_identity!.privateSeed),
      }));
    }

    if (!_registered) {
      await api.registerE2eeKey(deviceId, _identity!.publicKeyB64);
      _registered = true;
    }
    return _identity!;
  }

  /// Forget the identity (logout / account switch). Keeps cached
  /// conversation keys — they're per-device secrets too, but clearing
  /// them on logout is safer.
  Future<void> reset() async {
    _identity = null;
    _registered = false;
    _convKeys.clear();
    _convEpoch.clear();
    _convMembers.clear();
    _convCreator.clear();
    _sentCount.clear();
  }

  /// Fetch this user's registered device keys (for envelope lookup).
  Future<List<E2eeDeviceKey>> myDeviceKeys(E2eeApi api) =>
      api.e2eeKeys([_userId]);

  /// Create an E2EE conversation. Two-phase because the wrap AAD binds
  /// the conversation id, which only exists after creation:
  ///   1. POST /api/conversations {e2ee:true} → conv id.
  ///   2. Wrap the conversation key for every device of every member
  ///      (incl. self) with convId in the AAD, then
  ///      PUT /api/conversations/{id}/key-envelopes.
  ///
  /// The conversation key is cached locally so the creator can encrypt
  /// immediately. Other members unwrap it lazily via
  /// [keyForConversation] when they open the thread.
  ///
  /// Throws [E2eeException] when a participant has no registered key.
  Future<int> createE2eeConversation(
    E2eeApi api,
    List<int> participantIds, {
    String? subject,
  }) async {
    final identity = await ensureReady(api);

    // Pre-flight: every member must have at least one registered key.
    final memberIds = {...participantIds, _userId}.toList();
    final keys = await api.e2eeKeys(memberIds);
    final covered = keys.map((k) => k.userId).toSet();
    for (final uid in memberIds) {
      if (!covered.contains(uid)) {
        throw E2eeException(
            'A participant has no encryption keys on this device set up yet.');
      }
    }

    final convId = await api.createE2eeConversation(participantIds,
        subject: subject, deviceId: identity.deviceId);
    if (convId == 0) {
      throw E2eeException('Conversation creation failed.');
    }

    final convKey = await ConversationKey.generate();
    final envelopes = <String, String>{};
    for (final k in keys) {
      envelopes['${k.userId}:${k.deviceId}'] = await wrapConversationKey(
        wrapper: identity,
        convKey: convKey,
        convId: convId,
        target: k,
      );
    }
    await api.putKeyEnvelopes(convId, envelopes, identity.deviceId);
    _convKeys[convId] = {0: convKey};
    _convEpoch[convId] = 0;
    _convMembers[convId] = memberIds.toSet();
    _convCreator[convId] = _userId;
    _sentCount[convId] = 0;
    return convId;
  }

  /// Resolve (and cache) the conversation key for an opened
  /// conversation detail map (the JSON from GET /api/conversations/{id}
  /// or the `conversation` object returned by create).
  ///
  /// Returns null for non-e2ee conversations.
  Future<ConversationKey?> keyForConversation(
      E2eeApi api, Map<String, dynamic> detail) async {
    final conv = (detail['conversation'] as Map?)?.cast<String, dynamic>() ??
        detail;
    final convId = (conv['id'] as num?)?.toInt() ?? 0;
    if (convId == 0) return null;
    if (conv['e2ee'] != true) {
      _dropConversation(convId);
      return null;
    }
    // Capture member ids for key rotation.
    final participants = (conv['participants'] as List?) ?? const [];
    _convMembers[convId] = participants
        .map((p) => (p is Map ? (p['user_id'] as num?)?.toInt() : null))
        .whereType<int>()
        .toSet();
    final creator = (conv['created_by'] as num?)?.toInt();
    if (creator != null) _convCreator[convId] = creator;

    final identity = await ensureReady(api);
    final envelopes = ((conv['key_envelopes'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => KeyEnvelope.fromJson(e.cast<String, dynamic>()))
        .where((e) => e.deviceId == identity.deviceId)
        .toList();
    if (envelopes.isEmpty) {
      throw E2eeException(
          'No key envelope for this device — the conversation may have '
          'been created before this device registered.');
    }
    await _unwrapMyEnvelopes(api, convId, identity, envelopes);
    return _keyAt(convId, _convEpoch[convId] ?? 0);
  }

  /// Unwrap every envelope addressed to this device, caching each under
  /// its epoch. Safe to call repeatedly — already-cached epochs are
  /// skipped (unwrap is deterministic anyway, but skipping saves ECDH).
  Future<void> _unwrapMyEnvelopes(E2eeApi api, int convId,
      E2eeIdentity identity, List<KeyEnvelope> envelopes) async {
    final cached = _convKeys.putIfAbsent(convId, () => {});
    final todo = envelopes.where((e) => !cached.containsKey(e.epoch));
    if (todo.isEmpty) return;

    // Resolve wrapper public keys for all envelopes at once.
    final wrapperIds = todo.map((e) => e.wrappedByUserId).toSet().toList();
    final wrapperKeys = await api.e2eeKeys(wrapperIds);
    var unwrapped = 0;
    for (final e in todo) {
      // One bad envelope (missing wrapper key, rotated device, corrupt
      // blob) must not sink the whole batch — other epochs may still
      // decrypt fine.
      try {
        E2eeDeviceKey? wrapperKey;
        for (final k in wrapperKeys) {
          if (k.userId == e.wrappedByUserId &&
              k.deviceId == (e.wrappedByDeviceId ?? '')) {
            wrapperKey = k;
            break;
          }
        }
        if (wrapperKey == null) continue;
        final key = await unwrapEnvelope(
          recipient: identity,
          recipientUserId: _userId,
          targetDeviceId: identity.deviceId,
          wrappedKeyB64: e.wrappedKey,
          convId: convId,
          wrapperUserId: e.wrappedByUserId,
          wrapperDeviceId: e.wrappedByDeviceId ?? '',
          wrapperPublicKeyB64: wrapperKey.publicKeyWire,
          epoch: e.epoch,
        );
        cached[e.epoch] = key;
        unwrapped++;
        if (e.epoch > (_convEpoch[convId] ?? 0)) {
          _convEpoch[convId] = e.epoch;
        }
      } catch (_) {/* undecryptable envelope — skip this epoch */}
    }
    if (unwrapped == 0) {
      throw E2eeException(
          'Cannot unwrap any key envelope — the wrapping device\'s key '
          'may be unavailable.');
    }
  }

  void _dropConversation(int convId) {
    _convKeys.remove(convId);
    _convEpoch.remove(convId);
    _convMembers.remove(convId);
    _convCreator.remove(convId);
    _sentCount.remove(convId);
  }

  ConversationKey? _keyAt(int convId, int epoch) =>
      _convKeys[convId]?[epoch];

  /// Encrypt a message payload for sending. The conversation key is
  /// resolved via [keyForConversation] (or freshly generated for a new
  /// conversation — see [rememberKey]). Every [rotateEvery] messages a
  /// fresh key is generated and wrapped for all members (forward
  /// secrecy: old epochs are pruned after [keepEpochs] generations).
  Future<String> encryptBody({
    required int convId,
    required int senderId,
    required Map<String, dynamic> payload,
  }) async {
    await _maybeRotate(convId);
    final epoch = _convEpoch[convId] ?? 0;
    final key = _keyAt(convId, epoch);
    if (key == null) {
      throw E2eeException('No conversation key loaded for #$convId.');
    }
    _sentCount[convId] = (_sentCount[convId] ?? 0) + 1;
    return encryptMessageBody(
        convKey: key,
        convId: convId,
        senderId: senderId,
        payload: payload,
        epoch: epoch);
  }

  /// Generate the next epoch's conversation key and wrap it for every
  /// member device. Only the conversation creator may rotate: the node
  /// restricts envelope writes for *other* users to the creator, so a
  /// member-initiated rotation would 403 — and restricting it also
  /// prevents a malicious member injecting bad wraps for others.
  /// Skipped silently when member ids are unknown or this device isn't
  /// the creator (epoch ratcheting is best-effort).
  Future<void> _maybeRotate(int convId) async {
    final api = _api;
    final identity = _identity;
    if (api == null || identity == null) return;
    if (_convCreator[convId] != _userId) return;
    final count = (_sentCount[convId] ?? 0) + 1;
    if (count % rotateEvery != 0) return;

    final members = _convMembers[convId];
    if (members == null || members.isEmpty) return;

    final epoch = (_convEpoch[convId] ?? 0) + 1;
    final convKey = await ConversationKey.generate();
    final keys = await api.e2eeKeys(members.toList());
    if (keys.isEmpty) return; // nobody to wrap for — keep old epoch

    final envelopes = <String, String>{};
    for (final k in keys) {
      envelopes['${k.userId}:${k.deviceId}'] = await wrapConversationKey(
        wrapper: identity,
        convKey: convKey,
        convId: convId,
        target: k,
        epoch: epoch,
      );
    }
    await api.putKeyEnvelopes(convId, envelopes, identity.deviceId,
        epoch: epoch);

    final epochs = _convKeys.putIfAbsent(convId, () => {});
    epochs[epoch] = convKey;
    // Prune epochs too old to receive late messages for.
    for (final e in epochs.keys.toList()) {
      if (e < epoch - keepEpochs + 1) epochs.remove(e);
    }
    _convEpoch[convId] = epoch;
  }

  /// Decrypt a message body, trying cached epochs newest-first. When
  /// every cached epoch fails, refreshes envelopes from the node once
  /// (the sender may have rotated while we were offline) and retries.
  /// Plaintext bodies come back as {'v': 0, 'text': ...}.
  Future<Map<String, dynamic>> decryptBody({
    required int convId,
    required int senderId,
    required String body,
  }) async {
    if (!isE2eeBody(body)) {
      return {'v': 0, 'text': body};
    }
    var epochs = (_convKeys[convId]?.keys.toList() ?? const <int>[])
      ..sort((a, b) => b.compareTo(a));
    for (var attempt = 0; attempt < 2; attempt++) {
      for (final epoch in epochs) {
        final key = _keyAt(convId, epoch);
        if (key == null) continue;
        try {
          return await decryptMessageBody(
              convKey: key,
              convId: convId,
              senderId: senderId,
              body: body,
              epoch: epoch);
        } catch (_) {/* wrong epoch — try next */}
      }
      if (attempt == 0) {
        await _refreshEnvelopes(convId);
        epochs = (_convKeys[convId]?.keys.toList() ?? const <int>[])
          ..sort((a, b) => b.compareTo(a));
      }
    }
    throw E2eeException(
        'Message could not be decrypted — an epoch key is missing.');
  }

  /// Pull the latest envelopes for this device from the node and
  /// unwrap any epochs we don't have yet.
  Future<void> _refreshEnvelopes(int convId) async {
    final api = _api;
    final identity = _identity;
    if (api == null || identity == null) return;
    try {
      final detail = await api.conversationDetail(convId);
      final conv = (detail['conversation'] as Map?)
              ?.cast<String, dynamic>() ??
          detail;
      final envelopes = ((conv['key_envelopes'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => KeyEnvelope.fromJson(e.cast<String, dynamic>()))
          .where((e) => e.deviceId == identity.deviceId)
          .toList();
      if (envelopes.isNotEmpty) {
        await _unwrapMyEnvelopes(api, convId, identity, envelopes);
      }
    } catch (_) {/* offline / not a participant — give up quietly */}
  }

  /// Cache a freshly generated conversation key at epoch 0 (used
  /// right after creating an E2EE conversation).
  void rememberKey(int convId, ConversationKey key) {
    _convKeys[convId] = {0: key};
    _convEpoch[convId] = 0;
    _convCreator[convId] ??= _userId;
  }

  /// The key new messages would be encrypted under.
  ConversationKey? cachedKey(int convId) =>
      _keyAt(convId, _convEpoch[convId] ?? 0);

  /// Encrypt attachment bytes for upload under the current epoch;
  /// returns 'e2ee:' blob to store as the attachment content (uploaded
  /// as application/octet-stream).
  Future<String> encryptAttachmentBytes(
      int convId, List<int> bytes) async {
    await _maybeRotate(convId);
    final epoch = _convEpoch[convId] ?? 0;
    final key = _keyAt(convId, epoch);
    if (key == null) {
      throw E2eeException('No conversation key loaded for #$convId.');
    }
    return encryptAttachment(
        convKey: key, convId: convId, bytes: bytes, epoch: epoch);
  }

  Future<Uint8List> decryptAttachmentBytes(
      int convId, String blob) async {
    final epochs = (_convKeys[convId]?.keys.toList() ?? const <int>[])
      ..sort((a, b) => b.compareTo(a));
    for (final epoch in epochs) {
      final key = _keyAt(convId, epoch);
      if (key == null) continue;
      try {
        return await decryptAttachment(
            convKey: key, convId: convId, blob: blob, epoch: epoch);
      } catch (_) {/* wrong epoch — try next */}
    }
    throw E2eeException(
        'Attachment could not be decrypted — an epoch key is missing.');
  }

  static String _b64urlEncode(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');
}

/// End-to-end encryption primitives for TendrilMesh chat.
///
/// Pure-Dart implementation on package:cryptography so it runs
/// identically on Flutter (mobile/desktop) and Flutter web (WASM).
///
/// Key hierarchy:
///   - Each device holds an X25519 identity keypair (private key never
///     leaves the device; public key is registered on the node).
///   - Each E2EE conversation has a random 256-bit AES-GCM key. The
///     creator wraps it once per participant *device*:
///       wrapKey = HKDF-SHA256(ECDH(myPriv, theirPub),
///                             info = "trellis-e2ee-wrap:v1:{conv}:{tuid}:{tdid}")
///       blob    = AES-256-GCM(wrapKey, convKey, aad = same context)
///     The node stores only these opaque blobs.
///   - Messages are AES-256-GCM under the conversation key with
///     aad = "trellis-e2ee-msg:v1:{convId}:{senderId}" so ciphertext
///     can't be replayed across conversations or senders.
library tendrilmesh_shared.e2ee.e2ee;

import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'e2ee_schemes.dart';

export 'e2ee_schemes.dart';

/// Prefix marking an encrypted message/poll-label body on the wire.
const kE2eePrefix = 'e2ee:';

bool isE2eeBody(String? body) => body != null && body.startsWith(kE2eePrefix);

String _b64u(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

Uint8List _unb64u(String s) => base64Url.decode(base64Url.normalize(s));

final _x25519 = X25519();
final _aes = AesGcm.with256bits();
final _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
const _nonceLen = 12; // AES-GCM standard nonce
const _macLen = 16;

/// A device's X25519 identity. [privateSeed] is the 32-byte private
/// key — persist it in platform secure storage, never send it.
class E2eeIdentity {
  E2eeIdentity({
    required this.deviceId,
    required this.privateSeed,
    required this.publicKey,
  });

  final String deviceId;
  final Uint8List privateSeed;
  final Uint8List publicKey;

  String get publicKeyB64 => _b64u(publicKey);

  /// Generate a fresh identity for [deviceId].
  static Future<E2eeIdentity> generate(String deviceId) async {
    final kp = await _x25519.newKeyPair();
    final priv = await kp.extractPrivateKeyBytes();
    final pub = await kp.extractPublicKey();
    return E2eeIdentity(
      deviceId: deviceId,
      privateSeed: Uint8List.fromList(priv),
      publicKey: Uint8List.fromList(pub.bytes),
    );
  }

  /// Rehydrate from a stored seed; the public key is re-derived (it is
  /// public by design — the node also stores a copy for other users).
  static Future<E2eeIdentity> fromSeed(
      String deviceId, String seedB64) async {
    final seed = _unb64u(seedB64);
    final kp = await _x25519.newKeyPairFromSeed(seed);
    final pub = await kp.extractPublicKey();
    return E2eeIdentity(
      deviceId: deviceId,
      privateSeed: seed,
      publicKey: Uint8List.fromList(pub.bytes),
    );
  }

  Future<SimpleKeyPair> get _keyPair =>
      _x25519.newKeyPairFromSeed(privateSeed);

  /// ECDH shared secret with [theirPublicKey] (32 raw bytes).
  Future<Uint8List> sharedSecret(Uint8List theirPublicKey) async {
    final ss = await _x25519.sharedSecretKey(
      keyPair: await _keyPair,
      remotePublicKey:
          SimplePublicKey(theirPublicKey, type: KeyPairType.x25519),
    );
    return Uint8List.fromList(await ss.extractBytes());
  }
}

/// One registered device key as returned by GET /api/e2ee/keys.
///
/// [scheme] is the KEM suite tag parsed from the wire form — bare
/// base64url keys are `x25519` (pre-agility canonical), `scheme:…`
/// keys carry their tag. [publicKey] is always the raw key bytes.
class E2eeDeviceKey {
  const E2eeDeviceKey({
    required this.userId,
    required this.deviceId,
    required this.publicKey,
    this.scheme = 'x25519',
  });

  final int userId;
  final String deviceId;
  final Uint8List publicKey;
  final String scheme;

  /// The wire form to send back to the node, if ever needed.
  String get publicKeyWire => encodeE2eePublicKey(scheme, publicKey);

  factory E2eeDeviceKey.fromJson(Map<String, dynamic> json) {
    final parsed = parseE2eePublicKey('${json['public_key'] ?? ''}');
    return E2eeDeviceKey(
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      deviceId: '${json['device_id'] ?? ''}',
      publicKey: parsed.bytes,
      scheme: parsed.scheme,
    );
  }
}

/// AES-256 conversation key (32 random bytes).
class ConversationKey {
  ConversationKey(this.bytes);

  final Uint8List bytes;

  SecretKey get secret => SecretKeyData(bytes);

  static Future<ConversationKey> generate() async {
    final key = await _aes.newSecretKey();
    return ConversationKey(Uint8List.fromList(await key.extractBytes()));
  }
}

Future<Uint8List> _aesGcmCrypt(
  List<int> input, {
  required SecretKey key,
  required List<int> aad,
  required bool encrypt,
}) async {
  if (encrypt) {
    final box = await _aes.encrypt(
      input,
      secretKey: key,
      nonce: _aes.newNonce(),
      aad: aad,
    );
    return Uint8List.fromList(box.concatenation());
  }
  final box = SecretBox.fromConcatenation(
    input,
    nonceLength: _nonceLen,
    macLength: _macLen,
    copy: false,
  );
  return Uint8List.fromList(
      await _aes.decrypt(box, secretKey: key, aad: aad));
}

/// Epoch 0 keeps the legacy AAD (no suffix) so pre-rotation keys and
/// messages stay decryptable; epochs >= 1 append `:e{epoch}`.
String _wrapAad(int convId, int targetUserId, String targetDeviceId,
        {int epoch = 0}) =>
    'trellis-e2ee-wrap:v1:$convId:$targetUserId:$targetDeviceId' +
    (epoch > 0 ? ':e$epoch' : '');

String _msgAad(int convId, int senderId, {int epoch = 0}) =>
    'trellis-e2ee-msg:v1:$convId:$senderId' + (epoch > 0 ? ':e$epoch' : '');

String _attAad(int convId, {int epoch = 0}) =>
    'trellis-e2ee-att:v1:$convId' + (epoch > 0 ? ':e$epoch' : '');

/// Wrap [convKey] for one participant device. Returns the opaque
/// envelope string stored in conversation_key_envelopes.
///
/// The target's registered key scheme selects the KEM suite (X.10):
/// x25519 targets get the legacy ECDH wrap bit-for-bit; other schemes
/// produce a `scheme:base64url(kemCiphertext || aesGcmBox)` envelope.
Future<String> wrapConversationKey({
  required E2eeIdentity wrapper,
  required ConversationKey convKey,
  required int convId,
  required E2eeDeviceKey target,
  int epoch = 0,
}) async {
  final suite = kemSuiteForTag(target.scheme);
  final enc = await suite.encapsulate(
    wrapperPrivateKey: wrapper.privateSeed,
    targetPublicKey: target.publicKey,
  );
  final aadStr = _wrapAad(convId, target.userId, target.deviceId, epoch: epoch);
  // Domain-separate non-x25519 wraps so a future suite can never
  // collide with the classic KDF output. x25519 keeps the legacy info
  // string unchanged.
  final infoStr =
      suite.tag == 'x25519' ? aadStr : '$aadStr:kem:${suite.tag}';
  final wrapKey = await _hkdf.deriveKey(
    secretKey: SecretKeyData(enc.sharedSecret),
    nonce: utf8.encode('trellis-e2ee-salt:v1'),
    info: utf8.encode(infoStr),
  );
  final blob = await _aesGcmCrypt(
    convKey.bytes,
    key: wrapKey,
    aad: utf8.encode(aadStr),
    encrypt: true,
  );
  final totalLen = enc.ciphertext.length + blob.length;
  final payload = Uint8List(totalLen)
    ..setRange(0, enc.ciphertext.length, enc.ciphertext)
    ..setRange(enc.ciphertext.length, totalLen, blob);
  final b64 = _b64u(payload);
  return suite.tag == 'x25519' ? b64 : '${suite.tag}:$b64';
}

/// Unwrap a conversation key addressed to this device. The AAD context
/// is the *recipient's* ids (what wrapConversationKey used as target).
///
/// The envelope's own `scheme:` tag selects the KEM suite; untagged
/// envelopes are x25519. [kemPrivateKey] supplies this device's private
/// key material for non-x25519 suites (x25519 always uses
/// [recipient]'s seed); it is ignored by DH suites.
Future<ConversationKey> unwrapEnvelope({
  required E2eeIdentity recipient,
  required int recipientUserId,
  required String targetDeviceId,
  required String wrappedKeyB64,
  required int convId,
  required int wrapperUserId,
  required String wrapperDeviceId,
  required String wrapperPublicKeyB64,
  int epoch = 0,
  Uint8List? kemPrivateKey,
}) async {
  final (tag, payloadB64) = splitE2eeWireTag(wrappedKeyB64.trim());
  final suite = kemSuiteForTag(tag);
  final payload = _unb64u(payloadB64);
  final ctLen = suite.ciphertextLength;
  if (payload.length < ctLen) {
    throw const FormatException('e2ee envelope shorter than KEM ciphertext');
  }
  final kemCt =
      ctLen == 0 ? Uint8List(0) : Uint8List.sublistView(payload, 0, ctLen);
  final box = ctLen == 0
      ? payload
      : Uint8List.sublistView(payload, ctLen);
  final wrapperPub = parseE2eePublicKey(wrapperPublicKeyB64).bytes;
  final shared = await suite.decapsulate(
    privateKey: kemPrivateKey ?? recipient.privateSeed,
    peerPublicKey: wrapperPub,
    ciphertext: kemCt,
  );
  final aadStr = _wrapAad(convId, recipientUserId, targetDeviceId, epoch: epoch);
  final infoStr =
      suite.tag == 'x25519' ? aadStr : '$aadStr:kem:${suite.tag}';
  final wrapKey = await _hkdf.deriveKey(
    secretKey: SecretKeyData(shared),
    nonce: utf8.encode('trellis-e2ee-salt:v1'),
    info: utf8.encode(infoStr),
  );
  final plain = await _aesGcmCrypt(
    box,
    key: wrapKey,
    aad: utf8.encode(aadStr),
    encrypt: false,
  );
  return ConversationKey(Uint8List.fromList(plain));
}

/// Encrypt a UTF-8 JSON payload into an 'e2ee:' body string.
Future<String> encryptMessageBody({
  required ConversationKey convKey,
  required int convId,
  required int senderId,
  required Map<String, dynamic> payload,
  int epoch = 0,
}) async {
  final blob = await _aesGcmCrypt(
    utf8.encode(jsonEncode(payload)),
    key: convKey.secret,
    aad: utf8.encode(_msgAad(convId, senderId, epoch: epoch)),
    encrypt: true,
  );
  return '$kE2eePrefix${_b64u(blob)}';
}

/// Decrypt an 'e2ee:' body back to its JSON payload. Plaintext bodies
/// pass through as {'v': 0, 'text': body} for mixed conversations.
/// Throws on authentication failure — callers retry other epochs.
Future<Map<String, dynamic>> decryptMessageBody({
  required ConversationKey convKey,
  required int convId,
  required int senderId,
  required String body,
  int epoch = 0,
}) async {
  if (!isE2eeBody(body)) {
    return {'v': 0, 'text': body};
  }
  final plain = await _aesGcmCrypt(
    _unb64u(body.substring(kE2eePrefix.length)),
    key: convKey.secret,
    aad: utf8.encode(_msgAad(convId, senderId, epoch: epoch)),
    encrypt: false,
  );
  final decoded = jsonDecode(utf8.decode(plain));
  return decoded is Map<String, dynamic> ? decoded : {'v': 1, 'text': ''};
}

/// Encrypt arbitrary bytes (chat attachments) → 'e2ee:' blob.
Future<String> encryptAttachment({
  required ConversationKey convKey,
  required int convId,
  required List<int> bytes,
  int epoch = 0,
}) async {
  final blob = await _aesGcmCrypt(
    bytes,
    key: convKey.secret,
    aad: utf8.encode(_attAad(convId, epoch: epoch)),
    encrypt: true,
  );
  return '$kE2eePrefix${_b64u(blob)}';
}

/// Decrypt an attachment blob back to raw bytes. [blob] may be the
/// full 'e2ee:' string or raw base64url.
Future<Uint8List> decryptAttachment({
  required ConversationKey convKey,
  required int convId,
  required String blob,
  int epoch = 0,
}) async {
  final raw = blob.startsWith(kE2eePrefix)
      ? blob.substring(kE2eePrefix.length)
      : blob;
  final plain = await _aesGcmCrypt(
    _unb64u(raw),
    key: convKey.secret,
    aad: utf8.encode(_attAad(convId, epoch: epoch)),
    encrypt: false,
  );
  return Uint8List.fromList(plain);
}

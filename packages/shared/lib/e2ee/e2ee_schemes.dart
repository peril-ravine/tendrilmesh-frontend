/// KEM (key-encapsulation) seam for E2EE — Workstream X.10.
///
/// The wrap/unwrap path is algorithm-pluggable: each suite owns the
/// asymmetric primitive that turns a recipient's registered public key
/// into the AES wrap key's shared secret. The classic suite is
/// X25519 ECDH + HKDF (today's behavior, bit-for-bit); a future
/// post-quantum suite (e.g. ML-KEM) registers itself here and its
/// wire forms start flowing without touching call sites.
///
/// Wire agility rules (backward compatible):
///   - Public keys: bare base64url = x25519; `scheme:base64url` for
///     anything else. Untagged stays canonical so pre-agility clients
///     keep parsing every x25519 registration.
///   - Envelopes: bare base64url payload = x25519 wrap; `scheme:base64url`
///     for other suites. The tagged payload is
///     `kemCiphertext || aesGcmBox` — the suite's [ciphertextLength]
///     prefix is split off before the AES-GCM box is opened.
library tendrilmesh_shared.e2ee.e2ee_schemes;

import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Result of a KEM encapsulation: the ciphertext the recipient needs
/// to decapsulate (empty for DH schemes) plus the shared secret that
/// feeds the wrap-key KDF.
class KemEncapsulation {
  const KemEncapsulation({
    required this.ciphertext,
    required this.sharedSecret,
  });

  final Uint8List ciphertext;
  final Uint8List sharedSecret;
}

/// One key-establishment algorithm. Implementations must be
/// deterministic given the same inputs (encapsulation may be
/// randomized — that's fine, the ciphertext carries it).
abstract class E2eeKemSuite {
  /// Wire tag — `x25519`, `mlkem768`, … Lowercase `[a-z0-9-]`.
  String get tag;

  /// Byte length of the KEM ciphertext prefixed to tagged envelope
  /// payloads. 0 for DH schemes (no ciphertext travels).
  int get ciphertextLength;

  /// Encapsulate a shared secret for [targetPublicKey].
  ///
  /// [wrapperPrivateKey] is the wrapping device's private key material
  /// — required by DH suites (ECDH), ignored by KEM suites (public-key
  /// encapsulation needs no secret).
  Future<KemEncapsulation> encapsulate({
    required Uint8List wrapperPrivateKey,
    required Uint8List targetPublicKey,
  });

  /// Recover the shared secret. [privateKey] is this device's private
  /// key material for the suite; [peerPublicKey] is the *other* party's
  /// public key — required by DH suites (ECDH is symmetric), ignored
  /// by KEM suites. [ciphertext] is the suite's encapsulation output
  /// (empty for DH).
  Future<Uint8List> decapsulate({
    required Uint8List privateKey,
    required Uint8List? peerPublicKey,
    required Uint8List ciphertext,
  });
}

/// The classic suite: X25519 ECDH → raw shared secret, no KEM
/// ciphertext. This is exactly the pre-agility behavior.
class X25519KemSuite implements E2eeKemSuite {
  X25519KemSuite([X25519? x25519]) : _x25519 = x25519 ?? X25519();

  final X25519 _x25519;

  @override
  String get tag => 'x25519';

  @override
  int get ciphertextLength => 0;

  static SimplePublicKey _pub(Uint8List bytes) =>
      SimplePublicKey(bytes, type: KeyPairType.x25519);

  @override
  Future<KemEncapsulation> encapsulate({
    required Uint8List wrapperPrivateKey,
    required Uint8List targetPublicKey,
  }) async {
    final kp = await _x25519.newKeyPairFromSeed(wrapperPrivateKey);
    final ss = await _x25519.sharedSecretKey(
      keyPair: kp,
      remotePublicKey: _pub(targetPublicKey),
    );
    return KemEncapsulation(
      ciphertext: Uint8List(0),
      sharedSecret: Uint8List.fromList(await ss.extractBytes()),
    );
  }

  @override
  Future<Uint8List> decapsulate({
    required Uint8List privateKey,
    required Uint8List? peerPublicKey,
    required Uint8List ciphertext,
  }) async {
    if (peerPublicKey == null) {
      throw StateError('x25519 decapsulation requires the peer public key');
    }
    final kp = await _x25519.newKeyPairFromSeed(privateKey);
    final ss = await _x25519.sharedSecretKey(
      keyPair: kp,
      remotePublicKey: _pub(peerPublicKey),
    );
    return Uint8List.fromList(await ss.extractBytes());
  }
}

/// Registry of known KEM suites by wire tag. Packages implementing a
/// PQC suite register it at startup:
/// `e2eeKemSuites['mlkem768'] = MlKem768Suite();`
final Map<String, E2eeKemSuite> e2eeKemSuites = {
  'x25519': X25519KemSuite(),
};

final _tagPattern = RegExp(r'^[a-z0-9][a-z0-9-]{1,31}$');

String _b64u(List<int> bytes) =>
    base64Url.encode(bytes).replaceAll('=', '');

Uint8List _unb64u(String s) => base64Url.decode(base64Url.normalize(s));

/// Split a wire key/envelope string into `(scheme, payloadB64)`.
/// Untagged input is always `x25519` — the pre-agility canonical form.
(String, String) splitE2eeWireTag(String wire) {
  final idx = wire.indexOf(':');
  if (idx <= 0) return ('x25519', wire);
  final tag = wire.substring(0, idx);
  if (!_tagPattern.hasMatch(tag)) return ('x25519', wire);
  return (tag, wire.substring(idx + 1));
}

/// Look up the suite for a wire tag; unknown/absent tags fall back to
/// x25519 so pre-agility blobs always resolve.
E2eeKemSuite kemSuiteForTag(String? tag) =>
    e2eeKemSuites[tag] ?? e2eeKemSuites['x25519']!;

/// Parse a registered device public key. Returns the suite tag and raw
/// key bytes; throws [FormatException] on malformed input.
({String scheme, Uint8List bytes}) parseE2eePublicKey(String wire) {
  final (tag, payload) = splitE2eeWireTag(wire.trim());
  if (payload.isEmpty) {
    throw const FormatException('empty e2ee public key');
  }
  return (scheme: tag, bytes: _unb64u(payload));
}

/// Encode raw public-key bytes for the wire: bare base64url for x25519
/// (canonical/legacy), `scheme:base64url` for every other suite.
String encodeE2eePublicKey(String scheme, List<int> bytes) {
  final b64 = _b64u(bytes);
  return scheme == 'x25519' ? b64 : '$scheme:$b64';
}

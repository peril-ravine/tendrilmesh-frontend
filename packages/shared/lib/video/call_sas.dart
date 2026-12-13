import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// Derives a short human-comparable safety code from an SDP's DTLS
/// fingerprint so call participants can verify the DTLS-SRTP channel
/// out-of-band (e.g. read it aloud). Returns e.g. `"1A2B-3C4D"`, or null
/// when the SDP carries no sha-256 fingerprint.
///
/// The code binds to the fingerprint the remote peer's DTLS certificate
/// must match; a signaling MITM that substitutes its own certificate
/// changes the code on at least one side of the call.
Future<String?> callSafetyCode(String? sdp) async {
  final m = RegExp(r'a=fingerprint:sha-256\s+([0-9A-Fa-f:]+)')
      .firstMatch(sdp ?? '');
  final fp = m?.group(1);
  if (fp == null || fp.isEmpty) return null;
  final digest = await Sha256().hash(utf8.encode(fp.toUpperCase()));
  final hex = digest.bytes
      .take(4)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join()
      .toUpperCase();
  return '${hex.substring(0, 4)}-${hex.substring(4)}';
}

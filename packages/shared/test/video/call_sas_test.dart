import 'package:test/test.dart';
import 'package:tendrilmesh_shared/video/call_sas.dart';

void main() {
  test('derives a stable XXXX-XXXX code from an SDP fingerprint', () async {
    const sdp = 'v=0\r\n'
        'a=fingerprint:sha-256 AB:CD:EF:01:23:45:67:89:AB:CD:EF:01:23:45:67:89:AB:CD:EF:01:23:45:67:89\r\n';
    final code = await callSafetyCode(sdp);
    expect(code, matches(r'^[0-9A-F]{4}-[0-9A-F]{4}$'));
    expect(await callSafetyCode(sdp), code); // deterministic
  });

  test('returns null without a fingerprint', () async {
    expect(await callSafetyCode('v=0\r\no fingerprint here'), isNull);
    expect(await callSafetyCode(null), isNull);
  });
}

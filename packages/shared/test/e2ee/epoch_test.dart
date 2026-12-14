import 'package:test/test.dart';
import 'package:tendrilmesh_shared/e2ee/e2ee.dart';

void main() {
  test('epoch rotation roundtrip', () async {
    final alice = await E2eeIdentity.generate('a');
    final bob = await E2eeIdentity.generate('b');
    final bobKey = E2eeDeviceKey(userId: 2, deviceId: 'b', publicKey: bob.publicKey);

    // epoch 0
    final k0 = await ConversationKey.generate();
    final env0 = await wrapConversationKey(wrapper: alice, convKey: k0, convId: 7, target: bobKey);
    final u0 = await unwrapEnvelope(recipient: bob, recipientUserId: 2, targetDeviceId: 'b',
        wrappedKeyB64: env0, convId: 7, wrapperUserId: 1, wrapperDeviceId: 'a',
        wrapperPublicKeyB64: alice.publicKeyB64);
    expect(u0.bytes, k0.bytes);

    final msg0 = await encryptMessageBody(convKey: k0, convId: 7, senderId: 1,
        payload: {'v': 1, 'text': 'hello'}, epoch: 0);
    final d0 = await decryptMessageBody(convKey: u0, convId: 7, senderId: 1, body: msg0, epoch: 0);
    expect(d0['text'], 'hello');

    // epoch 1 — wrong-epoch decrypt must fail, right epoch must pass
    final k1 = await ConversationKey.generate();
    final env1 = await wrapConversationKey(wrapper: alice, convKey: k1, convId: 7, target: bobKey, epoch: 1);
    final u1 = await unwrapEnvelope(recipient: bob, recipientUserId: 2, targetDeviceId: 'b',
        wrappedKeyB64: env1, convId: 7, wrapperUserId: 1, wrapperDeviceId: 'a',
        wrapperPublicKeyB64: alice.publicKeyB64, epoch: 1);
    final msg1 = await encryptMessageBody(convKey: k1, convId: 7, senderId: 1,
        payload: {'v': 1, 'text': 'rotated'}, epoch: 1);
    await expectLater(
        decryptMessageBody(convKey: u0, convId: 7, senderId: 1, body: msg1, epoch: 0),
        throwsA(anything));
    final d1 = await decryptMessageBody(convKey: u1, convId: 7, senderId: 1, body: msg1, epoch: 1);
    expect(d1['text'], 'rotated');
    // old message still decrypts under epoch 0
    final d0b = await decryptMessageBody(convKey: u0, convId: 7, senderId: 1, body: msg0, epoch: 0);
    expect(d0b['text'], 'hello');
  });
}

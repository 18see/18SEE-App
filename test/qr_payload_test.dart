import 'package:flutter_test/flutter_test.dart';
import 'package:see_app/domain/qr_payload.dart';

void main() {
  test('parses a plain registration number', () {
    final payload = QrPayload.tryParse('18SEE-4821');
    expect(payload?.code, '18SEE-4821');
    expect(payload?.spouse, isFalse);
    expect(payload?.text, '18SEE-4821');
  });

  test('parses a spouse marker in any letter case', () {
    final payload = QrPayload.tryParse('18see-4762#Spouse');
    expect(payload?.code, '18SEE-4762');
    expect(payload?.spouse, isTrue);
    expect(payload?.text, '18SEE-4762#spouse');
  });

  test('extracts a code from noisy scanner text', () {
    final payload = QrPayload.tryParse('Unique registration QR\n18SEE-3987\n');
    expect(payload?.code, '18SEE-3987');
    expect(payload?.spouse, isFalse);

    final spouse = QrPayload.tryParse('noise before 18SEE-0158#spouse and after');
    expect(spouse?.code, '18SEE-0158');
    expect(spouse?.spouse, isTrue);
  });

  test('rejects garbage that is not an 18SEE code', () {
    expect(QrPayload.tryParse(''), isNull);
    expect(QrPayload.tryParse('UPI://pay'), isNull);
    expect(QrPayload.tryParse('18SEE-482'), isNull);
    expect(QrPayload.tryParse('SEE-4821'), isNull);
  });

  test('login helper rejects the spouse marker', () {
    expect(QrPayload.participantCode('18SEE-4821'), '18SEE-4821');
    expect(QrPayload.participantCode('18SEE-4821#spouse'), isNull);
  });

  test('clips a long raw scan for error hints', () {
    expect(QrPayload.clipRaw('18SEE-4821'), '18SEE-4821');
    expect(QrPayload.clipRaw('a' * 50).endsWith('…'), isTrue);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:see_app/domain/qr_payload.dart';

void main() {
  test('parses a plain registration number', () {
    final payload = QrPayload.tryParse('18SEE-4762');
    expect(payload?.code, '18SEE-4762');
    expect(payload?.text, '18SEE-4762');
  });

  test('rejects a legacy spouse marker in any letter case', () {
    expect(QrPayload.tryParse('18SEE-4762#spouse'), isNull);
    expect(QrPayload.tryParse('18SEE-4762#SPOUSE'), isNull);
    expect(QrPayload.isLegacySpouseMarker('18SEE-4762#spouse'), isTrue);
  });

  test('finds an embedded code and still rejects #spouse', () {
    final plain = QrPayload.tryParse('noise before 18SEE-0158 and after');
    expect(plain?.code, '18SEE-0158');

    final spouse = QrPayload.tryParse('noise before 18SEE-0158#spouse and after');
    expect(spouse, isNull);
    expect(QrPayload.isLegacySpouseMarker('noise before 18SEE-0158#spouse and after'), isTrue);
  });

  test('login helper rejects the spouse marker', () {
    expect(QrPayload.participantCode('18SEE-4821'), '18SEE-4821');
    expect(QrPayload.participantCode('18SEE-4821#spouse'), isNull);
  });

  test('normalises bare four digits to 18SEE-XXXX', () {
    expect(QrPayload.tryParse('4762')?.code, '18SEE-4762');
    expect(QrPayload.participantCode('0158'), '18SEE-0158');
    expect(QrPayload.tryParse('noise 4821 more')?.code, '18SEE-4821');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:see_app/domain/qr_payload.dart';

void main() {
  test('participant QR text is the registration number', () {
    expect(QrPayload(code: '18SEE-4821', spouse: false).text, '18SEE-4821');
    expect(QrPayload.participantCode('18SEE-4821#spouse'), isNull);
  });
}

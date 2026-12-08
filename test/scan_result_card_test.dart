import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:see_app/domain/conference_calendar.dart';
import 'package:see_app/domain/qr_payload.dart';
import 'package:see_app/ui/features/scan/views/scan_result_card.dart';

void main() {
  test('a plain QR uses the registration number only', () {
    final payload = QrPayload.tryParse('18SEE-4762');
    expect(payload, isNotNull);
    expect(payload!.code, '18SEE-4762');
    expect(payload.text, '18SEE-4762');
  });

  testWidgets('shows one mark tile for the scanned person', (tester) async {
    var marked = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScanResultCard(
            code: '18SEE-4762',
            affiliation: 'IIT Roorkee',
            category: 'Delegate',
            participant: const PersonMark(name: 'Asha Rao', recorded: false),
            onMark: (_) => marked = true,
          ),
        ),
      ),
    );

    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.byKey(const Key('mark-participant')), findsOneWidget);
    expect(find.byKey(const Key('mark-spouse')), findsNothing);

    await tester.tap(find.byKey(const Key('mark-participant')));
    expect(marked, isTrue);
  });

  testWidgets('a duplicate scan disables mark', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScanResultCard(
            code: '18SEE-4762',
            affiliation: 'IIT Roorkee',
            category: 'Delegate',
            participant: const PersonMark(
              name: 'Asha Rao',
              recorded: true,
              recordedLabel: '8 Dec, 4:00 pm',
            ),
            alert: 'Asha Rao was already scanned.',
            onMark: (_) {},
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('duplicate-alert')), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byKey(const Key('mark-participant')));
    expect(button.onPressed, isNull);
    expect(ScanPerson.participant.storageValue, 'participant');
  });
}

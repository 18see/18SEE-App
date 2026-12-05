import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:see_app/domain/conference_calendar.dart';
import 'package:see_app/domain/qr_payload.dart';
import 'package:see_app/ui/features/scan/views/scan_result_card.dart';

void main() {
  testWidgets('a spouse QR uses the partner code and a marker', (tester) async {
    final payload = QrPayload.tryParse('18see-4762#SPOUSE');
    expect(payload, isNotNull);
    expect(payload!.code, '18SEE-4762');
    expect(payload.spouse, isTrue);
    expect(payload.text, '18SEE-4762#spouse');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScanResultCard(
            code: payload.code,
            affiliation: 'IIT Roorkee',
            category: 'SAARC Delegates',
            participant: const PersonMark(name: 'Asha Rao', recorded: false),
            spouse: PersonMark(name: 'Ravi Rao', recorded: false),
            selected: ScanPerson.spouse,
            onMark: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('18SEE-4762'), findsOneWidget);
    expect(find.text('Ravi Rao'), findsOneWidget);
  });

  testWidgets('a duplicate spouse scan leaves the participant unmarked', (tester) async {
    final marked = <ScanPerson>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScanResultCard(
            code: '18SEE-4762',
            affiliation: 'IIT Roorkee',
            category: 'SAARC Delegates',
            participant: const PersonMark(name: 'Asha Rao', recorded: false),
            spouse: const PersonMark(
              name: 'Ravi Rao',
              recorded: true,
              recordedLabel: '10 Dec, 10:15 AM',
            ),
            selected: ScanPerson.spouse,
            alert: 'Ravi Rao was already scanned at 10 Dec, 10:15 AM by the desk.',
            onMark: marked.add,
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('duplicate-alert')), findsOneWidget);
    expect(find.text('Already scanned'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mark-participant')));
    await tester.pump();

    expect(marked, [ScanPerson.participant]);
    expect(find.text('Asha Rao'), findsOneWidget);
    final spouseButton = tester.widget<FilledButton>(find.byKey(const Key('mark-spouse')));
    expect(spouseButton.onPressed, isNull);
  });
}

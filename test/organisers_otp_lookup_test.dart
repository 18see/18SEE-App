import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:see_app/config.dart';
import 'package:see_app/data/conference_repository.dart';
import 'package:see_app/domain/records.dart';
import 'package:see_app/ui/features/organisers/view_models/organisers_view_model.dart';
import 'package:see_app/ui/features/organisers/views/organisers_view.dart';

import 'support/localized.dart';

class _FakeConferenceRepository extends Fake implements ConferenceRepository {
  OtpLookupResult? otpResult;
  AppFailure? otpFailure;

  @override
  Future<List<AppOrganiser>> organiserAllowlist() async => const [];

  @override
  Future<OtpLookupResult> lookupLatestOtp(String participantCode) async {
    final failure = otpFailure;
    if (failure != null) throw failure;
    final result = otpResult;
    if (result == null) throw AppFailure('No active sign-in code. Ask them to tap Continue again.');
    return result;
  }
}

void main() {
  testWidgets('shows the looked-up sign-in code', (tester) async {
    final repository = _FakeConferenceRepository()
      ..otpResult = OtpLookupResult(
        otp: '482193',
        emailHint: 'a•••@iitr.ac.in',
        expiresAt: DateTime(2026, 12, 8, 17, 20),
      );
    final model = OrganisersViewModel(repository);

    await tester.pumpWidget(localized(OrganisersView(viewModel: model, canManageAllowlist: false)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('otp-lookup-code')), '18SEE-4821');
    await tester.tap(find.byKey(const Key('otp-lookup-action')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('otp-lookup-digits')), findsOneWidget);
    expect(find.text('482193'), findsOneWidget);
    expect(find.textContaining('a•••@iitr.ac.in'), findsOneWidget);
  });

  testWidgets('shows an error when no active code exists', (tester) async {
    final repository = _FakeConferenceRepository();
    final model = OrganisersViewModel(repository);

    await tester.pumpWidget(localized(OrganisersView(viewModel: model, canManageAllowlist: false)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('otp-lookup-code')), '18SEE-4821');
    await tester.tap(find.byKey(const Key('otp-lookup-action')));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('otp-lookup-digits')), findsNothing);
    expect(model.error, 'No active sign-in code. Ask them to tap Continue again.');
    expect(find.text('No active sign-in code. Ask them to tap Continue again.'), findsOneWidget);
  });
}

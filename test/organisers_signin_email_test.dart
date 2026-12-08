import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:see_app/config.dart';
import 'package:see_app/data/conference_repository.dart';
import 'package:see_app/domain/records.dart';
import 'package:see_app/ui/features/organisers/view_models/organisers_view_model.dart';
import 'package:see_app/ui/features/organisers/views/organisers_view.dart';

import 'support/localized.dart';

class _FakeConferenceRepository extends Fake implements ConferenceRepository {
  AppFailure? signInFailure;
  bool saved = false;

  @override
  Future<List<AppOrganiser>> organiserAllowlist() async => const [];

  @override
  Future<void> setSignInEmail({
    required String participantCode,
    required String email,
    bool replace = false,
  }) async {
    final failure = signInFailure;
    if (failure != null) throw failure;
    saved = true;
  }
}

void main() {
  testWidgets('shows an error under Save email when the registration already has one', (tester) async {
    final repository = _FakeConferenceRepository()
      ..signInFailure = AppFailure('This registration already has a sign-in email.');
    final model = OrganisersViewModel(repository);

    await tester.pumpWidget(localized(OrganisersView(viewModel: model, canManageAllowlist: false)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('signin-code')), '18SEE-4821');
    await tester.enterText(find.byKey(const Key('signin-email')), 'ada@example.com');
    await tester.tap(find.byKey(const Key('save-signin-email')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('signin-email-error')), findsOneWidget);
    expect(find.text('This registration already has a sign-in email.'), findsWidgets);
    expect(repository.saved, isFalse);
  });

  testWidgets('shows a success notice under Save email', (tester) async {
    final repository = _FakeConferenceRepository();
    final model = OrganisersViewModel(repository);

    await tester.pumpWidget(localized(OrganisersView(viewModel: model, canManageAllowlist: false)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('signin-code')), '18SEE-0000');
    await tester.enterText(find.byKey(const Key('signin-email')), 'new@example.com');
    await tester.tap(find.byKey(const Key('save-signin-email')));
    await tester.pumpAndSettle();

    expect(repository.saved, isTrue);
    expect(find.byKey(const Key('signin-email-notice')), findsOneWidget);
    expect(find.textContaining('Sign-in email saved for 18SEE-0000'), findsWidgets);
  });
}

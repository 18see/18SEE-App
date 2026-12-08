import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:see_app/config.dart';
import 'package:see_app/data/conference_repository.dart';
import 'package:see_app/domain/records.dart';
import 'package:see_app/ui/features/organisers/view_models/organisers_view_model.dart';
import 'package:see_app/ui/features/organisers/views/organisers_view.dart';

import 'support/localized.dart';

class _FakeConferenceRepository extends Fake implements ConferenceRepository {
  AppFailure? grantFailure;
  bool granted = false;
  List<AppOrganiser> people = const [];

  @override
  Future<List<AppOrganiser>> organiserAllowlist() async => people;

  @override
  Future<void> grantOrganiser({
    required String participantCode,
    required String email,
    required bool canManageAdmins,
  }) async {
    final failure = grantFailure;
    if (failure != null) throw failure;
    granted = true;
    people = [
      AppOrganiser(
        participantCode: participantCode,
        email: email,
        canManageAdmins: canManageAdmins,
      ),
    ];
  }
}

void main() {
  Future<void> pumpGrantForm(WidgetTester tester, OrganisersViewModel model) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(localized(OrganisersView(viewModel: model, canManageAllowlist: true)));
    await tester.pumpAndSettle();
  }

  testWidgets('shows an error under Save organiser when grant fails', (tester) async {
    final repository = _FakeConferenceRepository()
      ..grantFailure = AppFailure('Only a managing organiser can change organiser access.');
    final model = OrganisersViewModel(repository);

    await pumpGrantForm(tester, model);

    await tester.enterText(find.byKey(const Key('grant-code')), '18SEE-4821');
    await tester.enterText(find.byKey(const Key('grant-email')), 'ada@example.com');
    await tester.tap(find.byKey(const Key('grant-organiser-action')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('grant-organiser-error')), findsOneWidget);
    expect(find.text('Only a managing organiser can change organiser access.'), findsWidgets);
    expect(repository.granted, isFalse);
  });

  testWidgets('shows a success notice under Save organiser', (tester) async {
    final repository = _FakeConferenceRepository();
    final model = OrganisersViewModel(repository);

    await pumpGrantForm(tester, model);

    await tester.enterText(find.byKey(const Key('grant-code')), '18SEE-4821');
    await tester.enterText(find.byKey(const Key('grant-email')), 'ada@example.com');
    await tester.tap(find.byKey(const Key('grant-organiser-action')));
    await tester.pumpAndSettle();

    expect(repository.granted, isTrue);
    expect(find.byKey(const Key('grant-organiser-notice')), findsOneWidget);
    expect(find.textContaining('Organiser access saved for 18SEE-4821'), findsWidgets);
    expect(find.text('18SEE-4821'), findsWidgets);
  });
}

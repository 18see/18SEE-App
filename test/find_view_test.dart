import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:see_app/config.dart';
import 'package:see_app/data/conference_repository.dart';
import 'package:see_app/domain/records.dart';
import 'package:see_app/ui/features/find/view_models/find_view_model.dart';
import 'package:see_app/ui/features/find/views/find_view.dart';

import 'support/localized.dart';

RegistrationProfile _person({
  required String id,
  required String code,
  String name = 'Ada Lovelace',
  String mobile = '9876543210',
  String email = 'ada@example.com',
}) {
  return RegistrationProfile(
    id: id,
    participantCode: code,
    fullName: name,
    badgeName: '',
    email: email,
    mobile: mobile,
    designation: '',
    affiliation: 'IIT Roorkee',
    department: '',
    country: 'India',
    category: 'Author',
    foodPreference: '',
    registeringForPaper: false,
    paperId: '',
    paperTitle: '',
    photoPath: null,
    detailsVerified: true,
  );
}

class _FakeConferenceRepository extends Fake implements ConferenceRepository {
  List<RegistrationProfile> hits = const [];
  AppFailure? failure;

  @override
  Future<List<RegistrationProfile>> searchRegistrations(String q) async {
    final error = failure;
    if (error != null) throw error;
    return hits;
  }
}

void main() {
  testWidgets('shows matching registration codes after search', (tester) async {
    final repository = _FakeConferenceRepository()
      ..hits = [
        _person(id: '1', code: '18SEE-4821'),
        _person(id: '2', code: '18SEE-0158', name: 'Alan Turing'),
      ];
    final model = FindViewModel(repository);

    await tester.pumpWidget(localized(FindView(viewModel: model)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('find-query')), 'Ada');
    await tester.tap(find.byKey(const Key('find-action')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('find-code-18SEE-4821')), findsOneWidget);
    expect(find.text('18SEE-4821'), findsWidgets);
    expect(find.byKey(const Key('find-code-18SEE-0158')), findsOneWidget);
  });

  testWidgets('shows empty copy when nothing matches', (tester) async {
    final repository = _FakeConferenceRepository();
    final model = FindViewModel(repository);

    await tester.pumpWidget(localized(FindView(viewModel: model)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('find-query')), 'zzzz');
    await tester.tap(find.byKey(const Key('find-action')));
    await tester.pumpAndSettle();

    expect(find.text('No registrations matched that search.'), findsOneWidget);
  });

  testWidgets('shows server error messages', (tester) async {
    final repository = _FakeConferenceRepository()
      ..failure = AppFailure('Enter at least two characters to search.');
    final model = FindViewModel(repository);

    await tester.pumpWidget(localized(FindView(viewModel: model)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('find-query')), 'ab');
    await tester.tap(find.byKey(const Key('find-action')));
    await tester.pumpAndSettle();

    expect(find.text('Enter at least two characters to search.'), findsOneWidget);
  });
}

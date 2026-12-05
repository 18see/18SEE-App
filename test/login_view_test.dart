import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:see_app/ui/features/auth/view_models/login_view_model.dart';
import 'package:see_app/ui/features/auth/views/login_view.dart';

void main() {
  testWidgets('rejects a registration number that is not 18SEE-XXXX', (tester) async {
    final codes = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: LoginView(
          viewModel: LoginViewModel(
            signInWithCode: (code) async => codes.add(code),
            signInOrganiser: ({required email, required password}) async {},
          ),
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('participant-code')), 'hello');
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pump();

    expect(find.text('Enter your registration number, like 18SEE-4821.'), findsOneWidget);
    expect(codes, isEmpty);
  });

  testWidgets('rejects a spouse marker on the sign-in screen', (tester) async {
    final codes = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: LoginView(
          viewModel: LoginViewModel(
            signInWithCode: (code) async => codes.add(code),
            signInOrganiser: ({required email, required password}) async {},
          ),
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('participant-code')), '18SEE-4762#spouse');
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pump();

    expect(find.text('Enter your registration number, like 18SEE-4821.'), findsOneWidget);
    expect(codes, isEmpty);
  });

  testWidgets('sends a normalised participant code', (tester) async {
    final codes = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: LoginView(
          viewModel: LoginViewModel(
            signInWithCode: (code) async => codes.add(code),
            signInOrganiser: ({required email, required password}) async {},
          ),
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('participant-code')), ' 18see-0158 ');
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pump();

    expect(codes, ['18SEE-0158']);
  });
}

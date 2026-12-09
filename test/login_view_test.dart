import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:see_app/data/auth_repository.dart';
import 'package:see_app/ui/features/auth/view_models/login_view_model.dart';
import 'package:see_app/ui/features/auth/views/login_view.dart';

import 'support/localized.dart';

void main() {
  LoginViewModel model({
    Future<AttendeeLoginChallenge?> Function(String code)? signInWithCode,
    List<String>? codes,
  }) {
    return LoginViewModel(
      signInWithCode: signInWithCode ??
          (code) async {
            codes?.add(code);
            return null;
          },
      verifyOtp: ({required code, required otp}) async {},
    );
  }

  testWidgets('rejects a registration number that is not 18SEE-XXXX', (tester) async {
    final codes = <String>[];
    await tester.pumpWidget(localized(LoginView(viewModel: model(codes: codes))));

    await tester.enterText(find.byKey(const Key('participant-code')), 'hello');
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pump();

    expect(find.text('Enter your registration number, like 18SEE-4821.'), findsOneWidget);
    expect(codes, isEmpty);
  });

  testWidgets('rejects a spouse marker on the sign-in screen', (tester) async {
    final codes = <String>[];
    await tester.pumpWidget(localized(LoginView(viewModel: model(codes: codes))));

    await tester.enterText(find.byKey(const Key('participant-code')), '18SEE-4762#spouse');
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pump();

    expect(find.text('Enter your registration number, like 18SEE-4821.'), findsOneWidget);
    expect(codes, isEmpty);
  });

  testWidgets('sends a normalised participant code', (tester) async {
    final codes = <String>[];
    await tester.pumpWidget(localized(LoginView(viewModel: model(codes: codes))));

    await tester.enterText(find.byKey(const Key('participant-code')), ' 18see-0158 ');
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pump();

    expect(codes, ['18SEE-0158']);
  });

  testWidgets('shows the email code step after a verified registration', (tester) async {
    await tester.pumpWidget(
      localized(
        LoginView(
          viewModel: model(
            signInWithCode: (code) async => const AttendeeLoginChallenge(emailHint: 'a•••@iitr.ac.in'),
          ),
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('participant-code')), '18SEE-4821');
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('otp-code')), findsOneWidget);
    expect(find.textContaining('a•••@iitr.ac.in'), findsOneWidget);
    expect(find.text('Organiser'), findsNothing);
    expect(find.text('Participant'), findsNothing);
  });

  testWidgets('English login fits a phone width', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(localized(LoginView(viewModel: model())));
    await tester.pumpAndSettle();

    expect(find.text('18SEE-2026'), findsOneWidget);
    expect(
      find.text('Enter the registration number from your confirmation, for example 18SEE-4821.'),
      findsNothing,
    );
    expect(find.text('Organiser'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

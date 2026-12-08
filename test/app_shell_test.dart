import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:see_app/l10n/app_localizations.dart';
import 'package:see_app/l10n/widget_localizations.dart';
import 'package:see_app/ui/core/app_shell.dart';

void main() {
  testWidgets('switching shell routes keeps a single navigator key', (tester) async {
    await _pumpShell(tester, width: 400);
    expect(find.text('announcements-body'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pump();

    final router = GoRouter.of(tester.element(find.text('announcements-body')));
    router.go('/programme');
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.takeException(), isNull);
    expect(find.text('programme-body'), findsOneWidget);

    router.go('/info/faq');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.takeException(), isNull);
    expect(find.text('faq-body'), findsOneWidget);
  });

  testWidgets('account pill opens My account', (tester) async {
    await _pumpShell(tester, width: 400, showAccount: true);
    expect(find.byKey(const Key('account-pill')), findsOneWidget);

    await tester.tap(find.byKey(const Key('account-pill')));
    await tester.pumpAndSettle();

    expect(find.text('account-body'), findsOneWidget);
  });
}

Future<void> _pumpShell(
  WidgetTester tester, {
  required double width,
  bool showAccount = false,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final router = GoRouter(
    initialLocation: '/announcements',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(
            location: state.uri.path,
            destinations: const [
              ShellDestination(path: '/announcements', label: 'Announcements', icon: Icons.campaign_outlined),
              ShellDestination(path: '/programme', label: 'Programme', icon: Icons.event_note_outlined),
              ShellDestination(path: '/info', label: 'Info', icon: Icons.info_outline),
              ShellDestination(path: '/account', label: 'My account', icon: Icons.badge_outlined),
            ],
            showAccount: showAccount,
            onSignOut: () {},
            child: child,
          );
        },
        routes: [
          GoRoute(path: '/announcements', builder: (_, _) => const Text('announcements-body')),
          GoRoute(path: '/programme', builder: (_, _) => const Text('programme-body')),
          GoRoute(
            path: '/info',
            builder: (_, _) => const Text('info-body'),
            routes: [
              GoRoute(path: 'faq', builder: (_, _) => const Text('faq-body')),
            ],
          ),
          GoRoute(path: '/account', builder: (_, _) => const Text('account-body')),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        ...widgetLocalizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
  await tester.pumpAndSettle();
}

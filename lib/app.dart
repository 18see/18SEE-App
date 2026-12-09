import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/notification_center.dart';
import 'l10n/app_localizations.dart';
import 'l10n/widget_localizations.dart';
import 'routing/app_router.dart';
import 'ui/core/app_theme.dart';
import 'ui/core/locale_controller.dart';
import 'ui/core/session_controller.dart';

class SeeApp extends StatefulWidget {
  const SeeApp({super.key, required this.dependencies, required this.session, required this.locale});

  final AppDependencies dependencies;
  final SessionController session;
  final LocaleController locale;

  @override
  State<SeeApp> createState() => _SeeAppState();
}

class _SeeAppState extends State<SeeApp> {
  late final GoRouter _router = buildRouter(widget.session);
  late final NotificationCenter _notifications = NotificationCenter(
    repository: widget.dependencies.conference,
    preferences: widget.locale.preferences,
  );

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_syncNotifications);
    _syncNotifications();
  }

  void _syncNotifications() {
    final session = widget.session;
    if (session.isSignedIn) {
      _notifications.start(
        registrationId: session.registrationId ?? '',
        userId: session.userId ?? '',
        isAdmin: session.isAdmin,
      );
    } else {
      _notifications.stop();
    }
  }

  @override
  void dispose() {
    widget.session.removeListener(_syncNotifications);
    _notifications.dispose();
    _router.dispose();
    widget.session.dispose();
    widget.locale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: widget.dependencies),
        ChangeNotifierProvider.value(value: widget.session),
        ChangeNotifierProvider.value(value: widget.locale),
        ChangeNotifierProvider<NotificationCenter?>.value(value: _notifications),
      ],
      child: ListenableBuilder(
        listenable: widget.locale,
        builder: (context, _) {
          return MaterialApp.router(
            title: '18SEE',
            theme: buildAppTheme(),
            locale: const Locale('en'),
            localizationsDelegates: const [
              ...AppLocalizations.localizationsDelegates,
              ...widgetLocalizationsDelegates,
            ],
            supportedLocales: const [Locale('en')],
            routerConfig: _router,
          );
        },
      ),
    );
  }
}

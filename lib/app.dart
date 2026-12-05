import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'routing/app_router.dart';
import 'ui/core/app_theme.dart';
import 'ui/core/session_controller.dart';

class SeeApp extends StatefulWidget {
  const SeeApp({super.key, required this.dependencies, required this.session});

  final AppDependencies dependencies;
  final SessionController session;

  @override
  State<SeeApp> createState() => _SeeAppState();
}

class _SeeAppState extends State<SeeApp> {
  late final GoRouter _router = buildRouter(widget.session);

  @override
  void dispose() {
    _router.dispose();
    widget.session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: widget.dependencies),
        ChangeNotifierProvider.value(value: widget.session),
      ],
      child: MaterialApp.router(
        title: '18SEE',
        theme: buildAppTheme(),
        routerConfig: _router,
      ),
    );
  }
}

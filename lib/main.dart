import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config.dart';
import 'data/auth_repository.dart';
import 'data/conference_repository.dart';
import 'routing/app_router.dart';
import 'ui/core/session_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await Supabase.initialize(url: AppConfig.supabaseUrl, publishableKey: AppConfig.supabaseAnonKey);
  final client = Supabase.instance.client;
  runApp(
    SeeApp(
      dependencies: AppDependencies(
        auth: AuthRepository(client),
        conference: ConferenceRepository(client),
      ),
      session: SessionController(client),
    ),
  );
}

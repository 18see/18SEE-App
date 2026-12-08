import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config.dart';
import 'data/auth_repository.dart';
import 'data/conference_repository.dart';
import 'data/device_token_sync.dart';
import 'data/reminder_scheduler.dart';
import 'routing/app_router.dart';
import 'ui/core/locale_controller.dart';
import 'ui/core/session_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await Supabase.initialize(url: AppConfig.supabaseUrl, publishableKey: AppConfig.supabaseAnonKey);
  final client = Supabase.instance.client;
  final preferences = await SharedPreferences.getInstance();
  try {
    await ReminderScheduler.instance.init();
  } catch (_) {
    // A missing notification plugin on this platform should not block sign-in.
  }
  final firebaseReady = await DeviceTokenSync.startFirebase();
  final conference = ConferenceRepository(client);
  if (firebaseReady) DeviceTokenSync(conference).listen(client);
  runApp(
    SeeApp(
      dependencies: AppDependencies(
        auth: AuthRepository(client),
        conference: conference,
      ),
      session: SessionController(client),
      locale: LocaleController(preferences),
    ),
  );
}

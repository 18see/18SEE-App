/// Public Supabase settings. The anon key is the same key the registration
/// website already ships. Access is limited by row level security.
/// Override either value with --dart-define. Never put the service role key here.
class AppConfig {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://fghizqqnkwviyzchlnuv.supabase.co',
  );

  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZnaGl6cXFua3d2aXl6Y2hsbnV2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTA5MTY0OTMsImV4cCI6MjEwNjQ5MjQ5M30.4Gw51nLKogVGBCE7_-a1i7Hp8dlOZq5Lbbs4dUkmNWg',
  );
}

class AppFailure implements Exception {
  AppFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

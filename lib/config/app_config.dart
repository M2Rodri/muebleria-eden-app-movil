class AppConfig {
  const AppConfig({
    required this.demoMode,
    required this.supabaseUrl,
    required this.supabasePublishableKey,
    this.apiBaseUrl = 'http://127.0.0.1:8080',
  });

  final bool demoMode;
  final String supabaseUrl;
  final String supabasePublishableKey;
  final String apiBaseUrl;

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      demoMode: bool.fromEnvironment('DEMO_MODE', defaultValue: true),
      supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
      supabasePublishableKey:
          String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
      apiBaseUrl: String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://127.0.0.1:8080',
      ),
    );
  }

  bool get hasSupabaseConfig =>
      supabaseUrl.trim().isNotEmpty &&
      supabasePublishableKey.trim().isNotEmpty;

  bool get useSupabase => !demoMode && hasSupabaseConfig;

  String get modeLabel => useSupabase ? 'SUPABASE' : 'DEMO';
}

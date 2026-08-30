class AppConfig {
  const AppConfig({
    required this.demoMode,
    required this.supabaseUrl,
    required this.supabasePublishableKey,
  });

  final bool demoMode;
  final String supabaseUrl;
  final String supabasePublishableKey;

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      demoMode: bool.fromEnvironment('DEMO_MODE', defaultValue: true),
      supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
      supabasePublishableKey:
          String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
    );
  }

  bool get hasSupabaseConfig =>
      supabaseUrl.trim().isNotEmpty &&
      supabasePublishableKey.trim().isNotEmpty;

  bool get useSupabase => !demoMode && hasSupabaseConfig;

  String get modeLabel => useSupabase ? 'SUPABASE' : 'DEMO';
}

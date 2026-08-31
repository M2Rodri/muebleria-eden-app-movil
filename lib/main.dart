import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config/app_config.dart';
import 'controllers/context_controller.dart';
import 'controllers/preferences_controller.dart';
import 'repositories/backend_rest_registro_repository.dart';
import 'repositories/demo_registro_repository.dart';
import 'repositories/registro_repository.dart';
import 'repositories/supabase_registro_repository.dart';
import 'services/backend_api_service.dart';
import 'services/location_service.dart';
import 'services/preferences_service.dart';
import 'services/weather_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  final prefs = await SharedPreferences.getInstance();

  final preferencesController = PreferencesController(
    PreferencesService(prefs),
  );

  final backendApiService = BackendApiService(
    baseUrl: config.apiBaseUrl,
  );
  await backendApiService.init();

  RegistroRepository repository;

  if (config.useSupabase) {
    await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabasePublishableKey,
    );
    repository = SupabaseRegistroRepository(Supabase.instance.client);
  } else if (config.demoMode) {
    repository = DemoRegistroRepository();
  } else {
    repository = BackendRestRegistroRepository(backendApiService);
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<AppConfig>.value(value: config),
        Provider<BackendApiService>.value(value: backendApiService),
        ChangeNotifierProvider<PreferencesController>.value(
          value: preferencesController,
        ),
        Provider<RegistroRepository>.value(value: repository),
        Provider<LocationService>(
          create: (providerContext) =>
              const LocationService(),
        ),
        Provider<WeatherService>(
          create: (providerContext) =>
              const WeatherService(),
        ),
        ChangeNotifierProvider<ContextController>(
          create: (providerContext) {
            return ContextController(
              locationService:
                  providerContext.read<LocationService>(),
              weatherService:
                  providerContext.read<WeatherService>(),
            );
          },
        ),
      ],
      child: const ProyectoFinalApp(),
    ),
  );
}

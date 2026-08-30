import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  PreferencesService(this.preferences);

  final SharedPreferences preferences;

  static const String darkModeKey = 'dark_mode';
  static const String nameKey = 'student_name';
  static const String sucursalKey = 'sucursal_activa';

  bool getDarkMode() => preferences.getBool(darkModeKey) ?? false;
  String getName() => preferences.getString(nameKey) ?? '';
  String getSucursal() => preferences.getString(sucursalKey) ?? '';

  Future<void> setDarkMode(bool value) {
    return preferences.setBool(darkModeKey, value);
  }

  Future<void> setName(String value) {
    return preferences.setString(nameKey, value.trim());
  }

  Future<void> setSucursal(String value) {
    return preferences.setString(sucursalKey, value.trim());
  }
}

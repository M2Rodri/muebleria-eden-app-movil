import 'package:flutter/material.dart';

import '../services/preferences_service.dart';

class PreferencesController extends ChangeNotifier {
  PreferencesController(this.service) {
    _darkMode = service.getDarkMode();
    _name = service.getName();
    _sucursal = service.getSucursal();
  }

  final PreferencesService service;

  bool _darkMode = false;
  String _name = '';
  String _sucursal = '';

  bool get darkMode => _darkMode;
  String get name => _name;
  String get sucursal => _sucursal;

  ThemeMode get themeMode =>
      _darkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    await service.setDarkMode(value);
  }

  Future<void> setName(String value) async {
    _name = value.trim();
    notifyListeners();
    await service.setName(_name);
  }

  Future<void> setSucursal(String value) async {
    _sucursal = value.trim();
    notifyListeners();
    await service.setSucursal(_sucursal);
  }
}

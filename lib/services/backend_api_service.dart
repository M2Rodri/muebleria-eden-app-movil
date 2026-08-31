import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio de cliente REST para comunicación con el backend Spring Boot.
/// Maneja autenticación JWT, estadísticas del dashboard, ventas, productos y alertas.
class BackendApiService {
  BackendApiService({
    required this.baseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  String? _jwtToken;
  Map<String, dynamic>? _currentUser;

  static const String _keyToken = 'backend_jwt_token';
  static const String _keyUser = 'backend_user_json';

  String? get token => _jwtToken;
  bool get isAuthenticated => _jwtToken != null && _jwtToken!.isNotEmpty;
  Map<String, dynamic>? get currentUser => _currentUser;

  /// Inicializa cargando el token guardado en SharedPreferences
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _jwtToken = prefs.getString(_keyToken);
      final userStr = prefs.getString(_keyUser);
      if (userStr != null) {
        _currentUser = jsonDecode(userStr) as Map<String, dynamic>;
      }
    } catch (_) {}
  }

  Map<String, String> _headers({bool withAuth = true}) {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
    };
    if (withAuth && _jwtToken != null && _jwtToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_jwtToken';
    }
    return headers;
  }

  /// Verifica si el backend está activo y respondiendo
  Future<bool> checkHealth() async {
    try {
      final uri = Uri.parse('$baseUrl/api/auth/test');
      final response = await _client.get(uri).timeout(
        const Duration(seconds: 4),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Inicia sesión con correo y contraseña contra Spring Boot
  Future<Map<String, dynamic>> login(String email, String password) async {
    final uri = Uri.parse('$baseUrl/api/auth/login');
    final response = await _client.post(
      uri,
      headers: _headers(withAuth: false),
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      _jwtToken = data['token']?.toString();
      _currentUser = data;

      final prefs = await SharedPreferences.getInstance();
      if (_jwtToken != null) {
        await prefs.setString(_keyToken, _jwtToken!);
      }
      await prefs.setString(_keyUser, jsonEncode(data));
      return data;
    } else {
      throw Exception(
        response.body.isNotEmpty
            ? response.body
            : 'Error de autenticación (${response.statusCode})',
      );
    }
  }

  /// Cierra sesión y limpia el token JWT local
  Future<void> logout() async {
    _jwtToken = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUser);
  }

  /// Obtiene estadísticas consolidadas del Dashboard
  Future<Map<String, dynamic>> getDashboardStats() async {
    final uri = Uri.parse('$baseUrl/api/dashboard/estadisticas');
    final response = await _client.get(uri, headers: _headers());
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Error al obtener estadísticas (${response.statusCode})');
  }

  /// Lista las ventas realizadas en el día actual
  Future<List<dynamic>> getVentasDelDia() async {
    final uri = Uri.parse('$baseUrl/api/ventas/del-dia');
    final response = await _client.get(uri, headers: _headers());
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Error al obtener ventas del día (${response.statusCode})');
  }

  /// Lista todas las ventas registradas
  Future<List<dynamic>> getVentas() async {
    final uri = Uri.parse('$baseUrl/api/ventas');
    final response = await _client.get(uri, headers: _headers());
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Error al obtener listado de ventas (${response.statusCode})');
  }

  /// Registra una nueva venta directa en el backend
  Future<Map<String, dynamic>> createVentaDirecta(
    Map<String, dynamic> ventaRequest, {
    int? userId,
  }) async {
    final actualUserId = userId ?? _currentUser?['id'] ?? 1;
    final uri = Uri.parse('$baseUrl/api/ventas?idUsuario=$actualUserId');
    final response = await _client.post(
      uri,
      headers: _headers(),
      body: jsonEncode(ventaRequest),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Error al registrar venta (${response.statusCode}): ${response.body}');
  }

  /// Lista todos los productos disponibles en catálogo
  Future<List<dynamic>> getProductos() async {
    final uri = Uri.parse('$baseUrl/api/productos');
    final response = await _client.get(uri, headers: _headers());
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Error al obtener productos (${response.statusCode})');
  }

  /// Lista alertas de inventario crítico
  Future<List<dynamic>> getAlertasInventario() async {
    final uri = Uri.parse('$baseUrl/api/inventario/alertas');
    final response = await _client.get(uri, headers: _headers());
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    return <dynamic>[];
  }
}

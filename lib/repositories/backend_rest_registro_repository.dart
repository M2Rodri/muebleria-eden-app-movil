import '../models/context_snapshot.dart';
import '../models/registro.dart';
import '../models/weather_snapshot.dart';
import '../services/backend_api_service.dart';
import 'demo_registro_repository.dart';
import 'registro_repository.dart';

/// Repositorio que consume la API REST del backend central Spring Boot
/// y transforma las ventas reales a la entidad de dominio Registro.
class BackendRestRegistroRepository implements RegistroRepository {
  BackendRestRegistroRepository(this._apiService);

  final BackendApiService _apiService;
  final List<Registro> _localCache = <Registro>[];

  @override
  Future<List<Registro>> fetchAll() async {
    try {
      final jsonList = await _apiService.getVentas();
      final items = <Registro>[];

      for (final raw in jsonList) {
        if (raw is Map<String, dynamic>) {
          // Extraer nombres de productos desde los detalles
          String desc = '';
          if (raw['detalles'] is List) {
            final list = raw['detalles'] as List;
            desc = list
                .map((d) => d is Map ? (d['nombreProducto'] ?? '') : '')
                .where((s) => s.toString().isNotEmpty)
                .join(', ');
          }
          if (desc.isEmpty) {
            desc = 'Cama / Colchón (${raw['metodoPago'] ?? 'Venta Directa'})';
          }

          final estadoStr = (raw['estado'] ?? 'PENDIENTE_PAGO')
              .toString()
              .toUpperCase();
          String estado = 'pendiente';
          if (estadoStr.contains('COMPLETADA') || estadoStr.contains('ENTREGADO')) {
            estado = 'entregado';
          } else if (estadoStr.contains('CAMINO') || estadoStr.contains('ENVIO')) {
            estado = 'en_camino';
          }

          items.add(
            Registro(
              id: raw['id']?.toString(),
              titulo: raw['nombreCliente']?.toString() ?? 'Cliente Mostrador',
              descripcion: desc,
              estado: estado,
              monto: (raw['montoTotal'] as num?)?.toDouble() ?? 0.0,
              telefono: raw['telefonoCliente']?.toString() ?? '700-12345',
              createdAt: DateTime.tryParse(raw['fechaVenta']?.toString() ?? '') ??
                  DateTime.now(),
              contexto: ContextSnapshot(
                latitude: -17.7840,
                longitude: -63.1812,
                weather: const WeatherSnapshot(
                  temperatureC: 28.5,
                  weatherCode: 0,
                  summary: 'Despejado (Santa Cruz)',
                ),
                capturedAt: DateTime.now(),
                source: 'backend_api',
              ),
            ),
          );
        }
      }

      _localCache.clear();
      _localCache.addAll(items);
      return items;
    } catch (_) {
      // Si el backend aún no tiene ventas o no está disponible, retorna la caché o demo
      if (_localCache.isNotEmpty) return _localCache;
      final demoItems = await DemoRegistroRepository().fetchAll();
      _localCache.addAll(demoItems);
      return demoItems;
    }
  }

  @override
  Future<void> create(Registro registro) async {
    try {
      final requestBody = {
        'nombreCliente': registro.titulo,
        'telefonoCliente': registro.telefono ?? '',
        'requiereEnvio': true,
        'observaciones': registro.descripcion,
        'subtotal': registro.monto ?? 0.0,
        'descuento': 0.0,
        'montoTotal': registro.monto ?? 0.0,
      };
      await _apiService.createVentaDirecta(requestBody);
      _localCache.insert(0, registro);
    } catch (_) {
      _localCache.insert(0, registro);
    }
  }

  @override
  Future<void> update(Registro registro) async {
    final index = _localCache.indexWhere((r) => r.id == registro.id);
    if (index != -1) {
      _localCache[index] = registro;
    }
  }

  @override
  Future<void> delete(String id) async {
    _localCache.removeWhere((r) => r.id == id);
  }
}

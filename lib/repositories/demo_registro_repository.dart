import '../models/registro.dart';
import 'registro_repository.dart';

/// Repositorio en memoria con datos reales de Mueblería Edén.
/// Funciona 100% offline — perfecto para modo DEMO y para la defensa.
class DemoRegistroRepository implements RegistroRepository {
  final List<Registro> _items = <Registro>[
    Registro(
      id: 'eden-1',
      titulo: 'Carlos Méndez',
      descripcion: 'Colchón Ortopédico 2 Plazas + Protector de colchón',
      estado: 'entregado',
      monto: 1850.0,
      precioOriginal: 1850.0,
      descuento: 0.0,
      metodoPago: 'Efectivo',
      telefono: '77812345',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    Registro(
      id: 'eden-2',
      titulo: 'Rosa Vargas',
      descripcion: 'Cama Box Spring King + 2 Almohadas Memory Foam',
      estado: 'en_camino',
      monto: 3100.0,
      precioOriginal: 3860.0,
      descuento: 760.0,
      metodoPago: 'Transferencia',
      telefono: '76543210',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    Registro(
      id: 'eden-3',
      titulo: 'Luis Torrico',
      descripcion: 'Cama Box 2 Plazas + Colchón Ortopédico 2 Plazas',
      estado: 'pendiente',
      monto: 3440.0,
      precioOriginal: 4050.0,
      descuento: 610.0,
      metodoPago: 'QR Simple',
      telefono: '71234567',
      createdAt: DateTime.now().subtract(const Duration(minutes: 20)),
    ),
    Registro(
      id: 'eden-4',
      titulo: 'Ana Suárez',
      descripcion: 'Juego de Sábanas 300 Hilos + Protector de Colchón',
      estado: 'pendiente',
      monto: 340.0,
      precioOriginal: 340.0,
      descuento: 0.0,
      metodoPago: 'Efectivo',
      telefono: '78965412',
      createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
    Registro(
      id: 'eden-5',
      titulo: 'Mario Pedraza',
      descripcion: 'Colchón Semidoble Espuma HR',
      estado: 'entregado',
      monto: 950.0,
      precioOriginal: 950.0,
      descuento: 0.0,
      metodoPago: 'Efectivo',
      telefono: '79001122',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
  ];

  Future<void> _delay() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  @override
  Future<List<Registro>> fetchAll() async {
    await _delay();
    return List<Registro>.unmodifiable(_items);
  }

  @override
  Future<void> create(Registro registro) async {
    await _delay();
    _items.insert(
      0,
      registro.copyWith(
        id: 'eden-${DateTime.now().microsecondsSinceEpoch}',
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> update(Registro registro) async {
    await _delay();
    final index = _items.indexWhere((item) => item.id == registro.id);
    if (index < 0) {
      throw StateError('Venta no encontrada en el registro.');
    }
    _items[index] = registro;
  }

  @override
  Future<void> delete(String id) async {
    await _delay();
    _items.removeWhere((item) => item.id == id);
  }
}

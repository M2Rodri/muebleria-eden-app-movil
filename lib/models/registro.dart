import 'context_snapshot.dart';

/// Representa una venta con entrega a domicilio de Mueblería Edén.
/// Estados: 'pendiente' | 'en_camino' | 'entregado'
class Registro {
  const Registro({
    this.id,
    required this.titulo,       // Nombre del cliente
    required this.descripcion,  // Producto(s) vendido(s)
    required this.estado,       // pendiente | en_camino | entregado
    this.monto,                 // Monto total en Bs.
    this.telefono,              // Teléfono del cliente
    this.metodoPago = 'Efectivo',
    this.descuento = 0.0,
    this.precioOriginal,
    this.createdAt,
    this.contexto,              // Coordenadas GPS del domicilio
  });

  final String? id;
  final String titulo;
  final String descripcion;
  final String estado;
  final double? monto;
  final String? telefono;
  final String metodoPago;
  final double descuento;
  final double? precioOriginal;
  final DateTime? createdAt;
  final ContextSnapshot? contexto;

  factory Registro.fromMap(Map<String, dynamic> map) {
    return Registro(
      id: map['id']?.toString(),
      titulo: map['titulo']?.toString() ?? '',
      descripcion: map['descripcion']?.toString() ?? '',
      estado: map['estado']?.toString() ?? 'pendiente',
      monto: (map['monto'] as num?)?.toDouble(),
      telefono: map['telefono']?.toString(),
      metodoPago: map['metodo_pago']?.toString() ?? 'Efectivo',
      descuento: (map['descuento'] as num?)?.toDouble() ?? 0.0,
      precioOriginal: (map['precio_original'] as num?)?.toDouble(),
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? ''),
      contexto: ContextSnapshot.tryFromDatabase(map),
    );
  }

  Map<String, dynamic> toInsertMap(String userId) {
    final data = <String, dynamic>{
      'user_id': userId,
      'titulo': titulo.trim(),
      'descripcion': descripcion.trim(),
      'estado': estado,
      if (monto != null) 'monto': monto,
      if (telefono != null && telefono!.trim().isNotEmpty)
        'telefono': telefono!.trim(),
      'metodo_pago': metodoPago,
      'descuento': descuento,
      if (precioOriginal != null) 'precio_original': precioOriginal,
    };

    if (contexto != null) {
      data.addAll(contexto!.toDatabaseMap());
    }
    return data;
  }

  Map<String, dynamic> toUpdateMap() {
    final data = <String, dynamic>{
      'titulo': titulo.trim(),
      'descripcion': descripcion.trim(),
      'estado': estado,
      if (monto != null) 'monto': monto,
      if (telefono != null && telefono!.trim().isNotEmpty)
        'telefono': telefono!.trim(),
      'metodo_pago': metodoPago,
      'descuento': descuento,
      if (precioOriginal != null) 'precio_original': precioOriginal,
    };

    if (contexto != null) {
      data.addAll({
        'latitude': contexto?.latitude,
        'longitude': contexto?.longitude,
        'temperature_c': contexto?.weather.temperatureC,
        'weather_code': contexto?.weather.weatherCode,
        'weather_summary': contexto?.weather.summary,
        'context_source': contexto?.source,
        'context_captured_at': contexto?.capturedAt.toUtc().toIso8601String(),
      });
    }
    return data;
  }

  Registro copyWith({
    String? id,
    String? titulo,
    String? descripcion,
    String? estado,
    double? monto,
    String? telefono,
    String? metodoPago,
    double? descuento,
    double? precioOriginal,
    DateTime? createdAt,
    ContextSnapshot? contexto,
  }) {
    return Registro(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      estado: estado ?? this.estado,
      monto: monto ?? this.monto,
      telefono: telefono ?? this.telefono,
      metodoPago: metodoPago ?? this.metodoPago,
      descuento: descuento ?? this.descuento,
      precioOriginal: precioOriginal ?? this.precioOriginal,
      createdAt: createdAt ?? this.createdAt,
      contexto: contexto ?? this.contexto,
    );
  }
}

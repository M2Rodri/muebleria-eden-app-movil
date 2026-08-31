/// Modelo de Promoción inspirado en la entidad Promocion del sistema central (ProyectoSistemaVenta)
class PromocionProducto {
  const PromocionProducto({
    required this.id,
    required this.nombre,
    required this.sku,
    required this.precioOriginal,
    required this.categoria,
    this.imagenUrl = '',
  });

  final int id;
  final String nombre;
  final String sku;
  final double precioOriginal;
  final String categoria;
  final String imagenUrl;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'nombre': nombre,
      'sku': sku,
      'precioOriginal': precioOriginal,
      'categoria': categoria,
      'imagenUrl': imagenUrl,
    };
  }

  factory PromocionProducto.fromMap(Map<String, dynamic> map) {
    return PromocionProducto(
      id: (map['id'] as num?)?.toInt() ?? 0,
      nombre: map['nombre']?.toString() ?? '',
      sku: map['sku']?.toString() ?? '',
      precioOriginal: (map['precioOriginal'] as num?)?.toDouble() ?? 0.0,
      categoria: map['categoria']?.toString() ?? '',
      imagenUrl: map['imagenUrl']?.toString() ?? '',
    );
  }
}

class Promocion {
  const Promocion({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.descuento,
    required this.fechaInicio,
    required this.fechaFin,
    this.activo = true,
    this.productos = const <PromocionProducto>[],
  });

  final String id;
  final String nombre;
  final String descripcion;
  final double descuento; // Porcentaje (ej. 15.0 = 15%)
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final bool activo;
  final List<PromocionProducto> productos;

  /// Lógica de vigencia oficial idéntica a ProyectoSistemaVenta (Promocion.java)
  bool get estaVigente {
    final now = DateTime.now();
    final hoy = DateTime(now.year, now.month, now.day);
    final inicio = DateTime(fechaInicio.year, fechaInicio.month, fechaInicio.day);
    final fin = DateTime(fechaFin.year, fechaFin.month, fechaFin.day, 23, 59, 59);
    return activo && !hoy.isBefore(inicio) && !hoy.isAfter(fin);
  }

  /// Estado legible de la promoción
  String get estadoLabel {
    if (!activo) return 'Desactivada';
    final now = DateTime.now();
    final hoy = DateTime(now.year, now.month, now.day);
    final inicio = DateTime(fechaInicio.year, fechaInicio.month, fechaInicio.day);
    final fin = DateTime(fechaFin.year, fechaFin.month, fechaFin.day, 23, 59, 59);

    if (hoy.isBefore(inicio)) return 'Próxima';
    if (hoy.isAfter(fin)) return 'Vencida';
    return 'Vigente';
  }

  /// Calcula el precio con el descuento aplicado
  double calcularPrecioDescuento(double precioOriginal) {
    if (descuento <= 0) return precioOriginal;
    final res = precioOriginal * (1 - (descuento / 100));
    return res < 0 ? 0 : res;
  }

  /// Días restantes para el fin de la promoción
  int get diasRestantes {
    final now = DateTime.now();
    final fin = DateTime(fechaFin.year, fechaFin.month, fechaFin.day);
    return fin.difference(now).inDays;
  }

  Promocion copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    double? descuento,
    DateTime? fechaInicio,
    DateTime? fechaFin,
    bool? activo,
    List<PromocionProducto>? productos,
  }) {
    return Promocion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      descuento: descuento ?? this.descuento,
      fechaInicio: fechaInicio ?? this.fechaInicio,
      fechaFin: fechaFin ?? this.fechaFin,
      activo: activo ?? this.activo,
      productos: productos ?? this.productos,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'descuento': descuento,
      'fechaInicio': fechaInicio.toIso8601String(),
      'fechaFin': fechaFin.toIso8601String(),
      'activo': activo,
      'productos': productos.map((p) => p.toMap()).toList(),
    };
  }

  factory Promocion.fromMap(Map<String, dynamic> map) {
    return Promocion(
      id: map['id']?.toString() ?? '',
      nombre: map['nombre']?.toString() ?? '',
      descripcion: map['descripcion']?.toString() ?? '',
      descuento: (map['descuento'] as num?)?.toDouble() ?? 0.0,
      fechaInicio: DateTime.tryParse(map['fechaInicio']?.toString() ?? '') ?? DateTime.now(),
      fechaFin: DateTime.tryParse(map['fechaFin']?.toString() ?? '') ?? DateTime.now().add(const Duration(days: 7)),
      activo: map['activo'] as bool? ?? true,
      productos: (map['productos'] as List<dynamic>?)
              ?.map((e) => PromocionProducto.fromMap(e as Map<String, dynamic>))
              .toList() ??
          const <PromocionProducto>[],
    );
  }
}

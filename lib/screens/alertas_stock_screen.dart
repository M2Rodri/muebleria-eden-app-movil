import 'package:flutter/material.dart';

/// Modelo simple de producto con stock para uso interno de esta pantalla.
class _ProductoStock {
  const _ProductoStock({
    required this.nombre,
    required this.stockActual,
    required this.stockMinimo,
    required this.categoria,
    required this.icono,
    required this.precio,
  });

  final String nombre;
  final int stockActual;
  final int stockMinimo;
  final String categoria;
  final IconData icono;
  final double precio;

  bool get enAlerta => stockActual <= stockMinimo;
  bool get critico => stockActual == 0;

  double get porcentaje =>
      stockMinimo == 0 ? 1.0 : (stockActual / (stockMinimo * 2)).clamp(0.0, 1.0);
}

class AlertasStockScreen extends StatefulWidget {
  const AlertasStockScreen({super.key});

  @override
  State<AlertasStockScreen> createState() => _AlertasStockScreenState();
}

class _AlertasStockScreenState extends State<AlertasStockScreen> {
  // Inventario de ejemplo de Muebleria Eden
  final List<_ProductoStock> _inventario = const <_ProductoStock>[
    _ProductoStock(
      nombre: 'Cama Box Spring King',
      stockActual: 1,
      stockMinimo: 2,
      categoria: 'Camas',
      icono: Icons.bed,
      precio: 3500.0,
    ),
    _ProductoStock(
      nombre: 'Cama Box 2 Plazas',
      stockActual: 3,
      stockMinimo: 2,
      categoria: 'Camas',
      icono: Icons.bed,
      precio: 2200.0,
    ),
    _ProductoStock(
      nombre: 'Cama Box Semidoble',
      stockActual: 0,
      stockMinimo: 2,
      categoria: 'Camas',
      icono: Icons.bed,
      precio: 1350.0,
    ),
    _ProductoStock(
      nombre: 'Colchon Ortopedico King',
      stockActual: 2,
      stockMinimo: 3,
      categoria: 'Colchones',
      icono: Icons.airline_seat_flat,
      precio: 2800.0,
    ),
    _ProductoStock(
      nombre: 'Colchon Ortopedico 2 Plazas',
      stockActual: 4,
      stockMinimo: 3,
      categoria: 'Colchones',
      icono: Icons.airline_seat_flat,
      precio: 1850.0,
    ),
    _ProductoStock(
      nombre: 'Colchon Memory Foam 2 Plazas',
      stockActual: 1,
      stockMinimo: 2,
      categoria: 'Colchones',
      icono: Icons.airline_seat_flat,
      precio: 2400.0,
    ),
    _ProductoStock(
      nombre: 'Colchon Semidoble Espuma HR',
      stockActual: 5,
      stockMinimo: 3,
      categoria: 'Colchones',
      icono: Icons.airline_seat_flat,
      precio: 950.0,
    ),
    _ProductoStock(
      nombre: 'Almohada Memory Foam',
      stockActual: 2,
      stockMinimo: 5,
      categoria: 'Accesorios',
      icono: Icons.spa_outlined,
      precio: 180.0,
    ),
    _ProductoStock(
      nombre: 'Protector de Colchon Impermeable',
      stockActual: 0,
      stockMinimo: 4,
      categoria: 'Accesorios',
      icono: Icons.shield_outlined,
      precio: 120.0,
    ),
    _ProductoStock(
      nombre: 'Juego de Sabanas King 400H',
      stockActual: 6,
      stockMinimo: 5,
      categoria: 'Accesorios',
      icono: Icons.local_laundry_service_outlined,
      precio: 320.0,
    ),
    _ProductoStock(
      nombre: 'Frazada Sherpa King',
      stockActual: 3,
      stockMinimo: 4,
      categoria: 'Accesorios',
      icono: Icons.dry_cleaning_outlined,
      precio: 240.0,
    ),
  ];

  bool _soloAlertas = true;

  List<_ProductoStock> get _filtrados =>
      _soloAlertas ? _inventario.where((p) => p.enAlerta).toList() : _inventario;

  @override
  Widget build(BuildContext context) {
    final alertas = _inventario.where((p) => p.enAlerta).toList();
    final criticos = alertas.where((p) => p.critico).length;
    final filtrados = _filtrados;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas de Stock'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(_soloAlertas ? 'Solo alertas' : 'Todos'),
              selected: _soloAlertas,
              onSelected: (v) => setState(() => _soloAlertas = v),
              avatar: Icon(
                _soloAlertas ? Icons.warning_amber : Icons.list,
                size: 16,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          // Resumen superior
          Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.errorContainer.withAlpha(100),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: <Widget>[
                const Icon(Icons.inventory_2_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${alertas.length} producto(s) por reponer'
                        '${criticos > 0 ? '  -  $criticos SIN STOCK' : ''}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: criticos > 0
                              ? Theme.of(context).colorScheme.error
                              : null,
                        ),
                      ),
                      const Text(
                        'Inventario actualizado - modo DEMO',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Lista de productos
          Expanded(
            child: filtrados.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.check_circle_outline,
                            size: 64, color: Colors.green),
                        SizedBox(height: 12),
                        Text(
                          'Todos los productos estan dentro del stock minimo.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                    itemCount: filtrados.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final p = filtrados[index];
                      return _ProductoStockCard(producto: p);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// Tarjeta individual de producto
class _ProductoStockCard extends StatelessWidget {
  const _ProductoStockCard({required this.producto});

  final _ProductoStock producto;

  Color _colorEstado(BuildContext context) {
    if (producto.critico) return Theme.of(context).colorScheme.error;
    if (producto.enAlerta) return Colors.orange;
    return Colors.green;
  }

  String get _etiqueta {
    if (producto.critico) return 'SIN STOCK';
    if (producto.enAlerta) return 'BAJO STOCK';
    return 'OK';
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorEstado(context);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: producto.enAlerta ? color.withAlpha(180) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: color.withAlpha(40),
                  child: Icon(producto.icono, color: color, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        producto.nombre,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        producto.categoria,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(
                    _etiqueta,
                    style: TextStyle(
                      fontSize: 11,
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: color.withAlpha(30),
                  side: BorderSide(color: color.withAlpha(80)),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: producto.porcentaje,
                minHeight: 8,
                backgroundColor: Colors.grey.withAlpha(60),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Stock actual: ${producto.stockActual} u.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  'Minimo: ${producto.stockMinimo} u.  -  Bs. ${producto.precio.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            if (producto.enAlerta) ...<Widget>[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.shopping_cart_outlined, size: 14, color: color),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        producto.critico
                            ? 'Reabastecer urgente - no hay unidades disponibles.'
                            : 'Considerar reabastecimiento pronto '
                                '(faltan ${producto.stockMinimo - producto.stockActual} u. para el minimo).',
                        style: TextStyle(fontSize: 12, color: color),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Producto del catálogo de Mueblería Edén
class _Producto {
  const _Producto({
    required this.nombre,
    required this.precio,
    required this.descripcion,
    required this.categoria,
    required this.icono,
  });

  final String nombre;
  final double precio;
  final String descripcion;
  final String categoria;
  final IconData icono;
}

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  static const List<_Producto> _productos = <_Producto>[
    // ── Camas ─────────────────────────────────────────────
    _Producto(
      nombre: 'Cama Box Spring King',
      precio: 3500.0,
      descripcion: '2.00 × 1.90 m · Madera maciza · Incluye base y cabecero',
      categoria: 'Camas',
      icono: Icons.bed,
    ),
    _Producto(
      nombre: 'Cama Box 2 Plazas',
      precio: 2200.0,
      descripcion: '1.90 × 1.40 m · Madera tornillo · Base tapizada',
      categoria: 'Camas',
      icono: Icons.bed,
    ),
    _Producto(
      nombre: 'Cama Box 1.5 Plazas',
      precio: 1600.0,
      descripcion: '1.90 × 1.05 m · Madera · Ideal para habitación individual',
      categoria: 'Camas',
      icono: Icons.bed,
    ),
    _Producto(
      nombre: 'Cama Box Semidoble',
      precio: 1350.0,
      descripcion: '1.90 × 1.20 m · Madera · Base con cajones incluidos',
      categoria: 'Camas',
      icono: Icons.bed,
    ),
    // ── Colchones ─────────────────────────────────────────
    _Producto(
      nombre: 'Colchón Ortopédico King',
      precio: 2800.0,
      descripcion: '2.00 × 1.90 m · Resortes ensacados · 30 cm espesor',
      categoria: 'Colchones',
      icono: Icons.airline_seat_flat,
    ),
    _Producto(
      nombre: 'Colchón Ortopédico 2 Plazas',
      precio: 1850.0,
      descripcion: '1.90 × 1.40 m · Resortes y espuma HR · Anti-ácaros',
      categoria: 'Colchones',
      icono: Icons.airline_seat_flat,
    ),
    _Producto(
      nombre: 'Colchón Semidoble Espuma HR',
      precio: 950.0,
      descripcion: '1.90 × 1.20 m · Alta densidad · Garantía 5 años',
      categoria: 'Colchones',
      icono: Icons.airline_seat_flat,
    ),
    _Producto(
      nombre: 'Colchón Memory Foam 2 Plazas',
      precio: 2400.0,
      descripcion: '1.90 × 1.40 m · Viscoelástico · Certificado Oeko-Tex',
      categoria: 'Colchones',
      icono: Icons.airline_seat_flat,
    ),
    // ── Accesorios ────────────────────────────────────────
    _Producto(
      nombre: 'Almohada Memory Foam',
      precio: 180.0,
      descripcion: 'Viscoelástica · Funda lavable · Ajuste cervical',
      categoria: 'Accesorios',
      icono: Icons.spa_outlined,
    ),
    _Producto(
      nombre: 'Protector de Colchón Impermeable',
      precio: 120.0,
      descripcion: 'Elástico · Lavable a 60°C · Tallas: 1.5, S/D y King',
      categoria: 'Accesorios',
      icono: Icons.shield_outlined,
    ),
    _Producto(
      nombre: 'Juego de Sábanas King 400H',
      precio: 320.0,
      descripcion: '100% algodón · 400 hilos · Incluye fundas de almohada',
      categoria: 'Accesorios',
      icono: Icons.local_laundry_service_outlined,
    ),
    _Producto(
      nombre: 'Frazada Sherpa King',
      precio: 240.0,
      descripcion: 'Polar suave · 2.20 × 2.40 m · Varios colores',
      categoria: 'Accesorios',
      icono: Icons.dry_cleaning_outlined,
    ),
  ];

  String _categoriaActiva = 'Todos';
  String _busqueda = '';
  final TextEditingController _busquedaCtrl = TextEditingController();

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  List<_Producto> get _filtrados {
    return _productos.where((p) {
      final matchCat =
          _categoriaActiva == 'Todos' || p.categoria == _categoriaActiva;
      final q = _busqueda.trim().toLowerCase();
      final matchQ = q.isEmpty ||
          p.nombre.toLowerCase().contains(q) ||
          p.descripcion.toLowerCase().contains(q);
      return matchCat && matchQ;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final categorias = <String>['Todos', 'Camas', 'Colchones', 'Accesorios'];
    final filtrados = _filtrados;

    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo de Productos')),
      body: Column(
        children: <Widget>[
          // ── Buscador ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _busquedaCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar producto...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busqueda.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _busquedaCtrl.clear();
                          setState(() => _busqueda = '');
                        },
                      )
                    : null,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (v) => setState(() => _busqueda = v),
            ),
          ),

          // ── Chips de categoría ────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: categorias.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _categoriaActiva == cat,
                    onSelected: (s) {
                      if (s) setState(() => _categoriaActiva = cat);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),

          // ── Lista de productos ────────────────────────────
          Expanded(
            child: filtrados.isEmpty
                ? const Center(
                    child: Text('Sin productos para esta búsqueda.'))
                : ListView.separated(
                    padding:
                        const EdgeInsets.fromLTRB(16, 12, 16, 20),
                    itemCount: filtrados.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final p = filtrados[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Icon(p.icono, size: 20),
                          ),
                          title: Text(
                            p.nombre,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                p.descripcion,
                                style: const TextStyle(fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Bs. ${p.precio.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: Chip(
                            label: Text(
                              p.categoria,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

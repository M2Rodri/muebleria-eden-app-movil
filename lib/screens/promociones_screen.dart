import 'package:flutter/material.dart';
import '../models/promocion.dart';
import '../widgets/product_image_widget.dart';

class PromocionesScreen extends StatefulWidget {
  const PromocionesScreen({super.key});

  @override
  State<PromocionesScreen> createState() => _PromocionesScreenState();
}

class _PromocionesScreenState extends State<PromocionesScreen> {
  // Catálogo base de productos disponibles para asociar a promociones con imágenes reales
  static const List<PromocionProducto> _catalogoDisponible = <PromocionProducto>[
    PromocionProducto(
      id: 1,
      nombre: 'Cama Box Spring King',
      sku: 'CAM-BS-KING-01',
      precioOriginal: 3500.0,
      categoria: 'Camas',
      imagenUrl: 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=500&auto=format&fit=crop&q=80',
    ),
    PromocionProducto(
      id: 2,
      nombre: 'Cama Box 2 Plazas',
      sku: 'CAM-BX-2P-02',
      precioOriginal: 2200.0,
      categoria: 'Camas',
      imagenUrl: 'https://images.unsplash.com/photo-1540518614846-7ede433c4570?w=500&auto=format&fit=crop&q=80',
    ),
    PromocionProducto(
      id: 3,
      nombre: 'Cama Box 1.5 Plazas',
      sku: 'CAM-BX-15P-03',
      precioOriginal: 1600.0,
      categoria: 'Camas',
      imagenUrl: 'https://images.unsplash.com/photo-1616046229478-9901c5536a45?w=500&auto=format&fit=crop&q=80',
    ),
    PromocionProducto(
      id: 4,
      nombre: 'Cama Box Semidoble',
      sku: 'CAM-BX-SD-04',
      precioOriginal: 1350.0,
      categoria: 'Camas',
      imagenUrl: 'https://images.unsplash.com/photo-1598928506311-c55ded91a20c?w=500&auto=format&fit=crop&q=80',
    ),
    PromocionProducto(
      id: 5,
      nombre: 'Colchón Ortopédico King',
      sku: 'COL-ORT-KG-01',
      precioOriginal: 2800.0,
      categoria: 'Colchones',
      imagenUrl: 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=500&auto=format&fit=crop&q=80',
    ),
    PromocionProducto(
      id: 6,
      nombre: 'Colchón Ortopédico 2 Plazas',
      sku: 'COL-ORT-2P-02',
      precioOriginal: 1850.0,
      categoria: 'Colchones',
      imagenUrl: 'https://images.unsplash.com/photo-1582582621959-48d27397dc69?w=500&auto=format&fit=crop&q=80',
    ),
    PromocionProducto(
      id: 7,
      nombre: 'Colchón Semidoble Espuma HR',
      sku: 'COL-SEM-HR-03',
      precioOriginal: 950.0,
      categoria: 'Colchones',
      imagenUrl: 'https://images.unsplash.com/photo-1629949009765-40f75053f3e5?w=500&auto=format&fit=crop&q=80',
    ),
    PromocionProducto(
      id: 8,
      nombre: 'Colchón Memory Foam 2 Plazas',
      sku: 'COL-MEM-2P-04',
      precioOriginal: 2400.0,
      categoria: 'Colchones',
      imagenUrl: 'https://images.unsplash.com/photo-1631049552057-403cdb8f0658?w=500&auto=format&fit=crop&q=80',
    ),
    PromocionProducto(
      id: 9,
      nombre: 'Almohada Memory Foam',
      sku: 'ACC-ALM-MEM-01',
      precioOriginal: 180.0,
      categoria: 'Accesorios',
      imagenUrl: 'https://images.unsplash.com/photo-1584100936595-c0654b55a2e2?w=500&auto=format&fit=crop&q=80',
    ),
    PromocionProducto(
      id: 10,
      nombre: 'Protector de Colchón Impermeable',
      sku: 'ACC-PROT-IMP-02',
      precioOriginal: 120.0,
      categoria: 'Accesorios',
      imagenUrl: 'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?w=500&auto=format&fit=crop&q=80',
    ),
    PromocionProducto(
      id: 11,
      nombre: 'Juego de Sábanas King 400H',
      sku: 'ACC-SAB-KG-03',
      precioOriginal: 320.0,
      categoria: 'Accesorios',
      imagenUrl: 'https://images.unsplash.com/photo-1616627547584-bf28cee262db?w=500&auto=format&fit=crop&q=80',
    ),
    PromocionProducto(
      id: 12,
      nombre: 'Frazada Sherpa King',
      sku: 'ACC-FRAZ-KG-04',
      precioOriginal: 240.0,
      categoria: 'Accesorios',
      imagenUrl: 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=500&auto=format&fit=crop&q=80',
    ),
  ];

  // Lista de promociones precargadas sincronizadas con la lógica del sistema
  late List<Promocion> _promociones;
  String _filtroActivo = 'Todas';
  String _busqueda = '';
  final TextEditingController _busquedaCtrl = TextEditingController();

  static const Color verdeOscuro = Color(0xFF1B3B2B);
  static const Color colorFondo = Color(0xFFF9F8F5);

  @override
  void initState() {
    super.initState();
    final hoy = DateTime.now();
    _promociones = <Promocion>[
      Promocion(
        id: 'promo-1',
        nombre: 'Semana del Descanso Ortopédico',
        descripcion: 'Descuento especial en combos de descanso King y colchones ortopédicos para Santa Cruz.',
        descuento: 20.0,
        fechaInicio: hoy.subtract(const Duration(days: 3)),
        fechaFin: hoy.add(const Duration(days: 10)),
        activo: true,
        productos: <PromocionProducto>[
          _catalogoDisponible[0], // Cama Box Spring King
          _catalogoDisponible[4], // Colchón Ortopédico King
          _catalogoDisponible[8], // Almohada Memory Foam
        ],
      ),
      Promocion(
        id: 'promo-2',
        nombre: 'Combo Matrimonial 2 Plazas',
        descripcion: 'Llévate el conjunto completo de cama box de 2 plazas más colchón y juego de sábanas.',
        descuento: 15.0,
        fechaInicio: hoy.subtract(const Duration(days: 5)),
        fechaFin: hoy.add(const Duration(days: 15)),
        activo: true,
        productos: <PromocionProducto>[
          _catalogoDisponible[1], // Cama Box 2 Plazas
          _catalogoDisponible[5], // Colchón Ortopédico 2 Plazas
          _catalogoDisponible[10], // Juego de Sábanas
        ],
      ),
      Promocion(
        id: 'promo-3',
        nombre: 'Pack Protector + Almohada Cervical',
        descripcion: 'Protege tu colchón nuevo y mejora tu descanso con accesorios de primera calidad.',
        descuento: 10.0,
        fechaInicio: hoy.subtract(const Duration(days: 1)),
        fechaFin: hoy.add(const Duration(days: 20)),
        activo: true,
        productos: <PromocionProducto>[
          _catalogoDisponible[8],  // Almohada Memory Foam
          _catalogoDisponible[9],  // Protector Impermeable
        ],
      ),
      Promocion(
        id: 'promo-4',
        nombre: 'Liquidación de Temporada Fría',
        descripcion: 'Últimas unidades de frazadas Sherpa ultra suaves a precio de remate.',
        descuento: 25.0,
        fechaInicio: hoy.subtract(const Duration(days: 30)),
        fechaFin: hoy.subtract(const Duration(days: 2)), // Vencida
        activo: true,
        productos: <PromocionProducto>[
          _catalogoDisponible[11], // Frazada Sherpa King
        ],
      ),
    ];
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  List<Promocion> get _promocionesFiltradas {
    return _promociones.where((p) {
      bool coincideFiltro = true;
      if (_filtroActivo == 'Vigentes') {
        coincideFiltro = p.estaVigente;
      } else if (_filtroActivo == 'Inactivas/Vencidas') {
        coincideFiltro = !p.estaVigente;
      }

      final q = _busqueda.trim().toLowerCase();
      final coincideBusqueda = q.isEmpty ||
          p.nombre.toLowerCase().contains(q) ||
          p.descripcion.toLowerCase().contains(q) ||
          p.productos.any((prod) => prod.nombre.toLowerCase().contains(q));

      return coincideFiltro && coincideBusqueda;
    }).toList();
  }

  void _toggleEstado(Promocion promo) {
    setState(() {
      final index = _promociones.indexWhere((p) => p.id == promo.id);
      if (index != -1) {
        _promociones[index] = promo.copyWith(activo: !promo.activo);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          !promo.activo
              ? 'Promoción "${promo.nombre}" activada'
              : 'Promoción "${promo.nombre}" desactivada',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _eliminarPromocion(Promocion promo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Eliminar Promoción'),
        content: Text('¿Estás seguro de eliminar la promoción "${promo.nombre}"?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      setState(() {
        _promociones.removeWhere((p) => p.id == promo.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Promoción "${promo.nombre}" eliminada')),
      );
    }
  }

  Future<void> _abrirFormulario([Promocion? promoExistente]) async {
    final resultado = await showModalBottomSheet<Promocion>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _FormularioPromocionModal(
        promocion: promoExistente,
        catalogo: _catalogoDisponible,
      ),
    );

    if (resultado != null && mounted) {
      setState(() {
        final index = _promociones.indexWhere((p) => p.id == resultado.id);
        if (index != -1) {
          _promociones[index] = resultado;
        } else {
          _promociones.insert(0, resultado);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: verdeOscuro,
          content: Text(
            promoExistente != null
                ? 'Promoción actualizada con éxito'
                : 'Nueva promoción creada con éxito',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtradas = _promocionesFiltradas;
    final vigentesCount = _promociones.where((p) => p.estaVigente).length;

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        title: const Text(
          'Promociones',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
        actions: <Widget>[
          IconButton(
            tooltip: 'Nueva Promoción',
            icon: const Icon(Icons.add_circle_outline, color: verdeOscuro),
            onPressed: () => _abrirFormulario(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        backgroundColor: verdeOscuro,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.local_offer_outlined),
        label: const Text('Nueva Promoción'),
      ),
      body: Column(
        children: <Widget>[
          // ── Banner explicativo ──────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: const Color(0xFFE8F4EC),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: verdeOscuro.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.percent_rounded, color: verdeOscuro, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '$vigentesCount promoción(es) activa(s) y vigente(s)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: verdeOscuro,
                        ),
                      ),
                      const Text(
                        'Conectado con la lógica de negocio de ProyectoSistemaVenta',
                        style: TextStyle(fontSize: 11, color: Color(0xFF4A6856)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Buscador ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              controller: _busquedaCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar promoción o producto...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _busqueda.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _busquedaCtrl.clear();
                          setState(() => _busqueda = '');
                        },
                      )
                    : null,
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              onChanged: (v) => setState(() => _busqueda = v),
            ),
          ),

          // ── Filtros Rápidos ─────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: <String>['Todas', 'Vigentes', 'Inactivas/Vencidas'].map((cat) {
                final selected = _filtroActivo == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      cat == 'Todas'
                          ? 'Todas (${_promociones.length})'
                          : cat == 'Vigentes'
                              ? 'Vigentes ($vigentesCount)'
                              : 'Inactivas (${_promociones.length - vigentesCount})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                        color: selected ? Colors.white : verdeOscuro,
                      ),
                    ),
                    selected: selected,
                    selectedColor: verdeOscuro,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: selected ? verdeOscuro : Colors.grey.shade300,
                    ),
                    onSelected: (s) {
                      if (s) setState(() => _filtroActivo = cat);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),

          // ── Listado de Promociones ──────────────────────────
          Expanded(
            child: filtradas.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.local_offer_outlined, size: 56, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        const Text(
                          'No hay promociones para este filtro.',
                          style: TextStyle(fontSize: 15, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                    itemCount: filtradas.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final promo = filtradas[index];
                      return _TarjetaPromocion(
                        promocion: promo,
                        onToggle: () => _toggleEstado(promo),
                        onEditar: () => _abrirFormulario(promo),
                        onEliminar: () => _eliminarPromocion(promo),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// TARJETA DE PROMOCIÓN DETALLADA
// ===========================================================================
class _TarjetaPromocion extends StatelessWidget {
  const _TarjetaPromocion({
    required this.promocion,
    required this.onToggle,
    required this.onEditar,
    required this.onEliminar,
  });

  final Promocion promocion;
  final VoidCallback onToggle;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  String _formatearFecha(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final bool esVigente = promocion.estaVigente;
    final Color badgeColor = esVigente
        ? const Color(0xFF2E7D32)
        : !promocion.activo
            ? Colors.red.shade700
            : Colors.grey.shade600;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: esVigente ? const Color(0xFF2E7D32).withValues(alpha: 0.3) : Colors.black12,
          width: esVigente ? 1.5 : 1.0,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Header de la tarjeta con porcentaje de descuento y menú
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: esVigente ? const Color(0xFFF1F8F4) : const Color(0xFFF8F9FA),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
            ),
            child: Row(
              children: <Widget>[
                // Píldora de porcentaje
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: esVigente ? const Color(0xFF1B3B2B) : Colors.grey.shade700,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.local_fire_department_rounded, color: Colors.amberAccent, size: 15),
                      const SizedBox(width: 4),
                      Text(
                        '${promocion.descuento.toStringAsFixed(0)}% OFF',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Estado (Vigente / Desactivada / Vencida)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    promocion.estadoLabel.toUpperCase(),
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 20),
                  onSelected: (val) {
                    if (val == 'toggle') onToggle();
                    if (val == 'edit') onEditar();
                    if (val == 'delete') onEliminar();
                  },
                  itemBuilder: (ctx) => <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'toggle',
                      child: Row(
                        children: <Widget>[
                          Icon(
                            promocion.activo ? Icons.pause_circle_outline : Icons.play_circle_outline,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(promocion.activo ? 'Desactivar' : 'Activar'),
                        ],
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Editar'),
                        ],
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.delete_outline, color: Colors.red, size: 18),
                          SizedBox(width: 8),
                          Text('Eliminar', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Contenido principal de la promoción
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  promocion.nombre,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1C241F),
                  ),
                ),
                if (promocion.descripcion.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    promocion.descripcion,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF5A665E),
                      height: 1.25,
                    ),
                  ),
                ],
                const SizedBox(height: 10),

                // Rango de fechas
                Row(
                  children: <Widget>[
                    const Icon(Icons.date_range_outlined, size: 14, color: Color(0xFF4E7760)),
                    const SizedBox(width: 6),
                    Text(
                      '${_formatearFecha(promocion.fechaInicio)} al ${_formatearFecha(promocion.fechaFin)}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4E7760),
                      ),
                    ),
                    if (esVigente) ...<Widget>[
                      const SizedBox(width: 6),
                      Text(
                        '(${promocion.diasRestantes} días restantes)',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                // Lista de productos con precio original tachado y precio de oferta
                Text(
                  'Productos incluidos (${promocion.productos.length}):',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1C241F),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F8F5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
                  ),
                  child: Column(
                    children: promocion.productos.map((prod) {
                      final precioPromo = promocion.calcularPrecioDescuento(prod.precioOriginal);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: <Widget>[
                            ProductImageWidget(
                              imageUrl: prod.imagenUrl,
                              width: 38,
                              height: 38,
                              borderRadius: 8,
                              fallbackIcon: Icons.bed_rounded,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    prod.nombre,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    prod.categoria,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                Text(
                                  'Bs. ${prod.precioOriginal.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                Text(
                                  'Bs. ${precioPromo.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E7A3E),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// MODAL DE CREACIÓN / EDICIÓN DE PROMOCIÓN (Fiel a PromocionModal.tsx)
// ===========================================================================
class _FormularioPromocionModal extends StatefulWidget {
  const _FormularioPromocionModal({
    this.promocion,
    required this.catalogo,
  });

  final Promocion? promocion;
  final List<PromocionProducto> catalogo;

  @override
  State<_FormularioPromocionModal> createState() => _FormularioPromocionModalState();
}

class _FormularioPromocionModalState extends State<_FormularioPromocionModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreCtrl;
  late TextEditingController _descripcionCtrl;
  late TextEditingController _descuentoCtrl;
  late DateTime _fechaInicio;
  late DateTime _fechaFin;
  late bool _activo;
  late List<int> _productosSeleccionadosIds;
  String _filtroCategoria = 'Todas';

  @override
  void initState() {
    super.initState();
    final p = widget.promocion;
    _nombreCtrl = TextEditingController(text: p?.nombre ?? '');
    _descripcionCtrl = TextEditingController(text: p?.descripcion ?? '');
    _descuentoCtrl = TextEditingController(
      text: p != null ? p.descuento.toStringAsFixed(0) : '15',
    );
    _fechaInicio = p?.fechaInicio ?? DateTime.now();
    _fechaFin = p?.fechaFin ?? DateTime.now().add(const Duration(days: 14));
    _activo = p?.activo ?? true;
    _productosSeleccionadosIds = p?.productos.map((prod) => prod.id).toList() ??
        <int>[widget.catalogo.first.id];
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    _descuentoCtrl.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    if (_fechaFin.isBefore(_fechaInicio)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La fecha de fin debe ser posterior a la de inicio.')),
      );
      return;
    }

    if (_productosSeleccionadosIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes seleccionar al menos un producto.')),
      );
      return;
    }

    final prods = widget.catalogo
        .where((item) => _productosSeleccionadosIds.contains(item.id))
        .toList();

    final nuevaPromo = Promocion(
      id: widget.promocion?.id ?? 'promo-${DateTime.now().millisecondsSinceEpoch}',
      nombre: _nombreCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim(),
      descuento: double.tryParse(_descuentoCtrl.text.trim()) ?? 10.0,
      fechaInicio: _fechaInicio,
      fechaFin: _fechaFin,
      activo: _activo,
      productos: prods,
    );

    Navigator.pop(context, nuevaPromo);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    widget.promocion != null ? 'Editar Promoción' : 'Nueva Promoción',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),

              // Nombre
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la promoción *',
                  hintText: 'Ej. Gran Descuento de Aniversario',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'El nombre es obligatorio' : null,
              ),
              const SizedBox(height: 12),

              // Descripción
              TextFormField(
                controller: _descripcionCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  hintText: 'Ej. Rebajas en camas y colchones seleccionados.',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // Descuento %
              TextFormField(
                controller: _descuentoCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Porcentaje de Descuento (%) *',
                  hintText: 'Ej. 20',
                  suffixText: '%',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  final numVal = double.tryParse(val ?? '');
                  if (numVal == null || numVal <= 0 || numVal > 100) {
                    return 'Ingrese un porcentaje válido entre 1 y 100';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Fechas
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(
                        'Inicio: ${_fechaInicio.day}/${_fechaInicio.month}/${_fechaInicio.year}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () async {
                        final pick = await showDatePicker(
                          context: context,
                          initialDate: _fechaInicio,
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2030),
                        );
                        if (pick != null) setState(() => _fechaInicio = pick);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(
                        'Fin: ${_fechaFin.day}/${_fechaFin.month}/${_fechaFin.year}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () async {
                        final pick = await showDatePicker(
                          context: context,
                          initialDate: _fechaFin,
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2030),
                        );
                        if (pick != null) setState(() => _fechaFin = pick);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Selector de productos con filtro por categoría
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text(
                    'Seleccionar Productos Incluidos *',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  Text(
                    '${_productosSeleccionadosIds.length} seleccionados',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1B3B2B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Chips de filtro por categoría (Camas, Colchones, Accesorios)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <String>['Todas', 'Camas', 'Colchones', 'Accesorios'].map((cat) {
                    final isSel = _filtroCategoria == cat;
                    final count = cat == 'Todas'
                        ? widget.catalogo.length
                        : widget.catalogo.where((p) => p.categoria == cat).length;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6, bottom: 6),
                      child: ChoiceChip(
                        label: Text(
                          '$cat ($count)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                            color: isSel ? Colors.white : const Color(0xFF1B3B2B),
                          ),
                        ),
                        selected: isSel,
                        selectedColor: const Color(0xFF1B3B2B),
                        backgroundColor: const Color(0xFFF9F8F5),
                        side: BorderSide(
                          color: isSel ? const Color(0xFF1B3B2B) : Colors.grey.shade300,
                        ),
                        onSelected: (s) {
                          if (s) setState(() => _filtroCategoria = cat);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 6),

              Container(
                height: 190,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Builder(
                  builder: (ctx) {
                    final productosFiltrados = _filtroCategoria == 'Todas'
                        ? widget.catalogo
                        : widget.catalogo.where((p) => p.categoria == _filtroCategoria).toList();

                    if (productosFiltrados.isEmpty) {
                      return const Center(
                        child: Text('No hay productos en esta categoría.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      );
                    }

                    return ListView.builder(
                      itemCount: productosFiltrados.length,
                      itemBuilder: (listCtx, idx) {
                        final item = productosFiltrados[idx];
                        final checked = _productosSeleccionadosIds.contains(item.id);
                        return CheckboxListTile(
                          dense: true,
                          secondary: ProductImageWidget(
                            imageUrl: item.imagenUrl,
                            width: 34,
                            height: 34,
                            borderRadius: 6,
                          ),
                          value: checked,
                          title: Text(item.nombre, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          subtitle: Text('Bs. ${item.precioOriginal.toStringAsFixed(0)} · ${item.categoria}',
                              style: const TextStyle(fontSize: 11)),
                          onChanged: (bool? val) {
                            setState(() {
                              if (val == true) {
                                _productosSeleccionadosIds.add(item.id);
                              } else {
                                _productosSeleccionadosIds.remove(item.id);
                              }
                            });
                          },
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Switch Activo
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Promoción Activa', style: TextStyle(fontSize: 14)),
                value: _activo,
                onChanged: (v) => setState(() => _activo = v),
              ),
              const SizedBox(height: 16),

              // Botón Guardar
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1B3B2B),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _guardar,
                  child: Text(
                    widget.promocion != null ? 'Guardar Cambios' : 'Crear Promoción',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

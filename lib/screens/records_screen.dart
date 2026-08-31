import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/producto_eden.dart';
import '../models/registro.dart';
import '../repositories/registro_repository.dart';
import '../widgets/product_image_widget.dart';
import 'record_form_screen.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key, this.initialFilter = 'todos'});

  final String initialFilter;

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  bool _loading = true;
  String? _error;
  List<Registro> _items = const <Registro>[];
  String _searchQuery = '';
  late String _selectedFilter;
  final TextEditingController _searchController = TextEditingController();

  static const Color verdeOscuro = Color(0xFF1B3B2B);
  static const Color colorFondo = Color(0xFFF9F8F5);

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.initialFilter;
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await context.read<RegistroRepository>().fetchAll();
      // Filtrar y limpiar cualquier entrada residual no relacionada con Mueblería Edén
      final sanitizadas = result.where((item) {
        final desc = item.descripcion.toLowerCase();
        final tit = item.titulo.toLowerCase();
        if (desc.contains('escolar') || tit.contains('escolar') || desc.contains('cuaderno')) {
          return false;
        }
        return true;
      }).toList();

      if (mounted) {
        setState(() => _items = sanitizadas);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  List<Registro> get _filteredItems {
    return _items.where((item) {
      final matchesFilter =
          _selectedFilter == 'todos' || item.estado == _selectedFilter;
      final query = _searchQuery.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          item.titulo.toLowerCase().contains(query) ||
          item.descripcion.toLowerCase().contains(query) ||
          (item.telefono?.toLowerCase().contains(query) ?? false);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  Future<void> _openForm([Registro? item]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (routeContext) => RecordFormScreen(initial: item),
      ),
    );
    if (changed == true) await _load();
  }

  Future<void> _delete(Registro item) async {
    final id = item.id;
    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          backgroundColor: Colors.white,
          title: const Text('Eliminar venta', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Text('¿Deseas eliminar la venta registrada para "${item.titulo}"?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await context.read<RegistroRepository>().delete(id);
      await _load();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo eliminar: $error')),
        );
      }
    }
  }

  Future<void> _cambiarEstadoRapido(Registro item, String nuevoEstado) async {
    final estadoPrevio = item.estado;
    try {
      final actualizado = item.copyWith(estado: nuevoEstado);
      // Optimistic update in UI
      setState(() {
        final idx = _items.indexWhere((i) => i.id == item.id);
        if (idx != -1) {
          _items[idx] = actualizado;
        }
      });

      await context.read<RegistroRepository>().update(actualizado);

      if (mounted) {
        final label = nuevoEstado == 'entregado'
            ? 'ENTREGADA ✅'
            : nuevoEstado == 'en_camino'
                ? 'EN CAMINO 🚚'
                : 'PENDIENTE ⏳';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: verdeOscuro,
            duration: const Duration(seconds: 2),
            content: Text('Venta de ${item.titulo} actualizada a $label'),
          ),
        );
      }
    } catch (error) {
      // Revert optimistic update
      if (mounted) {
        setState(() {
          final idx = _items.indexWhere((i) => i.id == item.id);
          if (idx != -1) {
            _items[idx] = item.copyWith(estado: estadoPrevio);
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cambiar estado: $error')),
        );
      }
    }
  }

  void _verComprobante(Registro item) {
    final nroRecibo = 'EDN-${item.id ?? DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final fecha = item.createdAt ?? DateTime.now();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.all(18),
          decoration: const BoxDecoration(
            color: verdeOscuro,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Comprobante de Venta',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Mueblería Edén · Santa Cruz',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Nº Recibo: $nroRecibo',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: verdeOscuro),
                  ),
                  Text(
                    '${fecha.day}/${fecha.month}/${fecha.year}',
                    style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                  ),
                ],
              ),
              const Divider(height: 18),
              _filaRecibo('Cliente:', item.titulo),
              if (item.telefono != null) _filaRecibo('Teléfono:', item.telefono!),
              _filaRecibo('Estado:', _getStatusLabel(item.estado)),
              if (item.contexto != null) _filaRecibo('Ubicación:', 'GPS Registrado (${item.contexto!.latitude.toStringAsFixed(3)}, ${item.contexto!.longitude.toStringAsFixed(3)})'),
              const Divider(height: 18),
              const Text('DETALLE DE PRODUCTO(S):', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 4),
              Text(item.descripcion, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F4EC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: verdeOscuro.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Text('TOTAL:', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: verdeOscuro)),
                    Text(
                      'Bs. ${item.monto?.toStringAsFixed(0) ?? '0'}',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: verdeOscuro),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar', style: TextStyle(color: verdeOscuro)),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: verdeOscuro),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Comprobante copiado para compartir por WhatsApp.')),
              );
            },
            icon: const Icon(Icons.share_rounded, size: 16),
            label: const Text('Compartir'),
          ),
        ],
      ),
    );
  }

  Widget _filaRecibo(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
          Flexible(
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'entregado':
        return const Color(0xFF2E7D32);
      case 'en_camino':
        return const Color(0xFF1D709F);
      case 'pendiente':
        return const Color(0xFFD97706);
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'entregado':
        return Icons.check_circle_outline;
      case 'en_camino':
        return Icons.local_shipping_outlined;
      case 'pendiente':
        return Icons.hourglass_empty;
      default:
        return Icons.help_outline;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'entregado':
        return 'ENTREGADO';
      case 'en_camino':
        return 'EN CAMINO';
      case 'pendiente':
        return 'PENDIENTE';
      default:
        return status.toUpperCase();
    }
  }

  String _obtenerImagenProducto(String descripcion) {
    final desc = descripcion.toLowerCase();
    for (final p in ProductoEden.catalogo) {
      if (desc.contains(p.nombre.toLowerCase()) || desc.contains(p.categoria.toLowerCase())) {
        return p.imagenUrl;
      }
    }
    if (desc.contains('almohada')) {
      return 'https://images.unsplash.com/photo-1584100936595-c0654b55a2e2?w=500&auto=format&fit=crop&q=80';
    } else if (desc.contains('sábana') || desc.contains('sabana')) {
      return 'https://images.unsplash.com/photo-1616627547584-bf28cee262db?w=500&auto=format&fit=crop&q=80';
    } else if (desc.contains('protector')) {
      return 'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?w=500&auto=format&fit=crop&q=80';
    } else if (desc.contains('colchón') || desc.contains('colchon')) {
      return 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=500&auto=format&fit=crop&q=80';
    }
    return 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=500&auto=format&fit=crop&q=80';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        title: const Text('Ventas y Entregas', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
        actions: <Widget>[
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh_rounded, color: verdeOscuro),
            onPressed: _load,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: verdeOscuro,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva Venta'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: verdeOscuro));
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.error_outline, size: 52, color: Colors.red),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: verdeOscuro),
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final filtered = _filteredItems;
    final total = _items.length;
    final pendientes = _items.where((i) => i.estado == 'pendiente').length;
    final enCamino = _items.where((i) => i.estado == 'en_camino').length;
    final entregados = _items.where((i) => i.estado == 'entregado').length;
    final montoTotalAcumulado = _items.fold(0.0, (sum, i) => sum + (i.monto ?? 0.0));

    return RefreshIndicator(
      color: verdeOscuro,
      backgroundColor: Colors.white,
      onRefresh: _load,
      child: Column(
        children: <Widget>[
          // ── Banner Explicativo con Estilo Promociones ────────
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
                  child: const Icon(Icons.shopping_bag_rounded, color: verdeOscuro, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '$total venta(s) registradas · Bs. ${montoTotalAcumulado.toStringAsFixed(0)} total',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: verdeOscuro,
                        ),
                      ),
                      const Text(
                        'Gestión completa de despachos a domicilio en Santa Cruz',
                        style: TextStyle(fontSize: 11, color: Color(0xFF4A6856)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Buscador ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por cliente, producto o teléfono...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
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
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),

          // ── Chips de filtro ───────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: <Widget>[
                _buildFilterChip('Todos ($total)', 'todos', _selectedFilter == 'todos'),
                const SizedBox(width: 8),
                _buildFilterChip('Pendientes ($pendientes)', 'pendiente', _selectedFilter == 'pendiente'),
                const SizedBox(width: 8),
                _buildFilterChip('En camino ($enCamino)', 'en_camino', _selectedFilter == 'en_camino'),
                const SizedBox(width: 8),
                _buildFilterChip('Entregados ($entregados)', 'entregado', _selectedFilter == 'entregado'),
              ],
            ),
          ),
          const Divider(height: 1),

          // ── Lista de ventas ───────────────────────────────
          Expanded(
            child: _items.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(Icons.receipt_long_outlined, size: 56, color: Colors.grey),
                          SizedBox(height: 12),
                          Text('Todavía no hay ventas registradas.', style: TextStyle(fontSize: 16)),
                          SizedBox(height: 4),
                          Text('Toca + Nueva Venta para registrar.', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  )
                : filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(Icons.search_off, size: 48, color: Colors.grey),
                            const SizedBox(height: 12),
                            const Text('Sin resultados para estos filtros.'),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _selectedFilter = 'todos';
                                });
                              },
                              child: const Text('Limpiar filtros'),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final statusColor = _getStatusColor(item.estado);
                          final statusIcon = _getStatusIcon(item.estado);
                          final statusLabel = _getStatusLabel(item.estado);
                          final imgUrl = _obtenerImagenProducto(item.descripcion);

                          return InkWell(
                            onTap: () => _verComprobante(item),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: verdeOscuro.withValues(alpha: 0.12),
                                  width: 1,
                                ),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.03),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  ProductImageWidget(
                                    imageUrl: imgUrl,
                                    width: 58,
                                    height: 58,
                                    borderRadius: 12,
                                    fallbackIcon: statusIcon,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            Expanded(
                                              child: Text(
                                                item.titulo,
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: statusColor.withValues(alpha: 0.12),
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: statusColor.withValues(alpha: 0.4), width: 0.8),
                                              ),
                                              child: Text(
                                                statusLabel,
                                                style: TextStyle(
                                                  color: statusColor,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          item.descripcion,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                        ),
                                        const SizedBox(height: 6),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Row(
                                              children: <Widget>[
                                                if (item.monto != null) ...<Widget>[
                                                  Text(
                                                    'Bs. ${item.monto!.toStringAsFixed(0)}',
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w800,
                                                      color: verdeOscuro,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                ],
                                                if (item.telefono != null) ...<Widget>[
                                                  Icon(Icons.phone_outlined, size: 12, color: Colors.grey.shade600),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    item.telefono!,
                                                    style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                                                  ),
                                                  const SizedBox(width: 10),
                                                ],
                                                if (item.contexto != null) ...<Widget>[
                                                  const Icon(Icons.location_on_outlined, size: 13, color: Color(0xFF1D709F)),
                                                  const SizedBox(width: 2),
                                                  const Text(
                                                    'GPS',
                                                    style: TextStyle(fontSize: 11, color: Color(0xFF1D709F), fontWeight: FontWeight.bold),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 8),

                                            // ── Botones de Control de Estados Rápido ────────────────
                                            Row(
                                              children: <Widget>[
                                                if (item.estado == 'pendiente') ...<Widget>[
                                                  InkWell(
                                                    onTap: () => _cambiarEstadoRapido(item, 'entregado'),
                                                    borderRadius: BorderRadius.circular(8),
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFF2E7D32),
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: const <Widget>[
                                                          Icon(Icons.check_circle_rounded, size: 13, color: Colors.white),
                                                          SizedBox(width: 4),
                                                          Text(
                                                            'Marcar Entregado',
                                                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  InkWell(
                                                    onTap: () => _cambiarEstadoRapido(item, 'en_camino'),
                                                    borderRadius: BorderRadius.circular(8),
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFFE8F4F8),
                                                        borderRadius: BorderRadius.circular(8),
                                                        border: Border.all(color: const Color(0xFF1D709F).withValues(alpha: 0.3)),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: const <Widget>[
                                                          Icon(Icons.local_shipping_outlined, size: 12, color: Color(0xFF1D709F)),
                                                          SizedBox(width: 4),
                                                          Text(
                                                            'En camino',
                                                            style: TextStyle(color: Color(0xFF1D709F), fontSize: 11, fontWeight: FontWeight.w600),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ] else if (item.estado == 'en_camino') ...<Widget>[
                                                  InkWell(
                                                    onTap: () => _cambiarEstadoRapido(item, 'entregado'),
                                                    borderRadius: BorderRadius.circular(8),
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFF2E7D32),
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: const <Widget>[
                                                          Icon(Icons.check_circle_rounded, size: 13, color: Colors.white),
                                                          SizedBox(width: 4),
                                                          Text(
                                                            'Confirmar Entrega',
                                                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ] else ...<Widget>[
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFFE8F5E9),
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: const <Widget>[
                                                        Icon(Icons.done_all_rounded, size: 12, color: Color(0xFF2E7D32)),
                                                        SizedBox(width: 4),
                                                        Text(
                                                          'Completado',
                                                          style: TextStyle(color: Color(0xFF2E7D32), fontSize: 10.5, fontWeight: FontWeight.bold),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_vert_rounded, size: 20, color: Colors.grey),
                                    onSelected: (value) {
                                      if (value == 'recibo') {
                                        _verComprobante(item);
                                      } else if (value == 'edit') {
                                        _openForm(item);
                                      } else if (value == 'delete') {
                                        _delete(item);
                                      }
                                    },
                                    itemBuilder: (menuContext) => <PopupMenuEntry<String>>[
                                      const PopupMenuItem<String>(
                                        value: 'recibo',
                                        child: Row(
                                          children: <Widget>[
                                            Icon(Icons.receipt_long_rounded, size: 18, color: verdeOscuro),
                                            SizedBox(width: 8),
                                            Text('Ver Comprobante'),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem<String>(
                                        value: 'edit',
                                        child: Row(
                                          children: <Widget>[
                                            Icon(Icons.edit_outlined, size: 18, color: verdeOscuro),
                                            SizedBox(width: 8),
                                            Text('Editar'),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem<String>(
                                        value: 'delete',
                                        child: Row(
                                          children: <Widget>[
                                            Icon(Icons.delete_outline, size: 18, color: Colors.red),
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
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, bool isSelected) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Colors.white : verdeOscuro,
        ),
      ),
      selected: isSelected,
      selectedColor: verdeOscuro,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: isSelected ? verdeOscuro : Colors.grey.shade300,
      ),
      onSelected: (s) {
        if (s) setState(() => _selectedFilter = value);
      },
    );
  }
}

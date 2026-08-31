import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/registro.dart';
import '../repositories/registro_repository.dart';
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
      if (mounted) {
        setState(() => _items = result);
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
          title: const Text('Eliminar venta'),
          content: Text('¿Eliminar la venta de "${item.titulo}"?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'entregado':
        return Colors.green;
      case 'en_camino':
        return Colors.blue;
      case 'pendiente':
        return Colors.orange;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ventas y Entregas'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nueva Venta'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.error_outline, size: 52),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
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

    return RefreshIndicator(
      onRefresh: _load,
      child: Column(
        children: <Widget>[
          // ── Buscador ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por cliente, producto o teléfono...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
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
                ChoiceChip(
                  label: Text('Todos ($total)'),
                  selected: _selectedFilter == 'todos',
                  onSelected: (s) {
                    if (s) setState(() => _selectedFilter = 'todos');
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  avatar: const Icon(Icons.hourglass_empty,
                      size: 16, color: Colors.orange),
                  label: Text('Pendientes ($pendientes)'),
                  selected: _selectedFilter == 'pendiente',
                  onSelected: (s) {
                    if (s) setState(() => _selectedFilter = 'pendiente');
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  avatar: const Icon(Icons.local_shipping_outlined,
                      size: 16, color: Colors.blue),
                  label: Text('En camino ($enCamino)'),
                  selected: _selectedFilter == 'en_camino',
                  onSelected: (s) {
                    if (s) setState(() => _selectedFilter = 'en_camino');
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  avatar: const Icon(Icons.check_circle_outline,
                      size: 16, color: Colors.green),
                  label: Text('Entregados ($entregados)'),
                  selected: _selectedFilter == 'entregado',
                  onSelected: (s) {
                    if (s) setState(() => _selectedFilter = 'entregado');
                  },
                ),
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
                          Icon(Icons.receipt_long_outlined,
                              size: 56, color: Colors.grey),
                          SizedBox(height: 12),
                          Text(
                            'Todavía no hay ventas registradas.',
                            style: TextStyle(fontSize: 16),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Toca + Nueva Venta para registrar.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  )
                : filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(Icons.search_off,
                                size: 48, color: Colors.grey),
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
                        padding:
                            const EdgeInsets.fromLTRB(16, 12, 16, 96),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final statusColor = _getStatusColor(item.estado);
                          final statusIcon = _getStatusIcon(item.estado);
                          final statusLabel = _getStatusLabel(item.estado);

                          return Card(
                            elevation: 1.5,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    statusColor.withValues(alpha: 0.15),
                                child: Icon(statusIcon, color: statusColor),
                              ),
                              title: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      item.titulo,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: statusColor
                                          .withValues(alpha: 0.13),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: statusColor, width: 1),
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
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      item.descripcion,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: <Widget>[
                                        if (item.monto != null) ...<Widget>[
                                          const Icon(Icons.payments_outlined,
                                              size: 13,
                                              color: Colors.green),
                                          const SizedBox(width: 3),
                                          Text(
                                            'Bs. ${item.monto!.toStringAsFixed(0)}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.green,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                        ],
                                        if (item.telefono != null) ...<Widget>[
                                          const Icon(Icons.phone_outlined,
                                              size: 13,
                                              color: Colors.grey),
                                          const SizedBox(width: 3),
                                          Text(
                                            item.telefono!,
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey),
                                          ),
                                          const SizedBox(width: 10),
                                        ],
                                        if (item.contexto != null) ...<Widget>[
                                          const Icon(Icons.location_on_outlined,
                                              size: 13,
                                              color: Colors.blue),
                                          const SizedBox(width: 3),
                                          const Text(
                                            'Con GPS',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.blue),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              isThreeLine: true,
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _openForm(item);
                                  } else if (value == 'delete') {
                                    _delete(item);
                                  }
                                },
                                itemBuilder: (menuContext) {
                                  return const <PopupMenuEntry<String>>[
                                    PopupMenuItem<String>(
                                      value: 'edit',
                                      child: Row(
                                        children: <Widget>[
                                          Icon(Icons.edit_outlined,
                                              size: 18),
                                          SizedBox(width: 8),
                                          Text('Editar'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem<String>(
                                      value: 'delete',
                                      child: Row(
                                        children: <Widget>[
                                          Icon(Icons.delete_outline,
                                              size: 18, color: Colors.red),
                                          SizedBox(width: 8),
                                          Text('Eliminar',
                                              style: TextStyle(
                                                  color: Colors.red)),
                                        ],
                                      ),
                                    ),
                                  ];
                                },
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

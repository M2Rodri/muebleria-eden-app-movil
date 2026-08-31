import 'package:flutter/material.dart';

import '../models/producto_eden.dart';
import '../widgets/product_image_widget.dart';

class AlertasStockScreen extends StatefulWidget {
  const AlertasStockScreen({super.key});

  @override
  State<AlertasStockScreen> createState() => _AlertasStockScreenState();
}

class _AlertasStockScreenState extends State<AlertasStockScreen> {
  String _filtro = 'Todos';

  static const Color verdeOscuro = Color(0xFF1B3B2B);
  static const Color colorFondo = Color(0xFFF9F8F5);

  List<ProductoEden> get _productos {
    if (_filtro == 'Todos') return ProductoEden.catalogo;
    if (_filtro == 'En alerta') {
      return ProductoEden.catalogo.where((p) => p.esBajoStock).toList();
    }
    if (_filtro == 'Crítico (0)') {
      return ProductoEden.catalogo.where((p) => p.esAgotado).toList();
    }
    return ProductoEden.catalogo.where((p) => !p.esBajoStock).toList();
  }

  @override
  Widget build(BuildContext context) {
    final todos = ProductoEden.catalogo;
    final enAlerta = todos.where((p) => p.esBajoStock).length;
    final criticos = todos.where((p) => p.esAgotado).length;
    final lista = _productos;

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        title: const Text('Alertas de Stock', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
      ),
      body: Column(
        children: <Widget>[
          // ── Banner Explicativo ────────────────────────────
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
                  child: const Icon(Icons.inventory_2_rounded, color: verdeOscuro, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '$enAlerta producto(s) en nivel de alerta ($criticos sin stock)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: verdeOscuro,
                        ),
                      ),
                      const Text(
                        'Control de reposición para el taller de carpintería y fábrica',
                        style: TextStyle(fontSize: 11, color: Color(0xFF4A6856)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Chips de Filtro ───────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: <String>[
                'Todos (${todos.length})',
                'En alerta ($enAlerta)',
                'Crítico (0) ($criticos)',
                'Stock normal (${todos.length - enAlerta})',
              ].map((label) {
                final key = label.startsWith('Todos')
                    ? 'Todos'
                    : label.startsWith('En alerta')
                        ? 'En alerta'
                        : label.startsWith('Crítico')
                            ? 'Crítico (0)'
                            : 'Normal';
                final sel = _filtro == key;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                        color: sel ? Colors.white : verdeOscuro,
                      ),
                    ),
                    selected: sel,
                    selectedColor: verdeOscuro,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: sel ? verdeOscuro : Colors.grey.shade300,
                    ),
                    onSelected: (s) {
                      if (s) setState(() => _filtro = key);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),

          // ── Lista de Alertas ──────────────────────────────
          Expanded(
            child: lista.isEmpty
                ? const Center(child: Text('No hay productos en esta categoría.'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                    itemCount: lista.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = lista[index];
                      final esAgotado = item.esAgotado;
                      final esAlerta = item.esBajoStock;

                      final colorEstado = esAgotado
                          ? const Color(0xFFD9480F)
                          : esAlerta
                              ? const Color(0xFFD97706)
                              : const Color(0xFF2E7D32);

                      final etiqueta = esAgotado
                          ? 'SIN STOCK (0)'
                          : esAlerta
                              ? 'STOCK BAJO (${item.stock})'
                              : 'NORMAL (${item.stock})';

                      return InkWell(
                        onTap: () => _mostrarDetalleProducto(item),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: esAlerta
                                  ? colorEstado.withValues(alpha: 0.3)
                                  : verdeOscuro.withValues(alpha: 0.12),
                              width: 1.0,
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
                                imageUrl: item.imagenUrl,
                                width: 64,
                                height: 64,
                                borderRadius: 12,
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
                                            item.nombre,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: colorEstado.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: colorEstado.withValues(alpha: 0.3), width: 0.8),
                                          ),
                                          child: Text(
                                            etiqueta,
                                            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: colorEstado),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.descripcion,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        Text(
                                          'Mínimo requerido: ${item.stockMinimo} u.',
                                          style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                                        ),
                                        Text(
                                          'Bs. ${item.precio.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            color: verdeOscuro,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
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

  void _mostrarDetalleProducto(ProductoEden item) {
    final esAgotado = item.esAgotado;
    final esAlerta = item.esBajoStock;
    final colorEstado = esAgotado
        ? const Color(0xFFD9480F)
        : esAlerta
            ? const Color(0xFFD97706)
            : const Color(0xFF2E7D32);

    final estadoTexto = esAgotado
        ? 'Agotado (0 unidades en almacén)'
        : esAlerta
            ? 'Stock Bajo (Quedan ${item.stock} u. — Mínimo ${item.stockMinimo})'
            : 'Stock Normal (${item.stock} u. disponibles)';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.45,
        maxChildSize: 0.90,
        builder: (sheetCtx, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: <Widget>[
            // Indicador de arrastre
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Imagen grande y badge
            Stack(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: ProductImageWidget(
                    imageUrl: item.imagenUrl,
                    width: double.infinity,
                    height: 180,
                    borderRadius: 16,
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: colorEstado,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                      ],
                    ),
                    child: Text(
                      esAgotado ? 'SIN STOCK' : esAlerta ? 'EN ALERTA' : 'DISPONIBLE',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: verdeOscuro.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      item.categoria.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Título y SKU
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item.nombre,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1C241F),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Código SKU: ${item.sku}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Bs. ${item.precio.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: verdeOscuro,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Estado de inventario
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorEstado.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorEstado.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    esAgotado ? Icons.warning_rounded : esAlerta ? Icons.error_outline_rounded : Icons.check_circle_outline,
                    color: colorEstado,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Nivel de Inventario:',
                          style: TextStyle(fontSize: 11, color: colorEstado, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          estadoTexto,
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: colorEstado),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Tarjetas de métricas de stock
            Row(
              children: <Widget>[
                Expanded(
                  child: _buildMetricTile(
                    label: 'Stock en tienda',
                    value: '${item.stock} u.',
                    icon: Icons.inventory_2_outlined,
                    color: colorEstado,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricTile(
                    label: 'Mínimo requerido',
                    value: '${item.stockMinimo} u.',
                    icon: Icons.production_quantity_limits_rounded,
                    color: verdeOscuro,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricTile(
                    label: 'A reponer',
                    value: item.stock < item.stockMinimo ? '${item.stockMinimo - item.stock} u.' : '0 u.',
                    icon: Icons.add_shopping_cart_rounded,
                    color: const Color(0xFF1D709F),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Descripción y Especificaciones
            const Text(
              'Especificaciones del Producto:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              item.descripcion,
              style: const TextStyle(fontSize: 13, color: Color(0xFF4A5568), height: 1.3),
            ),
            const SizedBox(height: 18),

            // Botones de acción
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: verdeOscuro,
                      side: const BorderSide(color: verdeOscuro),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Orden de reposición solicitada a taller para "${item.nombre}".'),
                          backgroundColor: verdeOscuro,
                        ),
                      );
                    },
                    icon: const Icon(Icons.factory_outlined, size: 18),
                    label: const Text('Solicitar a Taller'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: verdeOscuro,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Cerrar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F8F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: color),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}

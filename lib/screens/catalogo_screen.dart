import 'package:flutter/material.dart';

import '../models/producto_eden.dart';
import '../widgets/product_image_widget.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  String _categoriaActiva = 'Todos';
  String _busqueda = '';
  final TextEditingController _busquedaCtrl = TextEditingController();

  static const Color verdeOscuro = Color(0xFF1B3B2B);
  static const Color verdeSalvia = Color(0xFF4E7760);
  static const Color colorFondo = Color(0xFFF9F8F5);

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  List<ProductoEden> get _filtrados {
    return ProductoEden.catalogo.where((p) {
      final matchCat =
          _categoriaActiva == 'Todos' || p.categoria == _categoriaActiva;
      final q = _busqueda.trim().toLowerCase();
      final matchQ = q.isEmpty ||
          p.nombre.toLowerCase().contains(q) ||
          p.descripcion.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q);
      return matchCat && matchQ;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final categorias = <String>['Todos', 'Camas', 'Colchones', 'Accesorios'];
    final filtrados = _filtrados;
    final total = ProductoEden.catalogo.length;

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        title: const Text('Catálogo de Productos', style: TextStyle(fontWeight: FontWeight.w700)),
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
                  child: const Icon(Icons.bed_rounded, color: verdeOscuro, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '$total modelos y medidas disponibles en salón',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: verdeOscuro,
                        ),
                      ),
                      const Text(
                        'Precios oficiales en Bolivianos (Bs.) con fotos de alta resolución',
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
              controller: _busquedaCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre, medida o SKU...',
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

          // ── Chips de categoría ────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: categorias.map((cat) {
                final sel = _categoriaActiva == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      cat,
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
                ? const Center(child: Text('Sin productos para esta búsqueda.', style: TextStyle(color: Colors.grey)))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                    itemCount: filtrados.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final p = filtrados[index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: verdeOscuro.withValues(alpha: 0.12),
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
                              imageUrl: p.imagenUrl,
                              width: 68,
                              height: 68,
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
                                          p.nombre,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: verdeSalvia.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          p.categoria,
                                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: verdeSalvia),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    p.descripcion,
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Text(
                                        'Bs. ${p.precio.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          color: verdeOscuro,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        'SKU: ${p.sku}',
                                        style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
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

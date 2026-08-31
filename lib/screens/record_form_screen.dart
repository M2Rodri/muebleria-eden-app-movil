import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/context_snapshot.dart';
import '../models/producto_eden.dart';
import '../models/registro.dart';
import '../repositories/registro_repository.dart';
import '../widgets/context_card.dart';
import '../widgets/product_image_widget.dart';

class RecordFormScreen extends StatefulWidget {
  const RecordFormScreen({
    super.key,
    this.initial,
    this.initialContext,
  });

  final Registro? initial;
  final ContextSnapshot? initialContext;

  @override
  State<RecordFormScreen> createState() => _RecordFormScreenState();
}

class _RecordFormScreenState extends State<RecordFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _clienteController;
  late final TextEditingController _productoController;
  late final TextEditingController _montoController;
  late final TextEditingController _telefonoController;

  late String _estado;
  String _metodoPago = 'Efectivo';
  ProductoEden? _productoSeleccionado;
  double? _precioOriginal;
  ContextSnapshot? _contextSnapshot;
  bool _busy = false;

  static const Color verdeOscuro = Color(0xFF1B3B2B);
  static const Color verdeSalvia = Color(0xFF4E7760);
  static const Color colorFondo = Color(0xFFF9F8F5);

  @override
  void initState() {
    super.initState();
    _clienteController = TextEditingController(
      text: widget.initial?.titulo ?? '',
    );
    _productoController = TextEditingController(
      text: widget.initial?.descripcion ?? '',
    );
    _montoController = TextEditingController(
      text: widget.initial?.monto?.toStringAsFixed(0) ?? '',
    );
    _telefonoController = TextEditingController(
      text: widget.initial?.telefono ?? '',
    );
    _estado = widget.initial?.estado ?? 'pendiente';
    _contextSnapshot = widget.initialContext ?? widget.initial?.contexto;

    // Detectar si la venta corresponde a un producto del catálogo oficial
    if (widget.initial != null) {
      final desc = widget.initial!.descripcion.toLowerCase();
      for (final p in ProductoEden.catalogo) {
        if (desc.contains(p.nombre.toLowerCase())) {
          _productoSeleccionado = p;
          _precioOriginal = p.precio;
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    _clienteController.dispose();
    _productoController.dispose();
    _montoController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  void _seleccionarProductoDeCatalogo() async {
    final producto = await showModalBottomSheet<ProductoEden>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => const _CatalogoSelectorModal(),
    );

    if (producto != null) {
      setState(() {
        _productoSeleccionado = producto;
        _productoController.text = producto.nombre;
        _precioOriginal = producto.precio;
        _montoController.text = producto.precio.toStringAsFixed(0);
      });
    }
  }

  double? get _montoIngresado => double.tryParse(_montoController.text.trim());

  double? get _rebajaCalculada {
    if (_precioOriginal == null || _montoIngresado == null) return null;
    final dif = _precioOriginal! - _montoIngresado!;
    return dif > 0 ? dif : null;
  }

  double? get _porcentajeDescuento {
    if (_rebajaCalculada == null || _precioOriginal == null || _precioOriginal == 0) {
      return null;
    }
    return (_rebajaCalculada! / _precioOriginal!) * 100;
  }

  String get _nombreProductoActual {
    if (_productoSeleccionado != null) {
      return _productoSeleccionado!.nombre;
    }
    return _productoController.text.trim();
  }

  void _mostrarComprobanteModal() {
    final nombreProducto = _nombreProductoActual;

    if (_clienteController.text.trim().isEmpty || nombreProducto.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa al menos el nombre del cliente y el producto para generar el comprobante.'),
        ),
      );
      return;
    }

    final montoFinal = _montoIngresado ?? 0.0;
    final nroRecibo = 'EDN-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
    final fecha = DateTime.now();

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
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: verdeOscuro),
                  ),
                  Text(
                    '${fecha.day}/${fecha.month}/${fecha.year} ${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                  ),
                ],
              ),
              const Divider(height: 20),

              // Datos del cliente
              _itemComprobante('Cliente', _clienteController.text.trim()),
              if (_telefonoController.text.trim().isNotEmpty)
                _itemComprobante('Teléfono', _telefonoController.text.trim()),
              _itemComprobante('Método de Pago', _metodoPago),
              _itemComprobante('Estado Entrega', _estado.toUpperCase()),

              const Divider(height: 20),

              // Detalle del producto
              Text(
                'PRODUCTO(S)',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade600, letterSpacing: 0.5),
              ),
              const SizedBox(height: 4),
              Text(
                nombreProducto,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),

              const SizedBox(height: 12),
              if (_precioOriginal != null && _rebajaCalculada != null) ...<Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Text('Precio original:', style: TextStyle(color: Colors.grey, fontSize: 12.5)),
                    Text('Bs. ${_precioOriginal!.toStringAsFixed(0)}', style: const TextStyle(color: Colors.grey, fontSize: 12.5, decoration: TextDecoration.lineThrough)),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Text('Descuento / Rebaja:', style: TextStyle(color: Color(0xFFD9480F), fontWeight: FontWeight.bold, fontSize: 12.5)),
                    Text('- Bs. ${_rebajaCalculada!.toStringAsFixed(0)} (${_porcentajeDescuento!.toStringAsFixed(1)}%)', style: const TextStyle(color: Color(0xFFD9480F), fontWeight: FontWeight.bold, fontSize: 12.5)),
                  ],
                ),
                const SizedBox(height: 6),
              ],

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
                    const Text('TOTAL A PAGAR:', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: verdeOscuro)),
                    Text(
                      'Bs. ${montoFinal.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: verdeOscuro),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  '¡Gracias por confiar en Mueblería Edén!\nCamas · Colchones · Garantía de fábrica',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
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
                const SnackBar(
                  content: Text('Comprobante listo para enviar al cliente por WhatsApp.'),
                ),
              );
            },
            icon: const Icon(Icons.share_rounded, size: 18),
            label: const Text('Compartir'),
          ),
        ],
      ),
    );
  }

  Widget _itemComprobante(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700)),
          Text(valor, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);

    try {
      final repository = context.read<RegistroRepository>();
      final nombreProducto = _nombreProductoActual;

      final registro = Registro(
        id: widget.initial?.id,
        titulo: _clienteController.text.trim(),
        descripcion: nombreProducto,
        estado: _estado,
        monto: double.tryParse(_montoController.text.trim()),
        telefono: _telefonoController.text.trim().isEmpty
            ? null
            : _telefonoController.text.trim(),
        createdAt: widget.initial?.createdAt,
        contexto: _contextSnapshot,
      );

      if (widget.initial == null) {
        await repository.create(registro);
      } else {
        await repository.update(registro);
      }

      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rebaja = _rebajaCalculada;
    final porcentaje = _porcentajeDescuento;

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        title: Text(
          widget.initial == null ? 'Nueva Venta' : 'Editar Venta',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
        actions: <Widget>[
          IconButton(
            tooltip: 'Ver Comprobante',
            icon: const Icon(Icons.receipt_long_outlined, color: verdeOscuro),
            onPressed: _mostrarComprobanteModal,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 40),
          children: <Widget>[
            // ── Banner Superior ───────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F4EC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: verdeOscuro.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: const <Widget>[
                  Icon(Icons.storefront_rounded, color: verdeOscuro, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Registro oficial de ventas y despacho de Mueblería Edén',
                      style: TextStyle(color: verdeOscuro, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Datos del Cliente ─────────────────────────
            _buildSectionHeader('1. DATOS DEL CLIENTE', Icons.person_outline),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: verdeOscuro.withValues(alpha: 0.1)),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: <Widget>[
                  TextFormField(
                    controller: _clienteController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Nombre del cliente *',
                      hintText: 'Ej: Carlos Méndez',
                      prefixIcon: const Icon(Icons.person_outline, color: verdeSalvia),
                      filled: true,
                      fillColor: colorFondo,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.length < 3) return 'Mínimo 3 caracteres';
                      if (text.length > 80) return 'Máximo 80 caracteres';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _telefonoController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Teléfono / WhatsApp',
                      hintText: 'Ej: 77812345',
                      prefixIcon: const Icon(Icons.phone_outlined, color: verdeSalvia),
                      filled: true,
                      fillColor: colorFondo,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ── Selección de Producto ─────────────────────
            _buildSectionHeader('2. PRODUCTO Y PRECIO', Icons.bed_outlined),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: verdeOscuro.withValues(alpha: 0.1)),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // SI SE SELECCIONÓ DEL CATÁLOGO: MOSTRAR TARJETA ELEGANTE Y OCULTAR CAMPO DE TEXTO
                  if (_productoSeleccionado != null) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F8F4),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: verdeOscuro.withValues(alpha: 0.22), width: 1.2),
                      ),
                      child: Row(
                        children: <Widget>[
                          ProductImageWidget(
                            imageUrl: _productoSeleccionado!.imagenUrl,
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
                                  children: <Widget>[
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: verdeOscuro.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        _productoSeleccionado!.categoria.toUpperCase(),
                                        style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: verdeOscuro),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text('SKU: ${_productoSeleccionado!.sku}', style: TextStyle(fontSize: 10.5, color: Colors.grey.shade600)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _productoSeleccionado!.nombre,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1C241F)),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Precio catálogo: Bs. ${_productoSeleccionado!.precio.toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 12, color: verdeSalvia, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        TextButton.icon(
                          onPressed: _seleccionarProductoDeCatalogo,
                          icon: const Icon(Icons.swap_horiz_rounded, size: 18, color: verdeOscuro),
                          label: const Text('Cambiar producto', style: TextStyle(color: verdeOscuro, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _productoSeleccionado = null;
                              _precioOriginal = null;
                              _productoController.clear();
                              _montoController.clear();
                            });
                          },
                          icon: const Icon(Icons.edit_note_rounded, size: 18, color: Color(0xFFD97706)),
                          label: const Text('Escribir manual', style: TextStyle(color: Color(0xFFD97706), fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                  ] else ...<Widget>[
                    // SI NO ESTÁ SELECCIONADO DEL CATÁLOGO: BOTÓN PARA BUSCAR + CAMPO DE TEXTO MANUAL
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: verdeOscuro,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _seleccionarProductoDeCatalogo,
                            icon: const Icon(Icons.search_rounded, size: 20),
                            label: const Text('Elegir del Catálogo (Fotos)', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Campo de texto para producto personalizado
                    TextFormField(
                      controller: _productoController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'O escribe un producto personalizado *',
                        hintText: 'Ej: Cama tapizada especial 3 plazas a medida',
                        prefixIcon: const Icon(Icons.bed_outlined, color: verdeSalvia),
                        filled: true,
                        fillColor: colorFondo,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      validator: (value) {
                        if (_productoSeleccionado != null) return null;
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return 'Elige del catálogo o escribe el producto';
                        return null;
                      },
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                  const SizedBox(height: 14),

                  // Monto a cobrar
                  TextFormField(
                    controller: _montoController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Monto total a cobrar (Bs.) *',
                      hintText: 'Ej: 1850',
                      prefixIcon: const Icon(Icons.payments_outlined, color: verdeSalvia),
                      prefixText: 'Bs. ',
                      filled: true,
                      fillColor: colorFondo,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Indica el monto de la venta';
                      final num = double.tryParse(text);
                      if (num == null || num <= 0) return 'Monto no válido';
                      return null;
                    },
                    onChanged: (_) => setState(() {}),
                  ),

                  // Banner de Rebaja / Descuento automático si aplica
                  if (rebaja != null && porcentaje != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDECEB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFD9480F).withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.local_offer_rounded, color: Color(0xFFD9480F), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Rebaja acordada: Bs. ${rebaja.toStringAsFixed(0)} (${porcentaje.toStringAsFixed(1)}% OFF)',
                              style: const TextStyle(
                                color: Color(0xFFD9480F),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ── Método de Pago y Estado ───────────────────
            _buildSectionHeader('3. PAGO Y ENTREGA', Icons.local_shipping_outlined),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: verdeOscuro.withValues(alpha: 0.1)),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('Método de pago:', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF1C241F))),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: <String>['Efectivo', 'QR Simple', 'Transferencia', 'Tarjeta'].map((m) {
                      final selected = _metodoPago == m;
                      return ChoiceChip(
                        label: Text(m),
                        selected: selected,
                        selectedColor: verdeOscuro,
                        backgroundColor: colorFondo,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: selected ? Colors.white : verdeOscuro,
                          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (s) {
                          if (s) setState(() => _metodoPago = m);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Estado de la entrega
                  DropdownButtonFormField<String>(
                    initialValue: _estado,
                    decoration: InputDecoration(
                      labelText: 'Estado de la entrega',
                      prefixIcon: const Icon(Icons.local_shipping_outlined, color: verdeSalvia),
                      filled: true,
                      fillColor: colorFondo,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    items: const <DropdownMenuItem<String>>[
                      DropdownMenuItem(
                        value: 'pendiente',
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.hourglass_empty, size: 18, color: Colors.orange),
                            SizedBox(width: 8),
                            Text('Pendiente de despacho'),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'en_camino',
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.local_shipping_outlined, size: 18, color: Colors.blue),
                            SizedBox(width: 8),
                            Text('En camino al cliente'),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'entregado',
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.check_circle_outline, size: 18, color: Colors.green),
                            SizedBox(width: 8),
                            Text('Entregado con éxito'),
                          ],
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _estado = value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ── Contexto GPS ──────────────────────────────
            _buildSectionHeader('4. UBICACIÓN GPS', Icons.pin_drop_outlined),
            const SizedBox(height: 8),
            if (_contextSnapshot != null)
              ContextCard(snapshot: _contextSnapshot!)
            else
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: const <Widget>[
                    Icon(Icons.location_off_outlined, color: Colors.grey),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Sin ubicación GPS asignada. Se puede registrar ahora y capturar GPS en la pantalla de ubicación.',
                        style: TextStyle(color: Colors.grey, fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // ── Acciones Finales ──────────────────────────
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: verdeOscuro,
                      side: const BorderSide(color: verdeOscuro),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _mostrarComprobanteModal,
                    icon: const Icon(Icons.receipt_long_rounded),
                    label: const Text('Comprobante'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: verdeOscuro,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _busy ? null : _save,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(_busy ? 'Guardando...' : 'Guardar Venta', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: verdeSalvia),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: verdeOscuro,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}

/// Modal selector de productos con buscador en vivo e imágenes reales
class _CatalogoSelectorModal extends StatefulWidget {
  const _CatalogoSelectorModal();

  @override
  State<_CatalogoSelectorModal> createState() => _CatalogoSelectorModalState();
}

class _CatalogoSelectorModalState extends State<_CatalogoSelectorModal> {
  String _busqueda = '';
  String _categoria = 'Todas';
  final TextEditingController _ctrl = TextEditingController();

  static const Color verdeOscuro = Color(0xFF1B3B2B);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<ProductoEden> get _filtrados {
    return ProductoEden.catalogo.where((p) {
      final matchCat = _categoria == 'Todas' || p.categoria == _categoria;
      final q = _busqueda.trim().toLowerCase();
      final matchQuery = q.isEmpty ||
          p.nombre.toLowerCase().contains(q) ||
          p.descripcion.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q);
      return matchCat && matchQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtrados = _filtrados;

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Barra superior de arrastre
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
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Text(
                'Catálogo de Mueblería Edén',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1C241F)),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Buscador
          TextField(
            controller: _ctrl,
            decoration: InputDecoration(
              hintText: 'Buscar cama, colchón o accesorio...',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              filled: true,
              fillColor: const Color(0xFFF9F8F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            onChanged: (v) => setState(() => _busqueda = v),
          ),
          const SizedBox(height: 10),

          // Chips de categoría
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <String>['Todas', 'Camas', 'Colchones', 'Accesorios'].map((c) {
                final sel = _categoria == c;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: sel,
                    selectedColor: verdeOscuro,
                    backgroundColor: const Color(0xFFF9F8F5),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: sel ? Colors.white : verdeOscuro,
                      fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (s) {
                      if (s) setState(() => _categoria = c);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 16),

          // Lista de productos
          Expanded(
            child: filtrados.isEmpty
                ? const Center(child: Text('No se encontraron productos.'))
                : ListView.separated(
                    itemCount: filtrados.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = filtrados[index];
                      return InkWell(
                        onTap: () => Navigator.pop(context, item),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: verdeOscuro.withValues(alpha: 0.12)),
                          ),
                          child: Row(
                            children: <Widget>[
                              ProductImageWidget(
                                imageUrl: item.imagenUrl,
                                width: 54,
                                height: 54,
                                borderRadius: 10,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      item.nombre,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                    ),
                                    Text(
                                      item.descripcion,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: Colors.grey.shade600, fontSize: 11.5),
                                    ),
                                    const SizedBox(height: 2),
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
                              ),
                              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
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
}

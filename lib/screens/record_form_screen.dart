import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/context_snapshot.dart';
import '../models/registro.dart';
import '../repositories/registro_repository.dart';
import '../widgets/context_card.dart';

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
  ContextSnapshot? _contextSnapshot;
  bool _busy = false;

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
  }

  @override
  void dispose() {
    _clienteController.dispose();
    _productoController.dispose();
    _montoController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);

    try {
      final repository = context.read<RegistroRepository>();

      final registro = Registro(
        id: widget.initial?.id,
        titulo: _clienteController.text,
        descripcion: _productoController.text,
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null ? 'Nueva Venta' : 'Editar Venta',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            // ── Nombre del cliente ────────────────────────
            TextFormField(
              controller: _clienteController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre del cliente *',
                hintText: 'Ej: Carlos Méndez',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.length < 3) return 'Mínimo 3 caracteres';
                if (text.length > 80) return 'Máximo 80 caracteres';
                return null;
              },
            ),
            const SizedBox(height: 12),

            // ── Teléfono ──────────────────────────────────
            TextFormField(
              controller: _telefonoController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Teléfono del cliente',
                hintText: 'Ej: 77812345',
                prefixIcon: Icon(Icons.phone_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // ── Producto(s) vendido(s) ────────────────────
            TextFormField(
              controller: _productoController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Producto(s) vendido(s) *',
                hintText: 'Ej: Colchón Ortopédico 2 Plazas + Protector',
                prefixIcon: Icon(Icons.bed_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Indica el producto vendido';
                return null;
              },
            ),
            const SizedBox(height: 12),

            // ── Monto en Bs. ──────────────────────────────
            TextFormField(
              controller: _montoController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Monto total (Bs.) *',
                hintText: 'Ej: 1850',
                prefixIcon: Icon(Icons.payments_outlined),
                prefixText: 'Bs. ',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Indica el monto de la venta';
                final num = double.tryParse(text);
                if (num == null || num <= 0) return 'Monto no válido';
                return null;
              },
            ),
            const SizedBox(height: 12),

            // ── Estado de la entrega ──────────────────────
            DropdownButtonFormField<String>(
              initialValue: _estado,
              decoration: const InputDecoration(
                labelText: 'Estado de la entrega',
                prefixIcon: Icon(Icons.local_shipping_outlined),
                border: OutlineInputBorder(),
              ),
              items: const <DropdownMenuItem<String>>[
                DropdownMenuItem(
                  value: 'pendiente',
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.hourglass_empty,
                          size: 18, color: Colors.orange),
                      SizedBox(width: 8),
                      Text('Pendiente de despacho'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'en_camino',
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.local_shipping_outlined,
                          size: 18, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('En camino al cliente'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'entregado',
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.check_circle_outline,
                          size: 18, color: Colors.green),
                      SizedBox(width: 8),
                      Text('Entregado'),
                    ],
                  ),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _estado = value);
              },
            ),
            const SizedBox(height: 16),

            // ── Contexto GPS ──────────────────────────────
            if (_contextSnapshot != null)
              ContextCard(snapshot: _contextSnapshot!)
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: const <Widget>[
                      Icon(Icons.location_off_outlined, color: Colors.grey),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Sin ubicación GPS. Para agregar la ubicación '
                          'de entrega, ve a "Ubicación GPS de Entrega" '
                          'y usa el botón "Crear venta con esta ubicación".',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // ── Guardar ───────────────────────────────────
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(_busy ? 'Guardando...' : 'Guardar Venta'),
            ),
          ],
        ),
      ),
    );
  }
}

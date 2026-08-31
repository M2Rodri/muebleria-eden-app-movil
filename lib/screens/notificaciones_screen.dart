import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/context_controller.dart';
import '../repositories/registro_repository.dart';
import 'alertas_stock_screen.dart';
import 'context/context_lab_screen.dart';
import 'promociones_screen.dart';
import 'records_screen.dart';

enum TipoNotificacion { stock, entrega, promocion, clima }

class ItemNotificacion {
  const ItemNotificacion({
    required this.id,
    required this.titulo,
    required this.subtitulo,
    required this.detalle,
    required this.tipo,
    required this.fecha,
    required this.icono,
    required this.categoriaLabel,
    required this.colorAcento,
    required this.onTap,
    this.urgente = false,
  });

  final String id;
  final String titulo;
  final String subtitulo;
  final String detalle;
  final TipoNotificacion tipo;
  final DateTime fecha;
  final IconData icono;
  final String categoriaLabel;
  final Color colorAcento;
  final VoidCallback onTap;
  final bool urgente;
}

class NotificacionesScreen extends StatefulWidget {
  const NotificacionesScreen({super.key});

  @override
  State<NotificacionesScreen> createState() => _NotificacionesScreenState();
}

class _NotificacionesScreenState extends State<NotificacionesScreen> {
  String _filtro = 'Todas';
  bool _cargando = true;
  List<ItemNotificacion> _notificaciones = <ItemNotificacion>[];

  static const Color verdeOscuro = Color(0xFF1B3B2B);
  static const Color verdeSalvia = Color(0xFF4E7760);
  static const Color colorFondo = Color(0xFFF9F8F5);

  @override
  void initState() {
    super.initState();
    _cargarNotificaciones();
  }

  Future<void> _cargarNotificaciones() async {
    setState(() => _cargando = true);
    final lista = <ItemNotificacion>[];
    final ahora = DateTime.now();

    try {
      // 1. Alertas de Stock (Críticas de Mueblería Edén)
      lista.add(
        ItemNotificacion(
          id: 'stock-1',
          titulo: 'Stock Crítico: Cama Box Semidoble',
          subtitulo: '0 unidades disponibles en salón',
          detalle: 'Se requiere solicitar reposición al taller de carpintería.',
          tipo: TipoNotificacion.stock,
          categoriaLabel: 'STOCK AGOTADO',
          fecha: ahora.subtract(const Duration(minutes: 15)),
          icono: Icons.inventory_2_outlined,
          colorAcento: const Color(0xFFD9480F),
          urgente: true,
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute<void>(builder: (_) => const AlertasStockScreen()),
          ),
        ),
      );

      lista.add(
        ItemNotificacion(
          id: 'stock-2',
          titulo: 'Bajo Stock: Colchón Ortopédico King',
          subtitulo: 'Queda 1 unidad disponible (Mínimo: 3)',
          detalle: 'Alta demanda en pedidos a domicilio.',
          tipo: TipoNotificacion.stock,
          categoriaLabel: 'INVENTARIO BAJO',
          fecha: ahora.subtract(const Duration(hours: 1)),
          icono: Icons.warning_amber_rounded,
          colorAcento: const Color(0xFFD97706),
          urgente: true,
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute<void>(builder: (_) => const AlertasStockScreen()),
          ),
        ),
      );

      lista.add(
        ItemNotificacion(
          id: 'stock-3',
          titulo: 'Almohada Memory Foam por agotarse',
          subtitulo: 'Quedan 2 unidades en salón',
          detalle: 'Accesorio de alta rotación para combos de descanso.',
          tipo: TipoNotificacion.stock,
          categoriaLabel: 'ACCESORIOS',
          fecha: ahora.subtract(const Duration(hours: 4)),
          icono: Icons.spa_outlined,
          colorAcento: verdeSalvia,
          urgente: false,
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute<void>(builder: (_) => const AlertasStockScreen()),
          ),
        ),
      );

      // 2. Ventas y Entregas Pendientes
      try {
        final registros = await context.read<RegistroRepository>().fetchAll();
        final pendientes = registros.where((r) => r.estado == 'pendiente').toList();

        for (final p in pendientes) {
          lista.add(
            ItemNotificacion(
              id: 'entrega-${p.id}',
              titulo: 'Entrega pendiente: ${p.titulo}',
              subtitulo: p.descripcion,
              detalle: 'Monto: Bs. ${p.monto?.toStringAsFixed(0) ?? '0'} · Tel: ${p.telefono ?? 'No registrado'}. Requiere coordinar flete y ruta GPS.',
              tipo: TipoNotificacion.entrega,
              categoriaLabel: 'DESPACHO PENDIENTE',
              fecha: p.createdAt ?? ahora.subtract(const Duration(minutes: 45)),
              icono: Icons.local_shipping_outlined,
              colorAcento: const Color(0xFF1D709F),
              urgente: false,
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const RecordsScreen(initialFilter: 'pendiente'),
                ),
              ),
            ),
          );
        }
      } catch (_) {}

      // 3. Promociones Vigentes y Ofertas
      lista.add(
        ItemNotificacion(
          id: 'promo-1',
          titulo: 'Semana del Descanso Ortopédico (20% OFF)',
          subtitulo: 'Cama Box King + Colchón King + Almohada',
          detalle: 'Promoción activa hasta el fin de mes. Aplica descuento automático en ventas de salón.',
          tipo: TipoNotificacion.promocion,
          categoriaLabel: 'OFERTA ACTIVA',
          fecha: ahora.subtract(const Duration(days: 1)),
          icono: Icons.local_offer_outlined,
          colorAcento: verdeOscuro,
          urgente: false,
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute<void>(builder: (_) => const PromocionesScreen()),
          ),
        ),
      );

      lista.add(
        ItemNotificacion(
          id: 'promo-2',
          titulo: 'Combo Matrimonial 2 Plazas (15% OFF)',
          subtitulo: 'Cama + Colchón + Juego de Sábanas',
          detalle: 'Disponible para entrega a domicilio inmediata en Santa Cruz.',
          tipo: TipoNotificacion.promocion,
          categoriaLabel: 'COMBO ESPECIAL',
          fecha: ahora.subtract(const Duration(days: 2)),
          icono: Icons.percent_rounded,
          colorAcento: verdeOscuro,
          urgente: false,
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute<void>(builder: (_) => const PromocionesScreen()),
          ),
        ),
      );

      // 4. Clima y Operación en Santa Cruz
      final contextController = context.read<ContextController>();
      final snapshot = contextController.snapshot;
      final temp = snapshot?.weather.temperatureC.toStringAsFixed(1) ?? '28.0';
      final summary = snapshot?.weather.summary ?? 'Despejado';

      lista.add(
        ItemNotificacion(
          id: 'clima-1',
          titulo: 'Reporte Climático Santa Cruz: $temp°C ($summary)',
          subtitulo: 'Condición favorable para traslado de muebles',
          detalle: 'Sin alerta de lluvia. Recomendado despachar colchones y camas tapizadas en camión protegido.',
          tipo: TipoNotificacion.clima,
          categoriaLabel: 'CLIMA Y FLETE',
          fecha: ahora,
          icono: Icons.wb_sunny_outlined,
          colorAcento: const Color(0xFF2E7D32),
          urgente: false,
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute<void>(builder: (_) => const ContextLabScreen()),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _notificaciones = lista;
          _cargando = false;
        });
      }
    }
  }

  List<ItemNotificacion> get _filtradas {
    if (_filtro == 'Todas') return _notificaciones;
    if (_filtro == 'Stock') {
      return _notificaciones.where((n) => n.tipo == TipoNotificacion.stock).toList();
    }
    if (_filtro == 'Entregas') {
      return _notificaciones.where((n) => n.tipo == TipoNotificacion.entrega).toList();
    }
    if (_filtro == 'Promos') {
      return _notificaciones.where((n) => n.tipo == TipoNotificacion.promocion).toList();
    }
    if (_filtro == 'Clima') {
      return _notificaciones.where((n) => n.tipo == TipoNotificacion.clima).toList();
    }
    return _notificaciones;
  }

  String _formatearTiempo(DateTime fecha) {
    final diff = DateTime.now().difference(fecha);
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    return 'Hace ${diff.inDays} d';
  }

  @override
  Widget build(BuildContext context) {
    final filtradas = _filtradas;
    final total = _notificaciones.length;

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        title: const Text(
          'Centro de Notificaciones',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
        actions: <Widget>[
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh_rounded, color: verdeOscuro),
            onPressed: _cargarNotificaciones,
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          // ── Banner Superior Informativo en Estilo Promociones ────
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
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    color: verdeOscuro,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '$total avisos y notificaciones en tiempo real',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: verdeOscuro,
                        ),
                      ),
                      const Text(
                        'Alertas de inventario, entregas pendientes y promociones activas',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF4A6856),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Chips de Filtro ──────────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: <String>['Todas', 'Stock', 'Entregas', 'Promos', 'Clima'].map((f) {
                final selected = _filtro == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      f,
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
                      if (s) setState(() => _filtro = f);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),

          // ── Lista de Notificaciones Ordenada y Elegante ──────────
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator(color: verdeOscuro))
                : filtradas.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(Icons.notifications_off_outlined, size: 54, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            const Text(
                              'Sin notificaciones en esta categoría.',
                              style: TextStyle(fontSize: 15, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
                        itemCount: filtradas.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = filtradas[index];
                          return InkWell(
                            onTap: item.onTap,
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(14),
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
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: item.colorAcento.withValues(alpha: 0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Icon(item.icono, color: item.colorAcento, size: 20),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: item.colorAcento.withValues(alpha: 0.1),
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(color: item.colorAcento.withValues(alpha: 0.3), width: 0.8),
                                              ),
                                              child: Text(
                                                item.categoriaLabel,
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.bold,
                                                  color: item.colorAcento,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              _formatearTiempo(item.fecha),
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          item.titulo,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1C241F),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.subtitulo,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF38433C),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.detalle,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.grey.shade700,
                                            height: 1.25,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: <Widget>[
                                            const Text(
                                              'Ver en módulo',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: verdeOscuro,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            const Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 13,
                                              color: verdeOscuro,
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
}

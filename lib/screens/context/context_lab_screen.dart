import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../controllers/context_controller.dart';
import '../../models/context_snapshot.dart';
import '../../models/registro.dart';
import '../../repositories/registro_repository.dart';
import '../../widgets/context_card.dart';

class ContextLabScreen extends StatefulWidget {
  const ContextLabScreen({super.key});

  @override
  State<ContextLabScreen> createState() => _ContextLabScreenState();
}

class _ZonaSantaCruz {
  const _ZonaSantaCruz({
    required this.nombre,
    required this.distrito,
    required this.lat,
    required this.lng,
    required this.tarifaBase,
  });

  final String nombre;
  final String distrito;
  final double lat;
  final double lng;
  final double tarifaBase;
}

class _ContextLabScreenState extends State<ContextLabScreen> {
  // Tienda Central Mueblería Edén (Punto de origen fijo en Santa Cruz)
  static const double tiendaLat = -17.7833;
  static const double tiendaLng = -63.1821;
  static const String tiendaNombre = 'Mueblería Edén — Tienda Central';

  static const Color verdeOscuro = Color(0xFF1B3B2B);
  static const Color verdeSalvia = Color(0xFF4E7760);
  static const Color colorFondo = Color(0xFFF9F8F5);

  // Catálogo de zonas principales de despacho en Santa Cruz de la Sierra
  static const List<_ZonaSantaCruz> _zonas = <_ZonaSantaCruz>[
    _ZonaSantaCruz(
      nombre: 'Centro / Casco Viejo',
      distrito: 'Distrito 11 · 1er Anillo',
      lat: -17.7833,
      lng: -63.1821,
      tarifaBase: 25.0,
    ),
    _ZonaSantaCruz(
      nombre: 'Equipetrol / Barrio Sirari',
      distrito: 'Distrito 1 · 2do Anillo Norte',
      lat: -17.7689,
      lng: -63.1945,
      tarifaBase: 35.0,
    ),
    _ZonaSantaCruz(
      nombre: 'Plan 3000 / El Mechero',
      distrito: 'Distrito 8 · Zona Sudeste',
      lat: -17.8245,
      lng: -63.1420,
      tarifaBase: 55.0,
    ),
    _ZonaSantaCruz(
      nombre: 'Villa 1ro de Mayo',
      distrito: 'Distrito 7 · Zona Este',
      lat: -17.7950,
      lng: -63.1380,
      tarifaBase: 45.0,
    ),
    _ZonaSantaCruz(
      nombre: 'Pampa de la Isla',
      distrito: 'Distrito 6 · Av. Virgen de Cotoca',
      lat: -17.7620,
      lng: -63.1350,
      tarifaBase: 50.0,
    ),
    _ZonaSantaCruz(
      nombre: 'Doble Vía La Guardia Km 6',
      distrito: 'Distrito 10 · Zona Suroeste',
      lat: -17.8200,
      lng: -63.2200,
      tarifaBase: 45.0,
    ),
    _ZonaSantaCruz(
      nombre: 'Zona Norte / Los Cusis',
      distrito: 'Distrito 5 · Av. Banzer 4to Anillo',
      lat: -17.7550,
      lng: -63.1750,
      tarifaBase: 40.0,
    ),
    _ZonaSantaCruz(
      nombre: 'Satélite Norte / Warnes',
      distrito: 'Norte Integrado · Carretera al Norte',
      lat: -17.5500,
      lng: -63.1700,
      tarifaBase: 120.0,
    ),
  ];

  _ZonaSantaCruz _zonaSeleccionada = _zonas[0];
  final TextEditingController _direccionManualCtrl = TextEditingController();
  final TextEditingController _costoFinalCtrl = TextEditingController(text: '25');
  bool _mostrarSelectorZonas = true;

  @override
  void initState() {
    super.initState();
    _costoFinalCtrl.text = _zonaSeleccionada.tarifaBase.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _direccionManualCtrl.dispose();
    _costoFinalCtrl.dispose();
    super.dispose();
  }

  // Cálculo de distancia en km usando fórmula Haversine (Distance Matrix)
  double _calcularDistanciaKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0; // Radio de la Tierra en km
    final dLat = (lat2 - lat1) * (math.pi / 180.0);
    final dLon = (lon2 - lon1) * (math.pi / 180.0);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * (math.pi / 180.0)) *
            math.cos(lat2 * (math.pi / 180.0)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  double _calcularCostoTransporteSugerido(double distanciaKm) {
    if (distanciaKm <= 1.5) return 25.0;
    final bruto = 25.0 + (distanciaKm - 1.5) * 4.5;
    return (bruto / 5.0).round() * 5.0;
  }

  void _seleccionarZona(_ZonaSantaCruz zona) {
    setState(() {
      _zonaSeleccionada = zona;
      final dist = _calcularDistanciaKm(tiendaLat, tiendaLng, zona.lat, zona.lng);
      final sugerido = _calcularCostoTransporteSugerido(dist);
      _costoFinalCtrl.text = sugerido.toStringAsFixed(0);
    });

    context.read<ContextController>().useCustomLocation(
          latitude: zona.lat,
          longitude: zona.lng,
          zonaName: '${zona.nombre} (${zona.distrito})',
        );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ContextController>();
    final snapshot = controller.snapshot;

    final double latActual = snapshot?.latitude ?? _zonaSeleccionada.lat;
    final double lngActual = snapshot?.longitude ?? _zonaSeleccionada.lng;
    final double distancia = _calcularDistanciaKm(tiendaLat, tiendaLng, latActual, lngActual);
    final double costoSugerido = _calcularCostoTransporteSugerido(distancia);

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        title: const Text('Ubicación y Transporte', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: <Widget>[
          // ── Banner explicativo ────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F4EC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: verdeOscuro.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: const <Widget>[
                Icon(Icons.local_shipping_rounded, color: verdeOscuro, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Geocodificación de entrega, cálculo de distancia y costo de transporte sugerido',
                    style: TextStyle(color: verdeOscuro, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── 1. SELECTOR DE DIRECCIÓN / ZONA EN SANTA CRUZ ──────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: verdeOscuro.withValues(alpha: 0.1)),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: const <Widget>[
                        Icon(Icons.pin_drop_rounded, size: 18, color: verdeOscuro),
                        SizedBox(width: 8),
                        Text(
                          'Dirección de Entrega en Santa Cruz',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF1C241F)),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () => setState(() => _mostrarSelectorZonas = !_mostrarSelectorZonas),
                      child: Text(
                        _mostrarSelectorZonas ? 'Ocultar' : 'Ver zonas',
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: verdeSalvia),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Selector de Zonas Rápidas
                if (_mostrarSelectorZonas) ...<Widget>[
                  const Text(
                    'Zonas sugeridas de entrega:',
                    style: TextStyle(fontSize: 11.5, color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _zonas.map((zona) {
                      final isSel = _zonaSeleccionada.nombre == zona.nombre;
                      return ChoiceChip(
                        label: Text(zona.nombre),
                        selected: isSel,
                        selectedColor: verdeOscuro,
                        backgroundColor: colorFondo,
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          color: isSel ? Colors.white : verdeOscuro,
                          fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (s) {
                          if (s) _seleccionarZona(zona);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                ],

                // Campo para escribir dirección manual con respaldo sin conexión
                TextField(
                  controller: _direccionManualCtrl,
                  decoration: InputDecoration(
                    labelText: 'Dirección o referencia exacta del cliente',
                    hintText: 'Ej: Barrio Equipetrol Calle 7 Este #142',
                    prefixIcon: const Icon(Icons.search_rounded, color: verdeSalvia, size: 20),
                    suffixIcon: _direccionManualCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16),
                            onPressed: () {
                              _direccionManualCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: colorFondo,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── 2. CÁLCULO DE DISTANCIA Y COSTO DE TRANSPORTE ──
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F8F4),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: verdeOscuro.withValues(alpha: 0.22), width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: const <Widget>[
                        Icon(Icons.route_outlined, size: 18, color: verdeOscuro),
                        SizedBox(width: 8),
                        Text(
                          'Cálculo de Costo de Transporte',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: verdeOscuro),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: verdeOscuro.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('API Distance', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: verdeOscuro)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              InkWell(
                                onTap: () {
                                  context.read<ContextController>().useCustomLocation(
                                        latitude: tiendaLat,
                                        longitude: tiendaLng,
                                        zonaName: '$tiendaNombre (Origen)',
                                      );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      duration: Duration(seconds: 2),
                                      backgroundColor: verdeOscuro,
                                      content: Text('🏪 Enfocando Tienda Central de Mueblería Edén en el mapa.'),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: verdeOscuro,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const <Widget>[
                                      Icon(Icons.storefront_rounded, color: Colors.white, size: 13),
                                      SizedBox(width: 4),
                                      Text('Origen (Ver)', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text('Punto de partida', style: TextStyle(fontSize: 10.5, color: Colors.grey)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(tiendaNombre, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text('Distancia calculada: ${distancia.toStringAsFixed(1)} km',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1D709F))),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: verdeOscuro.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        children: <Widget>[
                          const Text('Sugerido:', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          Text(
                            'Bs. ${costoSugerido.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: verdeOscuro),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),

                // Campo editable de Costo Final acordado
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'Costo de transporte final (acordado):',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: TextField(
                        controller: _costoFinalCtrl,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: verdeOscuro),
                        decoration: InputDecoration(
                          prefixText: 'Bs. ',
                          filled: true,
                          fillColor: Colors.white,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── 3. ESTADO / MAPA / CLIMA EN TIEMPO REAL ────────────────────────
          _buildStatus(controller),
          const SizedBox(height: 14),

          // ── 4. BOTONES DE ACCIÓN NATIVA (GPS, ERROR CONTROLADO, OFFLINE) ────
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: verdeOscuro,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: controller.busy ? null : controller.useTarijaApi,
            icon: const Icon(Icons.location_city_outlined),
            label: const Text('1. SANTA CRUZ FIJA + CLIMA REAL', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE8F4EC),
              foregroundColor: verdeOscuro,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: controller.busy ? null : controller.useGpsAndApi,
            icon: const Icon(Icons.gps_fixed),
            label: const Text('2. GPS REAL — DOMICILIO DEL CLIENTE', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFD97706),
              side: const BorderSide(color: Color(0xFFD97706)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: controller.busy ? null : controller.simulateControlledError,
            icon: const Icon(Icons.warning_amber_rounded),
            label: const Text('3. SIMULAR FALLO DE RED (ERROR CONTROLADO)'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: controller.busy ? null : controller.useOfflineRescue,
            icon: const Icon(Icons.health_and_safety_outlined),
            label: const Text('PLAN B — RESCATE OFFLINE'),
          ),

          // ── Botón Registrar Despacho / Transporte ─────────
          if (snapshot != null) ...<Widget>[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: verdeOscuro,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => _mostrarModalRegistrarTransporte(
                  snapshot: snapshot,
                  costoTransporte: double.tryParse(_costoFinalCtrl.text.trim()) ?? costoSugerido,
                  distanciaKm: distancia,
                  zonaNombre: _zonaSeleccionada.nombre,
                ),
                icon: const Icon(Icons.local_shipping_rounded),
                label: const Text('REGISTRAR TRANSPORTE DE ENTREGA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _mostrarModalRegistrarTransporte({
    required ContextSnapshot snapshot,
    required double costoTransporte,
    required double distanciaKm,
    required String zonaNombre,
  }) async {
    final repository = context.read<RegistroRepository>();
    final ventas = await repository.fetchAll();

    if (!mounted) return;

    Registro? ventaSeleccionada = ventas.isNotEmpty ? ventas.first : null;
    String momentoPago = 'anticipado'; // 'anticipado' o 'contraentrega'
    final TextEditingController choferCtrl = TextEditingController(text: 'Don Mario (Camión Blanco)');
    final TextEditingController choferTelCtrl = TextEditingController(text: '78901234');
    final TextEditingController costoEditableCtrl = TextEditingController(text: costoTransporte.toStringAsFixed(0));

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          final costoFinal = double.tryParse(costoEditableCtrl.text.trim()) ?? costoTransporte;
          final montoVenta = ventaSeleccionada?.monto ?? 0.0;
          final totalGeneral = montoVenta + costoFinal;

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(modalCtx).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Row(
                        children: const <Widget>[
                          Icon(Icons.local_shipping_rounded, color: verdeOscuro, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Registrar Transporte de Entrega',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 8),

                  // 1. Selector de Cliente / Venta
                  const Text('1. ¿A QUÉ VENTA SE LE ASIGNA EL TRANSPORTE?',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: verdeOscuro)),
                  const SizedBox(height: 6),
                  if (ventas.isEmpty) ...<Widget>[
                    const Text('No hay ventas registradas aún. Se creará una nueva venta con estos datos.',
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ] else ...<Widget>[
                    DropdownButtonFormField<Registro>(
                      initialValue: ventaSeleccionada,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: colorFondo,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      items: ventas.map((v) {
                        return DropdownMenuItem<Registro>(
                          value: v,
                          child: Text(
                            '${v.titulo} — ${v.descripcion} (Bs. ${v.monto?.toStringAsFixed(0) ?? '0'})',
                            style: const TextStyle(fontSize: 12.5),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setModalState(() => ventaSeleccionada = val),
                    ),
                  ],
                  const SizedBox(height: 14),

                  // 2. Datos de entrega y distancia
                  const Text('2. DATOS DE DESTINO Y TRANSPORTE',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: verdeOscuro)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F8F4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: verdeOscuro.withValues(alpha: 0.15)),
                    ),
                    child: Column(
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            const Text('Zona destino:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            Text(zonaNombre, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            const Text('Distancia desde Tienda:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            Text('${distanciaKm.toStringAsFixed(1)} km',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1D709F))),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            const Text('Clima en destino:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            Text('${snapshot.weather.temperatureC.toStringAsFixed(0)}°C · ${snapshot.weather.summary}',
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF2E7D32))),
                          ],
                        ),
                        const Divider(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            const Text('Costo transporte acordado:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            SizedBox(
                              width: 90,
                              child: TextField(
                                controller: costoEditableCtrl,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.bold, color: verdeOscuro, fontSize: 13),
                                decoration: InputDecoration(
                                  prefixText: 'Bs. ',
                                  filled: true,
                                  fillColor: Colors.white,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                onChanged: (_) => setModalState(() {}),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3. ¿Cuándo se paga el transporte?
                  const Text('3. MODALIDAD DE PAGO DEL TRANSPORTE',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: verdeOscuro)),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: RadioListTile<String>(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: const Text('En tienda (Anticipado)', style: TextStyle(fontSize: 11.5)),
                          value: 'anticipado',
                          groupValue: momentoPago,
                          onChanged: (v) => setModalState(() => momentoPago = v ?? 'anticipado'),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Al chofer (Contra-entrega)', style: TextStyle(fontSize: 11.5)),
                          value: 'contraentrega',
                          groupValue: momentoPago,
                          onChanged: (v) => setModalState(() => momentoPago = v ?? 'contraentrega'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // 4. Chofer / Transporte
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: choferCtrl,
                          style: const TextStyle(fontSize: 12),
                          decoration: InputDecoration(
                            labelText: 'Chofer / Camión',
                            filled: true,
                            fillColor: colorFondo,
                            isDense: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: choferTelCtrl,
                          keyboardType: TextInputType.phone,
                          style: const TextStyle(fontSize: 12),
                          decoration: InputDecoration(
                            labelText: 'Teléfono Chofer',
                            filled: true,
                            fillColor: colorFondo,
                            isDense: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 5. Total
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F4EC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: verdeOscuro.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('Monto Producto: Bs. ${montoVenta.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                            Text('Transporte: Bs. ${costoFinal.toStringAsFixed(0)} ($momentoPago)',
                                style: const TextStyle(fontSize: 11, color: Color(0xFF1D709F), fontWeight: FontWeight.w600)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            const Text('TOTAL GENERAL:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: verdeOscuro)),
                            Text('Bs. ${totalGeneral.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: verdeOscuro)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Botón confirmar
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: verdeOscuro,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        if (ventaSeleccionada != null) {
                          final actualizado = ventaSeleccionada!.copyWith(
                            contexto: snapshot,
                            estado: 'en_camino',
                          );
                          await repository.update(actualizado);
                        }
                        if (context.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: verdeOscuro,
                              content: Text(
                                ventaSeleccionada != null
                                    ? '✅ Transporte de Bs. ${costoFinal.toStringAsFixed(0)} asignado a "${ventaSeleccionada!.titulo}". Pedido En Camino.'
                                    : '✅ Transporte registrado con éxito.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.check_circle_rounded),
                      label: const Text('CONFIRMAR DESPACHO / ENVÍO', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatus(ContextController controller) {
    if (controller.busy) {
      return Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              const CircularProgressIndicator(color: verdeOscuro),
              const SizedBox(width: 16),
              Expanded(child: Text(controller.statusText, style: const TextStyle(fontWeight: FontWeight.w600))),
            ],
          ),
        ),
      );
    }

    if (controller.status == ContextStatus.error) {
      return Card(
        color: Colors.red.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: <Widget>[
              const Icon(Icons.error_outline, size: 50, color: Colors.red),
              const SizedBox(height: 8),
              Text(
                controller.errorMessage ?? 'Error desconocido',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: verdeOscuro),
                onPressed: controller.retry,
                icon: const Icon(Icons.refresh),
                label: const Text('REINTENTAR'),
              ),
            ],
          ),
        ),
      );
    }

    final snapshot = controller.snapshot;
    if (snapshot == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              Icon(Icons.touch_app_outlined, color: Colors.grey),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Selecciona una zona de Santa Cruz o toca un botón para obtener GPS del cliente.',
                ),
              ),
            ],
          ),
        ),
      );
    }

    return _MapaEntrega(snapshot: snapshot);
  }
}

// ── Widget del mapa con selector de capas ────────────────────────
class _MapaEntrega extends StatefulWidget {
  const _MapaEntrega({required this.snapshot});
  final ContextSnapshot snapshot;

  @override
  State<_MapaEntrega> createState() => _MapaEntregaState();
}

enum MapLayerType { streets, googleHybrid, esriSatellite, topo }

class _MapaEntregaState extends State<_MapaEntrega> {
  MapLayerType _selectedLayer = MapLayerType.googleHybrid;

  String get _tileUrl {
    switch (_selectedLayer) {
      case MapLayerType.googleHybrid:
        return 'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}';
      case MapLayerType.esriSatellite:
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case MapLayerType.topo:
        return 'https://tile.opentopomap.org/{z}/{x}/{y}.png';
      case MapLayerType.streets:
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
  }

  int get _maxNativeZoom {
    switch (_selectedLayer) {
      case MapLayerType.googleHybrid:
        return 20;
      case MapLayerType.esriSatellite:
        return 18;
      case MapLayerType.topo:
        return 17;
      case MapLayerType.streets:
        return 19;
    }
  }

  String get _layerTitle {
    switch (_selectedLayer) {
      case MapLayerType.googleHybrid:
        return 'Satelital Híbrido';
      case MapLayerType.esriSatellite:
        return 'Satelital Esri';
      case MapLayerType.topo:
        return 'Relieve';
      case MapLayerType.streets:
        return 'Calles';
    }
  }

  @override
  Widget build(BuildContext context) {
    final point = LatLng(
      widget.snapshot.latitude,
      widget.snapshot.longitude,
    );

    return Column(
      children: <Widget>[
        ContextCard(snapshot: widget.snapshot),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 320,
            child: Stack(
              children: <Widget>[
                FlutterMap(
                  key: ValueKey<String>(
                    'map_${widget.snapshot.latitude}_${widget.snapshot.longitude}_$_selectedLayer',
                  ),
                  options: MapOptions(
                    initialCenter: point,
                    initialZoom: 14.5,
                    maxZoom: 22.0,
                    minZoom: 3.0,
                  ),
                  children: <Widget>[
                    TileLayer(
                      urlTemplate: _tileUrl,
                      maxNativeZoom: _maxNativeZoom,
                      maxZoom: 22.0,
                      userAgentPackageName: 'bo.muebleria.eden',
                    ),
                    MarkerLayer(
                      markers: <Marker>[
                        // Marcador 1: Tienda Central (Origen - Verde)
                        Marker(
                          point: const LatLng(-17.7833, -63.1821),
                          width: 64,
                          height: 52,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1B3B2B),
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: const <BoxShadow>[
                                    BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 1)),
                                  ],
                                ),
                                child: const Text(
                                  '🏪 TIENDA',
                                  style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900),
                                ),
                              ),
                              const Icon(
                                Icons.storefront_rounded,
                                size: 30,
                                color: Color(0xFF1B3B2B),
                              ),
                            ],
                          ),
                        ),
                        // Marcador 2: Domicilio del Cliente (Destino - Rojo Dinámico)
                        Marker(
                          point: point,
                          width: 64,
                          height: 54,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade700,
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: const <BoxShadow>[
                                    BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 1)),
                                  ],
                                ),
                                child: const Text(
                                  '📍 DESTINO',
                                  style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900),
                                ),
                              ),
                              const Icon(
                                Icons.location_pin,
                                size: 34,
                                color: Colors.red,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                // Selector de capas
                Positioned(
                  top: 10,
                  right: 10,
                  child: Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(24),
                    color: Theme.of(context)
                        .colorScheme
                        .surface
                        .withValues(alpha: 0.92),
                    child: PopupMenuButton<MapLayerType>(
                      tooltip: 'Cambiar capa del mapa',
                      initialValue: _selectedLayer,
                      onSelected: (layer) =>
                          setState(() => _selectedLayer = layer),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      itemBuilder: (menuContext) =>
                          <PopupMenuEntry<MapLayerType>>[
                        const PopupMenuItem<MapLayerType>(
                          value: MapLayerType.googleHybrid,
                          child: Row(
                            children: <Widget>[
                              Icon(Icons.satellite_alt, color: Colors.blue),
                              SizedBox(width: 10),
                              Text('Satelital Híbrido (Google)'),
                            ],
                          ),
                        ),
                        const PopupMenuItem<MapLayerType>(
                          value: MapLayerType.esriSatellite,
                          child: Row(
                            children: <Widget>[
                              Icon(Icons.satellite_alt_outlined),
                              SizedBox(width: 10),
                              Text('Satelital Puro (Esri HD)'),
                            ],
                          ),
                        ),
                        const PopupMenuItem<MapLayerType>(
                          value: MapLayerType.streets,
                          child: Row(
                            children: <Widget>[
                              Icon(Icons.map_outlined),
                              SizedBox(width: 10),
                              Text('Calles (OpenStreetMap)'),
                            ],
                          ),
                        ),
                        const PopupMenuItem<MapLayerType>(
                          value: MapLayerType.topo,
                          child: Row(
                            children: <Widget>[
                              Icon(Icons.terrain_outlined),
                              SizedBox(width: 10),
                              Text('Relieve (Topográfico)'),
                            ],
                          ),
                        ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(Icons.layers, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              _layerTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

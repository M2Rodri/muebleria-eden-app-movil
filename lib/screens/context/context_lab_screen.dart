import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../controllers/context_controller.dart';
import '../../models/context_snapshot.dart';
import '../../widgets/context_card.dart';
import '../record_form_screen.dart';

class ContextLabScreen extends StatelessWidget {
  const ContextLabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ContextController>();
    final snapshot = controller.snapshot;

    return Scaffold(
      appBar: AppBar(title: const Text('Ubicación GPS de Entrega')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: <Widget>[
          // ── Encabezado ────────────────────────────────────
          Text(
            'Localizar domicilio del cliente',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Captura el punto exacto de entrega para que el transportista '
            'llegue sin perderse. También consulta el clima para evitar '
            'mover muebles de madera con lluvia.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 14),

          // ── Tarjeta de estado ─────────────────────────────
          _buildStatus(controller),
          const SizedBox(height: 14),

          // ── Botones de acción ─────────────────────────────
          FilledButton.icon(
            onPressed: controller.busy ? null : controller.useTarijaApi,
            icon: const Icon(Icons.location_city_outlined),
            label: const Text('1. SANTA CRUZ FIJA + CLIMA REAL'),
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: controller.busy ? null : controller.useGpsAndApi,
            icon: const Icon(Icons.gps_fixed),
            label: const Text('2. GPS REAL — DOMICILIO DEL CLIENTE'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed:
                controller.busy ? null : controller.simulateControlledError,
            icon: const Icon(Icons.warning_amber_rounded),
            label: const Text('3. SIMULAR FALLO DE RED'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: controller.busy ? null : controller.useOfflineRescue,
            icon: const Icon(Icons.health_and_safety_outlined),
            label: const Text('PLAN B — RESCATE OFFLINE'),
          ),

          // ── Botón crear venta con esta ubicación ─────────
          if (snapshot != null) ...<Widget>[
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () async {
                final changed = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute<bool>(
                    builder: (routeContext) {
                      return RecordFormScreen(initialContext: snapshot);
                    },
                  ),
                );
                if (changed == true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        '✅ Venta registrada con ubicación GPS.',
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('CREAR VENTA CON ESTA UBICACIÓN'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatus(ContextController controller) {
    if (controller.busy) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              Expanded(child: Text(controller.statusText)),
            ],
          ),
        ),
      );
    }

    if (controller.status == ContextStatus.error) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: <Widget>[
              const Icon(Icons.error_outline, size: 50, color: Colors.red),
              const SizedBox(height: 8),
              Text(
                controller.errorMessage ?? 'Error desconocido',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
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
                  'Toca un botón para obtener la ubicación del cliente '
                  'o usar la posición actual del GPS.',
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
                        Marker(
                          point: point,
                          width: 56,
                          height: 56,
                          child: const Icon(
                            Icons.location_pin,
                            size: 52,
                            color: Colors.red,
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

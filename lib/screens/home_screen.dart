import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../controllers/preferences_controller.dart';
import '../repositories/registro_repository.dart';
import '../widgets/mode_banner.dart';
import 'about_adaptation_screen.dart';
import 'alertas_stock_screen.dart';
import 'catalogo_screen.dart';
import 'context/context_lab_screen.dart';
import 'records_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _ventasHoy = 0;
  double _montoHoy = 0.0;
  int _alertasStock = 0;
  bool _loadingResumen = true;

  @override
  void initState() {
    super.initState();
    _cargarResumenDia();
  }

  Future<void> _cargarResumenDia() async {
    setState(() => _loadingResumen = true);
    try {
      final items = await context.read<RegistroRepository>().fetchAll();
      final hoy = DateTime.now();
      final ventasDeHoy = items.where((item) {
        if (item.createdAt == null) return false;
        final f = item.createdAt!;
        return f.year == hoy.year &&
            f.month == hoy.month &&
            f.day == hoy.day;
      }).toList();

      final alertas = items
          .where((item) => item.estado == 'pendiente')
          .length;

      if (mounted) {
        setState(() {
          _ventasHoy = ventasDeHoy.length;
          _montoHoy = ventasDeHoy.fold(
            0.0,
            (sum, item) => sum + (item.monto ?? 0.0),
          );
          _alertasStock = alertas;
          _loadingResumen = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingResumen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<AppConfig>();
    final preferences = context.watch<PreferencesController>();
    final nombre = preferences.name.isEmpty ? 'Dueño' : preferences.name;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mueblería Edén'),
        centerTitle: true,
        actions: <Widget>[
          if (config.useSupabase)
            IconButton(
              tooltip: 'Cerrar sesión',
              onPressed: () {
                Supabase.instance.client.auth.signOut();
              },
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      body: Column(
        children: <Widget>[
          ModeBanner(live: config.useSupabase),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _cargarResumenDia,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: <Widget>[
                  // ── Saludo ──────────────────────────────────────
                  Text(
                    '¡Hola, $nombre! 👋',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Camas · Colchones · Accesorios · Santa Cruz',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // ── Tarjeta Resumen del Día ──────────────────────
                  Card(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _loadingResumen
                          ? const Center(child: CircularProgressIndicator())
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    const Icon(Icons.today_outlined),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Resumen de hoy',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: _ResumenChip(
                                        icono: Icons.shopping_bag_outlined,
                                        valor: '$_ventasHoy',
                                        etiqueta: 'Ventas hoy',
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _ResumenChip(
                                        icono: Icons.payments_outlined,
                                        valor: 'Bs. ${_montoHoy.toStringAsFixed(0)}',
                                        etiqueta: 'Monto total',
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _ResumenChip(
                                        icono: Icons.warning_amber_outlined,
                                        valor: '$_alertasStock',
                                        etiqueta: 'Pendientes',
                                        color: _alertasStock > 0
                                            ? Colors.orange
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                                if (_ventasHoy == 0)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 8),
                                    child: Text(
                                      'Todavía no hay ventas registradas hoy.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // ── Menú de Módulos ──────────────────────────────
                  _MenuCard(
                    icon: Icons.receipt_long_outlined,
                    title: '1. Ventas y Entregas',
                    subtitle: 'Registrar y gestionar ventas a domicilio',
                    onTap: () => _ir(context, const RecordsScreen()),
                  ),
                  _MenuCard(
                    icon: Icons.map_outlined,
                    title: '2. Ubicación GPS de Entrega',
                    subtitle: 'GPS + mapa para localizar al cliente',
                    onTap: () => _ir(context, const ContextLabScreen()),
                  ),
                  _MenuCard(
                    icon: Icons.inventory_2_outlined,
                    title: '3. Alertas de Stock',
                    subtitle: 'Productos con bajo inventario',
                    onTap: () => _ir(context, const AlertasStockScreen()),
                  ),
                  _MenuCard(
                    icon: Icons.bed_outlined,
                    title: '4. Catálogo de Productos',
                    subtitle: 'Precios y medidas de camas y colchones',
                    onTap: () => _ir(context, const CatalogoScreen()),
                  ),
                  _MenuCard(
                    icon: Icons.tune,
                    title: '5. Ajustes y Preferencias',
                    subtitle: 'Nombre, sucursal y configuración',
                    onTap: () => _ir(context, const SettingsScreen()),
                  ),
                  _MenuCard(
                    icon: Icons.info_outline,
                    title: '6. Sobre esta App',
                    subtitle: 'Adaptación del proyecto al negocio real',
                    onTap: () => _ir(context, const AboutAdaptationScreen()),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _ir(BuildContext context, Widget pantalla) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => pantalla),
    ).then((_) => _cargarResumenDia());
  }
}

// ── Widget chip de resumen ────────────────────────────────────────
class _ResumenChip extends StatelessWidget {
  const _ResumenChip({
    required this.icono,
    required this.valor,
    required this.etiqueta,
    this.color,
  });

  final IconData icono;
  final String valor;
  final String etiqueta;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(icono, color: color),
        const SizedBox(height: 4),
        Text(
          valor,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: color,
          ),
        ),
        Text(
          etiqueta,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ── Tarjeta de menú ───────────────────────────────────────────────
class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

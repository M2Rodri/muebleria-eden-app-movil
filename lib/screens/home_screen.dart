import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../controllers/preferences_controller.dart';
import '../repositories/registro_repository.dart';
import '../services/backend_api_service.dart';
import 'about_adaptation_screen.dart';
import 'alertas_stock_screen.dart';
import 'catalogo_screen.dart';
import 'context/context_lab_screen.dart';
import 'promociones_screen.dart';
import 'record_form_screen.dart';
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
  int _currentNavIndex = 0;

  // Paleta de colores cálida y elegante (Verde oscuro, Salvia, Crema y Pasteles)
  static const Color colorFondo = Color(0xFFF9F8F5); // Crema / Blanco cálido
  static const Color verdeOscuro = Color(0xFF1B3B2B); // Verde oscuro premium
  static const Color verdeSalvia = Color(0xFF4E7760); // Verde salvia suave
  static const Color textoPrincipal = Color(0xFF1C241F);
  static const Color textoSecundario = Color(0xFF717D75);

  @override
  void initState() {
    super.initState();
    _cargarResumenDia();
  }

  Future<void> _cargarResumenDia() async {
    setState(() => _loadingResumen = true);
    try {
      try {
        final backendApi = context.read<BackendApiService>();
        final stats = await backendApi.getDashboardStats();
        if (mounted && stats.isNotEmpty) {
          setState(() {
            _ventasHoy = (stats['totalVentasHoy'] ?? stats['ventasHoy'] as num?)?.toInt() ?? 0;
            _montoHoy = (stats['montoTotalHoy'] ?? stats['montoHoy'] as num?)?.toDouble() ?? 0.0;
            _alertasStock = (stats['alertasStock'] ?? stats['totalAlertas'] as num?)?.toInt() ?? 0;
            _loadingResumen = false;
          });
          return;
        }
      } catch (_) {}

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

  void _ir(Widget pantalla) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => pantalla),
    ).then((_) => _cargarResumenDia());
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<AppConfig>();
    final preferences = context.watch<PreferencesController>();
    final nombre = preferences.name.isEmpty ? 'Dueño' : preferences.name;

    return Scaffold(
      backgroundColor: colorFondo,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: verdeOscuro,
          backgroundColor: Colors.white,
          onRefresh: _cargarResumenDia,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
            children: <Widget>[
              // ── 1. ENCABEZADO CON MENÚ DE 3 LÍNEAS ────────────────────
              _buildHeader(config),
              const SizedBox(height: 14),

              // ── 2. BANNER DE CONEXIÓN SUPABASE ─────────────────────────
              _buildConnectionBanner(config),
              const SizedBox(height: 16),

              // ── 3. SALUDO CON ILUSTRACIÓN DE INTERIOR DE HOGAR ─────────
              _buildGreeting(nombre),
              const SizedBox(height: 16),

              // ── 4. RESUMEN DEL DÍA (CON ACCESOS INTERACTIVOS) ──────────
              _buildSummaryCard(),
              const SizedBox(height: 12),

              // ── 5. SECCIÓN PRINCIPAL: CUADRÍCULA DE MÓDULOS ───────────
              _buildModuleGrid(),
              const SizedBox(height: 22),
            ],
          ),
        ),
      ),
      // ── 6. BARRA DE NAVEGACIÓN FLOTANTE ELEVADA SIMPLIFICADA ──────────
      extendBody: true,
      bottomNavigationBar: _buildFloatingBottomNav(),
    );
  }

  // =========================================================================
  // SECCIÓN 1: ENCABEZADO CON MENÚ DE 3 LÍNEAS (Ajustes y Acerca de la app)
  // =========================================================================
  Widget _buildHeader(AppConfig config) {
    return Row(
      children: <Widget>[
        PopupMenuButton<String>(
          offset: const Offset(0, 48),
          elevation: 6,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: verdeOscuro.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          onSelected: (value) {
            if (value == 'ajustes') {
              _ir(const SettingsScreen());
            } else if (value == 'acerca') {
              _ir(const AboutAdaptationScreen());
            }
          },
          itemBuilder: (context) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              value: 'ajustes',
              child: Row(
                children: const <Widget>[
                  Icon(Icons.settings_outlined, color: verdeOscuro, size: 20),
                  SizedBox(width: 12),
                  Text(
                    'Ajustes y Preferencias',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                      color: textoPrincipal,
                    ),
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(height: 1),
            PopupMenuItem<String>(
              value: 'acerca',
              child: Row(
                children: const <Widget>[
                  Icon(Icons.info_outline_rounded, color: verdeOscuro, size: 20),
                  SizedBox(width: 12),
                  Text(
                    'Acerca de la app',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                      color: textoPrincipal,
                    ),
                  ),
                ],
              ),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: verdeOscuro.withValues(alpha: 0.12),
                width: 1,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.menu_rounded,
              color: verdeOscuro,
              size: 22,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const <Widget>[
              Text(
                'Mueblería Edén',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: textoPrincipal,
                  letterSpacing: -0.4,
                ),
              ),
              Text(
                'Tu negocio, siempre contigo.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: textoSecundario,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        if (config.useSupabase)
          IconButton.outlined(
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: verdeOscuro,
              side: BorderSide(
                color: verdeOscuro.withValues(alpha: 0.2),
                width: 1,
              ),
              elevation: 1,
              shadowColor: Colors.black12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            tooltip: 'Cerrar sesión',
            onPressed: () => Supabase.instance.client.auth.signOut(),
            icon: const Icon(Icons.logout_rounded, size: 19, color: verdeOscuro),
          ),
      ],
    );
  }

  // =========================================================================
  // SECCIÓN 2: BANNER DE CONEXIÓN SUPABASE
  // =========================================================================
  Widget _buildConnectionBanner(AppConfig config) {
    final bool isLive = config.useSupabase;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isLive ? verdeOscuro : const Color(0xFF2C3E50),
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: (isLive ? verdeOscuro : const Color(0xFF2C3E50))
                .withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isLive ? Icons.shield_outlined : Icons.offline_bolt_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isLive ? 'MODO SUPABASE' : 'MODO DEMO',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                Text(
                  isLive
                      ? 'Auth + PostgreSQL + RLS'
                      : 'Datos locales en memoria',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF0F261B),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF386B4F),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 6.5,
                  height: 6.5,
                  decoration: BoxDecoration(
                    color: isLive ? const Color(0xFF4EFA8B) : Colors.amberAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  isLive ? 'Conectado' : 'Offline',
                  style: const TextStyle(
                    color: Color(0xFFE8F5EE),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // SECCIÓN 3: SALUDO (Ilustración detallada de sillón, cuadros y planta)
  // =========================================================================
  Widget _buildGreeting(String nombre) {
    return Row(
      children: <Widget>[
        // Ilustración de interior de hogar: sillón con sombreado + cuadros de pared + planta
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: verdeSalvia.withValues(alpha: 0.18),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const CustomPaint(
            size: Size(56, 56),
            painter: _InteriorIllustrationPainter(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '¡Hola, $nombre! 👋',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textoPrincipal,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 1),
              const Text(
                'Camas · Colchones · Accesorios · Santa Cruz',
                style: TextStyle(
                  fontSize: 12,
                  color: textoSecundario,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // SECCIÓN 4: RESUMEN DEL DÍA (CON ACCESOS DIRECTOS INTERACTIVOS)
  // =========================================================================
  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 5),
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
                  Icon(Icons.calendar_today_outlined, size: 15, color: verdeSalvia),
                  SizedBox(width: 7),
                  Text(
                    'Resumen de hoy',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: textoPrincipal,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => _ir(const RecordsScreen()),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    children: const <Widget>[
                      Text(
                        'Ver todo',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: verdeSalvia,
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, size: 16, color: verdeSalvia),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_loadingResumen)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: verdeOscuro,
                ),
              ),
            )
          else ...<Widget>[
            Row(
              children: <Widget>[
                // 1. Ventas hoy (Tocar para ver listado)
                Expanded(
                  child: _buildMetricItem(
                    icon: Icons.shopping_bag_outlined,
                    value: '$_ventasHoy',
                    label: 'Ventas hoy',
                    bgColor: const Color(0xFFF1F8F4),
                    iconColor: const Color(0xFF2E7D32),
                    onTap: () => _ir(const RecordsScreen()),
                  ),
                ),
                const SizedBox(width: 10),
                // 2. Monto total (Verde billete - Tocar para ver ventas)
                Expanded(
                  child: _buildMetricItem(
                    icon: Icons.payments_outlined,
                    value: 'Bs. ${_montoHoy.toStringAsFixed(0)}',
                    label: 'Monto total',
                    bgColor: const Color(0xFFEFF8F2),
                    iconColor: const Color(0xFF257942),
                    onTap: () => _ir(const RecordsScreen()),
                  ),
                ),
                const SizedBox(width: 10),
                // 3. Pendientes (Triángulo naranja - Tocar para ver pendientes)
                Expanded(
                  child: _buildMetricItem(
                    icon: Icons.warning_amber_rounded,
                    value: '$_alertasStock',
                    label: 'Pendientes',
                    bgColor: const Color(0xFFFEF6E9),
                    iconColor: const Color(0xFFE67E22),
                    onTap: () => _ir(const RecordsScreen(initialFilter: 'pendiente')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () => _ir(const RecordsScreen()),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: colorFondo,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      _ventasHoy == 0
                          ? 'Todavía no hay ventas registradas hoy.'
                          : '$_ventasHoy venta(s) registradas con éxito. Toca para ver.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: textoSecundario,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required IconData icon,
    required String value,
    required String label,
    required Color bgColor,
    required Color iconColor,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: iconColor.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
          child: Column(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(icon, color: iconColor, size: 17),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: textoPrincipal,
                ),
              ),
              const SizedBox(height: 1),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: textoSecundario,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 13,
                    color: iconColor.withValues(alpha: 0.7),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // SECCIÓN 5: CUADRÍCULA (Módulo de Promociones integrado según ProyectoSistemaVenta)
  // =========================================================================
  Widget _buildModuleGrid() {
    return Column(
      children: <Widget>[
        // Fila 1: Tarjetas 1 y 2
        Row(
          children: <Widget>[
            Expanded(
              child: _ModuleCard(
                title: 'Ventas y\nEntregas',
                description: 'Registrar y gestionar ventas a domicilio',
                icon: Icons.shopping_cart_outlined,
                watermarkIcon: Icons.local_shipping_rounded,
                bgColor: const Color(0xFFE2F4E9), // Verde pastel vivo
                accentColor: const Color(0xFF1E7A3E),
                onTap: () => _ir(const RecordsScreen()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ModuleCard(
                title: 'Ubicación GPS\nde Entrega',
                description: 'GPS + mapa para localizar al cliente',
                icon: Icons.location_on_outlined,
                watermarkIcon: Icons.pin_drop_rounded,
                bgColor: const Color(0xFFE0F0F8), // Azul pastel vivo
                accentColor: const Color(0xFF1D709F),
                onTap: () => _ir(const ContextLabScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Fila 2: Tarjetas 3 y 4
        Row(
          children: <Widget>[
            Expanded(
              child: _ModuleCard(
                title: 'Alertas de\nStock',
                description: 'Productos con bajo inventario',
                icon: Icons.notifications_none_outlined,
                watermarkIcon: Icons.all_inbox_rounded,
                bgColor: const Color(0xFFFEEEDB), // Naranja/Ámbar pastel vivo
                accentColor: const Color(0xFFD97706),
                onTap: () => _ir(const AlertasStockScreen()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ModuleCard(
                title: 'Catálogo de\nProductos',
                description: 'Precios y medidas de camas y colchones',
                icon: Icons.bed_outlined,
                watermarkIcon: Icons.bed_rounded,
                bgColor: const Color(0xFFEFE6FA), // Morado/Lila pastel vivo
                accentColor: const Color(0xFF7C3AED),
                onTap: () => _ir(const CatalogoScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Fila 3: Tarjeta 5 (Módulo de Promociones - Full Ancho)
        _ModuleCardFullWidth(
          title: 'Módulo de Promociones',
          description: 'Descuentos, ofertas vigentes y combos especiales',
          icon: Icons.local_offer_outlined,
          watermarkIcon: Icons.percent_rounded,
          bgColor: const Color(0xFFFDECEB), // Coral/Naranja cálido pastel vivo
          accentColor: const Color(0xFFD9480F),
          onTap: () => _ir(const PromocionesScreen()),
        ),
      ],
    );
  }

  // =========================================================================
  // SECCIÓN 6: BARRA DE NAVEGACIÓN FLOTANTE ELEVADA (Inicio, +, Acceso Rápido)
  // =========================================================================
  Widget _buildFloatingBottomNav() {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.09),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              // Botón 1: Inicio (Izquierda)
              _buildNavItem(
                icon: Icons.home_rounded,
                label: 'Inicio',
                isSelected: _currentNavIndex == 0,
                onTap: () => setState(() => _currentNavIndex = 0),
              ),
              // Espacio central para la bolita flotante (+)
              const SizedBox(width: 70),
              // Botón 2: Acceso rápido a Promociones (Derecha)
              _buildNavItem(
                icon: Icons.local_offer_outlined,
                label: 'Promociones',
                isSelected: _currentNavIndex == 1,
                onTap: () {
                  setState(() => _currentNavIndex = 1);
                  _ir(const PromocionesScreen());
                },
              ),
            ],
          ),
          // Botón central flotante (+)
          Positioned(
            top: -14,
            child: GestureDetector(
              onTap: () async {
                final changed = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute<bool>(
                    builder: (_) => const RecordFormScreen(),
                  ),
                );
                if (changed == true) _cargarResumenDia();
              },
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: verdeOscuro,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: verdeOscuro.withValues(alpha: 0.38),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              icon,
              size: 23,
              color: isSelected ? verdeOscuro : const Color(0xFFA0A8A3),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                color: isSelected ? verdeOscuro : const Color(0xFFA0A8A3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// WIDGETS AUXILIARES: TARJETAS CON FLECHA '›' EN SU PROPIA FILA INFERIOR
// ===========================================================================
class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.watermarkIcon,
    required this.bgColor,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final IconData watermarkIcon;
  final Color bgColor;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 148,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.18),
            width: 1.0,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: accentColor.withValues(alpha: 0.18),
              blurRadius: 10,
              offset: const Offset(0, 3.5),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 5,
              offset: const Offset(0, 1.5),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Fila superior: Ícono circular + Título y Descripción
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(icon, color: accentColor, size: 19),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1C241F),
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF637368),
                          height: 1.18,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Fila inferior: Botón circular con flecha '›' + Marca de agua sutil en la misma fila
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 4,
                        offset: const Offset(0, 1.5),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: Color(0xFF637368),
                    ),
                  ),
                ),
                Icon(
                  watermarkIcon,
                  size: 32,
                  color: accentColor.withValues(alpha: 0.22),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleCardFullWidth extends StatelessWidget {
  const _ModuleCardFullWidth({
    required this.title,
    required this.description,
    required this.icon,
    required this.watermarkIcon,
    required this.bgColor,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final IconData watermarkIcon;
  final Color bgColor;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 74,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.18),
            width: 1.0,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: accentColor.withValues(alpha: 0.18),
              blurRadius: 10,
              offset: const Offset(0, 3.5),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 5,
              offset: const Offset(0, 1.5),
            ),
          ],
        ),
        child: Stack(
          children: <Widget>[
            Positioned(
              right: 48,
              bottom: -10,
              child: Icon(
                watermarkIcon,
                size: 64,
                color: accentColor.withValues(alpha: 0.16),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(icon, color: accentColor, size: 19),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1C241F),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF637368),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 1.5),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: 19,
                        color: Color(0xFF637368),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// ILUSTRACIÓN VECTORIAL ARTESANAL: DORMITORIO CON CAMA ORTOPÉDICA, CUADROS Y PLANTA
// ===========================================================================
class _InteriorIllustrationPainter extends CustomPainter {
  const _InteriorIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Fondo suave con gradiente cálido salvia
    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      const Radius.circular(18),
    );
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[Color(0xFFE8F2EC), Color(0xFFD6E7DC)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRRect(bgRect, bgPaint);

    final borderPaint = Paint()
      ..color = const Color(0xFF4E7760).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRRect(bgRect, borderPaint);

    // 2. Cuadros decorativos en la pared del dormitorio
    // Cuadro 1 (Arriba izquierda)
    final frame1 = RRect.fromRectAndRadius(
      const Rect.fromLTWH(8, 7, 13, 14),
      const Radius.circular(2),
    );
    final frame1Paint = Paint()..color = const Color(0xFFD4AF37).withValues(alpha: 0.7);
    canvas.drawRRect(frame1, frame1Paint);
    final frame1Inner = RRect.fromRectAndRadius(
      const Rect.fromLTWH(9.5, 8.5, 10, 11),
      const Radius.circular(1.2),
    );
    final frame1InnerPaint = Paint()..color = const Color(0xFFEBF4EE);
    canvas.drawRRect(frame1Inner, frame1InnerPaint);
    // Paisaje minimalista en el cuadro
    final artSun = Paint()..color = const Color(0xFFE59866);
    canvas.drawCircle(const Offset(14.5, 12), 2.0, artSun);
    final artHill = Paint()..color = const Color(0xFF52796F);
    final hillPath = Path()
      ..moveTo(9.5, 19.5)
      ..lineTo(14, 15.5)
      ..lineTo(17.5, 17.5)
      ..lineTo(19.5, 16)
      ..lineTo(19.5, 19.5)
      ..close();
    canvas.drawPath(hillPath, artHill);

    // Cuadro 2 (Arriba centro-derecha)
    final frame2 = RRect.fromRectAndRadius(
      const Rect.fromLTWH(24, 8, 9, 10),
      const Radius.circular(1.5),
    );
    final frame2Paint = Paint()..color = const Color(0xFF8D6E63).withValues(alpha: 0.6);
    canvas.drawRRect(frame2, frame2Paint);
    final frame2Inner = RRect.fromRectAndRadius(
      const Rect.fromLTWH(25, 9, 7, 8),
      const Radius.circular(1),
    );
    final frame2InnerPaint = Paint()..color = const Color(0xFFFFF3E0);
    canvas.drawRRect(frame2Inner, frame2InnerPaint);
    final artGeo = Paint()..color = const Color(0xFFD35400).withValues(alpha: 0.7);
    canvas.drawCircle(const Offset(28.5, 13), 1.8, artGeo);

    // 3. Planta de dormitorio a la derecha
    final potPath = Path()
      ..moveTo(44, 40)
      ..lineTo(49, 40)
      ..lineTo(48, 48)
      ..lineTo(45, 48)
      ..close();
    final potPaint = Paint()..color = const Color(0xFFD35400).withValues(alpha: 0.85);
    canvas.drawPath(potPath, potPaint);
    final potRim = RRect.fromRectAndRadius(
      const Rect.fromLTWH(43, 38.5, 7, 2),
      const Radius.circular(1),
    );
    canvas.drawRRect(potRim, Paint()..color = const Color(0xFFBA4A00));
    final leafPaint1 = Paint()..color = const Color(0xFF2D6A4F);
    final leafPaint2 = Paint()..color = const Color(0xFF52B788);
    final leaf1 = Path()
      ..moveTo(46, 39)
      ..quadraticBezierTo(43, 31, 41, 32)
      ..quadraticBezierTo(44, 35, 46, 39);
    canvas.drawPath(leaf1, leafPaint1);
    final leaf2 = Path()
      ..moveTo(46, 39)
      ..quadraticBezierTo(46, 26, 48, 25)
      ..quadraticBezierTo(48, 32, 46, 39);
    canvas.drawPath(leaf2, leafPaint2);

    // 4. Alfombra / base
    final rugRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(6, 47, 36, 4),
      const Radius.circular(2),
    );
    final rugPaint = Paint()..color = const Color(0xFFCADBD0);
    canvas.drawRRect(rugRect, rugPaint);

    // 5. CAMA ORTOPÉDICA & BOX SPRING (Mueblería Edén)
    // Sombra proyectada en la base
    final shadowPaint = Paint()
      ..color = const Color(0xFF1B3B2B).withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawOval(const Rect.fromLTWH(7, 46, 34, 4), shadowPaint);

    // Patas de madera de la cama
    final legPaint = Paint()
      ..color = const Color(0xFF6E473B)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(9, 44), const Offset(9, 48), legPaint);
    canvas.drawLine(const Offset(37, 44), const Offset(37, 48), legPaint);

    // Cabecera acolchonada premium (Headboard)
    final headboardRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(7, 21, 32, 16),
      const Radius.circular(3.5),
    );
    final headboardPaint = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[Color(0xFF244C37), Color(0xFF163224)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(const Rect.fromLTWH(7, 21, 32, 16));
    canvas.drawRRect(headboardRect, headboardPaint);

    // Botones de capitoneado en la cabecera
    final tuftPaint = Paint()..color = const Color(0xFF386B4F);
    canvas.drawCircle(const Offset(13, 26), 1.0, tuftPaint);
    canvas.drawCircle(const Offset(23, 26), 1.0, tuftPaint);
    canvas.drawCircle(const Offset(33, 26), 1.0, tuftPaint);

    // Almohadas ortopédicas (2 almohadas esponjosas)
    final pillowPaint = Paint()..color = Colors.white;
    final pillowShadow = Paint()..color = const Color(0xFFC2D6CC);
    // Almohada 1 (izquierda)
    final pillow1 = RRect.fromRectAndRadius(
      const Rect.fromLTWH(9, 29, 12, 6.5),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(pillow1, pillowShadow);
    final pillow1Top = RRect.fromRectAndRadius(
      const Rect.fromLTWH(9.5, 29, 11, 5.5),
      const Radius.circular(2),
    );
    canvas.drawRRect(pillow1Top, pillowPaint);
    // Almohada 2 (derecha)
    final pillow2 = RRect.fromRectAndRadius(
      const Rect.fromLTWH(24, 29, 12, 6.5),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(pillow2, pillowShadow);
    final pillow2Top = RRect.fromRectAndRadius(
      const Rect.fromLTWH(24.5, 29, 11, 5.5),
      const Radius.circular(2),
    );
    canvas.drawRRect(pillow2Top, pillowPaint);

    // Colchón ortopédico base (Box spring y colchón)
    final mattressRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(8, 33, 31, 12),
      const Radius.circular(3),
    );
    final mattressPaint = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[Color(0xFFF7FAF8), Color(0xFFE3EFE8)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(const Rect.fromLTWH(8, 33, 31, 12));
    canvas.drawRRect(mattressRect, mattressPaint);

    // Cubrecama / Edredón doblado en verde esmeralda y mostaza
    final duvetRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(8, 37, 31, 8),
      const Radius.circular(2.5),
    );
    final duvetPaint = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[Color(0xFF2C5E45), Color(0xFF1A3829)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(const Rect.fromLTWH(8, 37, 31, 8));
    canvas.drawRRect(duvetRect, duvetPaint);

    // Ribete o banda decorativa mostaza/dorada del edredón
    final goldTrim = RRect.fromRectAndRadius(
      const Rect.fromLTWH(8, 36.5, 31, 1.5),
      const Radius.circular(0.7),
    );
    canvas.drawRRect(goldTrim, Paint()..color = const Color(0xFFE5A93C));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

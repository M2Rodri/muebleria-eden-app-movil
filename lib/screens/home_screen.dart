import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../controllers/preferences_controller.dart';
import '../repositories/registro_repository.dart';
import 'about_adaptation_screen.dart';
import 'alertas_stock_screen.dart';
import 'catalogo_screen.dart';
import 'context/context_lab_screen.dart';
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
        child: RefreshIndicator(
          color: verdeOscuro,
          backgroundColor: Colors.white,
          onRefresh: _cargarResumenDia,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
            children: <Widget>[
              // ── 1. ENCABEZADO ─────────────────────────────────────────
              _buildHeader(config),
              const SizedBox(height: 18),

              // ── 2. BANNER DE CONEXIÓN ──────────────────────────────────
              _buildConnectionBanner(config),
              const SizedBox(height: 22),

              // ── 3. SALUDO ─────────────────────────────────────────────
              _buildGreeting(nombre),
              const SizedBox(height: 20),

              // ── 4. RESUMEN DEL DÍA ─────────────────────────────────────
              _buildSummaryCard(),
              const SizedBox(height: 24),

              // ── 5. SECCIÓN PRINCIPAL: CUADRÍCULA DE TARJETAS ───────────
              _buildModuleGrid(),
            ],
          ),
        ),
      ),
      // ── 6. BARRA DE NAVEGACIÓN FLOTANTE ELEVADA ───────────────────────
      extendBody: true,
      bottomNavigationBar: _buildFloatingBottomNav(),
    );
  }

  // =========================================================================
  // SECCIÓN 1: ENCABEZADO
  // =========================================================================
  Widget _buildHeader(AppConfig config) {
    return Row(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: verdeOscuro.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.bed_outlined,
            color: verdeOscuro,
            size: 24,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const <Widget>[
              Text(
                'Mueblería Edén',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: textoPrincipal,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Tu negocio, siempre contigo.',
                style: TextStyle(
                  fontSize: 13,
                  color: textoSecundario,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        if (config.useSupabase)
          IconButton.filledTonal(
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.red.shade400,
              elevation: 1,
              shadowColor: Colors.black12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            tooltip: 'Cerrar sesión',
            onPressed: () => Supabase.instance.client.auth.signOut(),
            icon: const Icon(Icons.logout_rounded, size: 20),
          ),
      ],
    );
  }

  // =========================================================================
  // SECCIÓN 2: BANNER DE CONEXIÓN
  // =========================================================================
  Widget _buildConnectionBanner(AppConfig config) {
    final bool isLive = config.useSupabase;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: isLive ? verdeOscuro : const Color(0xFF2C3E50),
        borderRadius: BorderRadius.circular(22),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: (isLive ? verdeOscuro : const Color(0xFF2C3E50))
                .withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isLive ? Icons.shield_outlined : Icons.offline_bolt_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isLive ? 'MODO SUPABASE' : 'MODO DEMO',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  isLive
                      ? 'Auth + PostgreSQL + RLS'
                      : 'Datos locales en memoria',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: isLive ? const Color(0xFF4EFA8B) : Colors.amberAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isLive ? 'Conectado' : 'Offline',
                  style: const TextStyle(
                    color: Colors.white,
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
  // SECCIÓN 3: SALUDO
  // =========================================================================
  Widget _buildGreeting(String nombre) {
    return Row(
      children: <Widget>[
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFFE8F2EC), Color(0xFFD6E8DE)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: verdeSalvia.withValues(alpha: 0.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.home_outlined,
              color: verdeOscuro,
              size: 28,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '¡Hola, $nombre! 👋',
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: textoPrincipal,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Camas · Colchones · Accesorios · Santa Cruz',
                style: TextStyle(
                  fontSize: 12.5,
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
  // SECCIÓN 4: RESUMEN DEL DÍA
  // =========================================================================
  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: const <Widget>[
              Icon(Icons.calendar_today_outlined, size: 16, color: verdeSalvia),
              SizedBox(width: 8),
              Text(
                'Resumen de hoy',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: textoPrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_loadingResumen)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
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
                // Mini tarjeta 1: Ventas
                Expanded(
                  child: _buildMetricItem(
                    icon: Icons.shopping_bag_outlined,
                    value: '$_ventasHoy',
                    label: 'Ventas hoy',
                    bgColor: const Color(0xFFF1F8F4),
                    iconColor: const Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(width: 10),
                // Mini tarjeta 2: Monto
                Expanded(
                  child: _buildMetricItem(
                    icon: Icons.payments_outlined,
                    value: 'Bs. ${_montoHoy.toStringAsFixed(0)}',
                    label: 'Monto total',
                    bgColor: const Color(0xFFEBF5FB),
                    iconColor: const Color(0xFF1E88E5),
                  ),
                ),
                const SizedBox(width: 10),
                // Mini tarjeta 3: Pendientes
                Expanded(
                  child: _buildMetricItem(
                    icon: Icons.hourglass_top_outlined,
                    value: '$_alertasStock',
                    label: 'Pendientes',
                    bgColor: const Color(0xFFFEF6E9),
                    iconColor: const Color(0xFFE67E22),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: colorFondo,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _ventasHoy == 0
                    ? 'Todavía no hay ventas registradas hoy.'
                    : '$_ventasHoy venta(s) registradas con éxito.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: textoSecundario,
                  fontWeight: FontWeight.w500,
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
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: textoPrincipal,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: textoSecundario,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // SECCIÓN 5: CUADRÍCULA DE TARJETAS (NUEVO FORMATO 2x2 + 1 FULL)
  // =========================================================================
  Widget _buildModuleGrid() {
    return Column(
      children: <Widget>[
        // Fila 1: Tarjeta 1 y Tarjeta 2
        Row(
          children: <Widget>[
            Expanded(
              child: _ModuleCard(
                title: 'Ventas y\nEntregas',
                description: 'Registrar y gestionar ventas a domicilio',
                icon: Icons.local_shipping_outlined,
                watermarkIcon: Icons.local_shipping_rounded,
                bgColor: const Color(0xFFF3F9F5), // Verde pastel
                accentColor: const Color(0xFF2E7D32),
                onTap: () => _ir(const RecordsScreen()),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _ModuleCard(
                title: 'Ubicación GPS\nde Entrega',
                description: 'GPS + mapa para localizar al cliente',
                icon: Icons.location_on_outlined,
                watermarkIcon: Icons.map_outlined,
                bgColor: const Color(0xFFF0F6FA), // Azul pastel
                accentColor: const Color(0xFF1976D2),
                onTap: () => _ir(const ContextLabScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Fila 2: Tarjeta 3 y Tarjeta 4
        Row(
          children: <Widget>[
            Expanded(
              child: _ModuleCard(
                title: 'Alertas de\nStock',
                description: 'Productos con bajo inventario',
                icon: Icons.notifications_none_outlined,
                watermarkIcon: Icons.inventory_2_outlined,
                bgColor: const Color(0xFFFEF8ED), // Amarillo/Naranja pastel
                accentColor: const Color(0xFFD97706),
                onTap: () => _ir(const AlertasStockScreen()),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _ModuleCard(
                title: 'Catálogo de\nProductos',
                description: 'Precios y medidas de camas y colchones',
                icon: Icons.bed_outlined,
                watermarkIcon: Icons.king_bed_outlined,
                bgColor: const Color(0xFFF6F2FA), // Lila/Morado pastel
                accentColor: const Color(0xFF7C3AED),
                onTap: () => _ir(const CatalogoScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Fila 3: Tarjeta 5 (Full Ancho)
        _ModuleCardFullWidth(
          title: 'Ajustes y Preferencias',
          description: 'Nombre, sucursal y configuración del sistema',
          icon: Icons.settings_outlined,
          watermarkIcon: Icons.tune_rounded,
          bgColor: const Color(0xFFFDF2F4), // Rosa pastel suave
          accentColor: const Color(0xFFE11D48),
          onTap: () => _ir(const SettingsScreen()),
        ),
      ],
    );
  }

  // =========================================================================
  // SECCIÓN 6: BARRA DE NAVEGACIÓN INFERIOR ELEVADA Y FLOTANTE
  // =========================================================================
  Widget _buildFloatingBottomNav() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      height: 68,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              _buildNavItem(
                icon: Icons.home_rounded,
                label: 'Inicio',
                isSelected: _currentNavIndex == 0,
                onTap: () => setState(() => _currentNavIndex = 0),
              ),
              _buildNavItem(
                icon: Icons.receipt_long_outlined,
                label: 'Ventas',
                isSelected: _currentNavIndex == 1,
                onTap: () {
                  setState(() => _currentNavIndex = 1);
                  _ir(const RecordsScreen());
                },
              ),
              const SizedBox(width: 54), // Espacio para el botón central '+'
              _buildNavItem(
                icon: Icons.notifications_none_outlined,
                label: 'Alertas',
                isSelected: _currentNavIndex == 2,
                onTap: () {
                  setState(() => _currentNavIndex = 2);
                  _ir(const AlertasStockScreen());
                },
              ),
              _buildNavItem(
                icon: Icons.more_horiz_rounded,
                label: 'Más',
                isSelected: _currentNavIndex == 3,
                onTap: () {
                  setState(() => _currentNavIndex = 3);
                  _ir(const AboutAdaptationScreen());
                },
              ),
            ],
          ),
          // Botón Central Grande '+' que sobresale
          Positioned(
            top: -6,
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
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: verdeOscuro.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 30,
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              icon,
              size: 22,
              color: isSelected ? verdeOscuro : const Color(0xFFA0A8A3),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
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
// WIDGETS AUXILIARES: TARJETA DE CUADRÍCULA Y TARJETA FULL ANCHO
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
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 165,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(22),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: <Widget>[
            // Ilustración decorativa de fondo muy sutil
            Positioned(
              right: -12,
              bottom: -12,
              child: Icon(
                watermarkIcon,
                size: 80,
                color: accentColor.withValues(alpha: 0.07),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(icon, color: accentColor, size: 20),
                      ),
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: Color(0xFF8C9890),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1C241F),
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF717D75),
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 84,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(22),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: <Widget>[
            Positioned(
              right: 20,
              bottom: -15,
              child: Icon(
                watermarkIcon,
                size: 90,
                color: accentColor.withValues(alpha: 0.07),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: accentColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1C241F),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF717D75),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: Color(0xFF8C9890),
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

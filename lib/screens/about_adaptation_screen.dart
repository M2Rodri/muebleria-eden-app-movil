import 'package:flutter/material.dart';

class AboutAdaptationScreen extends StatelessWidget {
  const AboutAdaptationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de la app')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1B3B2B),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.bed_rounded, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Mueblería Edén',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4EFA8B).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFF4EFA8B), width: 0.8),
                            ),
                            child: const Text(
                              'v1.0.0+1',
                              style: TextStyle(
                                color: Color(0xFF4EFA8B),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Gestión Móvil 360°',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 11.5,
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
          const SizedBox(height: 16),
          const _SectionTitle('App: Mueblería Edén — Gestión Móvil del Negocio'),
          const SizedBox(height: 8),
          const Text(
            'Aplicación móvil desarrollada en Flutter para que el dueño de '
            'Mueblería Edén gestione su negocio de camas, colchones y '
            'accesorios desde su celular, sin depender de la computadora.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          _AdaptItem(
            numero: '1',
            titulo: 'Problema real que resuelve',
            cuerpo:
                'El dueño de una tienda de descanso y mueblería en Santa Cruz '
                'necesita: registrar ventas en bolivianos (Bs.), controlar inventario '
                'con alertas de stock mínimo para reposición de taller, aplicar promociones '
                'y calcular el costo de transporte sugerido hasta el domicilio del cliente '
                'evitando pérdidas por fletes mal cobrados.',
          ),
          _AdaptItem(
            numero: '2',
            titulo: 'Entidad principal del dominio',
            cuerpo:
                'Venta (Registro): Modelo de negocio completo que almacena: cliente, '
                'teléfono, producto(s) vendido(s), precio de catálogo, rebaja acordada, '
                'monto final en Bs., método de pago (Efectivo, Transferencia, QR Simple, Tarjeta), '
                'estado de entrega (pendiente / entregado) y georreferenciación GPS.',
          ),
          _AdaptItem(
            numero: '3',
            titulo: 'API externa con sentido',
            cuerpo:
                '1. Open-Meteo REST API: Monitoreo en tiempo real de lluvia y clima '
                'para evitar daños en colchones y muebles durante el traslado.\n'
                '2. Distance & Geocoding: Cálculo de distancia desde la tienda central '
                '(-17.7833, -63.1821) y sugerencia de costo de transporte por zona en Santa Cruz.',
          ),
          _AdaptItem(
            numero: '4',
            titulo: 'Capacidad nativa con sentido (Hardware)',
            cuerpo:
                '• GPS Geolocator: Captura precisa de coordenadas del cliente.\n'
                '• Mapa interactivo (flutter_map): 4 capas dinámicas (Satelital Híbrido, '
                'Esri HD, OpenStreetMap y Relieve Topográfico).\n'
                '• Cámara / Galería de imágenes: Documentación visual de stock y catálogo de fábrica.',
          ),
          _AdaptItem(
            numero: '5',
            titulo: 'Estado de carga, dato y error',
            cuerpo:
                '• Loading: Indicadores de progreso circulares y skeletons en consultas asíncronas.\n'
                '• Éxito / Datos: Listados reactivos, balance financiero de hoy y visualización en mapa.\n'
                '• Error controlado: Captura de excepciones con botón "Reintentar" y botón para simular fallas.\n'
                '• Resiliencia / Plan B: Respaldo offline local que nunca bloquea el cierre de una venta.',
          ),
          _AdaptItem(
            numero: '6',
            titulo: 'Datos que deben persistirse',
            cuerpo:
                '• Supabase / PostgreSQL: Base de datos en la nube con Row Level Security (RLS) '
                'y autenticación segura de usuarios.\n'
                '• Modo DEMO: 5 ventas precargadas en memoria listas para defensa 100% offline.\n'
                '• SharedPreferences: Preferencias locales de sesión, nombre y sucursal.',
          ),
          _AdaptItem(
            numero: '7',
            titulo: 'Evidencias para defensa',
            cuerpo:
                '• APK compilado: app-release.apk funcional para demostración en dispositivo.\n'
                '• Dashboard financiero: Métricas de ventas, montos y métodos de pago.\n'
                '• CRUD completo: Creación, actualización rápida de estado, recibo y eliminación.\n'
                '• Control de stock: Alertas de stock bajo (0 o < mínimo) con detalle de reposición.',
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),
          const _SectionTitle('Arquitectura técnica'),
          const SizedBox(height: 10),
          _buildArchitectureCard(),
        ],
      ),
    );
  }

  static Widget _buildArchitectureCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B3B2B),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: const <Widget>[
              Icon(Icons.layers_rounded, color: Color(0xFF4EFA8B), size: 20),
              SizedBox(width: 8),
              Text(
                'Capas y Patrones de Diseño',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildArchRow('Patrón Arquitectónico', 'Controller → Service → Repository → Model → UI'),
          _buildArchRow('Gestión de Estado', 'Provider (ChangeNotifier)'),
          _buildArchRow('Backend & Auth', 'Supabase (PostgreSQL + RLS)'),
          _buildArchRow('Almacenamiento Local', 'SharedPreferences + Demo In-Memory'),
          _buildArchRow('Servicios Nativos & API', 'geolocator · flutter_map · Open-Meteo REST API'),
        ],
      ),
    );
  }

  static Widget _buildArchRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF4EFA8B),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class _AdaptItem extends StatelessWidget {
  const _AdaptItem({
    required this.numero,
    required this.titulo,
    required this.cuerpo,
  });

  final String numero;
  final String titulo;
  final String cuerpo;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CircleAvatar(
              radius: 14,
              child: Text(
                numero,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    titulo,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(cuerpo, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

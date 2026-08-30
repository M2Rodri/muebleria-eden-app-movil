import 'package:flutter/material.dart';

class AboutAdaptationScreen extends StatelessWidget {
  const AboutAdaptationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre esta App')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const <Widget>[
          _SectionTitle('App: Mueblería Edén — Gestión Móvil del Negocio'),
          SizedBox(height: 8),
          Text(
            'Aplicación móvil desarrollada en Flutter para que el dueño de '
            'Mueblería Edén gestione su negocio de camas, colchones y '
            'accesorios desde su celular, sin depender de la computadora.',
            style: TextStyle(color: Colors.grey),
          ),
          SizedBox(height: 20),
          _AdaptItem(
            numero: '1',
            titulo: 'Problema real que resuelve',
            cuerpo:
                'El dueño de una tienda local de camas y colchones en Santa Cruz '
                'necesita: registrar sus ventas del día y el monto en Bs., '
                'saber qué productos están agotándose, y ubicar el domicilio '
                'exacto del cliente para coordinar el flete de muebles pesados.',
          ),
          _AdaptItem(
            numero: '2',
            titulo: 'Entidad principal del dominio',
            cuerpo:
                'VentaEntrega (Registro): Almacena el nombre del cliente, '
                'teléfono, producto(s) vendido(s) (cama, colchón, accesorio), '
                'monto en Bolivianos (Bs.), estado de la entrega '
                '(pendiente / en camino / entregado) y coordenadas GPS '
                'del domicilio de entrega.',
          ),
          _AdaptItem(
            numero: '3',
            titulo: 'API externa con sentido',
            cuerpo:
                'Open-Meteo REST API (https://api.open-meteo.com): Consulta '
                'asíncrona con Future / async-await del estado del tiempo en '
                'la zona de entrega. Informa al dueño si hay lluvia o condiciones '
                'adversas para mover muebles de madera o colchones tapizados '
                'que pueden dañarse al mojarse durante el transporte.',
          ),
          _AdaptItem(
            numero: '4',
            titulo: 'Capacidad nativa con sentido (Hardware)',
            cuerpo:
                'GPS del dispositivo (geolocator) + Mapa interactivo '
                '(flutter_map): Captura las coordenadas exactas del domicilio '
                'del cliente al momento de la venta para que el chofer del flete '
                'llegue sin perderse. Selector de 4 capas: Satelital Google '
                'Híbrido, Esri HD, Calles OpenStreetMap y Relieve Topográfico.',
          ),
          _AdaptItem(
            numero: '5',
            titulo: 'Estado de carga, dato y error',
            cuerpo:
                'Flujo completo en la pantalla GPS:\n'
                '• Loading: CircularProgressIndicator mientras obtiene GPS o consulta API.\n'
                '• Datos: Tarjeta con latitud, longitud, temperatura y mapa interactivo.\n'
                '• Error controlado: Botón "Simular Error" + botón Reintentar.\n'
                '• Plan B Offline: Datos de rescate locales si no hay señal celular.',
          ),
          _AdaptItem(
            numero: '6',
            titulo: 'Datos que deben persistirse',
            cuerpo:
                '• SharedPreferences: Nombre del dueño y sucursal activa.\n'
                '• Modo DEMO (en memoria): 5 ventas de prueba con datos reales del negocio.\n'
                '• Supabase / PostgreSQL (modo en línea): Persistencia en la nube '
                'con Row Level Security (RLS) y autenticación de usuario.',
          ),
          _AdaptItem(
            numero: '7',
            titulo: 'Evidencias para defensa',
            cuerpo:
                '• APK funcional: app-release.apk generado con flutter build apk --release.\n'
                '• README.md: Descripción del negocio, arquitectura, instrucciones.\n'
                '• Carpeta evidencias/: Capturas de cada pantalla en funcionamiento.\n'
                '• Git: Historial de commits con avance progresivo del proyecto.',
          ),
          SizedBox(height: 20),
          Divider(),
          SizedBox(height: 8),
          _SectionTitle('Arquitectura técnica'),
          SizedBox(height: 8),
          Text(
            'Patrón: Controller → Service → Repository → Model → UI\n'
            'Estado: Provider (ChangeNotifier)\n'
            'Persistencia: SharedPreferences + Supabase / DemoRepository\n'
            'GPS: geolocator  |  Mapa: flutter_map  |  API: http',
            style: TextStyle(fontFamily: 'monospace', fontSize: 13),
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

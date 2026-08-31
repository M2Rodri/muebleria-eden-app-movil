# Mueblería Edén - Aplicación Móvil (Proyecto Final 360)

Aplicación móvil corporativa desarrollada en **Flutter (Material 3)** para la gestión operativa y comercial de **Mueblería Edén** (Santa Cruz de la Sierra, Bolivia), negocio especializado en camas, somieres, colchones ortopédicos y complementos de descanso.

---

## 1. Descripción del Proyecto
La aplicación móvil de **Mueblería Edén** digitaliza el flujo integral de ventas, control de inventario y entregas a domicilio. Proporciona al propietario y equipo de ventas herramientas para registrar pedidos con geolocalización GPS, emitir comprobantes digitales con cálculo automático de descuentos/rebajas, monitorear alertas de stock crítico, explorar el catálogo con fotografías reales y consultar promociones vigentes con soporte tanto en la nube (Supabase) como en modo offline/demostración.

---

## 2. Tecnologías y APIs Integradas
* **Framework & Lenguaje:** Flutter 3.44.8 / Dart 3.12.2 (Null Safety).
* **Diseño Visual:** Material 3 con paleta personalizada de marca (Verde Bosque `#1B3B2B`, Crema Cálido `#F9F8F5`, Ámbar `#D9822B`).
* **Backend Cloud & Base de Datos:** Supabase (PostgreSQL 15) con autenticación `Supabase Auth` y políticas RLS.
* **Gestor de Estado:** Provider 6.1.5 (`ChangeNotifier`, inyección de repositorios y controladores desacoplados).
* **APIs Externas Integradas:**
  * **Open-Meteo Weather API:** Consulta meteorológica en tiempo real para Santa Cruz de la Sierra (`https://api.open-meteo.com/v1/forecast`) para análisis de contexto climático en entregas.
  * **OpenStreetMap (Tile Server OSM):** Visualización de cartografía interactiva sin requerir API Keys de pago mediante `flutter_map` y `latlong2`.
  * *(Nota de transparencia técnica: Tras auditar el código fuente, la aplicación **no** utiliza Google Places API ni Google Distance Matrix; la geolocalización y renderizado cartográfico se resuelven de forma nativa y abierta mediante Geolocator y OpenStreetMap).*

---

## 3. Funcionalidades Principales
1. **Gestión de Ventas y Entregas (`records_screen.dart` & `record_form_screen.dart`):**
   * CRUD completo de pedidos con cliente, teléfono, dirección, fecha y estado de entrega (*Pendiente* / *Entregado*).
   * Selector interactivo de productos con fotos reales del catálogo de Mueblería Edén.
   * Cálculo automático de rebaja y porcentaje de descuento al pactar un precio final.
   * Selector de métodos de pago (*Efectivo, QR Simple, Transferencia Bancaria, Tarjeta*).
   * Generador de **Comprobante Digital de Venta** con desglose completo y opción de compartir por WhatsApp.
2. **Catálogo de Productos (`catalogo_screen.dart`):**
   * 12 productos reales organizados en categorías (*Camas de Madera, Somieres, Colchones Ortopédicos, Accesorios*), con precios en Bolivianos (Bs.), stock y especificaciones técnicas.
3. **Alertas de Stock e Inventario Crítico (`alertas_stock_screen.dart`):**
   * Detección en tiempo real de productos con inventario bajo o agotado con indicador visual de urgencia.
4. **Módulo de Promociones y Descuentos (`promociones_screen.dart`):**
   * Control de campañas por fecha de vigencia, cálculo de precios promocionales y filtro de activas/vencidas.
5. **Dashboard Ejecutivo (`home_screen.dart`):**
   * Saludo ilustrado, métricas clave del día (ventas del día, ingresos en Bs., entregas pendientes), acceso rápido a módulos y barra de navegación flotante inferior translúcida.
6. **Centro de Notificaciones (`notificaciones_screen.dart`):**
   * Bandeja unificada de alertas operativas, pedidos pendientes y avisos climáticos locales.

---

## 4. Capacidad Nativa Implementada
* **Geolocalización GPS Nativa (`geolocator: ^14.0.3`):**
  * **Ubicación en la app:** Utilizado en el módulo de registro de ventas (`record_form_screen.dart`) y en el laboratorio cartográfico de entregas (`context/context_lab_screen.dart`).
  * **Comportamiento:** Solicita permisos de ubicación en tiempo de ejecución (`ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION`), captura coordenadas satelitales (latitud/longitud) con alta precisión y georreferencia el punto de entrega en el mapa interactivo.

---

## 5. Manejo de Estados (Loading / Success / Error)
El proyecto implementa un patrón robusto de estados asíncronos y tolerancia a fallos en todas sus pantallas:

| Pantalla | Loading (Carga) | Success (Éxito) | Error / Fallback (Manejo de Errores) |
| :--- | :--- | :--- | :--- |
| **Login (`login_screen.dart`)** | Indicador circular en botón de ingreso. | Redirección automática por `AuthGate`. | SnackBar contextual con mensaje claro de credenciales inválidas. |
| **Ventas (`records_screen.dart`)** | Shimmer / `CircularProgressIndicator` centrado. | Listado de tarjetas de ventas con scroll y pull-to-refresh. | Mensaje amigable con botón de reintento ("Reintentar carga"). |
| **Formulario Venta (`record_form_screen.dart`)** | Bloqueo interactivo mientras guarda o captura GPS. | Notificación de guardado y apertura de comprobante digital. | Validación reactiva de campos y fallback a coordenadas manuales si falla el GPS. |
| **Mapa & GPS (`context_lab_screen.dart`)** | Indicador de espera satelital durante escaneo GPS / API clima. | Pines interactivos en mapa OpenStreetMap y tarjeta de clima. | Fallback a coordenadas por defecto de Santa Cruz (-17.7833, -63.1821) ante pérdida de señal. |
| **Alertas & Catálogo** | Carga asíncrona reactiva con `FutureBuilder`. | Cuadrículas de productos con fotos y badges de stock. | Imágenes de reserva elegantes (`ProductImageWidget`) si no hay conexión a internet. |

---

## 6. Requisitos Previos
* **Flutter SDK:** Version `3.35.0` o superior (probado en `3.44.8`).
* **Dart SDK:** Version `3.9.0` a `<4.0.0` (probado en `3.12.2`).
* **Android SDK:** API Level 31 a 35 (`minSdk = 21`, `targetSdk = 35`).
* **Java Development Kit (JDK):** OpenJDK 17.
* **Cuenta Supabase:** Proyecto creado en Supabase con la estructura ejecutada desde `supabase/04_MIGRACION_COMPLETA_Y_DATOS_INICIALES.sql`.

---

## 7. Instalación y Ejecución en Desarrollo

### 1. Clonar el repositorio y obtener paquetes:
```bash
git clone https://github.com/M2Rodri/muebleria-eden-app-movil.git
cd muebleria-eden-app-movil
flutter pub get
```

### 2. Configurar variables de entorno:
El proyecto utiliza archivos JSON de configuración mediante `--dart-define-from-file`:
* **Modo Supabase (Conectado a la nube):** `config/local.json`
```json
{
  "DEMO_MODE": "false",
  "SUPABASE_URL": "https://ilcbyytezumnqphkkaqm.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_J2qUBgJPsV_ZsUuCqaJTCg_dby3daZA",
  "API_BASE_URL": "http://127.0.0.1:8080"
}
```
* **Modo Demo (100% Offline / Datos Locales):** `config/demo.json`
```json
{
  "DEMO_MODE": "true",
  "SUPABASE_URL": "",
  "SUPABASE_PUBLISHABLE_KEY": "",
  "API_BASE_URL": "http://127.0.0.1:8080"
}
```

### 3. Ejecutar en emulador o dispositivo físico:
```bash
# Modo Supabase en vivo:
flutter run --dart-define-from-file=config/local.json

# Modo Demostración Offline:
flutter run --dart-define-from-file=config/demo.json
```

---

## 8. Compilación de Release APK

Para generar el paquete de distribución firmado para producción:

```bash
# 1. Limpieza de artefactos previos
flutter clean
flutter pub get

# 2. Análisis estático y pruebas
flutter analyze
flutter test

# 3. Compilación del APK Release firmado
flutter build apk --release --dart-define-from-file=config/local.json
```

El binario compilado se genera en:
📍 `build/app/outputs/flutter-apk/app-release.apk`

---

## 9. Estructura del Proyecto
```plaintext
lib/
├── config/          # Carga de variables de entorno y modo de operación
├── controllers/     # Controladores de estado ChangeNotifier (Contexto, Preferencias)
├── models/          # Modelos de datos (ProductoEden, Registro, Promocion, WeatherSnapshot)
├── repositories/    # Patrón Repositorio (SupabaseRegistroRepository, DemoRegistroRepository)
├── screens/         # Vistas de la aplicación (Home, Ventas, Catálogo, Alertas, Promociones, GPS)
├── services/        # Servicios (AuthService, LocationService, WeatherService, PreferencesService)
└── widgets/         # Componentes UI reutilizables (ProductImageWidget, ModeBanner, ContextCard)
```

---

## 10. Datos de la Entrega
* **Nombre de la Aplicación:** Mueblería Edén App Móvil
* **Application ID (Android):** `bo.edu.uajms.eden_muebleria`
* **Versión Oficial:** `3.0.0+1`
* **Keystore de Firma:** Firmado en modo Release (`upload-keystore.jks`)
* **Fecha de Compilación y Entrega:** 31 de Agosto de 2026

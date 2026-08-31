# CONTEXTO MAESTRO ACTUALIZADO: MUEBLERÍA EDÉN APP MÓVIL (SESIÓN 360 FINAL)

> **Documento de transferencia de contexto completo y hoja de ruta** para el asistente de IA / Antigravity.
> **Fecha de actualización:** 31 de Agosto de 2026
> **Repositorio GitHub:** [https://github.com/M2Rodri/muebleria-eden-app-movil.git](https://github.com/M2Rodri/muebleria-eden-app-movil.git)
> **Directorio de trabajo principal:** `D:/ProyectoFinal/PROYECTO_FINAL_360_SESION2_FINAL`
> **Sistema Base Backend / Web:** `D:/ProyectoFinal/ProyectoSistemaVenta`

---

## 1. ESTADO ACTUAL DEL PROYECTO
El proyecto es una aplicación móvil Flutter (Material 3) adaptada exclusivamente para el negocio real de **Mueblería Edén** (Santa Cruz de la Sierra, Bolivia), tienda especializada en camas, colchones ortopédicos y accesorios de descanso.

### Componentes y Módulos Desarrollados:
1. **`lib/screens/login_screen.dart`:** Autenticación con Supabase Auth (correo y contraseña).
2. **`lib/screens/home_screen.dart`:** Dashboard principal con:
   - Cabecera fija con menú hamburguesa (☰) que abre desplegable (*Ajustes y Preferencias*, *Acerca de la app*) y botón de logout.
   - Banner de conexión en vivo Supabase / Modo Demo.
   - Saludo con ilustración vectorial artesanal de interior de dormitorio.
   - Resumen del día (Ventas hoy, Monto total en Bs., Pendientes) con accesos interactivos directos a las pantallas correspondientes.
   - Cuadrícula de módulos:
     1. Ventas y Entregas (`records_screen.dart`)
     2. Ubicación GPS de Entrega (`context/context_lab_screen.dart`)
     3. Alertas de Stock (`alertas_stock_screen.dart`)
     4. Catálogo de Productos (`catalogo_screen.dart`)
     5. Promociones (`promociones_screen.dart`)
   - Barra de navegación flotante inferior translúcida con 3 botones: **Inicio**, **Acción Central (+)** y **Notificaciones**.
3. **`lib/screens/promociones_screen.dart`:** Módulo completo de promociones inspirado en `ProyectoSistemaVenta` (`Promocion.java` / `PromocionModal.tsx`), con control de vigencia, cálculo de precios con descuento, filtros y fotos de productos.
4. **`lib/screens/notificaciones_screen.dart`:** Centro de notificaciones consolidado (alertas de stock, ventas pendientes de entrega, ofertas vigentes y avisos climáticos de Santa Cruz).
5. **`lib/screens/records_screen.dart` & `record_form_screen.dart`:** CRUD completo de ventas con geolocalización GPS y visualización de productos e imágenes.
6. **`lib/screens/catalogo_screen.dart`:** Catálogo de 12 productos reales de Mueblería Edén con fotos de alta calidad, precios en Bs., categorías y buscador.
7. **`lib/screens/alertas_stock_screen.dart`:** Control de inventario crítico y faltantes con fotos de producto.
8. **`lib/screens/settings_screen.dart` & `about_adaptation_screen.dart`:** Configuración del dueño y pantalla "Acerca de la app" con versión `v1.0.0+1` y las 7 respuestas de defensa del diplomado.

---

## 2. REGLAS DE EJECUCIÓN Y PERSISTENCIA HÍBRIDA (SOLUCIÓN AL ERROR DE CONEXIÓN)
### Causa del error `SocketException: Connection refused (errno = 111) uri: http://127.0.0.1:8080/api/ventas`:
- En `main.dart` anteriormente se instanciaba `BackendRestRegistroRepository` por defecto apuntando a `127.0.0.1:8080`.
- En un teléfono físico Android (`SM A217M`) o cuando el backend Spring Boot no está corriendo localmente, `127.0.0.1` apunta al propio teléfono y produce error de conexión rechazada.

### Solución Arquitectural Implementada:
1. **Modo Supabase (`config/local.json`):** Si `useSupabase` está activo, utiliza directamente `SupabaseRegistroRepository` conectado a la nube Supabase (`https://ilcbyytezumnqphkkaqm.supabase.co`).
2. **Modo Demo (`config/demo.json`):** Utiliza `DemoRegistroRepository` con datos en memoria precargados de Mueblería Edén.
3. **Tolerancia a fallos:** Si en algún momento falla la red o el backend local, la app hace fallback automático a datos locales sin crashear ni mostrar pantalla roja de error de socket.

---

## 3. CHECKLIST DE TAREAS Y REQUERIMIENTOS DEL USUARIO
- [x] **Contexto Maestro:** Creado y mantenido `CONTEXTO_ACTUALIZADO.md` con el estado completo del proyecto.
- [x] **Unificación de Paleta Visual:** Toda la aplicación (Ventas, Notificaciones, Resumen de hoy, Catálogo, Alertas, GPS) ahora comparte la misma paleta cálida, elegante y armónica de Promociones (`verdeOscuro: 0xFF1B3B2B`, `colorFondo: 0xFFF9F8F5`, banners en `0xFFE8F4EC` y tarjetas blancas con bordes sutiles).
- [x] **Depuración de Datos Erróneos:** Eliminado cualquier registro residual no perteneciente al rubro (ej. escolares). Ahora el 100% de datos corresponde a Camas, Colchones y Accesorios de Mueblería Edén.
- [x] **Buscador y Selector de Productos en Nueva Venta (`record_form_screen.dart`):** Modal interactivo con buscador en vivo, categorías, precios y fotos reales de los 12 productos del catálogo, manteniendo la posibilidad de ingresar productos manuales/personalizados.
- [x] **Cálculo Automático de Rebaja / Descuento:** Si un producto del catálogo vale Bs. 1,800 y se acuerda Bs. 1,700, el sistema calcula automáticamente la rebaja otorgada (Bs. 100) y el porcentaje de descuento aplicado.
- [x] **Selector de Métodos de Pago:** Opciones directas para Efectivo, QR Simple, Transferencia Bancaria y Tarjeta.
- [x] **Generador de Comprobante Digital de Venta:** Modal con recibo oficial de Mueblería Edén (Nº de recibo, fecha, cliente, producto, método de pago, desglose de rebaja, total en Bs., GPS y opción de compartir por WhatsApp).
- [x] **Cabecera Fija en `home_screen.dart`:** Menú ☰ + título + logout completamente fijos en la parte superior.
- [x] **Barra Inferior Translúcida de 3 Botones:** Inicio, botón flotante central (+), y Notificaciones.
- [x] **Tarjeta y Módulo de Promociones:** Nombre oficial "Promociones" con filtros y cálculos.
- [x] **Imágenes Reales en Todos los Módulos:** `ProductImageWidget` en Catálogo, Promociones, Ventas, Alertas y Selector de productos.
- [x] **Versión Oficial:** `v1.0.0+1` en "Acerca de la app".
- [x] **Verificación y Pruebas:** `flutter analyze` (0 issues) y `flutter test` (All tests passed).

---

## 4. COMANDOS ÚTILES DE EJECUCIÓN
```bash
# Ejecutar en modo Supabase (Conectado a la nube):
flutter run --dart-define-from-file=config/local.json

# Ejecutar en modo Demo (100% Offline):
flutter run --dart-define-from-file=config/demo.json

# Compilar APK final Release para entrega:
flutter build apk --release
```

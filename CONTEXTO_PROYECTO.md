# CONTEXTO MAESTRO DEL PROYECTO: MUEBLERÍA EDÉN APP MÓVIL

> **Documento de transferencia de contexto completo** para el asistente de IA / Antigravity.
> **Fecha:** 30 de Agosto de 2026
> **Repositorio GitHub:** [https://github.com/M2Rodri/muebleria-eden-app-movil.git](https://github.com/M2Rodri/muebleria-eden-app-movil.git)
> **Directorio de trabajo:** `D:/ProyectoFinal/PROYECTO_FINAL_360_SESION2_FINAL`

---

## 1. MODELO DE NEGOCIO REAL (MUEBLERÍA EDÉN)
* **Ubicación:** Santa Cruz de la Sierra, Bolivia.
* **Giro del negocio:** Tienda física comercial atendida por su propio dueño. Comercializa camas (box spring, madera, tapizadas), colchones ortopédicos y accesorios de descanso (almohadas memory foam, protectores impermeables, sábanas).
* **Dinámica comercial:**
  - Venta pausada y personalizada en salón o por WhatsApp.
  - La entrega de muebles pesados y colchones grandes requiere **coordinar flete / transporte a domicilio**.
  - Muchas direcciones en la ciudad se manejan por referencias; por ello la app captura la **ubicación GPS exacta** del cliente en el mapa interactivo.
  - El dueño necesita consultar stock, verificar alertas de productos agotados y revisar las ventas diarias en Bolivianos (Bs.) desde su teléfono móvil.

---

## 2. RELACIÓN ENTRE LOS 3 PROYECTOS DEL ESPACIO DE TRABAJO
1. `D:/ProyectoFinal/ProyectoSistemaVenta`: Sistema Central Web en Spring Boot (puerto 8080) + PostgreSQL + Frontend administrativo en Next.js.
2. `D:/ProyectoFinal/muebleria_eden_app`: App móvil Flutter original pensada para red local.
3. `D:/ProyectoFinal/PROYECTO_FINAL_360_SESION2_FINAL`: **Proyecto principal del Diplomado / Docente**, donde se ha construido toda la solución con arquitectura por capas, Supabase y servicios nativos.

---

## 3. ARQUITECTURA TÉCNICA IMPLEMENTADA
* **Patrón:** Controller → Service → Repository → Model → UI (Material 3).
* **Gestión de Estado:** `Provider` (`ChangeNotifierProvider`, `MultiProvider`).
* **Persistencia Híbrida:**
  1. **Modo SUPABASE (En línea / Nube):** Conectado al proyecto `https://ilcbyytezumnqphkkaqm.supabase.co` mediante `config/local.json`. Usa la tabla `registros_demo` con RLS para las ventas y entregas.
  2. **Modo DEMO (Offline / Rescate):** `DemoRegistroRepository` con datos en memoria (5 ventas reales con productos y montos de Mueblería Edén) accesible con `config/demo.json`.
  3. **Persistencia Local:** `SharedPreferences` para el nombre del dueño (`student_name`), sucursal activa (`sucursal_activa`) y tema oscuro (`dark_mode`).
* **Hardware & Servicios:**
  - **GPS Nativo:** `geolocator` para capturar latitud/longitud del domicilio del cliente en Santa Cruz.
  - **Mapas Multicapa:** `flutter_map` con 4 capas (Satelital Google Híbrido, Esri HD, Calles OSM y Relieve).
  - **API Externa Asíncrona:** Open-Meteo REST API para consultar el estado del tiempo y alertas de lluvia antes del despacho.

---

## 4. LAS 7 PANTALLAS DE LA APP
1. **`lib/screens/login_screen.dart`:** Inicio de sesión con Supabase Auth (correo y contraseña del dueño).
2. **`lib/screens/home_screen.dart`:** Dashboard principal con diseño premium Android:
   - Encabezado con menú hamburguesa (☰) y botón verde oscuro de logout.
   - Banner de conexión Supabase (`MODO SUPABASE` + píldora integrada `● Conectado` en verde oscuro).
   - Saludo con ilustración decorativa de interior (sillón con volumen y sombreado, cuadros de pared y planta).
   - Resumen del día: 3 mini tarjetas pastel con espacio visible (Ventas hoy, Monto total en Bs. verde dinero y Pendientes con triángulo naranja).
   - Cuadrícula 2×2 de tarjetas con botón de flecha `›` en fila inferior izquierda independiente, marcas de agua decorativas y descripciones completas sin truncar (182px alto).
   - Tarjeta horizontal completa (Ajustes y Preferencias).
   - Barra de navegación inferior flotante elevada con botón central `+` para nueva venta.
3. **`lib/screens/records_screen.dart` & `record_form_screen.dart`:** CRUD completo de Ventas y Entregas (Cliente, Teléfono, Muebles vendidos, Monto en Bs., Estado: pendiente/en_camino/entregado y Contexto GPS).
4. **`lib/screens/context/context_lab_screen.dart`:** Ubicador GPS y Radar de Clima (fijar Santa Cruz -17.7840, -63.1812, GPS real, simular fallo de red y botón "Crear venta con esta ubicación").
5. **`lib/screens/alertas_stock_screen.dart`:** Alertas de inventario crítico (Colchón King, Colchón Semidoble agotado, faltantes de reposición).
6. **`lib/screens/catalogo_screen.dart`:** Catálogo ágil de 12 productos con fotos/iconos, medidas, categorías (Camas, Colchones, Accesorios) y precios en Bs.
7. **`lib/screens/settings_screen.dart` & `about_adaptation_screen.dart`:** Ajustes del dueño (nombre, sucursal) y las **7 respuestas oficiales para la defensa** del proyecto ante el docente.

---

## 5. ESTADO DE GIT Y REGLAS DE TRABAJO
* **Remoto configurado:** `origin -> https://github.com/M2Rodri/muebleria-eden-app-movil.git` (rama `main`).
* **Commits subidos hasta el momento:**
  1. `feat: adaptacion de app movil a Muebleria Eden con arquitectura por capas, persistencia Supabase y servicios nativos GPS`
  2. `style: reinterpretacion completa de la interfaz principal con layout en cuadricula 2x2, paleta calida premium y navegacion flotante`
* **REGLA DE ORO DE GIT:** **NUNCA HACER COMMIT NI PUSH AUTOMÁTICO.** El usuario siempre debe revisar primero con `flutter run` y dar autorización explícita antes de ejecutar cualquier comando de Git.

---

## 6. PENDIENTES PARA EL SIGUIENTE PASO
1. **Verificación visual:** Probar con `flutter run --dart-define-from-file=config/local.json` los últimos ajustes finos de la pantalla principal.
2. **Generar APK Release final:** Ejecutar `flutter build apk --release` (salida en `build/app/outputs/flutter-apk/app-release.apk`).
3. **Documentación:** Generar el archivo `README.md` final con la guía de arquitectura, endpoints y manual de ejecución.
4. **Evidencias:** Tomar las capturas de pantalla de los 6 módulos para la entrega.
5. **Commits finales:** Subir los últimos cambios cuando el usuario lo autorice.

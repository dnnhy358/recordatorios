# Recordatorios · App completa para Android (Flutter)

App de recordatorios **100% offline**, con interfaz estilo iOS, alarmas que suenan
con la app cerrada y tras reiniciar el móvil, listas/carpetas, etiquetas, repetición,
ubicación, posponer desde la notificación, widget de inicio, voz, lenguaje natural,
estadísticas y personalización total. El **inicio de sesión es opcional**.

---

## 1. Requisitos

- **Flutter SDK** 3.29 o superior (`flutter --version`). Usa `Color.withValues`
  y `CardThemeData`, disponibles desde Flutter 3.27/3.29.
- **Android SDK** + Android Studio (o `sdkmanager`), con **Android 6.0 (API 23)** o superior.
- **Java 17** (requerido por Gradle 8.x y AGP 8.x).
- Un dispositivo Android físico o un emulador.

Comprueba el entorno:

```bash
flutter doctor
```

---

## 2. Estructura del proyecto

```
recordatorios/
├── pubspec.yaml
├── analysis_options.yaml
├── assets/
│   └── images/                       # Fondos / imágenes opcionales
├── android/
│   ├── app/
│   │   ├── build.gradle              # AGP + desugaring (notificaciones)
│   │   └── src/main/
│   │       ├── AndroidManifest.xml   # Permisos, receptores, widget
│   │       ├── kotlin/com/example/recordatorios/
│   │       │   ├── MainActivity.kt
│   │       │   └── ReminderWidgetProvider.kt   # Widget de inicio
│   │       └── res/
│   │           ├── layout/reminder_widget.xml
│   │           ├── xml/reminder_widget_info.xml
│   │           ├── values/styles.xml
│   │           └── drawable/launch_background.xml
│   ├── build.gradle / settings.gradle / gradle.properties
│   └── gradle/wrapper/gradle-wrapper.properties
└── lib/
    ├── main.dart                     # Arranque + puente de notificaciones
    ├── app.dart                      # MultiProvider, tema, localización, rutas
    ├── core/
    │   ├── app_theme.dart            # Temas, color de acento, densidad, tarjetas
    │   ├── utils.dart                # Formatos y colores (prioridad, fechas)
    │   └── localization/app_localizations.dart   # ES / EN
    ├── data/
    │   ├── models/
    │   │   ├── enums.dart            # Priority, RepeatType, HomeSection, etc.
    │   │   ├── reminder.dart         # Modelo principal
    │   │   ├── subtask.dart  attachment.dart  repeat_rule.dart
    │   │   ├── location_reminder.dart
    │   │   ├── task_list.dart  folder.dart  tag.dart
    │   │   └── app_settings.dart     # Preferencias (JSON)
    │   └── database/app_database.dart  # SQLite (sqflite) offline
    ├── services/
    │   ├── notification_service.dart  # Notificaciones + alarmas exactas + acciones
    │   ├── alarm_service.dart         # Resincronización periódica / tras reinicio
    │   ├── location_service.dart      # Geocercas (llegar/salir)
    │   ├── nlp_service.dart           # Lenguaje natural en el dispositivo
    │   ├── voice_service.dart         # Dictado por voz
    │   ├── backup_service.dart        # Exportar / importar JSON
    │   ├── stats_service.dart         # Estadísticas de productividad
    │   └── widget_service.dart        # Sincronización del widget de inicio
    ├── providers/
    │   ├── reminder_provider.dart     # CRUD, filtros, orden, secciones
    │   ├── settings_provider.dart     # Personalización y efectos
    │   └── auth_provider.dart         # Login opcional + bloqueo (PIN/huella)
    ├── widgets/
    │   ├── reminder_card.dart  category_card.dart
    │   ├── empty_state.dart    background_wrapper.dart
    └── screens/
        ├── home_screen.dart           # Navegación inferior + búsqueda + alta rápida
        ├── home_tab.dart              # Tarjetas Hoy/Programados/Todos/Marcados/Completados
        ├── section_list_screen.dart   # Lista de una sección (reordenar/deslizar/mover)
        ├── reminder_edit_screen.dart  # Editor completo (fecha, prioridad, sub-tareas,
        │                              #  repetición, alertas, ubicación, etiquetas, adjuntos)
        ├── calendar_screen.dart       # Vista de calendario
        ├── lists_screen.dart          # Listas y carpetas
        ├── list_edit_screen.dart      # Crear/editar lista o carpeta
        ├── statistics_screen.dart     # Gráficas de productividad
        ├── settings_screen.dart       # Ajustes (cuenta, notif., seguridad, backup…)
        ├── appearance_screen.dart     # Personalización completa
        ├── onboarding_screen.dart     # Asistente inicial + permisos
        └── lock_screen.dart           # Bloqueo con PIN / huella
```

> Nota: las carpetas de iconos (`mipmap-*`), el `gradlew` y el `gradle-wrapper.jar`
> son binarios que genera automáticamente Flutter (paso 3). Por eso no se incluyen aquí.

---

## 3. Pasos para compilar el APK

### 3.1 Generar el scaffolding que falta (una sola vez)

Desde la raíz del proyecto (`recordatorios/`), ejecuta:

```bash
# Genera gradlew, gradle-wrapper.jar, iconos mipmap-* y archivos que no existan.
# NO sobrescribe los archivos de código ya presentes.
flutter create --platforms=android --org com.example --project-name recordatorios .
```

> Si `flutter create` reescribe `android/app/src/main/AndroidManifest.xml` o
> `android/app/build.gradle`, vuelve a copiar las versiones de este proyecto
> (ya incluyen permisos, receptores del widget y desugaring).

### 3.2 Instalar dependencias

```bash
flutter pub get
```

### 3.3 (Recomendado) Comprobar el código

```bash
flutter analyze
```

### 3.4 Compilar el APK

```bash
# APK de release (firmado con la clave de depuración por defecto):
flutter build apk --release

# Opcional: APK más pequeño por arquitectura
flutter build apk --split-per-abi --release
```

El APK resultante queda en:

```
build/app/outputs/flutter-apk/app-release.apk
# (o app-armeabi-v7a-release.apk / app-arm64-v8a-release.apk con --split-per-abi)
```

### 3.5 Firma de producción (opcional)

1. Crea un keystore:

   ```bash
   keytool -genkey -v -keystore ~/recordatorios.jks -keyalg RSA \
     -keysize 2048 -validity 10000 -alias recordatorios
   ```

2. Crea `android/key.properties`:

   ```properties
   storePassword=TU_PASSWORD
   keyPassword=TU_PASSWORD
   keyAlias=recordatorios
   storeFile=/ruta/a/recordatorios.jks
   ```

3. En `android/app/build.gradle`, sustituye `signingConfigs.debug` por una
   `signingConfigs.release` que lea `key.properties`.

---

## 4. Instalar el APK en el móvil

### Opción A — USB con ADB (recomendado)

```bash
# Verifica el dispositivo conectado (depuración USB activada)
adb devices

# Instala el APK
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

### Opción B — Copiar el archivo al teléfono

1. Copia `app-release.apk` al dispositivo (USB, correo, Drive…).
2. Ábrelo desde el teléfono y **permite instalar aplicaciones de origen desconocido**.
3. Pulsa **Instalar**.

### Opción C — Ejecutar en caliente (desarrollo)

```bash
flutter run
```

---

## 5. Primer uso y permisos

Al abrir por primera vez se muestra el **asistente de bienvenida**, que solicita:

- **Notificaciones** (`POST_NOTIFICATIONS`).
- **Alarmas exactas** (`SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`) — imprescindible
  para que las alarmas suenen a la hora exacta.
- **Ubicación** (opcional) — solo si usas recordatorios por lugar. Para geocercas en
  segundo plano, concede “Permitir siempre”.
- **Micrófono** — solo al usar el dictado por voz.

Para que las alarmas sobrevivan al **reinicio del móvil**, la app incluye un
`BootReceiver` que reprograma automáticamente los recordatorios pendientes.

Para añadir el **widget de inicio**: mantén pulsado el escritorio → *Widgets* →
busca **Recordatorios** → arrastra el widget. El widget se actualiza al abrir la app
y cada 30 min.

---

## 6. Notas técnicas

- **Base de datos local**: `sqflite` (SQLite). Tablas: `reminders`, `lists`, `folders`, `tags`.
  Subtareas, adjuntos, alertas, repetición y ubicación se guardan como JSON en la fila
  del recordatorio.
- **Alarmas**: `flutter_local_notifications` con `AndroidScheduleMode.exactAllowWhileIdle`
  + `android_alarm_manager_plus` para resincronización periódica (cada 6 h) y tras reinicio.
- **Acciones rápidas de notificación**: *Completar*, *Posponer 5 min*, *Posponer 1 h*.
- **Sonido y vibración por lista**: cada lista crea su propio canal de notificación.
- **Lenguaje natural**: analizador local por expresiones regulares (ES/EN) para
  “mañana a las 5 pm llamar a mamá”, “el lunes prioridad alta”, etc.
- **Idioma**: español e inglés (localización manual, sin conexión).
- **Sin conexión**: ninguna función requiere Internet.

---

## 7. Solución de problemas

- **“flutter: command not found”** → añade el SDK de Flutter al `PATH`.
- **Falta `android/local.properties`** → se crea solo al compilar; si no, añade
  `flutter.sdk=/ruta/al/flutter` y `sdk.dir=/ruta/Android/Sdk`.
- **“Desugaring” al compilar notificaciones** → ya está resuelto con
  `coreLibraryDesugaring` y `desugar_jdk_libs` en `android/app/build.gradle`.
- **No suenan las alarmas** → concede el permiso de **alarmas exactas** en
  *Ajustes → Apps → Recordatorios* y desactiva la optimización de batería.

# Archery Tracker

App de tiro con arco (Flutter) para registrar tiros conteados según la normativa
de World Archery, seguir el progreso, compartir resultados y entrenar
eliminatorias contra un rival simulado. Android primero; iOS y escritorio
(Windows) quedan preparados: toda la lógica es Dart puro.

## Funciones

- **Tiro conteado**: tandas independientes (suman al final), nº de tiradas y de
  flechas por tirada, tipo de arco (recurvo, compuesto, desnudo), sala/aire
  libre y plantillas rápidas (70 m, 50 m compuesto, 1440, sala 18/25 m…).
- **Dianas y distancias WA**: 122, 80, 80 reducida (5-10), 60, 40 y 40 triple
  (6-10); distancias de 90 a 18 m, marcando las oficiales de cada diana.
- **Anotación numérica** (X, 10…1, M) y **por posición** (lupa sobre el dedo,
  puntuación calculada con regla de la línea, corrección manual). Compuesto en
  sala: solo puntúa 10 el 10 interior.
- **Guardado local** (SQLite/Drift): cada flecha se guarda al instante; se puede
  retomar una sesión interrumpida. Exportar/importar copia JSON.
- **Estadísticas**: media, 10+X, histograma, mejor/peor tirada, mapa de impactos
  con centro y dispersión del grupo, gráfica de progreso por distancia y arco.
- **Compartir**: texto formateado para WhatsApp/Discord.
- **Eliminatoria** (no se guarda): sets de 3 flechas (2 pts por set, 1 por
  empate, gana el primero a 6, desempate a 5-5) o acumulada de compuesto
  (5×3 flechas); rival simulado de 5 niveles (principiante → olímpico).
- **Interfaz**: tema claro, oscuro o del sistema e idioma español/inglés
  (Ajustes); se aplican al momento y se recuerdan entre sesiones.

## Estructura

```
lib/domain/    reglas puras (dianas, puntuación, sesiones, stats, matches, rival)
lib/data/      Drift + repositorio (importación validada)
lib/features/  pantallas: home, shell (navegación), settings, session_setup, scoring,
               history, equipment, elimination
lib/l10n/      traducciones: src/*_{en,es}.json → app_*.arb (tool/merge_arb.dart)
lib/ui/        sistema de diseño: tema y tokens, iconos, logo, widgets comunes
lib/widgets/   pintado de la diana
test/          tests de dominio, repositorio y pantallas
```

## Instalación

### Opción A: instalar el APK en tu móvil Android

1. Compila el APK (ver «Compilar» más abajo) o copia
   `build/app/outputs/flutter-apk/app-release.apk` al móvil.
2. En el móvil, abre el archivo y permite «Instalar apps de origen
   desconocido» para la app desde la que lo abras (Ajustes → Seguridad).
3. Pulsa **Instalar** y abre «Archery Tracker».

### Opción B: ejecutar desde el código (móvil conectado o emulador)

1. Instala [Flutter](https://docs.flutter.dev/get-started/install) y Android
   Studio (con las *Command-line Tools*). Acepta las licencias:
   `flutter doctor --android-licenses`. Comprueba con `flutter doctor`.
2. Clona el repositorio y entra en la carpeta del proyecto.
3. Móvil: activa *Opciones de desarrollador* → *Depuración USB* y conéctalo.
   Emulador: crea uno en Android Studio (Device Manager) o con
   `flutter emulators --launch <id>`.
4. Ejecuta:

```powershell
flutter pub get
flutter devices      # comprueba que aparece tu dispositivo
flutter run
```

### Compilar

```powershell
flutter build apk --release    # build/app/outputs/flutter-apk/app-release.apk
flutter build apk --debug      # versión de depuración
```

Nota: si el proyecto y la caché de pub están en discos distintos de Windows,
`android/gradle.properties` ya incluye `kotlin.incremental=false` para evitar
un fallo de compilación de Kotlin.

### iOS

El código es compatible con iOS, pero compilar requiere un Mac con Xcode:
`flutter build ios`.

## Desarrollo

Requisitos en Windows: Flutter SDK, Android Studio (con cmdline-tools y
licencias aceptadas: `flutter doctor --android-licenses`) y el **Modo
desarrollador** de Windows activado (`start ms-settings:developers`).

```powershell
flutter pub get
dart run build_runner build      # regenera lib/data/database.g.dart si cambia el esquema
dart run tool/merge_arb.dart; flutter gen-l10n   # tras editar lib/l10n/src/*.json
flutter test tool/generate_icons_test.dart        # regenera los iconos de la app
flutter analyze
flutter test
flutter run                      # móvil/emulador Android conectado
flutter run -d windows           # versión de escritorio
```

## Licencia

Código disponible bajo [PolyForm Strict 1.0.0](LICENSE): puedes leer el código y usarlo
para fines no comerciales (personales, estudio, hobby, organizaciones sin ánimo de lucro),
pero **no está permitido distribuirlo ni modificarlo** ni crear obras derivadas.
No es una licencia de código abierto (open source) en sentido estricto.

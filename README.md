# Archery Tracking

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

## Estructura

```
lib/domain/    reglas puras (dianas, puntuación, sesiones, stats, matches, rival)
lib/data/      Drift + repositorio (importación validada)
lib/features/  pantallas: home, session_setup, scoring, history, elimination
lib/widgets/   pintado de la diana
test/          tests de dominio, repositorio y pantallas
```

## Desarrollo

Requisitos en Windows: Flutter SDK, Android Studio (con cmdline-tools y
licencias aceptadas: `flutter doctor --android-licenses`) y el **Modo
desarrollador** de Windows activado (`start ms-settings:developers`).

```powershell
flutter pub get
dart run build_runner build      # regenera lib/data/database.g.dart si cambia el esquema
flutter analyze
flutter test
flutter run                      # móvil/emulador Android conectado
flutter run -d windows           # versión de escritorio
```

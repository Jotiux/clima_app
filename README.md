# Clima App

App en Flutter para buscar una ciudad y ver su clima actual y el pronóstico de 7 días, usando la API gratuita de Open-Meteo. Permite guardar ciudades favoritas y elegir entre tema claro u oscuro.

## Datos del autor

| Dato | Detalle |
|---|---|
| Nombre | John William Rizzo Vaca |
| Usuario de GitHub | [Jotiux](https://github.com/Jotiux) |
| Asignatura | Programación para Dispositivos Móviles (Programación IV) |
| Docente | Gregorio Cruz |
| Institución | Universidad Ecotec |
| Colaboradores | Ricardo Iñiguez ([rinigueztn0505-cyber](https://github.com/rinigueztn0505-cyber)) y José Yépez ([Santiago-1983](https://github.com/Santiago-1983)) |

## Capturas

| Inicio | Resultados | Detalle |
|---|---|---|
| <img src="capturas/inicio.png" width="200"> | <img src="capturas/resultados.png" width="200"> | <img src="capturas/detalle.png" width="200"> |

| Favoritos | Tema oscuro | Error sin conexión |
|---|---|---|
| <img src="capturas/favoritos.png" width="200"> | <img src="capturas/tema_oscuro.png" width="200"> | <img src="capturas/error.png" width="200"> |

## Funcionalidades

- **Búsqueda de ciudades:** formulario que valida que el campo no esté vacío y tenga al menos 3 letras.
- **Lista de resultados:** muestra cada ciudad en una tarjeta con país, latitud y longitud.
- **Detalle del clima:** temperatura actual, viento y pronóstico de 7 días (mínima y máxima).
- **Favoritos:** se agrega o quita una ciudad con la estrella y se guarda en el teléfono.
- **Pantalla de favoritos:** lista de ciudades guardadas, que también abre su detalle.
- **Estados de carga y error:** indicador mientras llegan los datos y botón "Reintentar" si falla la conexión.
- **Tema claro y oscuro:** se cambia con un interruptor y la app lo recuerda al volver a abrirla.

## Tecnologías y paquetes

| Herramienta | Para qué se usa |
|---|---|
| Flutter y Dart | Construir la app |
| `material_ui` | Widgets de Material (botones, tarjetas, AppBar) |
| `http` | Pedir los datos a la API |
| `shared_preferences` | Guardar favoritos y el tema elegido en el teléfono |
| [Open-Meteo](https://open-meteo.com/) | API de búsqueda de ciudades y del pronóstico (sin clave) |

**Estructura del proyecto:**

```
lib/
├── main.dart
├── models/     city.dart, forecast.dart
├── screens/    home_screen.dart, detail_screen.dart, favorites_screen.dart
├── services/   weather_service.dart, favorites_service.dart, theme_service.dart
└── widgets/    city_card.dart
test/           city_test.dart, widget_test.dart
```

## Cómo clonar y ejecutar

Se necesita tener instalado Flutter y un emulador Android o un teléfono conectado.

```bash
git clone https://github.com/Jotiux/clima_app.git
cd clima_app
flutter pub get
flutter run
```

Para correr las pruebas:

```bash
flutter test
```

## Investigación: tema claro y oscuro que se recuerda

**Qué problema resuelve:** muchas personas prefieren el tema oscuro, sobre todo de noche. La app permite elegirlo con un interruptor y, como la elección se guarda en el teléfono, al cerrar y volver a abrir la app se mantiene el mismo tema.

**Cómo se instala y configura:**

1. Agregar el paquete: `flutter pub add shared_preferences`.
2. En `MaterialApp` definir dos temas, `theme` (claro) y `darkTheme` (oscuro), y elegir cuál se usa con `themeMode`.
3. Convertir `MyApp` en `StatefulWidget` para poder cambiar el tema mientras la app está abierta.

**Código explicado:**

`lib/services/theme_service.dart` guarda y lee el tema:

```dart
Future<bool> getDarkMode() async {
  final prefs = await SharedPreferences.getInstance();
  // Si nunca se guardó nada, se usa el tema claro.
  return prefs.getBool(_key) ?? false;
}

Future<void> saveDarkMode(bool value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_key, value);
}
```

En `lib/main.dart` se aplica el tema:

```dart
themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
home: HomeScreen(darkMode: _darkMode, onThemeChanged: _changeTheme),
```

- `getBool` lee un valor `true` o `false` guardado con una clave (`tema_oscuro`). El `?? false` da el tema claro la primera vez.
- `setBool` guarda la elección cada vez que se toca el interruptor.
- `themeMode` decide qué tema se ve. `HomeScreen` recibe el valor actual y una función (`onThemeChanged`) para avisar a `main.dart` cuando el usuario cambia el interruptor.

**Dificultades encontradas:**

- La pantalla de inicio no puede cambiar el tema por sí sola, porque el tema está en `MaterialApp`. Se resolvió pasando una función desde `main.dart` hasta `HomeScreen`.
- Leer el tema guardado tarda un instante, así que la app empieza en tema claro y cambia apenas lee el valor. Se usa `if (!mounted) return;` para no actualizar una pantalla que ya se cerró.

**Fuentes consultadas:**

- Flutter. (s. f.). *Use themes to share colors and font styles*. https://docs.flutter.dev/cookbook/design/themes
- Flutter. (s. f.). *ThemeMode enum*. https://api.flutter.dev/flutter/material/ThemeMode.html
- Flutter. (s. f.). *Store key-value data on disk*. https://docs.flutter.dev/cookbook/persistence/key-value
- Dart packages. (s. f.). *shared_preferences*. pub.dev. https://pub.dev/packages/shared_preferences

## Colaboración

| Compañero | Usuario de GitHub | Pull Request recibido |
|---|---|---|
| Ricardo Iñiguez | rinigueztn0505-cyber | [#1 Mejoras de accesibilidad y contraste](https://github.com/Jotiux/clima_app/pull/1) |
| José Yépez | Santiago-1983 | [#4 Pull-to-refresh en el detalle del clima](https://github.com/Jotiux/clima_app/pull/4) |

Al unir el PR #4 hubo un conflicto en `detail_screen.dart`, porque ese archivo también lo había cambiado el PR #1. Se resolvió dejando los dos cambios: la accesibilidad de Ricardo y el deslizar para actualizar de José.

## Uso de IA

Se usó Gemini como apoyo para consultar información de sitios útiles para el proyecto (documentación de Flutter, pub.dev y la API de Open-Meteo) y para entender cómo funcionan algunas partes del código.

## Enlaces

- Repositorio: https://github.com/Jotiux/clima_app
- Video demo: [Ver en Google Drive](https://drive.google.com/file/d/146HKiSrYYcQ2o_7ORL_JAoJOZdNjlfvm/view?usp=sharing)

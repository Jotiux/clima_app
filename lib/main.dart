import 'package:clima_app/screens/home_screen.dart';
import 'package:clima_app/services/theme_service.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _themeService = ThemeService();
  bool _darkMode = false; // true cuando el usuario elige el tema oscuro.

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  // Lee el tema guardado la última vez que se usó la app.
  Future<void> _loadTheme() async {
    final darkMode = await _themeService.getDarkMode();
    if (!mounted) return;
    setState(() {
      _darkMode = darkMode;
    });
  }

  void _changeTheme(bool value) {
    setState(() {
      _darkMode = value;
    });
    _themeService.saveDarkMode(value); // Guarda la elección.
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clima App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightBlue),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.lightBlue,
          brightness: Brightness.dark,
        ),
      ),
      // themeMode decide cuál de los dos temas se usa.
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(
        darkMode: _darkMode,
        onThemeChanged: _changeTheme,
      ),
    );
  }
}

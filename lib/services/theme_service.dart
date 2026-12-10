import 'package:shared_preferences/shared_preferences.dart';

// Guarda y lee el tema elegido (claro u oscuro) en la memoria del teléfono.
class ThemeService {
  static const _key = 'tema_oscuro';

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    // Si nunca se guardó nada, se usa el tema claro.
    return prefs.getBool(_key) ?? false;
  }

  Future<void> saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}

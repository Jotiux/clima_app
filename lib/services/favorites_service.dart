import 'dart:convert';

import 'package:clima_app/models/city.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Guarda y lee las ciudades favoritas en la memoria del teléfono.
class FavoritesService {
  static const _key = 'favoritos';

  Future<List<City>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    // Cada favorito se guarda como un texto JSON dentro de una lista.
    final List<String> saved = prefs.getStringList(_key) ?? [];
    return saved.map((text) => City.fromJson(jsonDecode(text))).toList();
  }

  Future<void> saveFavorites(List<City> cities) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> data =
        cities.map((city) => jsonEncode(city.toJson())).toList();
    await prefs.setStringList(_key, data);
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';

// Servicio que se comunica con la API de Open-Meteo (gratuita y sin clave).
class WeatherService {
  // Busca ciudades por nombre y devuelve una lista de City.
  Future<List<City>> searchCities(String name) async {
    final url = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search'
      '?name=$name&count=10&language=es&format=json',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Error al buscar la ciudad (${response.statusCode})');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);

    // Si no hay coincidencias, la API no envía la clave "results".
    final List<dynamic> results = data['results'] ?? [];

    return results.map((item) => City.fromJson(item)).toList();
  }
}

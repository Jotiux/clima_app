import 'package:clima_app/models/city.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('City.fromJson lee los datos que envía la API', () {
    final json = {
      'name': 'Guayaquil',
      'country': 'Ecuador',
      'latitude': -2.19,
      'longitude': -79.88,
    };

    final city = City.fromJson(json);

    expect(city.name, 'Guayaquil');
    expect(city.country, 'Ecuador');
    expect(city.latitude, -2.19);
    expect(city.longitude, -79.88);
  });

  test('City.fromJson usa un valor por defecto si no llega el país', () {
    final city = City.fromJson({
      'name': 'Isla',
      'latitude': 1.0,
      'longitude': 2.0,
    });

    expect(city.country, 'Desconocido');
  });

  test('City.toJson devuelve los mismos datos para guardarlos', () {
    final city = City.fromJson({
      'name': 'Cuenca',
      'country': 'Ecuador',
      'latitude': -2.9,
      'longitude': -79,
    });

    final json = city.toJson();

    expect(json['name'], 'Cuenca');
    expect(json['latitude'], -2.9);
    expect(json['longitude'], -79.0);
  });
}

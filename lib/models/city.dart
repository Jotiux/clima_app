// Modelo de una ciudad que devuelve la API de geocodificación de Open-Meteo.
class City {
  final String name;
  final String country; // Algunas ciudades no traen país, por eso usamos un valor por defecto.
  final double latitude;
  final double longitude;

  City({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  // Convierte el mapa (JSON) que llega de la API en un objeto City.
  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      name: json['name'] ?? 'Sin nombre',
      country: json['country'] ?? 'Desconocido',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  // Convierte el objeto City en un mapa para poder guardarlo como favorito.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

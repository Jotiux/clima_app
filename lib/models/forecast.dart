// Modelos del pronóstico que devuelve la API de Open-Meteo.

// Clima actual: temperatura y velocidad del viento.
class CurrentWeather {
  final double temperature;
  final double windSpeed;

  CurrentWeather({required this.temperature, required this.windSpeed});

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      temperature: (json['temperature_2m'] as num).toDouble(),
      windSpeed: (json['wind_speed_10m'] as num).toDouble(),
    );
  }
}

// Pronóstico de un día: fecha, temperatura máxima y mínima.
class DailyForecast {
  final String date;
  final double max;
  final double min;

  DailyForecast({required this.date, required this.max, required this.min});
}

// Pronóstico completo: clima actual + lista de días.
class Forecast {
  final CurrentWeather current;
  final List<DailyForecast> days;

  Forecast({required this.current, required this.days});

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> daily = json['daily'];

    // La API envía tres listas separadas; el mismo índice corresponde al mismo día.
    final List<dynamic> dates = daily['time'];
    final List<dynamic> maxList = daily['temperature_2m_max'];
    final List<dynamic> minList = daily['temperature_2m_min'];

    final List<DailyForecast> days = [];
    for (int i = 0; i < dates.length; i++) {
      days.add(
        DailyForecast(
          date: dates[i],
          max: (maxList[i] as num).toDouble(),
          min: (minList[i] as num).toDouble(),
        ),
      );
    }

    return Forecast(
      current: CurrentWeather.fromJson(json['current']),
      days: days,
    );
  }
}

import 'package:clima_app/models/city.dart';
import 'package:clima_app/models/forecast.dart';
import 'package:clima_app/services/favorites_service.dart';
import 'package:clima_app/services/weather_service.dart';
import 'package:material_ui/material_ui.dart';

// Pantalla de detalle: recibe la ciudad elegida y muestra su pronóstico.
class DetailScreen extends StatefulWidget {
  final City city;

  const DetailScreen({super.key, required this.city});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _service = WeatherService();
  final _favoritesService = FavoritesService();
  Future<Forecast>? _forecast;
  List<City> _favorites = [];

  @override
  void initState() {
    super.initState();
    _forecast = _service.getForecast(widget.city);
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favorites = await _favoritesService.getFavorites();
    if (!mounted) return;

    setState(() {
      _favorites = favorites;
    });
  }

  // Dos ciudades son la misma si tienen las mismas coordenadas.
  bool _isFavorite() {
    return _favorites.any(
      (c) =>
          c.latitude == widget.city.latitude &&
          c.longitude == widget.city.longitude,
    );
  }

  // Agrega o quita la ciudad de favoritos y guarda el cambio.
  Future<void> _toggleFavorite() async {
    final wasFavorite = _isFavorite();

    setState(() {
      if (wasFavorite) {
        _favorites.removeWhere(
          (c) =>
              c.latitude == widget.city.latitude &&
              c.longitude == widget.city.longitude,
        );
      } else {
        _favorites.add(widget.city);
      }
    });

    await _favoritesService.saveFavorites(_favorites);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasFavorite ? 'Quitada de favoritos' : 'Agregada a favoritos',
        ),
      ),
    );
  }

  // Actualiza el pronóstico al deslizar la pantalla hacia abajo.
  Future<void> _refreshForecast() async {
    final request = _service.getForecast(widget.city);

    setState(() {
      _forecast = request;
    });

    try {
      await request;
    } catch (_) {
      // FutureBuilder mostrará el mensaje de error.
    }
  }

  // Vuelve a pedir el pronóstico cuando el usuario toca "Reintentar".
  void _retry() {
    _refreshForecast();
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = _isFavorite();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.city.name),
        actions: [
          Semantics(
            button: true,
            label: isFavorite
                ? 'Quitar ${widget.city.name} de favoritos'
                : 'Agregar ${widget.city.name} a favoritos',
            child: IconButton(
              tooltip: isFavorite
                  ? 'Quitar de favoritos'
                  : 'Agregar a favoritos',
              onPressed: _toggleFavorite,
              icon: Icon(isFavorite ? Icons.star : Icons.star_border),
            ),
          ),
        ],
      ),
      body: FutureBuilder<Forecast>(
        future: _forecast,
        builder: (context, snapshot) {
          // Mientras llega la respuesta se muestra el indicador de carga.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return RefreshIndicator(
              onRefresh: _refreshForecast,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 400,
                    child: Center(
                      child: Semantics(
                        label: 'Cargando el pronóstico del clima',
                        liveRegion: true,
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // Si falla la conexión se muestra un mensaje y el botón para reintentar.
          if (snapshot.hasError) {
            return RefreshIndicator(
              onRefresh: _refreshForecast,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 400,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_off, size: 48),
                          const SizedBox(height: 8),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              'No se pudo cargar el pronóstico. Revisa tu conexión.',
                            ),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: _retry,
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final forecast = snapshot.data!;

          // Pantalla con actualización Pull-to-refresh.
          return RefreshIndicator(
            onRefresh: _refreshForecast,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Semantics(
                    label:
                        'Temperatura actual: ${forecast.current.temperature} grados Celsius. '
                        'Ciudad: ${widget.city.name}, ${widget.city.country}. '
                        'Velocidad del viento: ${forecast.current.windSpeed} kilómetros por hora.',
                    child: ExcludeSemantics(
                      child: ListTile(
                        leading: const Icon(Icons.thermostat, size: 40),
                        title: Text(
                          '${forecast.current.temperature} °C',
                          style: const TextStyle(fontSize: 28),
                        ),
                        subtitle: Text(
                          '${widget.city.country} . '
                          'Viento: ${forecast.current.windSpeed} km/h',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  header: true,
                  child: Text(
                    'Pronóstico de 7 días',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                ...forecast.days.map((day) {
                  return Semantics(
                    label:
                        '${day.date}. Temperatura mínima ${day.min} grados. '
                        'Temperatura máxima ${day.max} grados.',
                    child: ExcludeSemantics(
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.calendar_today),
                          title: Text(day.date),
                          trailing: Text('${day.min}°C / ${day.max}°C'),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}

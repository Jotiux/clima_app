import 'package:clima_app/models/city.dart';
import 'package:clima_app/screens/detail_screen.dart';
import 'package:clima_app/screens/favorites_screen.dart';
import 'package:clima_app/services/weather_service.dart';
import 'package:clima_app/widgets/city_card.dart';
import 'package:material_ui/material_ui.dart';

// Pantalla de inicio: formulario para buscar una ciudad.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.darkMode,
    required this.onThemeChanged,
  });

  final bool darkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cityController = TextEditingController();
  final _service = WeatherService();

  List<City> _cities = [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  String? _validateCity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Escribe el nombre de una ciudad';
    }
    if (value.trim().length < 3) {
      return 'Escribe al menos 3 letras';
    }
    return null;
  }

  Future<void> _search() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final cities = await _service.searchCities(_cityController.text.trim());
      if (!mounted) return;

      setState(() {
        _cities = cities;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cities = [];
        _error = 'No se pudo buscar. Revisa tu conexión.';
      });
    }

    if (!mounted) return;

    setState(() {
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clima por ciudad'),
        actions: [
          // Interruptor accesible para cambiar el tema.
          MergeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.dark_mode),
                Semantics(
                  label: 'Activar tema oscuro',
                  child: Switch(
                    value: widget.darkMode,
                    onChanged: widget.onThemeChanged,
                  ),
                ),
              ],
            ),
          ),

          // Botón para abrir la pantalla de favoritos.
          IconButton(
            tooltip: 'Mis ciudades favoritas',
            icon: const Icon(Icons.star),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _cityController,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  labelText: 'Ciudad',
                  hintText: 'Ej: Guayaquil',
                  helperText: 'Escribe al menos 3 letras',
                  prefixIcon: Icon(Icons.location_city),
                  border: OutlineInputBorder(),
                ),
                validator: _validateCity,
                onFieldSubmitted: (_) => _search(),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _search,
                icon: const Icon(Icons.search),
                label: const Text('Buscar', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 16),

            if (_loading)
              Semantics(
                label: 'Buscando ciudades, espera un momento',
                liveRegion: true,
                child: CircularProgressIndicator(),
              ),

            if (_error != null)
              Column(
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _loading ? null : _search,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),

            Semantics(
              liveRegion: true,
              child: Text('Ciudades encontradas: ${_cities.length}'),
            ),

            const SizedBox(height: 8),

            Expanded(
              child: ListView.builder(
                itemCount: _cities.length,
                itemBuilder: (context, index) {
                  final city = _cities[index];

                  return CityCard(
                    city: city,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailScreen(city: city),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

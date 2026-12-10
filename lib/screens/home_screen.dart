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

  final bool darkMode; // Tema actual que llega desde main.dart.
  final ValueChanged<bool> onThemeChanged; // Avisa a main.dart el nuevo tema.

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>(); // Permite validar el formulario.
  final _cityController = TextEditingController(); // Guarda lo que escribe el usuario.
  final _service = WeatherService();

  List<City> _cities = [];
  bool _loading = false; // true mientras se espera la respuesta de la API.
  String? _error; // Mensaje que se muestra si la búsqueda falla.

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  // Reglas de validación del campo de búsqueda.
  String? _validateCity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Escribe el nombre de una ciudad';
    }
    if (value.trim().length < 3) {
      return 'Escribe al menos 3 letras';
    }
    return null; // null significa que el texto es válido.
  }

  Future<void> _search() async {
    // Si alguna regla no se cumple, se muestra el mensaje y no se busca.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    // try/catch atrapa el error si no hay internet o la API no responde.
    try {
      final cities = await _service.searchCities(_cityController.text.trim());
      setState(() {
        _cities = cities;
      });
    } catch (e) {
      setState(() {
        _cities = [];
        _error = 'No se pudo buscar. Revisa tu conexión.';
      });
    }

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
          // Interruptor para cambiar entre tema claro y oscuro.
          const Icon(Icons.dark_mode),
          Switch(
            value: widget.darkMode,
            onChanged: widget.onThemeChanged,
          ),
          // Botón para abrir la pantalla de favoritos.
          IconButton(
            icon: const Icon(Icons.star),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritesScreen(),
                ),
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
                decoration: const InputDecoration(
                  labelText: 'Ciudad',
                  hintText: 'Ej: Guayaquil',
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
                onPressed: _loading ? null : _search, // Se desactiva mientras busca.
                icon: const Icon(Icons.search),
                label: const Text('Buscar'),
              ),
            ),
            const SizedBox(height: 16),
            if (_loading) const CircularProgressIndicator(),
            if (_error != null)
              Column(
                children: [
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                  TextButton(
                    onPressed: _search,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            Text('Ciudades encontradas: ${_cities.length}'),
            const SizedBox(height: 8),
            // Expanded le da a la lista el espacio que queda en la pantalla.
            Expanded(
              child: ListView.builder(
                itemCount: _cities.length,
                itemBuilder: (context, index) {
                  final city = _cities[index];
                  return CityCard(
                    city: city,
                    onTap: () {
                      // Abre la pantalla de detalle y le pasa la ciudad elegida.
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

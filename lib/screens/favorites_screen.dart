import 'package:clima_app/models/city.dart';
import 'package:clima_app/screens/detail_screen.dart';
import 'package:clima_app/services/favorites_service.dart';
import 'package:clima_app/widgets/city_card.dart';
import 'package:material_ui/material_ui.dart';

// Pantalla que muestra las ciudades guardadas como favoritas.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _favoritesService = FavoritesService();
  List<City> _favorites = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favorites = await _favoritesService.getFavorites();
    if (!mounted) return;
    setState(() {
      _favorites = favorites;
    });
  }

  Future<void> _openDetail(City city) async {
    // Espera a que el usuario regrese del detalle.
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(city: city),
      ),
    );
    // Vuelve a leer la lista por si quitó la ciudad de favoritos.
    _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis favoritos'),
      ),
      body: _favorites.isEmpty
          ? const Center(
              child: Text('Aún no tienes ciudades favoritas.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _favorites.length,
              itemBuilder: (context, index) {
                final city = _favorites[index];
                return CityCard(
                  city: city,
                  onTap: () => _openDetail(city),
                );
              },
            ),
    );
  }
}

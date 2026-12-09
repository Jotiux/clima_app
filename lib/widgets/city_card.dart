import 'package:clima_app/models/city.dart';
import 'package:material_ui/material_ui.dart';

// Tarjeta reutilizable que muestra los datos de una ciudad.
class CityCard extends StatelessWidget {
  final City city;

  const CityCard({super.key, required this.city});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.location_on, color: Colors.lightBlue),
        title: Text(city.name),
        subtitle: Text(
          '${city.country}\n'
          'Lat: ${city.latitude.toStringAsFixed(2)}  '
          'Lon: ${city.longitude.toStringAsFixed(2)}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

import 'package:flutter_test/flutter_test.dart';

import 'package:clima_app/main.dart';

void main() {
  testWidgets('El formulario muestra un mensaje si el campo está vacío',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Se presiona Buscar sin escribir nada.
    await tester.tap(find.text('Buscar'));
    await tester.pump();

    expect(find.text('Escribe el nombre de una ciudad'), findsOneWidget);
  });
}

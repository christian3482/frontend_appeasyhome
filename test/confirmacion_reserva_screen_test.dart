import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend_appeasyhome/screens/reservas/confirmacion_reserva_screen.dart';

void main() {
  testWidgets(
    'Debe mostrar la pantalla Confirmación de Reserva',
    (WidgetTester tester) async {

      final propiedad = {
        "id": 1,
        "titulo": "Casa de prueba",
        "direccion": "Lima, Perú",
        "precio": 150,
        "imagen": "foto.jpg",
      };

      await tester.pumpWidget(
        MaterialApp(
          home: ConfirmacionReservaScreen(
            propiedad: propiedad,
          ),
        ),
      );

      expect(find.byType(ConfirmacionReservaScreen), findsOneWidget);

      expect(find.text("Confirmación de Reserva"), findsOneWidget);

      expect(find.text("Casa de prueba"), findsOneWidget);

      expect(find.text("Lima, Perú"), findsOneWidget);

      expect(find.text("Confirmar y pagar"), findsOneWidget);
    },
  );
}
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend_appeasyhome/screens/propiedad/crear_propiedad_screen.dart';


void main() {
  testWidgets('Debe mostrar Crear Propiedad',
      (WidgetTester tester) async {

    await tester.pumpWidget(
      const MaterialApp(
        home: CrearPropiedadScreen(),
      ),
    );

    expect(find.byType(CrearPropiedadScreen), findsOneWidget);
  });
}
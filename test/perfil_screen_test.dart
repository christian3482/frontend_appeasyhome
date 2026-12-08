import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';


import 'package:frontend_appeasyhome/screens/perfil/perfil_screen.dart';


void main() {
  testWidgets('Debe mostrar Perfil',
      (WidgetTester tester) async {

    await tester.pumpWidget(
      const MaterialApp(
        home: PerfilScreen(),
      ),
    );

    expect(find.byType(PerfilScreen), findsOneWidget);
  });
}
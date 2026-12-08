import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend_appeasyhome/screens/auth/register_screen.dart';

void main() {
  testWidgets('Debe mostrar la pantalla Registro',
      (WidgetTester tester) async {

    await tester.pumpWidget(
      const MaterialApp(
        home: RegisterScreen(),
      ),
    );

    expect(find.byType(RegisterScreen), findsOneWidget);
  });
}
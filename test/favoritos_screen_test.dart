import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';


import 'package:frontend_appeasyhome/screens/favoritos/favoritos_screen.dart';


void main() {
  testWidgets('Debe cargar Favoritos',
      (WidgetTester tester) async {

    await tester.pumpWidget(
      const MaterialApp(
        home: FavoritosScreen(),
      ),
    );

    expect(find.byType(FavoritosScreen), findsOneWidget);
  });
}
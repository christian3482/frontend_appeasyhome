import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend_appeasyhome/screens/auth/login_screen.dart';

void main() {
  testWidgets('Debe mostrar la pantalla Login',
      (WidgetTester tester) async {

    await tester.pumpWidget(

 MaterialApp(
    home: LoginScreen(),
 ),

);

await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
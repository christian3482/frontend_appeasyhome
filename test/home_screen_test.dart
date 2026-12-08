import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:frontend_appeasyhome/screens/home/home_screen.dart';

void main() {
  testWidgets('Debe cargar Home', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: HomeScreen())),
    );

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}

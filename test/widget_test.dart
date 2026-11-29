import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aesthetic/main.dart';

void main() {
  testWidgets('Muestra inicio y opciones de selección', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('¡Bienvenido a aesthetic!'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Tomar foto'), findsOneWidget);
    expect(find.text('Importar desde la galeria'), findsOneWidget);
  });
}

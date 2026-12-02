import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('calcula una suma y muestra el resultado', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.text('7'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('3'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('muestra un error al dividir entre cero', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.byKey(const ValueKey('calculator-button-8')));
    await tester.tap(find.byKey(const ValueKey('calculator-button-÷')));
    await tester.tap(find.byKey(const ValueKey('calculator-button-0')));
    await tester.tap(find.byKey(const ValueKey('calculator-button-=')));
    await tester.pumpAndSettle();

    expect(find.text('Error'), findsOneWidget);
    expect(find.text('No se puede dividir entre 0'), findsOneWidget);
  });

  testWidgets('muestra las operaciones completadas en el historial', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.text('7'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('3'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('calculator-history-button')));
    await tester.pumpAndSettle();

    expect(find.text('Historial'), findsOneWidget);
    expect(find.text('7 + 3 = 10'), findsOneWidget);
  });
}

// This is a basic Flutter widget test for Dryvo.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:drywall_app/main.dart';

void main() {
  testWidgets('Dryvo app inicia na tela de login', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const DrywallApp());
    await tester.pumpAndSettle();

    expect(find.text('Dryvo'), findsOneWidget);
    expect(find.text('Orçamentos e gestão para sua obra'), findsOneWidget);
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });
}

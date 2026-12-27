import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:harou_ai/main.dart';

void main() {
  testWidgets('HAROU AI displays its chat interface', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HarouAI());

    expect(find.text('HAROU AI'), findsOneWidget);
    expect(find.textContaining('Bonjour ! Je suis HAROU AI'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.send), findsOneWidget);
  });
}

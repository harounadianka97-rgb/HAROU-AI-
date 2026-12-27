import 'package:flutter_test/flutter_test.dart';
import 'package:harou_ai/main.dart';

void main() {
  testWidgets('HAROU AI displays its welcome message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HarouAI());

    expect(find.text('HAROU AI'), findsOneWidget);
    expect(find.text('Bonjour ! Je suis HAROU AI.'), findsOneWidget);
    expect(find.text('Créateur et propriétaire : HAROU CEE'), findsOneWidget);
  });
}

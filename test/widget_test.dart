import 'package:flutter_test/flutter_test.dart';
import 'package:lexinuma/main.dart';

void main() {
  testWidgets('LexiNuma smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const LexiNumaApp());
    expect(find.text('LexiNuma Ready!'), findsOneWidget);
  });
}

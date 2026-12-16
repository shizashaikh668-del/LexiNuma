import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lexinuma/core/services/storage_service.dart';
import 'package:lexinuma/core/services/user_provider.dart';
import 'package:lexinuma/main.dart';

void main() {
  testWidgets('LexiNuma HomeScreen renders title', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => UserProvider(),
        child: const LexiNumaApp(),
      ),
    );
    expect(find.text('LEXINUMA'), findsOneWidget);
  });
}

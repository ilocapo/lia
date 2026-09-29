import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia_admin/main.dart';
import 'package:lia_core/lia_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the back-office starts in French', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const LiaAdminApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lia · Équipe'), findsOneWidget);
  });
}

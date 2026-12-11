import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:moneywise/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MoneyWise app opens successfully',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MoneyWiseApp());

    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(MoneyWiseApp), findsOneWidget);
  });
}

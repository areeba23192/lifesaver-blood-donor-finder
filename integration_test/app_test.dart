import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifesaver_blood_donor_finder/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Login and see donor list', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.text('LifeSaver'), findsOneWidget);
    expect(find.text('Blood Donor Finder'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '03001234567');
    await tester.pump();

    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.pump();

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Login'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Search Donor'), findsOneWidget);
    expect(find.text('Areeba Amjad'), findsOneWidget);
  });
}

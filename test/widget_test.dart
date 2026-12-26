import 'package:flutter_test/flutter_test.dart';
import 'package:lifesaver_blood_donor_finder/main.dart';

void main() {
  testWidgets('Login screen shows LifeSaver and opens Home', (tester) async {
    await tester.pumpWidget(const LifeSaverApp());

    expect(find.text('LifeSaver'), findsOneWidget);
    expect(find.text('Blood Donor Finder'), findsOneWidget);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Search Donor'), findsOneWidget);
    expect(find.text('EMERGENCY REQUEST'), findsOneWidget);
  });
}

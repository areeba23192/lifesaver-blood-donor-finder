import 'package:flutter_test/flutter_test.dart';
import 'package:lifesaver_blood_donor_finder/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('Login screen shows LifeSaver', (tester) async {
    await tester.pumpWidget(const LifeSaverApp());

    expect(find.text('LifeSaver'), findsOneWidget);
    expect(find.text('Blood Donor App'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}

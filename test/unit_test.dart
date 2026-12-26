import 'package:flutter_test/flutter_test.dart';
import 'package:lifesaver_blood_donor_finder/models/donor.dart';

void main() {
  group('Donor list unit tests', () {
    test('Total donors are 8', () {
      expect(donors.length, 8);
    });

    test('Faisalabad has 3 donors', () {
      final result = donors.where((d) => d.city == 'Faisalabad').toList();
      expect(result.length, 3);
    });

    test('Search by blood group A+ gives Areeba Amjad', () {
      final result = donors.where((d) => d.blood == 'A+').toList();
      expect(result.length, 1);
      expect(result.first.name, 'Areeba Amjad');
    });

    test('Available donors are 6', () {
      final result = donors.where((d) => d.available).toList();
      expect(result.length, 6);
    });

    test('Every donor has a last donation date', () {
      for (final d in donors) {
        expect(d.lastDonation.isNotEmpty, true);
      }
    });
  });
}

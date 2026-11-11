import 'package:trellis_shared/presentation/village/village_tavern_schedule.dart';
import 'package:test/test.dart';

void main() {
  group('tavernShiftActive', () {
    const evening = [(17.0, 26.0)]; // 17:00–02:00
    const late = [(18.5, 27.5)]; // 18:30–03:30

    test('matches inside a same-day window', () {
      expect(tavernShiftActive(12.0, const [(9.0, 17.0)]), isTrue);
      expect(tavernShiftActive(18.0, const [(9.0, 17.0)]), isFalse);
    });

    test('wraps past midnight when end > 24', () {
      expect(tavernShiftActive(20.0, evening), isTrue);
      expect(tavernShiftActive(1.0, evening), isTrue);
      expect(tavernShiftActive(3.0, evening), isFalse);
      expect(tavernShiftActive(16.9, evening), isFalse);
    });

    test('handles fractional hours and late-night wrap', () {
      expect(tavernShiftActive(18.6, late), isTrue);
      expect(tavernShiftActive(3.4, late), isTrue);
      expect(tavernShiftActive(3.6, late), isFalse);
      expect(tavernShiftActive(18.4, late), isFalse);
    });

    test('empty shifts mean never on shift', () {
      expect(tavernShiftActive(12.0, const []), isFalse);
    });
  });

  group('tavernPatronSpots', () {
    test('fills free seats in order when nothing is claimed', () {
      final spots = tavernPatronSpots(3, const {});
      expect(spots, [
        tavernSeatSpots[0],
        tavernSeatSpots[1],
        tavernSeatSpots[2],
      ]);
    });

    test('skips seats claimed by local patrons', () {
      final spots = tavernPatronSpots(2, {0, 8});
      expect(spots, [tavernSeatSpots[1], tavernSeatSpots[2]]);
    });

    test('overflow patrons wait at standing spots', () {
      final spots = tavernPatronSpots(tavernSeatSpots.length + 2, const {});
      expect(spots.length, tavernSeatSpots.length + 2);
      expect(spots[tavernSeatSpots.length], tavernStandSpots[0]);
      expect(spots[tavernSeatSpots.length + 1], tavernStandSpots[1]);
    });

    test('standing spots wrap when heavily oversubscribed', () {
      final spots = tavernPatronSpots(
          tavernSeatSpots.length + tavernStandSpots.length + 1, const {});
      expect(
          spots.last, tavernStandSpots[0]); // 25th overflow wraps to first
    });

    test('capacity covers seats plus standing room', () {
      expect(tavernCapacity,
          tavernSeatSpots.length + tavernStandSpots.length);
    });
  });
}

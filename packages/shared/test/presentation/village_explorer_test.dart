import 'package:tendrilmesh_shared/presentation/village/village_explorer.dart';
import 'package:test/test.dart';

void main() {
  group('explorerSweepOrder', () {
    test('boustrophedon covers every cell exactly once, rows alternating',
        () {
      final order = explorerSweepOrder(0, 4, 4, spiral: false);
      expect(order.length, 5 * 4);
      expect(order.toSet().length, order.length); // no duplicates
      // Row 0 forward, row 1 reversed.
      expect(order.sublist(0, 5).map((c) => c.$1), [0, 1, 2, 3, 4]);
      expect(order.sublist(5, 10).map((c) => c.$1), [4, 3, 2, 1, 0]);
      expect(order[4], (4, 0));
      expect(order[5], (4, 1)); // snake continues down the same side
    });

    test('spiral walks the perimeter before shrinking inward', () {
      final order = explorerSweepOrder(0, 4, 4, spiral: true);
      expect(order.length, 5 * 4);
      expect(order.toSet().length, order.length);
      // First ring: top row left→right, then right column down.
      expect(order.sublist(0, 5).map((c) => c.$1), [0, 1, 2, 3, 4]);
      expect(order[5], (4, 1));
      expect(order[7], (4, 3));
      // Bottom row right→left, then left column up.
      expect(order[8], (3, 3));
      expect(order[11], (0, 3));
      expect(order[13], (0, 1));
      // After the outer ring, the inner cells begin.
      expect(order[14], (1, 1));
    });

    test('consecutive spiral cells are edge-adjacent', () {
      final order = explorerSweepOrder(0, 6, 6, spiral: true);
      for (var i = 1; i < order.length; i++) {
        final d = (order[i].$1 - order[i - 1].$1).abs() +
            (order[i].$2 - order[i - 1].$2).abs();
        expect(d, 1, reason: 'cells $i discontinuity: '
            '${order[i - 1]} -> ${order[i]}');
      }
    });
  });
}

/// Ordered grid cells for explorer coverage sweeps — pure Dart so the
/// pattern logic is unit-testable without the scene renderer.
library;

/// Ordered (i, j) grid cells for a coverage sweep over columns
/// [iMin]–[iMax] and rows 0–[rows). `spiral` walks the shrinking
/// rectangle perimeter (frontier expansion); otherwise rows are swept
/// boustrophedon-style, alternating direction each row (lawnmower
/// survey). Every cell in the rectangle appears exactly once.
List<(int, int)> explorerSweepOrder(
    int iMin, int iMax, int rows, {required bool spiral}) {
  final order = <(int, int)>[];
  if (spiral) {
    var top = 0, bottom = rows - 1, left = iMin, right = iMax;
    while (top <= bottom && left <= right) {
      for (var i = left; i <= right; i++) {
        order.add((i, top));
      }
      for (var j = top + 1; j <= bottom; j++) {
        order.add((right, j));
      }
      if (top < bottom) {
        for (var i = right - 1; i >= left; i--) {
          order.add((i, bottom));
        }
      }
      if (left < right) {
        for (var j = bottom - 1; j > top; j--) {
          order.add((left, j));
        }
      }
      top++;
      bottom--;
      left++;
      right--;
    }
  } else {
    for (var j = 0; j < rows; j++) {
      final fwd = j % 2 == 0;
      for (var k = 0; k <= iMax - iMin; k++) {
        order.add((fwd ? iMin + k : iMax - k, j));
      }
    }
  }
  return order;
}

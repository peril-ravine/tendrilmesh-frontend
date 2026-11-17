/// Tavern daily rhythm + capacity model — pure Dart helpers so the
/// schedule logic is unit-testable without the DOM renderer.
library;

/// Table seats in the tavern interior, in assignment order.
const tavernSeatSpots = <(double, double)>[
  (-4.4, -2.4), (-2.6, -2.4), (-4.4, -0.6), (-2.6, -0.6),
  (1.4, -0.3), (3.6, -0.3), (1.4, 1.3), (3.6, 1.3),
  (-1.5, 2.3), (0.5, 2.3), (-1.5, 3.7), (0.5, 3.7),
  (-5.8, 1.5), (5.8, -1.5), (-5.8, -3.0), (5.5, 2.8),
];

/// Standing room for overflow patrons: bar rail queue, doorway, and
/// hearth listeners.
const tavernStandSpots = <(double, double)>[
  (5.0, -1.6), (5.0, -0.4), (5.0, 0.8), // bar rail queue
  (-1.9, 4.2), (-0.6, 4.4), (0.7, 4.3), (1.9, 4.2), // by the door
  (-3.6, -3.3), (-1.2, -3.6), // hearth listeners
];

/// Total patron spots: every table seat plus the standing room.
final tavernCapacity = tavernSeatSpots.length + tavernStandSpots.length;

/// Whether fractional [hour] (local wall-clock) falls inside any of
/// [shifts]. Each window is (startHour, endHour); end > 24 wraps past
/// midnight, e.g. (18.5, 27.5) means 18:30–03:30.
bool tavernShiftActive(double hour, List<(double, double)> shifts) {
  for (final s in shifts) {
    final start = s.$1, end = s.$2;
    if (end <= 24) {
      if (hour >= start && hour < end) return true;
    } else if (hour >= start || hour < end - 24) {
      return true;
    }
  }
  return false;
}

/// Seat indices not claimed by [claimedSeats], in seat order.
List<int> tavernFreeSeats(Set<int> claimedSeats) => [
      for (var i = 0; i < tavernSeatSpots.length; i++)
        if (!claimedSeats.contains(i)) i,
    ];

/// Standing spot for the [overflowIndex]-th patron past the free seats.
(double, double) tavernStandSpot(int overflowIndex) =>
    tavernStandSpots[
        overflowIndex % tavernStandSpots.length];

/// Spots for [count] arriving patrons: free table seats in order,
/// then standing spots once seating fills.
List<(double, double)> tavernPatronSpots(
    int count, Set<int> claimedSeats) {
  final free = tavernFreeSeats(claimedSeats);
  return [
    for (var i = 0; i < count; i++)
      i < free.length
          ? tavernSeatSpots[free[i]]
          : tavernStandSpot(i - free.length),
  ];
}

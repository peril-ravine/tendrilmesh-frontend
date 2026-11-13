import 'package:web/web.dart';

/// Shared scaffold for week-view calendars: a time gutter plus one column
/// per day, each column a positioned grid area callers can drop hour
/// lines, slots, or event bars into.
///
/// Used by schedule_calendar (read-only appointment bars) and
/// availability_editor (draggable 30-minute slots + block bars) so both
/// render the same week layout.
class WeekGridScaffold {
  WeekGridScaffold(this.element, this.cells, this.yForMin);

  /// Flex row containing the gutter and day columns — append to a parent.
  final HTMLElement element;

  /// Per-day positioned grid areas, index-aligned with [days]. Callers add
  /// their own children (slots, bars, lines) using absolute positioning.
  final List<HTMLDivElement> cells;

  /// Minutes-from-midnight → pixels within a cell.
  final double Function(int minutes) yForMin;
}

/// Build the week grid. [days] must be the 7 displayed days (any order is
/// preserved). [rangeStartMin]/[rangeEndMin] bound the visible hours.
/// [headerFor] supplies each column's header widget (button or label).
WeekGridScaffold buildWeekGrid({
  required List<DateTime> days,
  required int rangeStartMin,
  required int rangeEndMin,
  required HTMLElement Function(int dayIndex, DateTime day) headerFor,
  double pxPerHour = 44,
  bool showHourLines = true,
  String Function(int hour)? hourLabel,
}) {
  final spanMin = rangeEndMin - rangeStartMin;
  final gridHeight = spanMin / 60 * pxPerHour;
  double yForMin(int m) => (m - rangeStartMin) / 60 * pxPerHour;

  String defaultHourLabel(int hour) =>
      '${hour.toString().padLeft(2, '0')}:00';
  final label = hourLabel ?? defaultHourLabel;

  final wrap = document.createElement('div') as HTMLDivElement;
  wrap.style.display = 'flex';
  wrap.style.gap = '4px';
  wrap.style.flex = '1';
  wrap.style.minHeight = '0';

  // Time gutter
  final gutter = document.createElement('div') as HTMLDivElement;
  gutter.style.width = '38px';
  gutter.style.flexShrink = '0';
  gutter.style.position = 'relative';
  for (var m = rangeStartMin; m < rangeEndMin; m += 60) {
    final lbl = document.createElement('div') as HTMLDivElement
      ..textContent = label(m ~/ 60)
      ..style.cssText =
          'position:absolute;top:${yForMin(m) - 6}px;right:4px;'
          'font-size:0.6rem;opacity:0.55;';
    gutter.appendChild(lbl);
  }
  wrap.appendChild(gutter);

  final cells = <HTMLDivElement>[];
  for (var di = 0; di < days.length; di++) {
    final col = document.createElement('div') as HTMLDivElement;
    col.style.cssText =
        'flex:1;min-width:0;display:flex;flex-direction:column;';
    col.appendChild(headerFor(di, days[di]));

    final cell = document.createElement('div') as HTMLDivElement;
    cell.style.cssText =
        'position:relative;flex:1;border:1px solid rgba(128,128,128,0.2);'
        'border-radius:0 0 8px 8px;height:${gridHeight}px;overflow:hidden;';

    if (showHourLines) {
      for (var m = rangeStartMin + 60; m < rangeEndMin; m += 60) {
        final line = document.createElement('div') as HTMLDivElement;
        line.style.cssText =
            'position:absolute;left:0;right:0;top:${yForMin(m)}px;'
            'border-top:1px solid rgba(128,128,128,0.12);pointer-events:none;';
        cell.appendChild(line);
      }
    }

    col.appendChild(cell);
    cells.add(cell);
    wrap.appendChild(col);
  }

  return WeekGridScaffold(wrap, cells, yForMin);
}

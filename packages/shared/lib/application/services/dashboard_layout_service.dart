library trellis_shared.application.dashboard_layout_service;

import 'dart:async';
import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../infrastructure/logger.dart';

/// Widget-stage layout styles available for dashboard pages.
///
/// Each layout is rendered by a dedicated section pair:
/// - [div3d]: 3D perspective stage (`div3d` + `div3dControlBar`)
/// - [div2d]: flat category-grouped grid (`div2d` + `div2dControlBar`)
/// - [cockpit]: flat grid with maximize overlay + focus dimming
///   (`cockpit` + `cockpitControlBar`)
///
/// Add new layouts by extending this enum and registering their section
/// pair; [sectionLayoutAffinity] maps section type prefixes to a layout.
enum DashboardLayout {
  div3d,
  div2d,
  cockpit;

  /// Short label for the layout switcher.
  String get label => switch (this) {
        DashboardLayout.div3d => '3D',
        DashboardLayout.div2d => '2D',
        DashboardLayout.cockpit => 'Cockpit',
      };

  /// Phosphor icon class for the layout switcher.
  String get icon => switch (this) {
        DashboardLayout.div3d => 'ph ph-cube',
        DashboardLayout.div2d => 'ph ph-squares-four',
        DashboardLayout.cockpit => 'ph ph-television',
      };
}

/// Holds the user's preferred dashboard widget-stage layout.
///
/// The preference persists in `localStorage` (per browser) and changes are
/// broadcast on [changes] so the host app can re-render the active layout
/// pair. Pages declare every layout pair; sections whose type maps to a
/// different layout are filtered out before rendering.
class DashboardLayoutService {
  static const String storageKey = 'trellis.dashboard.layout';
  static const DashboardLayout defaultLayout = DashboardLayout.cockpit;

  DashboardLayout _layout = defaultLayout;
  final StreamController<DashboardLayout> _changes =
      StreamController<DashboardLayout>.broadcast();
  bool _started = false;

  DashboardLayout get layout => _layout;
  Stream<DashboardLayout> get changes => _changes.stream;

  /// Load the stored preference. Idempotent.
  void start() {
    if (_started) return;
    _started = true;

    try {
      final stored = window.localStorage.getItem(storageKey);
      if (stored != null) {
        final parsed = DashboardLayout.values
            .where((l) => l.name == stored)
            .firstOrNull;
        if (parsed != null) {
          _layout = parsed;
        }
      }
    } catch (e) {
      TrellisLogger.warn('Could not read dashboard layout preference: $e');
    }

    TrellisLogger.info('Dashboard layout: ${_layout.name}');
  }

  /// Switch layout, persist the preference, and notify listeners.
  void setLayout(DashboardLayout layout) {
    if (layout == _layout) return;
    _layout = layout;

    try {
      window.localStorage.setItem(storageKey, layout.name);
    } catch (e) {
      TrellisLogger.warn('Could not persist dashboard layout: $e');
    }

    TrellisLogger.info('Dashboard layout changed: ${layout.name}');
    _changes.add(layout);
  }

  /// The layout a section type belongs to, or null for layout-agnostic
  /// sections (header, footer, content sections, ...).
  static String? sectionLayoutAffinity(String type) {
    if (type.startsWith(DashboardLayout.div3d.name)) {
      return DashboardLayout.div3d.name;
    }
    if (type.startsWith(DashboardLayout.div2d.name)) {
      return DashboardLayout.div2d.name;
    }
    if (type.startsWith(DashboardLayout.cockpit.name)) {
      return DashboardLayout.cockpit.name;
    }
    return null;
  }

  /// Sections visible under the active layout: layout-agnostic sections
  /// plus the pair belonging to [layout].
  List<Section> visibleSections(List<Section> sections) {
    return sections.where((section) {
      final affinity =
          sectionLayoutAffinity(section.type.toString());
      return affinity == null || affinity == _layout.name;
    }).toList();
  }

  void dispose() {
    _changes.close();
  }
}

library trellis_shared.application.dashboard_layout_service;

import 'dart:async';
import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import 'auth_service.dart';
import 'config_service.dart';
import 'service_locator.dart';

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
  cockpit,
  opa;

  /// Short label for the layout switcher.
  String get label => switch (this) {
        DashboardLayout.div3d => '3D',
        DashboardLayout.div2d => '2D',
        DashboardLayout.cockpit => 'Cockpit',
        DashboardLayout.opa => 'OPA',
      };

  /// Phosphor icon class for the layout switcher.
  String get icon => switch (this) {
        DashboardLayout.div3d => 'ph ph-cube',
        DashboardLayout.div2d => 'ph ph-squares-four',
        DashboardLayout.cockpit => 'ph ph-television',
        DashboardLayout.opa => 'ph ph-squares-four',
      };
}

/// Holds the user's preferred dashboard widget-stage layout.
///
/// Resolution order: the account's `preferences.dashboard_layout` (synced
/// via `/api/profile` when authenticated) wins over the `localStorage` cache,
/// which is the fallback for anonymous visitors. Changes broadcast on
/// [changes] so the host app can re-render the active layout pair. Pages
/// declare every layout pair; sections whose type maps to a different
/// layout are filtered out before rendering.
class DashboardLayoutService {
  static const String storageKey = 'trellis.dashboard.layout';
  static const String preferenceKey = 'dashboard_layout';
  static const DashboardLayout defaultLayout = DashboardLayout.opa;

  DashboardLayout _layout = defaultLayout;
  final StreamController<DashboardLayout> _changes =
      StreamController<DashboardLayout>.broadcast();
  bool _started = false;

  /// Remote preferences map as last read from /api/profile.
  Map<String, dynamic> _remotePreferences = {};

  /// Effective layout — coerced into [allowedLayouts] so a stale stored
  /// preference can't select a layout the site doesn't offer.
  DashboardLayout get layout {
    final allowed = allowedLayouts();
    return allowed.contains(_layout) ? _layout : allowed.first;
  }
  Stream<DashboardLayout> get changes => _changes.stream;

  /// Load the stored preference, then sync from the user account when
  /// authenticated. Idempotent.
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
    unawaited(_syncFromServer());
  }

  /// Pull `preferences.dashboard_layout` from the user profile and apply it
  /// when present. No-op for anonymous visitors or on any failure — the
  /// localStorage/default layout remains in effect.
  Future<void> _syncFromServer() async {
    try {
      final auth = locator.get<AuthService>();
      if (!auth.isAuthenticated) return;

      final api = locator.get<ApiClient>();
      final profile = await api.getJson('/profile');
      final prefs = profile['preferences'];
      _remotePreferences =
          prefs is Map ? prefs.cast<String, dynamic>() : <String, dynamic>{};

      final remote = _remotePreferences[preferenceKey]?.toString();
      final parsed = DashboardLayout.values
          .where((l) => l.name == remote)
          .firstOrNull;
      if (parsed != null && parsed != _layout) {
        _applyLocal(parsed);
      }
    } catch (e) {
      TrellisLogger.debug('Dashboard layout server sync skipped: $e');
    }
  }

  /// Switch layout, persist locally and to the user account, and notify
  /// listeners.
  void setLayout(DashboardLayout layout) {
    if (layout == this.layout || !allowedLayouts().contains(layout)) return;
    _applyLocal(layout);
    unawaited(_persistRemote());
  }

  void _applyLocal(DashboardLayout layout) {
    _layout = layout;

    try {
      window.localStorage.setItem(storageKey, layout.name);
    } catch (e) {
      TrellisLogger.warn('Could not persist dashboard layout: $e');
    }

    TrellisLogger.info('Dashboard layout changed: ${layout.name}');
    _changes.add(layout);
  }

  /// Write the preference into the account's preferences object. The server
  /// merges it over stored preferences, so other keys are preserved.
  Future<void> _persistRemote() async {
    try {
      final auth = locator.get<AuthService>();
      if (!auth.isAuthenticated) return;

      final api = locator.get<ApiClient>();
      await api.put('/auth/profile', body: {
        'preferences': {
          ..._remotePreferences,
          preferenceKey: layout.name,
        },
      });
      _remotePreferences[preferenceKey] = layout.name;
    } catch (e) {
      TrellisLogger.warn('Could not persist dashboard layout remotely: $e');
    }
  }

  /// Layouts this site allows, from `site.dashboard.layouts`. Absent
  /// config means all layouts (backwards compatibility); standardized
  /// nodes declare `["opa"]` to retire the widget-grid layouts.
  List<DashboardLayout> allowedLayouts() {
    try {
      final dash = locator.get<ConfigService>().cachedConfig.dashboard;
      final raw = dash['layouts'] as List?;
      if (raw != null && raw.isNotEmpty) {
        final allowed = <DashboardLayout>[
          for (final name in raw)
            if (DashboardLayout.values
                    .where((l) => l.name == name.toString())
                    .firstOrNull
                case final l?)
              l,
        ];
        if (allowed.isNotEmpty) return allowed;
      }
    } catch (_) {}
    return DashboardLayout.values;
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
    if (type.startsWith(DashboardLayout.opa.name)) {
      return DashboardLayout.opa.name;
    }
    return null;
  }

  /// Sections visible under the active layout: layout-agnostic sections
  /// plus the pair belonging to [layout].
  List<Section> visibleSections(List<Section> sections) {
    return sections.where((section) {
      final affinity =
          sectionLayoutAffinity(section.type.toString());
      return affinity == null || affinity == layout.name;
    }).toList();
  }

  void dispose() {
    _changes.close();
  }
}

library tendrilmesh_shared.application.dashboard_theme_service;

import 'dart:async';
import 'package:web/web.dart';

import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import 'auth_service.dart';
import 'service_locator.dart';

/// Dashboard chrome theme.
///
/// Applied as `data-dashboard-theme` on `<html>` — `dashboard.css`
/// scopes its palette variables to that attribute, so switching themes
/// is a pure CSS cascade with no re-render. The phosphor-styled
/// layouts (3D stage, cockpit cards, log viewers) keep their own
/// hardcoded dark surfaces regardless of theme.
enum DashboardTheme {
  light,
  dark;

  /// Short label for the theme toggle.
  String get label => switch (this) {
        DashboardTheme.light => 'Light',
        DashboardTheme.dark => 'Dark',
      };

  /// Phosphor icon class for the theme toggle — shows the theme you
  /// would switch *to*.
  String get icon => switch (this) {
        DashboardTheme.light => 'ph ph-moon',
        DashboardTheme.dark => 'ph ph-sun',
      };
}

/// Holds the user's preferred dashboard theme.
///
/// Resolution order mirrors [DashboardLayoutService]: the account's
/// `preferences.dashboard_theme` (synced via `/api/profile` when
/// authenticated) wins over the `localStorage` cache, which is the
/// fallback for anonymous visitors. Changes broadcast on [changes].
class DashboardThemeService {
  static const String storageKey = 'tendrilmesh.dashboard.theme';
  static const String preferenceKey = 'dashboard_theme';
  static const DashboardTheme defaultTheme = DashboardTheme.light;

  DashboardTheme _theme = defaultTheme;
  final StreamController<DashboardTheme> _changes =
      StreamController<DashboardTheme>.broadcast();
  bool _started = false;

  /// Remote preferences map as last read from /api/profile.
  Map<String, dynamic> _remotePreferences = {};

  DashboardTheme get theme => _theme;
  Stream<DashboardTheme> get changes => _changes.stream;

  /// The theme a toggle click would select.
  DashboardTheme get toggleTarget => switch (_theme) {
        DashboardTheme.light => DashboardTheme.dark,
        DashboardTheme.dark => DashboardTheme.light,
      };

  /// Load the stored preference, sync from the user account when
  /// authenticated, and apply the effective theme to the document.
  /// Idempotent.
  void start() {
    if (_started) return;
    _started = true;

    try {
      final stored = window.localStorage.getItem(storageKey);
      if (stored != null) {
        final parsed = DashboardTheme.values
            .where((t) => t.name == stored)
            .firstOrNull;
        if (parsed != null) {
          _theme = parsed;
        }
      }
    } catch (e) {
      TendrilMeshLogger.warn('Could not read dashboard theme preference: $e');
    }

    _applyDocument();
    TendrilMeshLogger.info('Dashboard theme: ${_theme.name}');
    unawaited(_syncFromServer());
  }

  /// Pull `preferences.dashboard_theme` from the user profile and apply
  /// it when present. No-op for anonymous visitors or on any failure.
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
      final parsed = DashboardTheme.values
          .where((t) => t.name == remote)
          .firstOrNull;
      if (parsed != null && parsed != _theme) {
        _applyLocal(parsed);
      }
    } catch (e) {
      TendrilMeshLogger.debug('Dashboard theme server sync skipped: $e');
    }
  }

  /// Switch theme, persist locally and to the user account, apply to
  /// the document, and notify listeners.
  void setTheme(DashboardTheme theme) {
    if (theme == _theme) return;
    _applyLocal(theme);
    unawaited(_persistRemote());
  }

  void _applyLocal(DashboardTheme theme) {
    _theme = theme;

    try {
      window.localStorage.setItem(storageKey, theme.name);
    } catch (e) {
      TendrilMeshLogger.warn('Could not persist dashboard theme: $e');
    }

    _applyDocument();
    TendrilMeshLogger.info('Dashboard theme changed: ${theme.name}');
    _changes.add(theme);
  }

  void _applyDocument() {
    try {
      document.documentElement
          ?.setAttribute('data-dashboard-theme', _theme.name);
    } catch (e) {
      TendrilMeshLogger.warn('Could not apply dashboard theme: $e');
    }
  }

  /// Write the preference into the account's preferences object. The
  /// server merges it over stored preferences, so other keys survive.
  Future<void> _persistRemote() async {
    try {
      final auth = locator.get<AuthService>();
      if (!auth.isAuthenticated) return;

      final api = locator.get<ApiClient>();
      await api.put('/auth/profile', body: {
        'preferences': {
          ..._remotePreferences,
          preferenceKey: _theme.name,
        },
      });
      _remotePreferences[preferenceKey] = _theme.name;
    } catch (e) {
      TendrilMeshLogger.warn('Could not persist dashboard theme remotely: $e');
    }
  }

  void dispose() {
    _changes.close();
  }
}

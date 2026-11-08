library trellis_shared.application.widget_visibility_service;

import 'dart:async';
import 'dart:convert';

import 'package:web/web.dart';

import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import 'auth_service.dart';
import 'service_locator.dart';

/// Per-user dashboard widget visibility.
///
/// Each user can hide widget apps they don't use. Hidden ids are stored in
/// the account's `preferences.hidden_widgets` (synced via `/api/profile`,
/// same mechanism as `dashboard_layout`) with a `localStorage` fallback for
/// anonymous sessions. [changes] broadcasts so the dashboard re-renders
/// with the filtered widget set; [load_widgets] consults [isHidden] before
/// registering each app — role permissions still apply first.
class WidgetVisibilityService {
  static const String storageKey = 'trellis.dashboard.hiddenWidgets';
  static const String preferenceKey = 'hidden_widgets';

  final Set<String> _hidden = {};
  final Map<String, String> _catalog = {};
  final StreamController<Set<String>> _changes =
      StreamController<Set<String>>.broadcast();
  bool _started = false;
  Map<String, dynamic> _remotePreferences = {};

  Set<String> get hidden => Set.unmodifiable(_hidden);
  Map<String, String> get catalog => Map.unmodifiable(_catalog);
  Stream<Set<String>> get changes => _changes.stream;

  bool isHidden(String widgetId) => _hidden.contains(widgetId);

  /// Record an app id → display title so the picker can list everything
  /// the site config offers, including currently-hidden widgets.
  void registerApp(String id, String title) {
    _catalog[id] = title;
  }

  /// Load the stored preference, then sync from the user account when
  /// authenticated. Idempotent.
  void start() {
    if (_started) return;
    _started = true;

    try {
      final stored = window.localStorage.getItem(storageKey);
      if (stored != null) {
        final decoded = jsonDecode(stored);
        if (decoded is List) {
          _hidden.addAll(decoded.map((e) => e.toString()));
        }
      }
    } catch (e) {
      TrellisLogger.warn('Could not read hidden widgets preference: $e');
    }

    TrellisLogger.info('Hidden dashboard widgets: ${_hidden.length}');
    unawaited(_syncFromServer());
  }

  /// Pull `preferences.hidden_widgets` from the user profile and apply it
  /// when present. No-op for anonymous visitors or on any failure.
  Future<void> _syncFromServer() async {
    try {
      final auth = locator.get<AuthService>();
      if (!auth.isAuthenticated) return;

      final api = locator.get<ApiClient>();
      final profile = await api.getJson('/profile');
      final prefs = profile['preferences'];
      _remotePreferences =
          prefs is Map ? prefs.cast<String, dynamic>() : <String, dynamic>{};

      final remote = _remotePreferences[preferenceKey];
      if (remote is List) {
        final ids = remote.map((e) => e.toString()).toSet();
        if (!_setEquals(ids, _hidden)) {
          _hidden
            ..clear()
            ..addAll(ids);
          _persistLocal();
          _changes.add(Set.unmodifiable(_hidden));
        }
      }
    } catch (e) {
      TrellisLogger.debug('Hidden widgets server sync skipped: $e');
    }
  }

  /// Toggle a widget's visibility, persist locally and remotely, and
  /// notify listeners so the dashboard re-renders.
  void toggle(String widgetId) {
    if (!_hidden.remove(widgetId)) {
      _hidden.add(widgetId);
    }
    _persistLocal();
    unawaited(_persistRemote());
    TrellisLogger.info(
        'Widget ${_hidden.contains(widgetId) ? 'hidden' : 'shown'}: $widgetId');
    _changes.add(Set.unmodifiable(_hidden));
  }

  void _persistLocal() {
    try {
      window.localStorage.setItem(storageKey, jsonEncode(_hidden.toList()));
    } catch (e) {
      TrellisLogger.warn('Could not persist hidden widgets: $e');
    }
  }

  /// Write the preference into the account's preferences object. The
  /// server merges it over stored preferences, so other keys are preserved.
  Future<void> _persistRemote() async {
    try {
      final auth = locator.get<AuthService>();
      if (!auth.isAuthenticated) return;

      final api = locator.get<ApiClient>();
      await api.put('/auth/profile', body: {
        'preferences': {
          ..._remotePreferences,
          preferenceKey: _hidden.toList(),
        },
      });
      _remotePreferences[preferenceKey] = _hidden.toList();
    } catch (e) {
      TrellisLogger.warn('Could not persist hidden widgets remotely: $e');
    }
  }

  static bool _setEquals(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  void dispose() {
    _changes.close();
  }
}

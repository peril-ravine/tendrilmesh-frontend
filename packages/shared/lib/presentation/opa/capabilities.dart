library tendrilmesh_shared.presentation.opa.capabilities;

import 'dart:async';

/// Shared record of which OPA tabs this server can actually serve.
///
/// The stage probes each tab's backing endpoint on mount and marks
/// failures here; views (e.g. the Overview's quick actions) subscribe to
/// [changes] so they can hide destinations that would only error.
class OpaCapabilities {
  OpaCapabilities._();
  static final OpaCapabilities instance = OpaCapabilities._();

  final Set<String> _unavailable = {};
  final StreamController<Set<String>> _changes =
      StreamController<Set<String>>.broadcast();

  /// Overview is the fallback landing tab and is always available.
  bool isAvailable(String tab) =>
      tab == 'overview' || !_unavailable.contains(tab);

  Set<String> get unavailable => Set.unmodifiable(_unavailable);
  Stream<Set<String>> get changes => _changes.stream;

  void markUnavailable(String tab) {
    if (_unavailable.add(tab)) {
      _changes.add(Set.unmodifiable(_unavailable));
    }
  }

  /// Restore a tab hidden by an earlier probe/dependency failure —
  /// e.g. the village is hosted again.
  void markAvailable(String tab) {
    if (_unavailable.remove(tab)) {
      _changes.add(Set.unmodifiable(_unavailable));
    }
  }
}

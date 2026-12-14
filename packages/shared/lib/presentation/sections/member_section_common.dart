library tendrilmesh_shared.presentation.sections.member_common;

import 'dart:js_interop';

import 'package:web/web.dart';

import '../../application/services/domicile_service.dart';
import 'client_portal_common.dart';

export '../../application/services/domicile_service.dart';

/// Shared plumbing for the member-space sections (Workstream P).
///
/// Every section renders a persistent card shell once and receives
/// its data through the domicile bind channel (a map handler per
/// key, keyed off a hidden `[data-bind]` anchor so BindService only
/// fetches keys whose view is on screen). DOM writes go through
/// [writeText]/[MemberRowList] — all diff-gated, so a quiet poll
/// writes nothing (Code Guide §6.6).

/// The standard member-space card: titled section with a body pane.
HTMLElement memberCard(String title, {String? id}) {
  final card = document.createElement('section') as HTMLElement;
  card.className = 'tendrilmesh-member-card';
  if (id != null) card.id = id;
  final h = document.createElement('h2') as HTMLElement;
  h.className = 'tendrilmesh-member-card-title';
  h.textContent = title;
  card.appendChild(h);
  final body = document.createElement('div') as HTMLElement;
  body.className = 'tendrilmesh-member-card-body';
  card.appendChild(body);
  return card;
}

/// A row inside a member card: label + value, diff-gated.
HTMLElement memberRow(String label, {String? id}) {
  final row = document.createElement('div') as HTMLElement;
  row.className = 'tendrilmesh-member-row';
  if (id != null) row.id = id;
  final l = document.createElement('span') as HTMLElement;
  l.className = 'tendrilmesh-member-row-label';
  l.textContent = label;
  final v = document.createElement('span') as HTMLElement;
  v.className = 'tendrilmesh-member-row-value';
  v.textContent = '…';
  row..appendChild(l)..appendChild(v);
  return row;
}

/// TextContent write only on change — per-element last-written
/// strings, the same discipline BindService._written uses.
final _written = <Element, String>{};

void writeText(Element el, String text) {
  if (_written[el] == text) return;
  if (el.textContent != text) el.textContent = text;
  _written[el] = text;
}

/// Input write guarded against focus — never clobber typing.
void writeInput(HTMLInputElement el, String value) {
  if (el.ownerDocument?.activeElement == el) return;
  if (el.value != value) el.value = value;
}

/// Hidden anchor that keeps a bind key "on screen" for its section.
/// Map-handler keys are only fetched while a `[data-bind]` target
/// exists; sections carry one so their key stays live.
HTMLElement bindAnchor(String key) {
  final el = document.createElement('span') as HTMLElement;
  el.hidden = true.toJS;
  el.setAttribute('data-bind', key);
  return el;
}

/// A member-section data mount: anchor + map handler + initial
/// "loading" state. [onData] receives the key's payload (null when
/// the node lacks the surface — the section shows its empty state).
class MemberBind {
  MemberBind(HTMLElement host, String key, this.onData) {
    host.appendChild(bindAnchor(key));
    final svc = domicileService();
    svc.bind.registerMapHandler(key, (payload) {
      onData(payload);
    });
  }

  final void Function(Map<String, dynamic> payload) onData;

  void dispose() {
    // Map handlers are keyed per view; re-mounting a section
    // re-registers. Nothing else to release (no timers here).
  }
}

/// Append-only, diff-gated list rendering: rows are created once per
/// key, updated in place (signature-gated), appended in payload
/// order, and removed when absent. Never wipes the container.
class MemberRowList {
  MemberRowList(this.container, this.builder);

  /// Builds the row element for a data map. The row's own child
  /// value cells are updated through [update] below.
  final HTMLElement Function(Map<String, dynamic> row) builder;

  final HTMLElement container;
  final Map<String, HTMLElement> _rows = {};
  final Map<String, String> _sigs = {};

  /// Sync the list against [rows] (each a JSON map).
  /// [keyOf] gives the stable row id; [sigOf] a change signature
  /// (skip updates when unchanged); [update] repaints the row's
  /// value cells (diff-gated internally by the caller's writes).
  void sync(
    List<dynamic> rows, {
    required String Function(Map<String, dynamic> row) keyOf,
    required String Function(Map<String, dynamic> row) sigOf,
    required void Function(HTMLElement el, Map<String, dynamic> row) update,
  }) {
    final seen = <String>{};
    HTMLElement? prev;
    for (final raw in rows) {
      if (raw is! Map) continue;
      final row = raw.cast<String, dynamic>();
      final key = keyOf(row);
      if (key.isEmpty || !seen.add(key)) continue;
      final sig = sigOf(row);
      var el = _rows[key];
      if (el == null) {
        el = builder(row);
        _rows[key] = el;
        _sigs[key] = sig;
        // Insert at the right position (after previous row, or first).
        if (prev == null) {
          final first = container.firstChild;
          if (first != null) {
            container.insertBefore(el, first);
          } else {
            container.appendChild(el);
          }
        } else {
          prev.nextSibling == null
              ? container.appendChild(el)
              : container.insertBefore(el, prev.nextSibling);
        }
      } else if (_sigs[key] != sig) {
        _sigs[key] = sig;
        update(el, row);
      }
      prev = el;
    }
    // Rows that vanished from the payload leave the DOM.
    _rows.removeWhere((key, el) {
      if (seen.contains(key)) return false;
      el.remove();
      _sigs.remove(key);
      return true;
    });
  }

  int get length => _rows.length;
}

/// "just now" / "2h ago" / "Nov 16" style labels.
String relativeTime(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  final at = parseApiUtc(iso);
  final diff = DateTime.now().toUtc().difference(at);
  if (diff.isNegative) {
    final ahead = -diff;
    if (ahead.inMinutes < 60) return 'in ${ahead.inMinutes}m';
    if (ahead.inHours < 24) return 'in ${ahead.inHours}h';
    return 'in ${(ahead.inHours / 24).floor()}d';
  }
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return formatDayLabel(
      at.toLocal().toIso8601String().substring(0, 10));
}

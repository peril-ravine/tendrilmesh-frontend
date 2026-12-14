library tendrilmesh_shared.widgets.office_manifest;

import 'dart:async';

import 'package:web/web.dart' as web;

/// Declarative app manifest (Workstream M).
///
/// Office modules may carry a `manifest` block in their site-def
/// `office.modules` entry:
///
/// ```json
/// { "id": "meetings", "manifest": {
///   "requirements": { "org_tier": 200 },
///   "actions": [{
///     "id": "delete", "label": "Delete", "danger": true,
///     "handler": "studio.meeting.delete", "confirm": "Delete?",
///     "requirements": { "any_of": ["creator", "admin"] }
///   }],
///   "events": ["meeting.changed"]
/// }}
/// ```
///
/// The manifest declares *which* actions show and *where*; the `handler`
/// key resolves through [officeActionHandlers], a client-side registry
/// populated by each view. Requirements are UX hints — the server
/// (`StudioApi` role/org-tier/ownership checks) stays authoritative.
/// Modules without a manifest render exactly as before.

/// Action handler signature — receives the record the action bar was
/// rendered for (null for module-level bars).
typedef OfficeActionHandler = FutureOr<void> Function(
    Map<String, dynamic>? record);

/// Client-side action registry. Views register handlers at init or
/// lazily; keys are the manifest `handler` strings.
final officeActionHandlers = <String, OfficeActionHandler>{};

/// Requirement predicates shared by module and action level.
/// All set fields must pass (AND); [anyOf] tokens are OR'd.
class OfficeRequirements {
  const OfficeRequirements({
    this.roles,
    this.orgTier,
    this.anyOf,
    this.recordWhere,
    this.always = false,
    this.never = false,
  });

  /// User roles allowed (lowercased compare). Empty/null = any.
  final List<String>? roles;

  /// Minimum `users.org_tier` (higher = more privileged; server
  /// OrgTiers: MEMBER=100, MANAGEMENT=200, EXECUTIVE=300).
  final int? orgTier;

  /// `any_of` tokens: `creator` (record.created_by == user.id),
  /// `owner` (record.owner == user.id — projects use `owner`),
  /// `admin` (role admin|superAdmin), `member` (any signed-in user).
  final List<String>? anyOf;

  /// Field predicates on the rendered record — each entry is
  /// `field → expected`, where expected is a scalar (string equality)
  /// or `{"eq": v}` / `{"neq": v}` / `{"in": [v…]}`. Requires [record];
  /// fails when record is null.
  final Map<String, dynamic>? recordWhere;

  final bool always;
  final bool never;

  factory OfficeRequirements.fromJson(Map<String, dynamic> m) {
    return OfficeRequirements(
      roles: (m['roles'] as List?)
          ?.map((e) => '$e'.toLowerCase())
          .toList(),
      orgTier: m['org_tier'] is num ? (m['org_tier'] as num).toInt() : null,
      anyOf: (m['any_of'] as List?)?.map((e) => '$e').toList(),
      recordWhere: m['record_where'] is Map
          ? (m['record_where'] as Map).cast<String, dynamic>()
          : null,
      always: m['always'] == true,
      never: m['never'] == true,
    );
  }
}

/// One manifest action — maps to a registered handler.
class OfficeManifestAction {
  const OfficeManifestAction({
    required this.id,
    required this.label,
    required this.handler,
    this.icon,
    this.primary = false,
    this.danger = false,
    this.confirm,
    this.requirements,
    this.scope = 'record',
    this.title,
  });

  final String id;
  final String label;
  final String handler;
  final String? icon;
  final bool primary;
  final bool danger;
  final String? confirm;
  final OfficeRequirements? requirements;

  /// Where the action renders: `module` (view-level bar, e.g. "+ New")
  /// or `record` (per-item bar in detail panes / list rows). Defaults
  /// to `record` so module bars never leak record-scoped actions.
  final String scope;

  /// Optional tooltip (button `title` attribute).
  final String? title;

  factory OfficeManifestAction.fromJson(Map<String, dynamic> m) {
    return OfficeManifestAction(
      id: '${m['id'] ?? ''}',
      label: '${m['label'] ?? m['id'] ?? ''}',
      handler: '${m['handler'] ?? ''}',
      icon: m['icon']?.toString(),
      primary: m['primary'] == true,
      danger: m['danger'] == true,
      confirm: m['confirm']?.toString(),
      requirements: m['requirements'] is Map
          ? OfficeRequirements.fromJson(
              (m['requirements'] as Map).cast<String, dynamic>())
          : null,
      scope: '${m['scope'] ?? 'record'}',
      title: m['title']?.toString(),
    );
  }
}

/// Parsed `manifest` block for one office module.
class OfficeModuleManifest {
  const OfficeModuleManifest({
    this.requirements,
    this.actions = const [],
    this.events = const [],
    this.drop = const [],
  });

  final OfficeRequirements? requirements;
  final List<OfficeManifestAction> actions;
  final List<String> events;

  /// Action ids to remove when this manifest is merged over a base
  /// (site-defs use it to hide a built-in action without redeclaring
  /// the rest).
  final List<String> drop;

  factory OfficeModuleManifest.fromJson(Map<String, dynamic> m) {
    return OfficeModuleManifest(
      requirements: m['requirements'] is Map
          ? OfficeRequirements.fromJson(
              (m['requirements'] as Map).cast<String, dynamic>())
          : null,
      actions: [
        for (final a in (m['actions'] as List? ?? const []))
          if (a is Map)
            OfficeManifestAction.fromJson(a.cast<String, dynamic>()),
      ],
      events: [
        for (final e in (m['events'] as List? ?? const [])) '$e',
      ],
      drop: [
        for (final d in (m['drop'] as List? ?? const [])) '$d',
      ],
    );
  }
}

/// Merge a site-def manifest over a built-in default: action ids in
/// [over] replace same-id base actions in place, new ids append;
/// [over.drop] removes ids; requirements/events fall back to base
/// when the override doesn't declare them.
OfficeModuleManifest mergeOfficeModuleManifests(
    OfficeModuleManifest? base, OfficeModuleManifest? over) {
  if (base == null) return over ?? const OfficeModuleManifest();
  if (over == null) return base;
  final byId = {for (final a in base.actions) a.id: a};
  final order = [for (final a in base.actions) a.id];
  for (final d in over.drop) {
    byId.remove(d);
    order.remove(d);
  }
  for (final a in over.actions) {
    if (!byId.containsKey(a.id)) order.add(a.id);
    byId[a.id] = a;
  }
  return OfficeModuleManifest(
    requirements: over.requirements ?? base.requirements,
    actions: [for (final id in order) byId[id]!],
    events: over.events.isNotEmpty ? over.events : base.events,
  );
}

/// Evaluate requirements against the signed-in user. [record] is the
/// item the action bar renders for (null at module level). [orgTier]
/// comes from `user['org_tier']` (int; missing → MEMBER=100).
bool officeRequirementsAllow(
  OfficeRequirements? req, {
  required Map<String, dynamic> user,
  Map<String, dynamic>? record,
}) {
  if (req == null) return true;
  if (req.never) return false;
  if (req.always) return true;

  final roles = req.roles;
  if (roles != null && roles.isNotEmpty) {
    if (!roles.contains('${user['role'] ?? ''}'.toLowerCase())) {
      return false;
    }
  }

  final role = '${user['role'] ?? ''}'.toLowerCase();
  final isAdmin = role == 'admin' || role == 'superadmin';

  final minTier = req.orgTier;
  if (minTier != null && !isAdmin) {
    // Mirrors server OrgTiers::orgTierAtLeast — system admins bypass
    // as node operators; members need org_tier >= min (default 100).
    final tier = user['org_tier'] is num
        ? (user['org_tier'] as num).toInt()
        : 100; // OrgTiers::MEMBER
    if (tier < minTier) return false;
  }

  final anyOf = req.anyOf;
  if (anyOf != null && anyOf.isNotEmpty) {
    final ok = anyOf.any((t) => switch (t) {
          'creator' =>
            record != null &&
                '${record['created_by']}' == '${user['id']}',
          'owner' =>
            record != null &&
                '${record['owner']}' == '${user['id']}',
          'admin' => isAdmin,
          'member' => true,
          _ => false,
        });
    if (!ok) return false;
  }

  final where = req.recordWhere;
  if (where != null && where.isNotEmpty) {
    if (record == null) return false;
    for (final e in where.entries) {
      if (!_recordFieldMatches(record[e.key], e.value)) return false;
    }
  }

  return true;
}

/// `record_where` predicate: scalar → string equality; map ops
/// `eq`/`neq`/`in` compare loosely (stringified).
bool _recordFieldMatches(dynamic actual, dynamic expected) {
  if (expected is Map) {
    final m = expected.cast<String, dynamic>();
    if (m.containsKey('neq')) {
      return '$actual' != '${m['neq']}';
    }
    if (m.containsKey('in')) {
      final list = m['in'];
      return list is List && list.any((v) => '$actual' == '$v');
    }
    if (m.containsKey('eq')) return '$actual' == '${m['eq']}';
    return false;
  }
  return '$actual' == '$expected';
}

/// Render a manifest action bar — one button per visible action, in
/// declared order. Actions whose handler isn't registered, or whose
/// requirements fail, are skipped. Returns null when nothing renders
/// (callers append conditionally).
web.HTMLElement? officeActionBar(
  OfficeModuleManifest? manifest, {
  required Map<String, dynamic> user,
  Map<String, dynamic>? record,
  String scope = 'record',
}) {
  if (manifest == null) return null;
  if (!officeRequirementsAllow(manifest.requirements,
      user: user, record: record)) {
    return null;
  }
  final bar = web.document.createElement('div') as web.HTMLDivElement
    ..className = 'office-action-bar'
    ..style.display = 'flex'
    ..style.gap = '0.4rem'
    ..style.flexWrap = 'wrap';
  var rendered = 0;
  for (final a in manifest.actions) {
    if (a.scope != scope) continue;
    if (!officeRequirementsAllow(a.requirements,
        user: user, record: record)) {
      continue;
    }
    final handler = officeActionHandlers[a.handler];
    if (handler == null || a.id.isEmpty) continue;
    final btn = web.document.createElement('button') as web.HTMLButtonElement
      ..className =
          'tendrilmesh-btn tendrilmesh-btn-sm${a.primary ? ' tendrilmesh-btn-primary' : ''}'
      ..textContent = a.icon == null ? a.label : '${a.icon} ${a.label}'
      ..style.fontSize = '0.78rem';
    if (a.danger) btn.style.color = 'crimson';
    if (a.title != null) btn.title = a.title!;
    btn.onClick.listen((_) async {
      final confirmText = a.confirm;
      if (confirmText != null && !web.window.confirm(confirmText)) return;
      await handler(record);
    });
    bar.appendChild(btn);
    rendered++;
  }
  return rendered == 0 ? null : bar;
}

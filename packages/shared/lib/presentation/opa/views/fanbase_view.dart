library tendrilmesh_shared.presentation.opa.views;

import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/ui_kit.dart';

/// Fanbase tab — fans table + fan groups, backed by
/// /api/admin/{fans,fan-groups}.
class OpaFanbaseView extends OpaView {
  String _tab = 'fans';
  List<Map<String, dynamic>> _fans = [];
  List<Map<String, dynamic>> _groups = [];
  String? _error;

  /// Group member-management panel state (null = list view).
  int? _groupId;
  Map<String, dynamic>? _groupDetail;
  bool _groupLoading = false;

  @override
  Future<void> load() async {
    try {
      final fans = await api.getJson('/admin/fans?per_page=100');
      final rawFans = fans['data'] ?? fans['items'] ?? fans['fans'];
      _fans = rawFans is List
          ? rawFans.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
          : [];

      final groups = await api.getJson('/admin/fan-groups?per_page=100');
      final rawGroups = groups['data'] ?? groups['items'] ?? groups['groups'];
      _groups = rawGroups is List
          ? rawGroups.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
          : [];
      _error = null;
    } catch (e) {
      _error = 'Failed to load fanbase: $e';
      TendrilMeshLogger.warn(_error!);
    }
  }

  @override
  String render() {
    if (_groupDetail != null || _groupLoading) return _renderGroup();
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('🧑‍🤝‍🧑 Fanbase',
        subtitle: 'Fans and fan groups',
        actions: OpaWidgets.button(
            _tab == 'fans' ? 'New Group' : 'New Group',
            action: _tab == 'fans' ? 'noop' : 'new-group')));

    buf.write('''<div class="opa-subtabs">
      <button type="button" class="opa-subtab ${_tab == 'fans' ? 'active' : ''}" data-action="subtab" data-tab="fans">Fans (${_fans.length})</button>
      <button type="button" class="opa-subtab ${_tab == 'groups' ? 'active' : ''}" data-action="subtab" data-tab="groups">Groups (${_groups.length})</button>
    </div>''');

    if (_error != null) {
      buf.write(OpaWidgets.card('<p class="opa-error">${OpaDom.esc(_error!)}</p>'));
      return buf.toString();
    }

    if (_tab == 'fans') {
      if (_fans.isEmpty) {
        buf.write(OpaWidgets.emptyState('No fans registered yet.'));
      } else {
        buf.write('<div class="opa-table-wrap"><table class="opa-table"><thead><tr>'
            '<th>Name</th><th>Email</th><th>Location</th><th>Subscribed</th><th></th>'
            '</tr></thead><tbody>');
        for (final f in _fans) {
          final id = f['id'];
          buf.write('<tr>'
              '<td>${OpaDom.esc('${f['name'] ?? ''}')}</td>'
              '<td>${OpaDom.esc('${f['email'] ?? ''}')}</td>'
              '<td>${OpaDom.esc('${f['city'] ?? ''}${f['country'] != null && '${f['country']}'.isNotEmpty ? ', ${f['country']}' : ''}')}</td>'
              '<td>${f['subscribed'] == true || f['email_subscribed'] == true ? '✓' : '—'}</td>'
              '<td><button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-fan" data-id="${OpaDom.esc('$id')}">Delete</button></td>'
              '</tr>');
        }
        buf.write('</tbody></table></div>');
      }
    } else {
      buf.write('''<div class="opa-toolbar">
        ${OpaWidgets.button('New Group', action: 'new-group')}
      </div>''');
      if (_groups.isEmpty) {
        buf.write(OpaWidgets.emptyState('No fan groups yet.'));
      } else {
        buf.write('<div class="opa-tile-grid">');
        for (final g in _groups) {
          final id = g['id'];
          buf.write('''<div class="opa-tile">
            <div class="opa-tile-body">
              <div class="opa-tile-title">${OpaDom.esc('${g['name'] ?? 'Group'}')}</div>
              <div class="opa-tile-meta">${OpaDom.esc('${g['status'] ?? 'active'} · ${g['member_count'] ?? g['members_count'] ?? 0} members')}</div>
              <div class="opa-tile-actions">
                <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="manage-group" data-id="${OpaDom.esc('$id')}">Members</button>
                <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="edit-group" data-id="${OpaDom.esc('$id')}">Edit</button>
                <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-group" data-id="${OpaDom.esc('$id')}">Delete</button>
              </div>
            </div>
          </div>''');
        }
        buf.write('</div>');
      }
    }
    return buf.toString();
  }

  // ------------------------------------------------------------------
  // Group member management
  // ------------------------------------------------------------------

  String _renderGroup() {
    final buf = StringBuffer();
    final group = (_groupDetail?['group'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final name = '${group['name'] ?? 'Group'}';
    buf.write(OpaWidgets.pageHeader('👥 $name',
        subtitle: 'Group members',
        actions: '<button type="button" class="opa-btn opa-btn-ghost" data-action="group-back">← All fanbase</button>'));

    if (_groupLoading) {
      buf.write(OpaWidgets.card('<p class="opa-muted">Loading…</p>'));
      return buf.toString();
    }

    final members = (_groupDetail?['members'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();

    // Fan picker — datalist of name → fan id so admins never type ids.
    final fanOptions = _fans.map((f) {
      final fid = f['id'];
      final label = '${f['name'] ?? 'fan'}${'${f['email'] ?? ''}'.isEmpty ? '' : ' — ${f['email']}'}';
      return '<option value="$fid">${OpaDom.esc(label)}</option>';
    }).join();

    buf.write(OpaWidgets.card('''
      <div class="opa-card-head">
        <h3 class="opa-card-title">Members (${members.length})</h3>
      </div>
      <div class="opa-item-add">
        <input id="opa-fan-member" class="opa-input opa-input-sm" list="opa-dl-fans" placeholder="pick a fan to add" type="text">
        <datalist id="opa-dl-fans">$fanOptions</datalist>
        <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="add-member">+ Add member</button>
      </div>
      ${members.isEmpty ? '<p class="opa-muted">No members yet.</p>' : ''}
      <div class="opa-record-list">
        ${members.map(_memberRow).join()}
      </div>'''));
    return buf.toString();
  }

  String _memberRow(Map<String, dynamic> m) {
    final fanId = m['id'] is num ? (m['id'] as num).toInt() : 0;
    final meta = <String>[
      if ('${m['city'] ?? ''}'.isNotEmpty) '${m['city']}',
      if ('${m['joined_at'] ?? ''}'.isNotEmpty) 'joined ${m['joined_at']}',
    ].join(' · ');
    return '''<div class="opa-record opa-record--compact">
      <div class="opa-record-body">
        <div class="opa-record-title">${OpaDom.esc('${m['name'] ?? 'Fan'}')}</div>
        <div class="opa-record-meta">${OpaDom.esc(meta)}</div>
      </div>
      <div class="opa-record-actions">
        <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="remove-member" data-fan="$fanId">✕</button>
      </div>
    </div>''';
  }

  Future<void> _openGroup(int id) async {
    final group = _groups.where((g) => g['id'] == id).firstOrNull;
    final slug = '${group?['slug'] ?? ''}';
    if (slug.isEmpty) return;
    _groupId = id;
    _groupDetail = null;
    _groupLoading = true;
    rerender();
    try {
      _groupDetail = await api.getJson('/fan-groups/$slug');
      _groupLoading = false;
      await load();
      rerender();
    } catch (e) {
      _groupLoading = false;
      _groupDetail = null;
      _groupId = null;
      TendrilMeshLogger.warn('Group detail failed: $e');
      web.window.alert('Failed to load group: $e');
      rerender();
    }
  }

  Future<void> _refreshGroup() async {
    final gid = _groupId;
    if (gid == null) return;
    final group = _groups.where((g) => g['id'] == gid).firstOrNull;
    final slug = '${group?['slug'] ?? ''}';
    if (slug.isEmpty) return;
    try {
      _groupDetail = await api.getJson('/fan-groups/$slug');
      await load();
      rerender();
    } catch (e) {
      web.window.alert('Refresh failed: $e');
    }
  }

  Future<void> _addMember() async {
    final gid = _groupId;
    final input = root.querySelector('#opa-fan-member') as web.HTMLInputElement?;
    final fanId = int.tryParse(input?.value.trim() ?? '');
    if (gid == null || fanId == null) {
      web.window.alert('Pick a fan first');
      return;
    }
    try {
      await api.post('/admin/fan-groups/$gid/members', body: {'fan_id': fanId});
      input?.value = '';
      await _refreshGroup();
    } catch (e) {
      web.window.alert('Add failed: $e');
    }
  }

  Future<void> _removeMember(int fanId) async {
    final gid = _groupId;
    if (gid == null) return;
    try {
      await api.delete('/admin/fan-groups/$gid/members/$fanId');
      await _refreshGroup();
    } catch (e) {
      web.window.alert('Remove failed: $e');
    }
  }

  void _openGroupEditor([Map<String, dynamic>? item]) {
    final isNew = item == null;
    OpaModal.show(
      title: isNew ? 'New Fan Group' : 'Edit Group',
      contentHtml: '''<form class="opa-form" data-opa-group-form>
        ${OpaFields.text('name', 'Name', value: '${item?['name'] ?? ''}', required: true)}
        ${OpaFields.textarea('description', 'Description', value: '${item?['description'] ?? ''}')}
        <div class="opa-form-actions">
          <button type="submit" class="opa-btn opa-btn-primary">Save</button>
          <button type="button" class="opa-btn opa-btn-ghost" data-action="close-modal">Cancel</button>
        </div>
      </form>''',
      onReady: (h) {
        OpaModal.wire(h);
        final form = h.querySelector('form[data-opa-group-form]');
        form?.addEventListener('submit', ((web.Event e) {
          e.preventDefault();
          final fields = OpaDom.readForm(form);
          _saveGroup(fields, item?['id']);
        }).toJS);
      },
    );
  }

  Future<void> _saveGroup(Map<String, String> fields, dynamic id) async {
    try {
      if (id == null) {
        await api.post('/admin/fan-groups', body: fields);
      } else {
        await api.put('/admin/fan-groups/$id', body: fields);
      }
      OpaModal.close();
      await load();
      rerender();
    } catch (e) {
      web.window.alert('Save failed: $e');
    }
  }

  @override
  void mount() {
    root.addEventListener('click', ((web.Event e) {
      final t = e.target as web.Element?;
      final el = t?.closest(
          '[data-action="subtab"], [data-action="new-group"], [data-action="delete-fan"], [data-action="delete-group"], [data-action="manage-group"], [data-action="edit-group"], [data-action="group-back"], [data-action="add-member"], [data-action="remove-member"]');
      if (el == null) return;
      e.preventDefault();
      final action = el.getAttribute('data-action');
      if (action == 'subtab') {
        _tab = el.getAttribute('data-tab') ?? 'fans';
        rerender();
      } else if (action == 'new-group') {
        _openGroupEditor();
      } else if (action == 'edit-group') {
        final gid = int.tryParse(el.getAttribute('data-id') ?? '');
        final g = _groups.where((x) => x['id'] == gid).firstOrNull;
        if (g != null) _openGroupEditor(g);
      } else if (action == 'manage-group') {
        final gid = int.tryParse(el.getAttribute('data-id') ?? '');
        if (gid != null) _openGroup(gid);
      } else if (action == 'group-back') {
        _groupId = null;
        _groupDetail = null;
        rerender();
      } else if (action == 'add-member') {
        _addMember();
      } else if (action == 'remove-member') {
        final fanId = int.tryParse(el.getAttribute('data-fan') ?? '');
        if (fanId != null) _removeMember(fanId);
      } else if (action == 'delete-fan') {
        _delete('/admin/fans/${el.getAttribute('data-id')}');
      } else if (action == 'delete-group') {
        _delete('/admin/fan-groups/${el.getAttribute('data-id')}');
      }
    }).toJS);
  }

  Future<void> _delete(String path) async {
    if (!web.window.confirm('Delete? This cannot be undone.')) return;
    try {
      await api.delete(path);
      await load();
      rerender();
    } catch (e) {
      web.window.alert('Delete failed: $e');
    }
  }
}

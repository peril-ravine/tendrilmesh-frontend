library trellis_shared.presentation.opa.views;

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
      TrellisLogger.warn(_error!);
    }
  }

  @override
  String render() {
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
          '[data-action="subtab"], [data-action="new-group"], [data-action="delete-fan"], [data-action="delete-group"]');
      if (el == null) return;
      e.preventDefault();
      final action = el.getAttribute('data-action');
      if (action == 'subtab') {
        _tab = el.getAttribute('data-tab') ?? 'fans';
        rerender();
      } else if (action == 'new-group') {
        _openGroupEditor();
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

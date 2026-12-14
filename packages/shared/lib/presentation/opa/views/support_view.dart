library tendrilmesh_shared.presentation.opa.views;

import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/ui_kit.dart';

/// Support tab — submit technical issues and track their status.
/// Backed by /api/support/tickets (node) which also forwards to
/// tendrilmesh-control for admin triage.
class OpaSupportView extends OpaView {
  List<Map<String, dynamic>> _tickets = [];
  Map<String, dynamic>? _summary;
  bool _isAdmin = false;
  String? _error;
  bool _sending = false;

  static const _categories = {
    'general': 'General',
    'bug': 'Bug report',
    'feature': 'Feature request',
    'performance': 'Performance',
    'security': 'Security',
    'other': 'Other',
  };
  static const _priorities = {
    'low': 'Low',
    'normal': 'Normal',
    'high': 'High',
    'urgent': 'Urgent',
  };
  static const _statuses = ['open', 'in_progress', 'resolved', 'closed'];

  @override
  Future<void> load() async {
    try {
      final data = await api.getJson('/support/tickets?per_page=50');
      final raw = data['data'];
      _tickets = raw is List
          ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
          : [];
      _summary = data['summary'] is Map
          ? (data['summary'] as Map).cast<String, dynamic>()
          : null;
      _isAdmin = _summary != null;
      _error = null;
    } catch (e) {
      _error = 'Failed to load tickets: $e';
      TendrilMeshLogger.warn(_error!);
    }
  }

  String _statusBadge(String status) {
    final cls = switch (status) {
      'resolved' || 'closed' => 'opa-badge opa-badge-ok',
      'in_progress' => 'opa-badge opa-badge-warn',
      _ => 'opa-badge',
    };
    return '<span class="$cls">${OpaDom.esc(status.replaceAll('_', ' '))}</span>';
  }

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('🎫 Support',
        subtitle: 'Report technical issues — tickets are triaged by admins'));

    buf.write('''<div class="opa-card"><h3>New ticket</h3>
      <form id="opa-support-form" class="opa-form">
        ${OpaFields.text('subject', 'Subject', required: true, placeholder: 'Short summary')}
        <div class="opa-form-row">
          ${OpaFields.select('category', 'Category', _categories, value: 'general')}
          ${OpaFields.select('priority', 'Priority', _priorities, value: 'normal')}
        </div>
        ${OpaFields.textarea('body', 'Details', rows: 6)}
        <button type="submit" class="opa-btn opa-btn-primary" ${_sending ? 'disabled' : ''}>${_sending ? 'Sending…' : 'Submit ticket'}</button>
      </form></div>''');

    if (_error != null) {
      buf.write(OpaWidgets.card('<p class="opa-error">${OpaDom.esc(_error!)}</p>'));
      return buf.toString();
    }

    if (_isAdmin && _summary != null) {
      buf.write('<div class="opa-stat-grid">');
      for (final st in _statuses) {
        buf.write(OpaWidgets.statCard(
            st.replaceAll('_', ' '), '${_summary?[st] ?? 0}'));
      }
      buf.write('</div>');
    }

    if (_tickets.isEmpty) {
      buf.write(OpaWidgets.emptyState('No tickets yet.'));
      return buf.toString();
    }

    buf.write('<div class="opa-comment-list">');
    for (final t in _tickets) {
      final id = t['id'];
      final status = '${t['status'] ?? 'open'}';
      final priority = '${t['priority'] ?? 'normal'}';
      buf.write('''<div class="opa-comment">
        <div class="opa-comment-head">
          <strong>#${OpaDom.esc('$id')} ${OpaDom.esc('${t['subject'] ?? ''}')}</strong>
          ${_statusBadge(status)}
          <span class="opa-badge">${OpaDom.esc(priority)}</span>
          <span class="opa-comment-date">${OpaDom.esc('${t['created_at'] ?? ''}')}</span>
        </div>
        <p class="opa-comment-body">${OpaDom.esc('${t['body'] ?? ''}')}</p>
        <div class="opa-comment-meta">${OpaDom.esc('${t['submitter_name'] ?? t['submitter_email'] ?? ''}')} · ${OpaDom.esc('${t['node_domain'] ?? ''}')}</div>
        ${_isAdmin ? '''<div class="opa-comment-actions">
          ${status != 'in_progress' ? '<button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="ticket-status" data-id="${OpaDom.esc('$id')}" data-status="in_progress">In progress</button>' : ''}
          ${status != 'resolved' ? '<button type="button" class="opa-btn opa-btn-success opa-btn-sm" data-action="ticket-status" data-id="${OpaDom.esc('$id')}" data-status="resolved">Resolve</button>' : ''}
          ${status != 'closed' ? '<button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="ticket-status" data-id="${OpaDom.esc('$id')}" data-status="closed">Close</button>' : ''}
          ${status != 'open' ? '<button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="ticket-status" data-id="${OpaDom.esc('$id')}" data-status="open">Reopen</button>' : ''}
        </div>''' : ''}
      </div>''');
    }
    buf.write('</div>');
    return buf.toString();
  }

  @override
  void mount() {
    final form = root.querySelector('#opa-support-form');
    form?.addEventListener('submit', ((web.Event e) {
      e.preventDefault();
      _submit();
    }).toJS);

    root.addEventListener('click', ((web.Event e) {
      final t = e.target as web.Element?;
      final el = t?.closest('[data-action="ticket-status"]');
      if (el == null) return;
      e.preventDefault();
      _setStatus(el.getAttribute('data-id') ?? '',
          el.getAttribute('data-status') ?? '');
    }).toJS);
  }

  Future<void> _submit() async {
    final form = root.querySelector('#opa-support-form') as web.HTMLFormElement?;
    if (form == null || _sending) return;
    final fields = OpaDom.readForm(form);
    if ((fields['subject'] ?? '').trim().isEmpty ||
        (fields['body'] ?? '').trim().isEmpty) {
      web.window.alert('Subject and details are required.');
      return;
    }
    _sending = true;
    rerender();
    try {
      await api.postJson('/support/tickets', body: {
        'subject': fields['subject'],
        'body': fields['body'],
        'category': fields['category'] ?? 'general',
        'priority': fields['priority'] ?? 'normal',
      });
      await load();
    } catch (e) {
      web.window.alert('Submit failed: $e');
    } finally {
      _sending = false;
      rerender();
    }
  }

  Future<void> _setStatus(String id, String status) async {
    if (id.isEmpty) return;
    try {
      await api.put('/support/tickets/$id', body: {'status': status});
      await load();
      rerender();
    } catch (e) {
      web.window.alert('Update failed: $e');
    }
  }
}

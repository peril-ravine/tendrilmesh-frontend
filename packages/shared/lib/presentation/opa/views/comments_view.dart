library tendrilmesh_shared.presentation.opa.views;

import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/ui_kit.dart';

/// Comments tab — moderation queue backed by /api/admin/comments.
class OpaCommentsView extends OpaView {
  String _status = 'pending';
  List<Map<String, dynamic>> _comments = [];
  Map<String, int> _counts = {};
  String? _error;

  static const _statuses = ['pending', 'approved', 'rejected', 'spam'];

  @override
  Future<void> load() async {
    try {
      final data = await api.getJson('/admin/comments?status=$_status&per_page=100');
      final raw = data['data'] ?? data['items'] ?? data['comments'];
      _comments = raw is List
          ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
          : [];
      final counts = data['counts'];
      _counts = counts is Map
          ? counts.map((k, v) => MapEntry('$k', v is num ? v.toInt() : 0))
          : {};
      _error = null;
    } catch (e) {
      _error = 'Failed to load comments: $e';
      TendrilMeshLogger.warn(_error!);
    }
  }

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('💬 Comments',
        subtitle: 'Moderation queue'));

    buf.write('<div class="opa-subtabs">');
    for (final st in _statuses) {
      buf.write('<button type="button" class="opa-subtab ${_status == st ? 'active' : ''}" data-action="subtab" data-tab="$st">${st[0].toUpperCase()}${st.substring(1)} (${_counts[st] ?? ''})</button>');
    }
    buf.write('</div>');

    if (_error != null) {
      buf.write(OpaWidgets.card('<p class="opa-error">${OpaDom.esc(_error!)}</p>'));
      return buf.toString();
    }
    if (_comments.isEmpty) {
      buf.write(OpaWidgets.emptyState('No $_status comments.'));
      return buf.toString();
    }

    buf.write('<div class="opa-comment-list">');
    for (final c in _comments) {
      final id = c['id'];
      final author = '${c['author_name'] ?? c['name'] ?? c['user_name'] ?? 'Anonymous'}';
      final body = '${c['body'] ?? c['content'] ?? ''}';
      final target = '${c['collection'] ?? ''}${c['slug'] != null ? '/${c['slug']}' : ''}';
      buf.write('''<div class="opa-comment">
        <div class="opa-comment-head">
          <strong>${OpaDom.esc(author)}</strong>
          <span class="opa-comment-target">${OpaDom.esc(target)}</span>
          <span class="opa-comment-date">${OpaDom.esc('${c['created_at'] ?? ''}')}</span>
        </div>
        <p class="opa-comment-body">${OpaDom.esc(body)}</p>
        <div class="opa-comment-actions">
          ${_status != 'approved' ? '<button type="button" class="opa-btn opa-btn-success opa-btn-sm" data-action="comment-status" data-id="${OpaDom.esc('$id')}" data-status="approved">Approve</button>' : ''}
          ${_status != 'spam' ? '<button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="comment-status" data-id="${OpaDom.esc('$id')}" data-status="spam">Spam</button>' : ''}
          ${_status != 'rejected' ? '<button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="comment-status" data-id="${OpaDom.esc('$id')}" data-status="rejected">Reject</button>' : ''}
          <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-comment" data-id="${OpaDom.esc('$id')}">Delete</button>
        </div>
      </div>''');
    }
    buf.write('</div>');
    return buf.toString();
  }

  @override
  void mount() {
    root.addEventListener('click', ((web.Event e) {
      final t = e.target as web.Element?;
      final el = t?.closest('[data-action="subtab"], [data-action="comment-status"], [data-action="delete-comment"]');
      if (el == null) return;
      e.preventDefault();
      final action = el.getAttribute('data-action');
      if (action == 'subtab') {
        _status = el.getAttribute('data-tab') ?? 'pending';
        rerender();
      } else if (action == 'comment-status') {
        _setStatus(el.getAttribute('data-id') ?? '',
            el.getAttribute('data-status') ?? '');
      } else if (action == 'delete-comment') {
        _delete(el.getAttribute('data-id') ?? '');
      }
    }).toJS);
  }

  Future<void> _setStatus(String id, String status) async {
    if (id.isEmpty) return;
    try {
      await api.put('/admin/comments/$id/status', body: {'status': status});
      await load();
      rerender();
    } catch (e) {
      web.window.alert('Update failed: $e');
    }
  }

  Future<void> _delete(String id) async {
    if (id.isEmpty || !web.window.confirm('Delete comment?')) return;
    try {
      await api.delete('/admin/comments/$id');
      await load();
      rerender();
    } catch (e) {
      web.window.alert('Delete failed: $e');
    }
  }
}

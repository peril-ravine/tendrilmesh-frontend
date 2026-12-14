import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:tendrilmesh_shared/tendrilmesh_shared.dart';
import 'package:web/web.dart';

import '../../presentation/sections/client_portal_common.dart';
import 'community_format.dart';

/// Bulletin board widget — the node-wide classified board. Renders a
/// category filter, post cards with claim/lifecycle actions, a create
/// form, and a "my posts" view. Mounts only when the site's bulletin
/// dependency holds (`/social/bulletin/info` probe).
///
/// Workstream X.2: the post list flows through [BindService] — rows
/// render via the `bulletin_post_row` mini-template and diff-write on
/// content change; actions delegate through `data-action`. Chrome
/// (chips, note, form) stays imperative with a signature guard.
HTMLDivElement initializeBulletinWidget(Map<String, dynamic> config) {
  final String w = widgetDim(config['width'], '640px');
  final String h = widgetDim(config['height'], '640px');

  final card = document.createElement('div') as HTMLDivElement
    ..className = 'template-widget bulletin-widget'
    ..style.width = w
    ..style.height = h
    ..style.overflowY = 'auto';

  final state = _BulletinWidgetState(card, config);
  unawaited(state.boot());

  // Websocket-first: social.updated broadcasts (post.*) trigger an
  // immediate bind refresh; the 60s poll remains the fallback.
  autoRefreshWidget(card, 'bulletin', const Duration(seconds: 60),
      state.tick,
      livePrefixes: {'post.'});

  return card;
}

class _BulletinWidgetState {
  _BulletinWidgetState(this.card, this.config) {
    card.appendChild(_chrome);
    _list.setAttribute('data-bind', 'bulletin_posts');
    card.appendChild(_list);
  }

  final HTMLDivElement card;
  final Map<String, dynamic> config;

  /// Persistent chrome (header/controls/note/form) + bind target.
  final HTMLDivElement _chrome = document.createElement('div') as HTMLDivElement;
  final HTMLDivElement _list = document.createElement('div') as HTMLDivElement
    ..className = 'bulletin-list';

  BulletinService? _service;
  late final BindService _bind;

  List<String> _categories = const [];
  String _category = '';
  bool _mine = false;
  bool _posting = false;
  bool _loading = true;
  String? _note;
  String? _chromeSig;
  int _lastCount = -1;

  /// Last fetched posts — mirrored for action handlers that need the
  /// full row (edit prompt prefill) since bind rows are innerHTML.
  List<Map<String, dynamic>> _posts = const [];

  static const _categoryLabels = {
    'announcements': 'Announcements',
    'needed': 'Needed',
    'services': 'Services',
    'free_items': 'Free items',
    'sales': 'For sale',
    'lost_found': 'Lost & found',
    'events': 'Events',
    'housing': 'Housing',
    'jobs': 'Jobs',
    'referrals': 'Referrals',
    'alerts': 'Alerts',
    'governance': 'Governance',
    'other': 'Other',
  };

  static const _claimable = {
    'needed', 'services', 'free_items', 'sales', 'lost_found',
    'housing', 'jobs', 'referrals',
  };

  Future<void> boot() async {
    final client = nodeApiClient();
    if (client == null) {
      _loading = false;
      _note = 'API unavailable.';
      render();
      return;
    }
    _service = BulletinService(client);
    _bind = BindService(fetcher: _fetch);
    _bind.registerRows('bulletin_posts',
        template: 'bulletin_post_row', mapRow: _postBindRow);
    _wireActions();
    _bind.glean(card);
    onWidgetRemoved(card, _bind.dispose);
    await _bind.refresh(force: true);
    render();
  }

  /// Bind fetcher — one board request per refresh; posts/categories
  /// are mirrored into widget state for chrome + action handlers.
  Future<Map<String, dynamic>> _fetch(Set<String> keys) async {
    final svc = _service;
    if (svc == null) return const {};
    final res = await svc.board(
        category: _category.isEmpty ? null : _category,
        mine: _mine);
    _loading = false;
    if (res != null) {
      _posts = (res['posts'] as List? ?? const [])
          .whereType<Map>()
          .map((p) => p.cast<String, dynamic>())
          .toList();
      _categories = (res['categories'] as List? ?? const [])
          .map((c) => c.toString())
          .toList();
      _lastCount = _posts.length;
    }
    return {'bulletin_posts': _posts};
  }

  /// Poll tick — bind refresh + chrome repaint (loading/empty/note).
  Future<void> tick() async {
    await _bind.refresh();
    render();
  }

  void _wireActions() {
    _bind.onAction('bulletin-claim', (el, _) {
      final id = _rowId(el);
      if (id == null) return;
      unawaited(() async {
        final res = await _service?.claim(id);
        _note = res == null
            ? 'Claim failed — ${_service?.lastError ?? 'try again'}'
            : null;
        await _bind.refresh(force: true);
        render();
      }());
    });
    _bind.onAction('bulletin-edit', (el, _) {
      final id = _rowId(el);
      final post = _posts.firstWhere(
          (p) => '${p['id']}' == '${el.getAttribute('data-id')}',
          orElse: () => const <String, dynamic>{});
      if (id == null || post.isEmpty) return;
      final next = window.prompt('Edit post:', '${post['body'] ?? ''}');
      if (next == null || next.trim().isEmpty) return;
      unawaited(() async {
        await _service?.update(id, {'body': next.trim()});
        await _bind.refresh(force: true);
      }());
    });
    _bind.onAction('bulletin-resolve', (el, _) {
      final id = _rowId(el);
      if (id == null) return;
      unawaited(() async {
        await _service?.setStatus(id, 'resolved');
        await _bind.refresh(force: true);
      }());
    });
    _bind.onAction('bulletin-pause', (el, _) {
      final id = _rowId(el);
      if (id == null) return;
      unawaited(() async {
        await _service?.setStatus(id, 'paused');
        await _bind.refresh(force: true);
      }());
    });
    _bind.onAction('bulletin-remove', (el, _) {
      final id = _rowId(el);
      if (id == null) return;
      if (!window.confirm('Remove this post?')) return;
      unawaited(() async {
        await _service?.setStatus(id, 'removed', reason: 'moderator action');
        await _bind.refresh(force: true);
      }());
    });
    _bind.onAction('bulletin-report', (el, _) {
      final id = _rowId(el);
      if (id == null) return;
      final reason =
          window.prompt('Why are you reporting this? (optional)');
      if (reason == null) return;
      unawaited(() async {
        await _service?.report(id,
            reason: reason.trim().isEmpty ? null : reason.trim());
        _note = 'Reported — thanks.';
        render();
      }());
    });
  }

  /// Local numeric id only — `remote:` federated rows never get action
  /// buttons (mapRow suppresses them), this is belt-and-braces.
  int? _rowId(Element el) {
    final raw = el.getAttribute('data-id') ?? '';
    return int.tryParse(raw);
  }

  /// Chrome signature — header, chips, note, form visibility, empty
  /// state. Post rows are owned by BindService, not this render.
  void render() {
    final sig = jsonEncode({
      'c': _categories,
      'cat': _category,
      'mine': _mine,
      'post': _posting,
      'load': _loading,
      'note': _note,
      'empty': _lastCount == 0,
    });
    if (sig == _chromeSig) return;
    _chromeSig = sig;
    _renderChrome();
  }

  void _renderChrome() {
    _chrome.textContent = '';
    final head = document.createElement('div') as HTMLDivElement
      ..className = 'bulletin-head';
    head.append(document.createElement('strong') as HTMLElement
      ..textContent = 'Bulletin Board');
    final controls = document.createElement('div') as HTMLDivElement
      ..className = 'bulletin-controls';

    final chips = document.createElement('div') as HTMLDivElement
      ..className = 'bulletin-chips';
    void chip(String label, String value) {
      final b = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className =
            'social-btn social-btn-small bulletin-chip${_category == value && !_mine ? ' bulletin-chip-active' : ''}'
        ..textContent = label;
      b.addEventListener('click', (MouseEvent _) {
        _category = value;
        _mine = false;
        unawaited(tick());
      }.toJS);
      chips.appendChild(b);
    }

    chip('All', '');
    for (final c in _categories) {
      chip(_categoryLabels[c] ?? c, c);
    }
    final mineBtn = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className =
          'social-btn social-btn-small bulletin-chip${_mine ? ' bulletin-chip-active' : ''}'
      ..textContent = 'My posts';
    mineBtn.addEventListener('click', (MouseEvent _) {
      _mine = !_mine;
      if (_mine) _category = '';
      unawaited(tick());
    }.toJS);
    chips.appendChild(mineBtn);
    controls.appendChild(chips);

    final postBtn = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'social-btn social-btn-small social-btn-primary'
      ..textContent = _posting ? 'Close' : 'Post';
    postBtn.addEventListener('click', (MouseEvent _) {
      _posting = !_posting;
      render();
    }.toJS);
    controls.appendChild(postBtn);
    head.appendChild(controls);
    _chrome.appendChild(head);

    if (_note != null) {
      _chrome.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = _note!);
    }

    if (_posting) _renderForm();

    if (_loading) {
      _chrome.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Loading…');
      return;
    }
    if (_lastCount == 0) {
      _chrome.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Nothing here yet.');
    }
  }

  void _renderForm() {
    if (!_posting || _service == null) return;
    final form = document.createElement('div') as HTMLDivElement
      ..className = 'bulletin-form';

    final catSel = document.createElement('select') as HTMLSelectElement
      ..className = 'social-input';
    for (final c in _categories.isEmpty
        ? _categoryLabels.keys.toList()
        : _categories) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = c
        ..text = _categoryLabels[c] ?? c;
      catSel.appendChild(opt);
    }
    if (_category.isNotEmpty) catSel.value = _category;

    final bodyIn = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'social-input'
      ..placeholder = 'What\'s the word? (max 2000 chars)'
      ..rows = 3;
    final locIn = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..placeholder = 'Location (optional)'
      ..type = 'text';
    final contactSel = document.createElement('select') as HTMLSelectElement
      ..className = 'social-input';
    for (final c in ['profile_link', 'message', 'none']) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = c
        ..text = c == 'profile_link'
            ? 'Contact via profile'
            : c == 'message'
                ? 'Accept messages'
                : 'No contact';
      contactSel.appendChild(opt);
    }
    final submit = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'social-btn social-btn-primary'
      ..textContent = 'Post to board';

    submit.addEventListener('click', (MouseEvent _) {
      unawaited(() async {
        final body = bodyIn.value.trim();
        if (body.isEmpty) {
          _note = 'Write something first.';
          render();
          return;
        }
        submit.disabled = true;
        _note = null;
        final res = await _service!.create({
          'body': body,
          'category': catSel.value,
          if (locIn.value.trim().isNotEmpty)
            'location_text': locIn.value.trim(),
          'contact_pref': contactSel.value,
        });
        submit.disabled = false;
        if (res == null) {
          _note = 'Post failed — ${_service!.lastError ?? 'try again'}.';
          render();
          return;
        }
        _posting = false;
        _note = 'Posted.';
        _bind.invalidate('bulletin_posts');
        await _bind.refresh(force: true);
        render();
      }());
    }.toJS);

    form.appendChild(catSel);
    form.appendChild(bodyIn);
    form.appendChild(locIn);
    form.appendChild(contactSel);
    form.appendChild(submit);
    _chrome.appendChild(form);
  }

  /// mapRow for `bulletin_post_row` — precompute every display string
  /// and permission flag the template needs. Remote (`remote:`) ids
  /// get no action flags: their routes are node-local.
  Map<String, dynamic> _postBindRow(Map<String, dynamic> p) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final status =
        '${p['effective_status'] ?? p['status'] ?? 'published'}';
    final cat = '${p['category'] ?? 'other'}';
    final rawId = p['id'];
    final isRemote = rawId is String && rawId.startsWith('remote:');
    final numericId = rawId is num
        ? rawId.toInt()
        : (rawId is String && int.tryParse(rawId) != null
            ? int.parse(rawId)
            : null);

    final author = (p['author'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final authorName = socialUserName(author);

    final meta = <String>[
      if ((p['claimed_by_name'] as String?)?.isNotEmpty == true)
        'claimed by ${p['claimed_by_name']}',
      if (p['expires_at'] is String &&
          (p['expires_at'] as String).isNotEmpty &&
          status == 'published')
        'expires ${socialWhen(socialParseTs(p['expires_at'] as String), now)}',
    ];

    final canEdit = !isRemote &&
        p['can_edit'] == true &&
        status == 'published';
    final canModerate = !isRemote && p['can_moderate'] == true;
    final canReport = !isRemote && p['can_report'] == true;
    final canClaim = !isRemote &&
        numericId != null &&
        status == 'published' &&
        (p['can_claim'] == true ||
            (_claimable.contains(cat) && p['can_edit'] != true));
    final hasActions =
        canClaim || canEdit || canModerate || canReport;

    return {
      'id': '${p['id']}',
      'author_id': author['id'] ?? '',
      'author_name': authorName,
      'author_initial': authorName.isEmpty
          ? '?'
          : authorName.substring(0, 1).toUpperCase(),
      'category_label': _categoryLabels[cat] ?? cat,
      'status': status,
      'dimmed': status != 'published',
      'status_badge': status != 'published',
      'status_label': status,
      'org_name': p['org_name'] ?? '',
      'origin': p['origin'] ?? '',
      'location': p['location_text'] ?? '',
      'when': p['created_at'] is String
          ? socialWhen(socialParseTs(p['created_at'] as String), now)
          : '',
      'body': '${p['body'] ?? ''}',
      'meta': meta.join(' · '),
      'can_claim': canClaim,
      'can_edit': canEdit,
      'can_moderate': canModerate,
      'can_report': canReport,
      'has_actions': hasActions,
    };
  }
}

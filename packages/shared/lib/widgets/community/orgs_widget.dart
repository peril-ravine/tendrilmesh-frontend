import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:tendrilmesh_shared/tendrilmesh_shared.dart';
import 'package:web/web.dart';

import '../../presentation/sections/client_portal_common.dart';

/// Organizations widget — directory of guilds/unions/clubs/co-ops plus
/// the caller's memberships. Detail view shows roster (per
/// roster_visibility), join/leave, officer actions, and the Digital
/// Commons link. Available on every node — orgs are a platform
/// primitive, no site-def flag.
///
/// Audit §3 compliant: chrome re-renders on signature change only;
/// directory/mine/member rows diff by key+signature — polls with
/// identical data cost zero DOM work.
HTMLDivElement initializeOrgsWidget(Map<String, dynamic> config) {
  final String w = widgetDim(config['width'], '640px');
  final String h = widgetDim(config['height'], '560px');

  final card = document.createElement('div') as HTMLDivElement
    ..className = 'template-widget orgs-widget'
    ..style.width = w
    ..style.height = h
    ..style.overflowY = 'auto';

  final state = _OrgsWidgetState(card);
  unawaited(state.boot());

  // Websocket-first: orgs.updated broadcasts trigger an immediate
  // refresh; the 90s poll remains the fallback.
  autoRefreshWidget(card, 'orgs', const Duration(seconds: 90),
      state.tick,
      livePrefixes: {'org.'});

  return card;
}

class _OrgsWidgetState {
  _OrgsWidgetState(this.card) {
    card.appendChild(_chrome);
    card.appendChild(_listMode);
    card.appendChild(_detailBox);
  }

  final HTMLDivElement card;
  OrgsService? _service;

  /// Persistent chrome + two view containers (directory mode vs org
  /// detail); rows inside diff by key, containers toggle by mode.
  final HTMLDivElement _chrome = document.createElement('div') as HTMLDivElement;
  final HTMLDivElement _listMode = document.createElement('div') as HTMLDivElement;
  final HTMLDivElement _detailBox = document.createElement('div') as HTMLDivElement;
  final HTMLDivElement _mineList = document.createElement('div') as HTMLDivElement;
  final HTMLDivElement _dirList = document.createElement('div') as HTMLDivElement;
  final HTMLDivElement _memberList = document.createElement('div') as HTMLDivElement;

  List<Map<String, dynamic>> _directory = const [];
  List<Map<String, dynamic>> _mine = const [];
  Map<String, dynamic>? _detail;
  Map<String, dynamic>? _commons;
  List<Map<String, dynamic>> _members = const [];
  String? _selectedSlug;
  bool _loading = true;
  bool _creating = false;
  String? _note;
  String? _chromeSig;
  String? _detailSig;

  /// slug/user_id → row element + content signature for diff-by-key.
  final Map<String, HTMLDivElement> _dirEls = {};
  final Map<String, String> _dirSigs = {};
  final Map<String, HTMLDivElement> _mineEls = {};
  final Map<String, String> _mineSigs = {};
  final Map<String, HTMLDivElement> _memberEls = {};
  final Map<String, String> _memberSigs = {};
  HTMLParagraphElement? _dirNote;

  static const _kindLabels = {
    'guild': 'Guild', 'union': 'Union', 'club': 'Club',
    'cooperative': 'Co-op', 'association': 'Association',
    'professional': 'Professional', 'neighborhood': 'Neighborhood',
    'school': 'School', 'charity': 'Charity', 'other': 'Other',
  };

  Future<void> boot() async {
    final client = nodeApiClient();
    if (client == null) {
      _loading = false;
      _note = 'API unavailable.';
      render();
      return;
    }
    _service = OrgsService(client);
    await refreshDirectory();
    await refreshMine();
  }

  /// Poll/live tick — refresh every visible surface: directory, my
  /// orgs, and the open detail (profile + roster + commons).
  Future<void> tick() async {
    await refreshDirectory();
    await refreshMine();
    final slug = _selectedSlug;
    final svc = _service;
    if (slug != null && svc != null) {
      _detail = await svc.show(slug);
      _members = await svc.members(slug);
      _commons = await svc.commons(slug);
      render();
    }
  }

  Future<void> refreshDirectory() async {
    final svc = _service;
    if (svc == null) return;
    _directory = await svc.directory();
    _loading = false;
    render();
  }

  Future<void> refreshMine() async {
    final svc = _service;
    if (svc == null) return;
    _mine = await svc.mine();
    render();
  }

  Future<void> openOrg(String slug) async {
    final svc = _service;
    if (svc == null) return;
    _selectedSlug = slug;
    _detail = await svc.show(slug);
    _members = await svc.members(slug);
    _commons = await svc.commons(slug);
    render();
  }

  void closeOrg() {
    _selectedSlug = null;
    _detail = null;
    _commons = null;
    _members = const [];
    render();
  }

  void render() {
    // Chrome sig: header controls + note + mode. List/detail contents
    // diff separately — polls with identical data write nothing.
    final chromeSig = jsonEncode({
      'mode': _selectedSlug != null ? 'detail' : 'list',
      'det': _detail?['name'],
      'create': _creating,
      'note': _note,
      'load': _loading,
    });
    if (chromeSig != _chromeSig) {
      _chromeSig = chromeSig;
      _renderChrome();
    }

    final detailMode = _selectedSlug != null;
    _listMode.style.display = detailMode ? 'none' : '';
    _detailBox.style.display = detailMode ? '' : 'none';

    if (detailMode) {
      _syncDetail();
    } else {
      _syncLists();
    }
  }

  void _renderChrome() {
    _chrome.textContent = '';
    final detailMode = _selectedSlug != null;
    final head = document.createElement('div') as HTMLDivElement
      ..className = 'bulletin-head';
    head.append(document.createElement('strong') as HTMLElement
      ..textContent =
          detailMode ? '${_detail?['name'] ?? _selectedSlug}' : 'Organizations');
    final controls = document.createElement('div') as HTMLDivElement
      ..className = 'bulletin-controls';
    if (detailMode) {
      final back = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'social-btn social-btn-small'
        ..textContent = '← All orgs';
      back.addEventListener('click', (MouseEvent _) {
        closeOrg();
      }.toJS);
      controls.appendChild(back);
    } else {
      final createBtn = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'social-btn social-btn-small social-btn-primary'
        ..textContent = _creating ? 'Close' : 'New org';
      createBtn.addEventListener('click', (MouseEvent _) {
        _creating = !_creating;
        render();
      }.toJS);
      controls.appendChild(createBtn);
    }
    head.appendChild(controls);
    _chrome.appendChild(head);

    if (_note != null) {
      _chrome.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = _note!);
    }
    if (_creating && !detailMode) _renderCreateForm();
  }

  /// Generic diff-by-key row sync: keeps a persistent container,
  /// rebuilds only rows whose content signature changed, drops vanished
  /// keys, appends new ones in order.
  void _syncRows(
    List<Map<String, dynamic>> rows,
    String Function(Map<String, dynamic>) keyOf,
    HTMLDivElement Function(Map<String, dynamic>) build,
    HTMLDivElement container,
    Map<String, HTMLDivElement> els,
    Map<String, String> sigs,
  ) {
    final seen = <String>{};
    for (final row in rows) {
      final key = keyOf(row);
      seen.add(key);
      final sig = jsonEncode(row);
      var el = els[key];
      if (el == null || sigs[key] != sig || !el.isConnected) {
        final fresh = build(row);
        if (el != null && el.parentNode != null) {
          el.replaceWith(fresh);
        } else {
          container.appendChild(fresh);
        }
        el = fresh;
        els[key] = el;
        sigs[key] = sig;
      }
      container.appendChild(el);
    }
    els.removeWhere((key, el) {
      if (seen.contains(key)) return false;
      el.remove();
      sigs.remove(key);
      return true;
    });
  }

  void _syncLists() {
    // Section titles + lists are static chrome for list mode — rebuild
    // once (cheap) but only when membership emptiness flips.
    final dirEmpty = _directory.isEmpty && !_loading;
    final sig = jsonEncode({'mine': _mine.length, 'dirEmpty': dirEmpty});
    if (sig != _listModeSig) {
      _listModeSig = sig;
      _listMode.textContent = '';
      if (_mine.isNotEmpty) {
        _listMode.append(document.createElement('h4') as HTMLHeadingElement
          ..className = 'orgs-section-title'
          ..textContent = 'Your organizations');
        _listMode.appendChild(_mineList);
      } else {
        _mineList.remove();
      }
      _listMode.append(document.createElement('h4') as HTMLHeadingElement
        ..className = 'orgs-section-title'
        ..textContent = 'Directory');
      _listMode.appendChild(_dirList);
    }

    // Persistent empty/loading note — text updates in place, element
    // detaches when real rows are present.
    final note = _dirNote ??= document.createElement('p') as HTMLParagraphElement
      ..className = 'social-note';
    if (_loading) {
      note.textContent = 'Loading…';
    } else if (_directory.isEmpty) {
      note.textContent = 'No public organizations yet.';
    } else {
      note.textContent = '';
    }
    if (note.textContent!.isEmpty) {
      note.remove();
    } else if (note.parentNode == null) {
      _dirList.insertBefore(note, _dirList.firstChild);
    }
    if (_loading) return;
    _syncRows(_directory, (o) => '${o['slug']}', _orgRow,
        _dirList, _dirEls, _dirSigs);
    _syncRows(_mine, (o) => '${o['slug']}',
        (o) => _orgRow(o, mine: true), _mineList, _mineEls, _mineSigs);
  }

  String? _listModeSig;

  void _syncDetail() {
    final sig = jsonEncode({
      'org': _detail,
      'mem': _members,
      'com': _commons,
      'note': _note,
    });
    if (sig == _detailSig) return;
    _detailSig = sig;
    _detailBox.textContent = '';
    _renderDetailBody();
  }

  HTMLDivElement _orgRow(Map<String, dynamic> o, {bool mine = false}) {
    final row = document.createElement('div') as HTMLDivElement
      ..className = 'orgs-row';
    final slug = '${o['slug'] ?? ''}';

    final info = document.createElement('button') as HTMLButtonElement
      ..className = 'orgs-row-info';
    info.appendChild(document.createElement('strong') as HTMLElement
      ..textContent = '${o['name'] ?? slug}');
    final meta = <String>[
      _kindLabels['${o['kind']}'] ?? '${o['kind']}',
      '${o['member_count'] ?? 0} members',
      if (mine && o['my_role'] != null) 'you: ${o['my_role']}',
      if (o['my_status'] != null && o['my_status'] != 'active')
        '${o['my_status']}',
    ];
    info.append(document.createElement('span') as HTMLSpanElement
      ..className = 'orgs-row-meta'
      ..textContent = meta.join(' · '));
    final desc = o['description'] as String?;
    if (desc != null && desc.isNotEmpty) {
      info.append(document.createElement('span') as HTMLSpanElement
        ..className = 'orgs-row-desc'
        ..textContent = desc);
    }
    info.addEventListener('click', (MouseEvent _) {
      unawaited(openOrg(slug));
    }.toJS);
    row.appendChild(info);

    final view = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'social-btn social-btn-small'
      ..textContent = 'View';
    view.addEventListener('click', (MouseEvent _) {
      unawaited(openOrg(slug));
    }.toJS);
    row.appendChild(view);
    return row;
  }

  void _renderCreateForm() {
    final svc = _service;
    if (svc == null) return;
    final form = document.createElement('div') as HTMLDivElement
      ..className = 'bulletin-form';

    final nameIn = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..placeholder = 'Name'
      ..type = 'text';
    final slugIn = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..placeholder = 'slug (lowercase-hyphen)'
      ..type = 'text';
    final descIn = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'social-input'
      ..placeholder = 'Description (optional)'
      ..rows = 2;

    final kindSel = document.createElement('select') as HTMLSelectElement
      ..className = 'social-input';
    for (final k in _kindLabels.keys) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = k
        ..text = _kindLabels[k]!;
      kindSel.appendChild(opt);
    }
    final visSel = document.createElement('select') as HTMLSelectElement
      ..className = 'social-input';
    for (final v in ['public', 'private']) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = v
        ..text = v == 'public' ? 'Public profile' : 'Private profile';
      visSel.appendChild(opt);
    }
    final policySel = document.createElement('select') as HTMLSelectElement
      ..className = 'social-input';
    for (final p in ['open', 'approval', 'invite']) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = p
        ..text = p == 'open'
            ? 'Open join'
            : p == 'approval'
                ? 'Approval required'
                : 'Invite only';
      policySel.appendChild(opt);
    }

    final submit = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'social-btn social-btn-primary'
      ..textContent = 'Create';
    submit.addEventListener('click', (MouseEvent _) {
      unawaited(() async {
        if (nameIn.value.trim().isEmpty || slugIn.value.trim().isEmpty) {
          _note = 'Name and slug are required.';
          render();
          return;
        }
        submit.disabled = true;
        final org = await svc.create({
          'name': nameIn.value.trim(),
          'slug': slugIn.value.trim(),
          'kind': kindSel.value,
          'visibility': visSel.value,
          'join_policy': policySel.value,
          if (descIn.value.trim().isNotEmpty)
            'description': descIn.value.trim(),
        });
        submit.disabled = false;
        if (org == null) {
          _note = 'Create failed — check the slug is unique.';
          render();
          return;
        }
        _creating = false;
        _note = 'Organization created — you\'re the founder.';
        await refreshMine();
        await refreshDirectory();
        final slug = '${org['slug']}';
        if (slug.isNotEmpty) await openOrg(slug);
      }());
    }.toJS);

    form.appendChild(nameIn);
    form.appendChild(slugIn);
    form.appendChild(descIn);
    form.appendChild(kindSel);
    form.appendChild(visSel);
    form.appendChild(policySel);
    form.appendChild(submit);
    _chrome.appendChild(form);
  }

  void _renderDetailBody() {
    final org = _detail;
    if (org == null) {
      _detailBox.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Organization not found or not visible.');
      return;
    }

    final slug = '${org['slug']}';
    final svc = _service;
    final meta = <String>[
      _kindLabels['${org['kind']}'] ?? '${org['kind']}',
      '${org['member_count'] ?? 0} members',
      '${org['join_policy']}',
      '${org['visibility']}',
      if (org['my_role'] != null) 'you: ${org['my_role']}',
      if (org['my_status'] != null && org['my_status'] != 'active')
        'status: ${org['my_status']}',
    ];
    _detailBox.append(document.createElement('p') as HTMLParagraphElement
      ..className = 'orgs-row-meta'
      ..textContent = meta.join(' · '));
    final desc = org['description'] as String?;
    if (desc != null && desc.isNotEmpty) {
      _detailBox.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-post-body'
        ..textContent = desc);
    }
    final bylaws = org['bylaws'] as String?;
    if (bylaws != null && bylaws.isNotEmpty) {
      _detailBox.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-post-body'
        ..textContent = bylaws);
    }

    // Membership actions
    final actions = document.createElement('div') as HTMLDivElement
      ..className = 'social-post-actions';
    final myStatus = '${org['my_status'] ?? ''}';
    final myRole = org['my_role'] as String?;

    void act(String label, String cls, FutureOr<void> Function() fn) {
      final b = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'social-btn social-btn-small $cls'
        ..textContent = label;
      b.addEventListener('click', (MouseEvent _) {
        unawaited(() async {
          b.disabled = true;
          await fn();
          await refreshMine();
          _detail = await svc?.show(slug);
          _members = await svc?.members(slug) ?? const [];
          _commons = await svc?.commons(slug);
          _detailSig = null; // force detail rebuild
          render();
        }());
      }.toJS);
      actions.appendChild(b);
    }

    if (myStatus.isEmpty || myStatus == 'left') {
      act('Join', 'social-btn-primary', () async {
        final status = await svc?.join(slug);
        _note = status == null
            ? 'Join failed — ${svc?.lastError ?? 'not allowed'}'
            : status == 'pending'
                ? 'Application sent — awaiting approval.'
                : 'Welcome aboard.';
      });
    } else if (myStatus == 'pending') {
      _detailBox.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Your membership is pending approval.');
    } else if (myStatus == 'active') {
      act('Leave', 'social-btn-danger', () async {
        if (window.confirm('Leave this organization?')) {
          await svc?.leave(slug);
          _note = 'You left the organization.';
        }
      });
      act('Set title', '', () async {
        final t = window.prompt('Your title in this org (e.g. Treasurer):',
            '${org['my_title'] ?? ''}');
        if (t != null) {
          await svc?.updateMe(slug, {'title': t.trim()});
        }
      });
    }
    if (actions.hasChildNodes()) _detailBox.appendChild(actions);

    // Commons link
    _detailBox.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'orgs-section-title'
      ..textContent = 'Commons');
    if (org['can_officer'] == true || myRole == 'founder') {
      final prov = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'social-btn social-btn-small'
        ..textContent = 'Provision commons group';
      prov.addEventListener('click', (MouseEvent _) {
        unawaited(() async {
          prov.disabled = true;
          final ok = await svc?.provisionCommons(slug) ?? false;
          _note = ok ? 'Commons group provisioned.' : 'Provision failed.';
          _detailSig = null;
          render();
        }());
      }.toJS);
      _detailBox.appendChild(prov);
    }
    final commons = _commons;
    if (commons != null) {
      final group = commons['group'] as Map?;
      final resources = commons['resources'] as List? ?? const [];
      _detailBox.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'orgs-row-meta'
        ..textContent =
            'Group: ${group?['name'] ?? slug} · ${resources.length} resources');
    }

    // Roster — diffed by user_id like the other lists.
    _detailBox.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'orgs-section-title'
      ..textContent = 'Members (${_members.length})');
    if (_members.isEmpty) {
      _detailBox.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Roster not visible.');
    }
    _syncRows(_members, (m) => '${m['user_id']}', (m) {
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'orgs-row';
      row.append(document.createElement('span') as HTMLSpanElement
        ..className = 'orgs-row-meta'
        ..textContent =
            '${m['name'] ?? 'Member'} — ${m['role']}${m['role_label'] != null ? ' (${m['role_label']})' : ''}${m['title'] != null ? ' · ${m['title']}' : ''} · ${m['status']}');
      if (org['can_officer'] == true && m['status'] == 'pending') {
        final uid = m['user_id'];
        if (uid is num) {
          final approve = document.createElement('button')
              as HTMLButtonElement
            ..type = 'button'
            ..className = 'social-btn social-btn-small'
            ..textContent = 'Approve';
          approve.addEventListener('click', (MouseEvent _) {
            unawaited(() async {
              await svc?.memberAction(slug, uid.toInt(), 'approve', {});
              _members = await svc?.members(slug) ?? const [];
              _detailSig = null;
              render();
            }());
          }.toJS);
          row.appendChild(approve);
        }
      }
      return row;
    }, _memberList, _memberEls, _memberSigs);
    // _memberList is rebuilt inside _detailBox each detail render —
    // re-append the persistent container so diffs survive.
    _detailBox.appendChild(_memberList);
  }
}

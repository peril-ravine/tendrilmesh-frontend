library trellis_office;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:trellis_shared/presentation/dom.dart';
import 'package:trellis_shared/presentation/opa/ui_kit.dart';
import 'package:trellis_shared/presentation/opa/markdown.dart';
import 'package:trellis_shared/presentation/opa/image_picker.dart';
import 'package:trellis_shared/presentation/sections/client_portal_common.dart';
import 'package:trellis_shared/node/models.dart' show kQuickReactions;
import 'package:trellis_shared/domain/value_objects/design_tokens.dart';
import 'package:trellis_shared/widgets/templates/bundled_templates.dart';

void main() {
  final appLogger = AppLogger()
    ..setLevel(TrellisLogger.INFO)
    ..addTransport(WebLogTransport());
  locator.register<AppLogger>(appLogger);
  TrellisLogger.attach(appLogger);
  OfficeApp().init().catchError((error, stackTrace) {
    TrellisLogger.error('Failed to initialize Office', error, stackTrace);
  });
}

/// Office — the node studio: a distraction-free workspace where members
/// do their work. Top-level views: **Desk** (private scratch-pad notes),
/// **Tasks** (daily + persistent to-dos), and **Publication** (the
/// editorial pipeline — issues, pencraft documents draft → review →
/// approved → published, and edition assembly). Auth-gated like the
/// dashboard: anonymous visitors get the sign-in modal; node APIs
/// enforce ownership and roles.
class OfficeApp {
  late ApiClient _api;
  late AuthService _auth;
  WebSocketClient? _wsClient;
  String _wsUrl = '';
  List<String> _wsUrls = const [];
  MeshVideoRoom? _videoRoom;
  StreamSubscription<VideoRoomEvent>? _videoSub;
  HTMLElement? _callOverlay;
  Map<String, dynamic>? _callUser;
  List<Map<String, dynamic>> _iceServers = const [];

  // Chat state
  HTMLElement? _chatPanel;
  HTMLElement? _chatListBox;
  HTMLElement? _chatThreadBox;
  HTMLElement? _chatInputRow;
  HTMLElement? _chatReplyBar;
  Map<String, dynamic>? _chatReplyTo;
  Timer? _presenceTimer;
  List<Map<String, dynamic>> _chatConvos = [];
  Map<String, dynamic>? _chatDetail;
  int? _chatConvId;
  Timer? _chatTimer;
  int _chatUserId = 0;
  Map<String, dynamic>? _chatUser;
  StreamSubscription<Map<String, dynamic>>? _chatLiveSub;
  StreamSubscription<Map<String, dynamic>>? _liveSub;
  StreamSubscription<Map<String, dynamic>>? _liveContentSub;
  HTMLElement? _ringOverlay;
  String _ringSlug = '';
  String _siteDomain = '';

  // State
  List<Map<String, dynamic>> _issues = [];
  String? _issueSlug;
  Map<String, dynamic>? _issueDetail;
  late FlatplanEditor _fpEditor;
  bool _flatplanFold = false;
  List<Map<String, dynamic>> _docs = [];
  Map<String, dynamic>? _doc;
  Map<String, dynamic>? _lastUser;
  String _statusFilter = '';
  String _rightTab = 'editor'; // 'editor' | 'assembly' | 'flatplan'
  // Distraction-free flatplan: hides office chrome + doc list, moves the
  // editor's layers panel to the left. Toggled from the flatplan bar.
  bool _fpFocus = false;
  // Publication doc list collapse — the column can shrink to a strip.
  bool _pubListCollapsed = false;
  bool _busy = false;
  String? _dragDocSlug;
  // Per-view load failures — rendered as a retry banner in the shell
  // so a dead API never masquerades as an empty list.
  final Map<String, String> _loadErrors = {};

  // Studio state — Desk (notes) and Tasks are per-user private
  // surfaces backed by /api/studio/*; Publication is the shared
  // editorial pipeline.
  String _view = 'publication'; // 'desk' | 'meetings' | 'ledger' | 'shipments' | 'events' | 'projects' | 'chat' | 'publication'

  /// Top-level modules in tab order. A node's site-def can restrict
  /// this via `office.modules` (e.g. a newspaper site with no use for
  /// Projects); absent config falls back to [_defaultModules] — the
  /// core studio set — rather than every module.
  static const _viewDefs = [
    ('desk', 'Desk'),
    ('meetings', 'Meetings'),
    ('ledger', 'Ledger'),
    ('shipments', 'Shipments'),
    ('subscribers', 'Subscribers'),
    ('events', 'Events'),
    ('projects', 'Projects'),
    ('chat', 'Chat'),
    ('publication', 'Publication'),
  ];
  Set<String> _officeModules = {}; // empty = default set

  /// Widget-backed office modules (schedule calendar, availability
  /// editor, treatment notes…) resolved from `dashboard.apps`,
  /// `availableWidgets`, `widgetRegistry`, or bundled templates.
  /// Populated by [_loadOfficeModules]; [_moduleTabs] is the ordered
  /// (id, label) list the tab bar renders.
  final List<String> _widgetModuleIds = [];
  final Map<String, String> _moduleLabels = {};
  final Map<String, Map<String, dynamic>> _moduleConfigs = {};
  Map<String, dynamic> _siteApps = const {};
  List<(String, String)> _moduleTabs = [
    for (final d in _viewDefs) (d.$1, d.$2),
  ];

  /// Modules shown when a node's site-def has no `office.modules`
  /// config — the generic studio surfaces (tasks lives inside Desk).
  /// Vertical/business modules (meetings, shipments, subscribers,
  /// publication) and chat are opt-in per node.
  static const _defaultModules = {
    'desk',
    'ledger',
    'events',
  };
  List<Map<String, dynamic>> _notes = [];
  Map<String, dynamic>? _note;
  List<Map<String, dynamic>> _tasks = [];
  String _taskScope = 'all'; // 'all' | 'today' | 'upcoming' | 'done'
  List<Map<String, dynamic>> _meetings = [];
  Map<String, dynamic>? _meeting;
  List<Map<String, dynamic>> _meetingMembers = [];
  String _meetScope = 'active'; // 'active' | 'past' | 'all'
  Map<String, dynamic>? _ledgerSummary;
  List<Map<String, dynamic>> _ledgerEntries = [];
  String _ledgerKindFilter = '';
  String _ledgerFrom = '';
  String _ledgerTo = '';
  String? _ledgerEditing;

  // Desk calendar
  String _deskTab = 'notes'; // 'notes' | 'calendar' | 'tasks'
  List<Map<String, dynamic>> _calEvents = [];
  List<String> _calFeeds = [];
  DateTime _calMonth = DateTime.now();
  DateTime _calSelected = DateTime.now();
  bool _calLoading = false;
  bool _calLoaded = false;
  String? _calError;
  List<Map<String, dynamic>> _shipments = [];
  Map<String, dynamic>? _shipment;
  String _shipScope = 'open'; // 'open' | 'done' | 'all'
  bool _shipFormOpen = false;
  // Ledger inventory stock (item → {on_hand, unit}) — feeds the
  // consumable picker in the shipment form.
  Map<String, Map<String, dynamic>> _shipStock = {};
  List<Map<String, dynamic>> _subscribers = [];
  List<Map<String, dynamic>> _ledgerSubs = [];
  String _subStatusFilter = ''; // '' | 'active' | 'lapsed'
  String? _subEditing;
  List<Map<String, dynamic>> _events = [];
  Map<String, dynamic>? _event;
  String _eventScope = 'upcoming'; // 'upcoming' | 'past' | 'all'
  bool _eventFormOpen = false;
  String _eventSection = 'events'; // 'events' | 'venues'
  List<Map<String, dynamic>> _venues = [];
  Map<String, dynamic>? _venue;
  bool _venueFormOpen = false;
  List<Map<String, dynamic>> _projects = [];
  Map<String, dynamic>? _project;
  String _projScope = 'active';
  bool _projFormOpen = false;
  Map<String, List<Map<String, dynamic>>> _linkCandidates = {};
  String _linkPickerType = 'task';
  String _linkPickerSlug = '';

  static const _kinds = [
    'article', 'artwork', 'letter', 'photo', 'column',
    'want_ad', 'crossword', 'doodle', 'other',
  ];
  static const _statusLabels = {
    '': 'All',
    'draft': 'Drafts',
    'in_review': 'In review',
    'approved': 'Approved',
    'published': 'Published',
  };
  static const _issueStatuses = ['planning', 'assembling', 'locked', 'released'];

  Future<void> init() async {
    final apiUrl = document
            .querySelector('meta[name="api-url"]')
            ?.getAttribute('content') ??
        '';
    _wsUrl = document
            .querySelector('meta[name="ws-url"]')
            ?.getAttribute('content') ??
        '';
    try {
      _wsUrls = (jsonDecode(document
                  .querySelector('meta[name="ws-urls"]')
                  ?.getAttribute('content') ??
              '[]') as List)
          .map((e) => '$e')
          .toList();
    } catch (_) {
      _wsUrls = const [];
    }
    _siteDomain = document
            .querySelector('meta[name="site-domain"]')
            ?.getAttribute('content') ??
        '';
    _api = ApiClient(baseUrl: apiUrl);
    _api.initializeFromStorage();
    _api.onUnauthorized = _handleUnauthorized;
    locator.register<ApiClient>(_api);
    // Widgets resolve `tokens.*` style refs through StyleResolver —
    // register a tokenless default now; _loadOfficeModules replaces it
    // with the node's real design tokens once site-config arrives.
    locator.register<StyleResolver>(StyleResolver(
        designTokens: DesignTokens(
            colors: const {},
            typography: const {},
            spacing: const {},
            borderRadius: const {})));
    _auth = AuthService(_api);
    _auth.initializeFromStorage();
    _fpEditor = FlatplanEditor(
      api: _api,
      allDocs: () => _docs,
      rerender: () {
        final h = document.getElementById('app') as HTMLElement?;
        if (h != null && _lastUser != null) _rerender(h, _lastUser!);
      },
      status: _status,
      reloadIssue: _loadIssueDetail,
    );

    // Deep links — /office?view=publication&issue={slug}&tab=flatplan
    // opens straight into a view (share links, help references).
    try {
      final q = Uri.base.queryParameters;
      const views = {
        'desk', 'meetings', 'ledger', 'shipments',
        'subscribers', 'events', 'projects', 'chat', 'publication',
      };
      if (q['view'] == 'tasks') {
        // Tasks moved inside Desk — keep old links working.
        _view = 'desk';
        _deskTab = 'tasks';
      } else if (views.contains(q['view'])) {
        _view = q['view']!;
      } else if (q['view'] != null && q['view']!.isNotEmpty) {
        // Widget-backed office modules aren't in the built-in set —
        // accept any id; _loadOfficeModules validates it against the
        // enabled modules and falls back if it isn't one.
        _view = q['view']!;
      }
      if (q['issue'] != null) _issueSlug = q['issue'];
      if (['editor', 'assembly', 'flatplan'].contains(q['tab'])) {
        _rightTab = q['tab']!;
      }
    } catch (_) {}

    final host =
        (document.getElementById('app') as HTMLElement?) ?? document.body!;
    host.textContent = '';
    (document.body as HTMLElement).style.backgroundColor = '#f4f4f4';
    (document.body as HTMLElement).style.color = '#262626';

    final token = window.localStorage.getItem('auth_token');
    Map<String, dynamic>? user;
    if (token != null && token.isNotEmpty) {
      try {
        user = await _auth.getCurrentUser();
      } catch (_) {
        final raw = window.localStorage.getItem('current_user');
        if (raw != null) {
          user = jsonDecode(raw) as Map<String, dynamic>;
        }
      }
    }

    if (user == null) {
      _renderGate(host);
    } else {
      host.append(_el('div',
              text: 'Loading Office…',
              className: 'office-shell')
        ..style.cssText =
            'padding:3rem 1.5rem;text-align:center;opacity:0.7;');
      await _loadOfficeModules(user);
      try {
        await _loadAllData();
      } catch (e) {
        _loadErrors['publication'] = '$e';
      }
      // _rerender (not _renderShell) — it clears the "Loading Office…"
      // placeholder and surfaces render exceptions instead of leaving
      // them to die silently on top of the shell.
      _rerender(host, user);
    }
  }

  /// Definitive auth failure (refresh exhausted): drop tokens, stop
  /// chat polling, and fall back to the sign-in gate.
  void _handleUnauthorized() {
    _api.clearTokens();
    window.localStorage.removeItem('current_user');
    _resetChatDom();
    final host = document.getElementById('app') as HTMLElement?;
    if (host != null) {
      host.textContent = '';
      _renderGate(host);
    }
  }

  // ---------- helpers ----------

  HTMLElement _el(String tag, {String? className, String? text}) {
    final el = document.createElement(tag) as HTMLElement;
    if (className != null) el.className = className;
    if (text != null) el.textContent = text;
    return el;
  }

  HTMLAnchorElement _linkEl(String href, String text) {
    final a = document.createElement('a') as HTMLAnchorElement
      ..href = href
      ..text = text
      ..target = '_blank'
      ..rel = 'noopener';
    return a;
  }

  void _status(String msg, [bool isError = false]) {
    final el = document.getElementById('office-status') as HTMLElement?;
    if (el != null) {
      el.textContent = msg;
      el.style.color = isError ? 'crimson' : 'inherit';
      el.style.opacity = '0.8';
    }
  }

  Future<void> _guard(Future<void> Function() fn) async {
    if (_busy) return;
    _busy = true;
    try {
      await fn();
    } catch (e) {
      _status('Error: $e', true);
    } finally {
      _busy = false;
    }
  }

  // ---------- data ----------

  // NOTE: call _loadAllData directly inside _guard'd callbacks —
  // _guard holds _busy, so a nested _guard(_loadAllData) would no-op.
  Future<void> _loadAllData() async {
        final data = await _api.getJson('/pencraft/issues');
        _issues = ((data['issues'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
        // Default to the first non-released issue, else the first.
        if (_issueSlug == null ||
            !_issues.any((i) => i['slug'] == _issueSlug)) {
          final open = _issues
              .where((i) => i['status'] != 'released')
              .toList();
          _issueSlug = (open.isNotEmpty ? open.first :
                  _issues.isNotEmpty ? _issues.first : null)?['slug']
              as String?;
        }
        await _loadIssueDetail();
        await _loadDocs();
  }

  Future<void> _loadIssueDetail() async {
    if (_issueSlug == null) {
      _issueDetail = null;
      return;
    }
    final data = await _api.getJson('/pencraft/issues/$_issueSlug');
    _issueDetail = (data['issue'] as Map?)?.cast<String, dynamic>();
  }

  Future<void> _loadDocs() async {
    final q = _statusFilter.isEmpty ? '' : '?status=$_statusFilter';
    final data = await _api.getJson('/pencraft/docs$q');
    _docs = ((data['docs'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> _loadDoc(String slug) async {
    final data = await _api.getJson('/pencraft/docs/$slug');
    _doc = (data['doc'] as Map?)?.cast<String, dynamic>();
  }

  // ---------- studio data ----------

  Future<void> _loadNotes() async {
    final data = await _api.getJson('/studio/notes');
    _notes = ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> _loadNote(String slug) async {
    final data = await _api.getJson('/studio/notes/$slug');
    _note = (data['note'] as Map?)?.cast<String, dynamic>();
  }

  Future<void> _loadTasks() async {
    final data = await _api.getJson('/studio/tasks?scope=$_taskScope');
    _tasks = ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> _loadMeetings() async {
    final data = await _api.getJson('/studio/meetings?scope=$_meetScope');
    _meetings = ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> _loadMeeting(String slug) async {
    final results = await Future.wait([
      _api.getJson('/studio/meetings/$slug'),
      _api.getJson('/members'),
    ]);
    _meeting =
        ((results[0]['meeting'] as Map?)?.cast<String, dynamic>());
    _meetingMembers = ((results[1]['data'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> _loadLedger() async {
    final params = <String>[
      if (_ledgerKindFilter.isNotEmpty) 'kind=$_ledgerKindFilter',
      if (_ledgerFrom.isNotEmpty) 'from=$_ledgerFrom',
      if (_ledgerTo.isNotEmpty) 'to=$_ledgerTo',
    ];
    final q = params.isEmpty ? '' : '?${params.join('&')}';
    final results = await Future.wait([
      _api.getJson('/studio/ledger/summary'),
      _api.getJson('/studio/ledger/entries$q'),
      _api.getJson('/studio/subscribers'),
    ]);
    _ledgerSummary = results[0];
    _ledgerEntries = ((results[1]['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    _ledgerSubs = ((results[2]['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> _loadShipments() async {
    final data = await _api.getJson('/studio/shipments?status=$_shipScope');
    _shipments = ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    // Consumable choices come from ledger stock — best-effort so a
    // ledger failure doesn't block the shipment list.
    try {
      final sum = await _api.getJson('/studio/ledger/summary');
      final inv = sum['inventory'];
      _shipStock = inv is Map
          ? inv.map((k, v) => MapEntry('$k',
              v is Map ? v.cast<String, dynamic>() : const {}))
          : const {};
    } catch (_) {
      _shipStock = const {};
    }
  }

  Future<void> _loadShipment(String slug) async {
    final data = await _api.getJson('/studio/shipments/$slug');
    _shipment = (data['shipment'] as Map?)?.cast<String, dynamic>();
  }

  Future<void> _loadSubscribers() async {
    final q = _subStatusFilter.isEmpty ? '' : '?status=$_subStatusFilter';
    final data = await _api.getJson('/studio/subscribers$q');
    _subscribers = ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> _loadEvents() async {
    final data = await _api.getJson('/studio/events?scope=$_eventScope');
    _events = ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> _loadEvent(String slug) async {
    final data = await _api.getJson('/studio/events/$slug');
    _event = (data['event'] as Map?)?.cast<String, dynamic>();
  }

  Future<void> _loadVenues() async {
    final data = await _api.getJson('/studio/venues');
    _venues = ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> _loadVenue(String slug) async {
    final data = await _api.getJson('/studio/venues/$slug');
    _venue = (data['venue'] as Map?)?.cast<String, dynamic>();
  }

  Future<void> _loadProjects() async {
    final data = await _api.getJson('/studio/projects?scope=$_projScope');
    _projects = ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> _loadProject(String slug) async {
    final data = await _api.getJson('/studio/projects/$slug');
    _project = (data['project'] as Map?)?.cast<String, dynamic>();
  }

  /// Lazy-load link-picker candidates for one type.
  Future<void> _ensureLinkCandidates(String type) async {
    if (_linkCandidates.containsKey(type)) return;
    _linkCandidates[type] = const [];
    try {
      switch (type) {
        case 'task':
          final d = await _api.getJson('/studio/tasks?scope=all');
          _linkCandidates[type] = ((d['items'] as List?) ?? const [])
              .whereType<Map>()
              .map((e) => {
                    'slug': '${e['slug']}',
                    'title': '${e['done'] == true ? '✓ ' : ''}${e['text'] ?? ''}',
                    'sub': e['due'] != null ? 'due ${e['due']}' : '',
                  })
              .toList();
        case 'note':
          final d = await _api.getJson('/studio/notes');
          _linkCandidates[type] = ((d['items'] as List?) ?? const [])
              .whereType<Map>()
              .map((e) => {
                    'slug': '${e['slug']}',
                    'title': '${e['title'] ?? '(untitled)'}',
                    'sub': 'note',
                  })
              .toList();
        case 'meeting':
          final d = await _api.getJson('/studio/meetings?scope=all');
          _linkCandidates[type] = ((d['items'] as List?) ?? const [])
              .whereType<Map>()
              .map((e) => {
                    'slug': '${e['slug']}',
                    'title': '${e['title'] ?? '(untitled)'}',
                    'sub': '${e['stage'] ?? ''}',
                  })
              .toList();
        case 'event':
          final d = await _api.getJson('/studio/events?scope=all');
          _linkCandidates[type] = ((d['items'] as List?) ?? const [])
              .whereType<Map>()
              .map((e) => {
                    'slug': '${e['slug']}',
                    'title': '${e['title'] ?? '(untitled)'}',
                    'sub': '${e['event_date'] ?? ''} ${e['stage'] ?? ''}',
                  })
              .toList();
        case 'doc':
          final d = await _api.getJson('/pencraft/docs');
          _linkCandidates[type] = ((d['docs'] as List?) ?? const [])
              .whereType<Map>()
              .map((e) {
            final kind = '${e['kind'] ?? 'other'}';
            final st = '${e['status'] ?? 'draft'}';
            return {
              'slug': '${e['slug']}',
              'title': '${e['title'] ?? '(untitled)'}',
              'sub': '${Flatplan.kindLabel(kind)} · ${Flatplan.statusName(st)}',
            };
          })
              .toList();
      }
    } catch (e) {
      _linkCandidates[type] = const [];
      _status('Could not load link candidates: $e', true);
    }
  }

  // ---------- shell ----------

  void _renderGate(HTMLElement host) {
    final wrap = _el('div', className: 'office-shell')
      ..style.cssText =
          'max-width:520px;margin:12vh auto;padding:0 1.5rem;text-align:center;';
    wrap
      ..append(_el('h1', text: 'Office')
        ..style.cssText = 'font-size:1.6rem;margin-bottom:0.5rem;')
      ..append(_el('p',
              text: 'The board workspace — issues, drafts, and the '
                  'next edition. Sign in to continue.')
          ..style.cssText = 'opacity:0.7;margin-bottom:1.5rem;');
    final btn = _el('button', className: 'trellis-btn', text: 'Sign in');
    btn.onClick.listen((_) => showPortalSignIn());
    wrap.append(btn);
    host.append(wrap);
  }

  void _renderShell(HTMLElement host, Map<String, dynamic> user) {
    _lastUser = user;
    _liveOn();
    // Flatplan focus mode strips the office chrome for max canvas room.
    final fpFocus =
        _view == 'publication' && _rightTab == 'flatplan' && _fpFocus;
    final wrap = _el('div', className: 'office-shell')
      ..style.cssText =
          'display:flex;flex-direction:column;min-height:100vh;';

    // Header
    final head = _el('header')
      ..style.cssText =
          'display:flex;align-items:center;gap:1rem;flex-wrap:wrap;padding:0.75rem 1.25rem;border-bottom:1px solid rgba(0,0,0,0.12);';
    head.append(_el('strong', text: 'Office')
      ..style.cssText = 'font-size:1.1rem;');

    // Issue picker
    final issueSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = _inputStyle() + 'max-width:260px;';
    for (final i in _issues) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = '${i['slug']}'
        ..text = '${i['title']}${i['status'] == 'released' ? ' (released)' : ''}';
      if ('${i['slug']}' == _issueSlug) opt.selected = true;
      issueSel.append(opt);
    }
    issueSel.onChange.listen((_) {
      _issueSlug = issueSel.value;
      _guard(() async {
        try {
          await _loadIssueDetail();
          _loadErrors.remove('publication');
        } catch (e) {
          _loadErrors['publication'] = '$e';
        }
        _rerender(host, user);
      });
    });
    head.append(issueSel);

    final newIssueBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: '+ Issue')
          ..style.cssText = 'font-size:0.8rem;';
    newIssueBtn.onClick.listen((_) => _showIssueForm(host));
    head.append(newIssueBtn);

    // Profile — avatar button in the header, available on every tab.
    final meBtn = _el('button', className: 'trellis-btn trellis-btn-sm')
      ..style.cssText =
          'display:flex;align-items:center;padding:0.15rem;border-radius:50%;margin-left:auto;';
    meBtn.title = 'Profile';
    meBtn.append(_avatarEl('${user['avatar_path'] ?? ''}',
        '${user['name'] ?? '?'}', 26));
    meBtn.onClick.listen((_) => _showProfile(user));
    head.append(meBtn);

    final who = _el('span',
        text: '${user['name'] ?? 'board'} · ${user['role'] ?? ''}')
      ..style.cssText = 'font-size:0.8rem;opacity:0.6;';
    head.append(who);

    final helpBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '?')
      ..style.cssText = 'font-size:0.9rem;';
    helpBtn.title = 'How Office works';
    helpBtn.onClick.listen((_) => _showHelp(document.getElementById('app') as HTMLElement));
    head.append(helpBtn);

    // Tech support — life-preserver button opens a ticket form backed
    // by /api/support/tickets (admins triage in the dashboard).
    final supportBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '🛟')
      ..style.cssText = 'font-size:0.9rem;';
    supportBtn.title = 'Report a problem';
    supportBtn.onClick.listen((_) => _showSupportTicket());
    head.append(supportBtn);

    // Mobile app download — rendered only when the site-def's mobile
    // manifest declares one (mobile.download.url).
    unawaited(() async {
      try {
        final cfg = await _api.getJson('/site-config');
        final video = (cfg['video'] as Map?)?.cast<String, dynamic>();
        _iceServers = (video?['iceServers'] as List?)
                ?.whereType<Map>()
                .map((e) => e.cast<String, dynamic>())
                .toList() ??
            const [];
        final mobile = (cfg['mobile'] as Map?)?.cast<String, dynamic>();
        final dl = (mobile?['download'] as Map?)
            ?.cast<String, dynamic>();
        final url = '${dl?['url'] ?? ''}';
        if (url.isEmpty) return;
        final a = document.createElement('a') as HTMLAnchorElement
          ..className = 'trellis-btn trellis-btn-sm'
          ..style.cssText = 'font-size:0.8rem;text-decoration:none;'
          ..href = url
          ..text = '${dl?['label'] ?? 'Get the app'}';
        head.append(a);
      } catch (_) {}
    }());

    final outBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Sign out')
      ..style.cssText = 'font-size:0.8rem;';
    outBtn.onClick.listen((_) async {
      await _auth.logout();
      window.location.href = '/';
    });
    head.append(outBtn);
    if (!fpFocus) wrap.append(head);

    final statusEl = _el('div', text: '')
      ..id = 'office-status'
      ..style.cssText =
          'padding:0.35rem 1.25rem;font-size:0.8rem;border-bottom:1px solid rgba(0,0,0,0.07);min-height:1.4em;';
    wrap.append(statusEl);

    // View switcher — the studio's top-level modules.
    if (!fpFocus) wrap.append(_viewTabs());

    // Load-failure banner — sits above whichever pane is active.
    final viewErr = _loadErrors[_view];
    if (viewErr != null) {
      wrap.append(_errorStrip(viewErr));
    }

    if (_view == 'desk') {
      wrap.append(_deskPane());
      host.append(wrap);
      host.style.height = '100vh';
      (document.body as HTMLElement).style.height = '100vh';
      (document.body as HTMLElement).style.margin = '0';
      (document.documentElement as HTMLElement).style.height = '100%';
      return;
    }
    if (_view == 'meetings') {
      wrap.append(_meetingsPane());
      host.append(wrap);
      host.style.height = '100vh';
      (document.body as HTMLElement).style.height = '100vh';
      (document.body as HTMLElement).style.margin = '0';
      (document.documentElement as HTMLElement).style.height = '100%';
      return;
    }
    if (_view == 'ledger') {
      wrap.append(_ledgerPane());
      host.append(wrap);
      host.style.height = '100vh';
      (document.body as HTMLElement).style.height = '100vh';
      (document.body as HTMLElement).style.margin = '0';
      (document.documentElement as HTMLElement).style.height = '100%';
      return;
    }
    if (_view == 'shipments') {
      wrap.append(_shipmentsPane());
      host.append(wrap);
      host.style.height = '100vh';
      (document.body as HTMLElement).style.height = '100vh';
      (document.body as HTMLElement).style.margin = '0';
      (document.documentElement as HTMLElement).style.height = '100%';
      return;
    }
    if (_view == 'subscribers') {
      wrap.append(_subscribersPane());
      host.append(wrap);
      host.style.height = '100vh';
      (document.body as HTMLElement).style.height = '100vh';
      (document.body as HTMLElement).style.margin = '0';
      (document.documentElement as HTMLElement).style.height = '100%';
      return;
    }
    if (_view == 'events') {
      wrap.append(_eventsPane());
      host.append(wrap);
      host.style.height = '100vh';
      (document.body as HTMLElement).style.height = '100vh';
      (document.body as HTMLElement).style.margin = '0';
      (document.documentElement as HTMLElement).style.height = '100%';
      return;
    }
    if (_view == 'projects') {
      wrap.append(_projectsPane());
      host.append(wrap);
      host.style.height = '100vh';
      (document.body as HTMLElement).style.height = '100vh';
      (document.body as HTMLElement).style.margin = '0';
      (document.documentElement as HTMLElement).style.height = '100%';
      return;
    }
    if (_view == 'chat') {
      wrap.append(_chatTabPane(user));
      host.append(wrap);
      host.style.height = '100vh';
      (document.body as HTMLElement).style.height = '100vh';
      (document.body as HTMLElement).style.margin = '0';
      (document.documentElement as HTMLElement).style.height = '100%';
      return;
    }
    if (_widgetModuleIds.contains(_view)) {
      wrap.append(_widgetPane(_view));
      host.append(wrap);
      host.style.height = '100vh';
      (document.body as HTMLElement).style.height = '100vh';
      (document.body as HTMLElement).style.margin = '0';
      (document.documentElement as HTMLElement).style.height = '100%';
      return;
    }

    // Filter chips + new submission
    final bar = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.5rem;flex-wrap:wrap;padding:0.6rem 1.25rem;border-bottom:1px solid rgba(0,0,0,0.09);';
    for (final entry in _statusLabels.entries) {
      final chip = _el('button',
          className: 'trellis-btn trellis-btn-sm',
          text: entry.value)
        ..style.cssText =
            'font-size:0.78rem;${_statusFilter == entry.key ? 'outline:2px solid currentColor;' : 'opacity:0.65;'}';
      chip.onClick.listen((_) {
        _statusFilter = entry.key;
        _guard(() async {
          await _loadDocs();
          _rerender(host, user);
        });
      });
      bar.append(chip);
    }
    final spacer = _el('span')..style.cssText = 'flex:1;';
    bar.append(spacer);
    final subBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: '+ Submission')
          ..style.cssText = 'font-size:0.8rem;';
    subBtn.onClick.listen((_) => _showDocForm(host, isSubmission: true));
    bar.append(subBtn);
    final refreshBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: '↻')
          ..style.cssText = 'font-size:0.8rem;';
    refreshBtn.onClick.listen((_) => _guard(() async {
          await _loadAllData();
          _rerender(host, user);
        }));
    bar.append(refreshBtn);
    if (!fpFocus) wrap.append(bar);

    // Body: docs list | right pane
    final body = _el('div', className: 'office-split')
      ..style.cssText = 'display:flex;flex:1;min-height:0;';

    // Left: doc list — collapsible to a strip; hidden entirely in
    // flatplan focus mode (the canvas gets the room instead).
    if (!fpFocus) {
      if (_pubListCollapsed) {
        final strip = _el('div', className: 'office-list-col')
          ..style.cssText =
              'width:34px;flex-shrink:0;border-right:1px solid rgba(0,0,0,0.12);'
              'display:flex;flex-direction:column;align-items:center;gap:0.5rem;padding:0.5rem 0;';
        final exp = _el('button', text: '»')
          ..style.cssText =
              'border:none;background:transparent;cursor:pointer;font-size:1rem;opacity:0.6;';
        exp.title = 'Show document list';
        exp.onClick.listen((_) {
          _pubListCollapsed = false;
          _rerender(host, user);
        });
        strip.append(exp);
        strip.append(_el('span', text: '${_docs.length}')
          ..style.cssText =
              'font-size:0.68rem;opacity:0.5;writing-mode:vertical-rl;');
        body.append(strip);
      } else {
        final list = _el('div', className: 'office-list-col')
          ..style.cssText =
              'width:300px;flex-shrink:0;border-right:1px solid rgba(0,0,0,0.12);display:flex;flex-direction:column;min-height:0;';
        final listHead = _el('div')
          ..style.cssText =
              'display:flex;align-items:center;gap:0.4rem;padding:0.4rem 0.6rem;'
              'border-bottom:1px solid rgba(0,0,0,0.08);flex-shrink:0;';
        listHead.append(_el('span', text: 'Documents')
          ..style.cssText = 'flex:1;font-size:0.78rem;opacity:0.7;');
        final colBtn = _el('button', text: '«')
          ..style.cssText =
              'border:none;background:transparent;cursor:pointer;font-size:0.95rem;opacity:0.55;';
        colBtn.title = 'Collapse document list';
        colBtn.onClick.listen((_) {
          _pubListCollapsed = true;
          _rerender(host, user);
        });
        listHead.append(colBtn);
        list.append(listHead);
        final listBody = _el('div')
          ..style.cssText = 'flex:1;overflow-y:auto;padding:0.5rem;min-height:0;';
        for (final d in _docs) {
          listBody.append(_docRow(d));
        }
        if (_docs.isEmpty) {
          listBody.append(_el('p', text: 'No documents in this filter.')
            ..style.cssText = 'opacity:0.6;font-size:0.85rem;padding:0.5rem;');
        }
        list.append(listBody);
        body.append(list);
      }
    }

    // Right pane
    final right = _el('div')
      ..style.cssText =
          'flex:1;display:flex;flex-direction:column;min-width:0;min-height:0;';
    if (!fpFocus) right.append(_rightTabs());
    if (_rightTab == 'editor') {
      right.append(_editorPane());
    } else if (_rightTab == 'flatplan') {
      right.append(_flatplanPane());
    } else {
      right.append(_assemblyPane());
    }
    body.append(right);
    wrap.append(body);

    host.append(wrap);
    host.style.height = '100vh';
    (document.body as HTMLElement).style.height = '100vh';
    (document.body as HTMLElement).style.margin = '0';
    (document.documentElement as HTMLElement).style.height = '100%';
  }

  /// Banner shown when the active view's data failed to load — offers
  /// a retry instead of letting stale/empty data pose as reality.
  HTMLElement _errorStrip(String err) {
    final strip = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.75rem;flex-wrap:wrap;'
          'padding:0.45rem 1.25rem;font-size:0.82rem;'
          'background:rgba(178,34,34,0.08);border-bottom:1px solid rgba(178,34,34,0.25);color:#7a1f1f;';
    strip.append(_el('span',
        text: 'Couldn\'t load this view — $err'));
    final retry = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Retry')
      ..style.cssText = 'font-size:0.78rem;';
    retry.onClick.listen((_) => _guard(() async {
          _status('Loading…');
          try {
            await _loadViewData();
          } finally {
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }
        }));
    strip.append(retry);
    return strip;
  }

  void _rerender(HTMLElement host, Map<String, dynamic> user) {
    host.textContent = '';
    try {
      _renderShell(host, user);
    } catch (e, st) {
      TrellisLogger.error('Office render failed', e, st);
      host.append(_el('div',
              text: 'Something went wrong rendering this view.\n\n$e',
              className: 'office-shell')
        ..style.cssText =
            'padding:2rem;color:crimson;font-family:monospace;font-size:0.8rem;white-space:pre-wrap;');
    }
  }

  static String _inputStyle() =>
      'padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.20);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;';

  // ---------- view switcher ----------

  HTMLElement _viewTabs() {
    final tabs = _el('div', className: 'office-tabs')
      ..style.cssText =
          'display:flex;gap:0.25rem;padding:0.5rem 1.25rem 0;border-bottom:1px solid rgba(0,0,0,0.12);';
    for (final t in _moduleTabs) {
      final active = _view == t.$1;
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm'
              '${active ? ' office-tab-active' : ''}',
          text: t.$2)
        ..style.cssText =
            'font-size:0.8rem;border-radius:6px 6px 0 0;${active ? 'background:rgba(0,0,0,0.09);' : 'opacity:0.6;'}';
      b.onClick.listen((_) => _guard(() async {
            _view = t.$1;
            _status('Loading…');
            try {
              await _loadViewData();
            } finally {
              _rerender(document.getElementById('app') as HTMLElement,
                  _lastUser!);
            }
          }));
      tabs.append(b);
    }
    return tabs;
  }

  /// Read the node's site-def for `office.modules` — the enabled
  /// top-level tabs. Entries are strings or `{id, roles: [...]}`
  /// objects; a roles list restricts the module to those user roles
  /// (e.g. ledger/shipments/subscribers are admin-only on BMH).
  /// Missing/empty config falls back to [_defaultModules]. A
  /// deep-linked or stale `_view` outside the enabled set falls back
  /// to the first enabled module.
  Future<void> _loadOfficeModules(Map<String, dynamic> user) async {
    try {
      final cfg = await _api.getJson('/site-config');
      // dashboard.apps lives under `site` in the merged site-config.
      _siteApps = (((cfg['site'] as Map?)?['dashboard'] as Map?)?['apps']
                  as Map?)
              ?.map((k, v) => MapEntry('$k', v)) ??
          const {};

      // Widgets resolve `tokens.*` style refs through StyleResolver —
      // re-register with the node's real design tokens (register()
      // overwrites the tokenless default from init).
      final siteData =
          (cfg['site'] as Map?)?.cast<String, dynamic>() ?? const {};
      final dt = siteData['designTokens'];
      locator.register<StyleResolver>(StyleResolver(
          designTokens:
              DesignTokens.fromJson(dt is Map ? dt.cast<String, dynamic>() : const {})));

      final office = (cfg['office'] as Map?)?.cast<String, dynamic>();
      final raw = office?['modules'] as List? ?? const [];
      final role = '${user['role'] ?? ''}'.toLowerCase();
      bool allowed(dynamic entry) {
        if (entry is! Map) return true;
        final roles = (entry['roles'] as List?)
                ?.map((e) => '$e'.toLowerCase())
                .toList() ??
            const <String>[];
        return roles.isEmpty || roles.contains(role);
      }

      String idOf(dynamic entry) =>
          entry is Map ? '${entry['id'] ?? ''}' : '$entry';
      String labelOf(dynamic entry, String id) {
        if (entry is Map && '${entry['title'] ?? ''}'.isNotEmpty) {
          return '${entry['title']}';
        }
        final app = _siteApps[id];
        final content = app is Map ? app['content'] : null;
        if (content is Map && '${content['title'] ?? ''}'.isNotEmpty) {
          return '${content['title']}';
        }
        return widgetRegistry[id]?.title ?? id;
      }

      bool isWidgetId(String id) =>
          _siteApps.containsKey(id) ||
          availableWidgets.containsKey(id) ||
          widgetRegistry.containsKey(id) ||
          bundledTemplates.containsKey(id);

      _widgetModuleIds.clear();
      _moduleLabels.clear();
      _moduleConfigs.clear();
      final mods = <String>{};
      for (final entry in raw.where(allowed)) {
        final id = idOf(entry);
        if (id.isEmpty) continue;
        final builtin = _viewDefs.any((d) => d.$1 == id);
        if (!builtin && !isWidgetId(id)) continue;
        mods.add(id);
        if (!builtin) _widgetModuleIds.add(id);
        _moduleLabels[id] = labelOf(entry, id);
        final ec = entry is Map ? entry['config'] : null;
        if (ec is Map) {
          _moduleConfigs[id] = ec.map((k, v) => MapEntry('$k', v));
        }
      }
      if (mods.isNotEmpty) {
        _officeModules = mods;
      } else if (raw.isEmpty) {
        _officeModules = _defaultModules;
      }
      _moduleTabs = _buildModuleTabs();
      if (_officeModules.isNotEmpty &&
          !_officeModules.contains(_view)) {
        _view = _moduleTabs.isNotEmpty
            ? _moduleTabs.first.$1
            : _viewDefs.first.$1;
      }
    } catch (_) {}
  }

  /// Ordered (id, label) tabs: built-in modules keep [_viewDefs]
  /// order; widget modules follow in site-config order.
  List<(String, String)> _buildModuleTabs() {
    if (_officeModules.isEmpty) {
      return [for (final d in _viewDefs) (d.$1, d.$2)];
    }
    return [
      for (final d in _viewDefs)
        if (_officeModules.contains(d.$1)) (d.$1, d.$2),
      for (final id in _widgetModuleIds)
        if (_officeModules.contains(id))
          (id, _moduleLabels[id] ?? widgetRegistry[id]?.title ?? id),
    ];
  }

  String _moduleLabel(String id) =>
      _moduleLabels[id] ?? widgetRegistry[id]?.title ?? id;

  /// Lazy-load whichever studio dataset the active view needs.
  /// Records failures in [_loadErrors] so the shell can show a retry
  /// banner instead of letting an empty list impersonate "no data".
  Future<void> _loadViewData() async {
    // Chat polls only while its tab is mounted; leaving it stops the
    // timer but keeps conversation state for a quick return.
    if (_view != 'chat') _resetChatDom();
    _loadErrors.remove(_view);
    try {
      if (_view == 'desk') {
        if (_notes.isEmpty) {
          await _loadNotes();
          if (_note == null && _notes.isNotEmpty) {
            await _loadNote('${_notes.first['slug']}');
          }
        }
        await _loadTasks();
      } else if (_view == 'meetings') {
        await _loadMeetings();
        if (_meeting == null && _meetings.isNotEmpty) {
          await _loadMeeting('${_meetings.first['slug']}');
        }
      } else if (_view == 'ledger') {
        await _loadLedger();
      } else if (_view == 'shipments') {
        await _loadShipments();
        if (_shipment == null && _shipments.isNotEmpty) {
          await _loadShipment('${_shipments.first['slug']}');
        }
      } else if (_view == 'subscribers') {
        await _loadSubscribers();
      } else if (_view == 'projects') {
        await _loadProjects();
        if (_project == null && _projects.isNotEmpty) {
          await _loadProject('${_projects.first['slug']}');
        }
      } else if (_view == 'events') {
        if (_eventSection == 'venues') {
          await _loadVenues();
          if (_venue == null && _venues.isNotEmpty) {
            await _loadVenue('${_venues.first['slug']}');
          }
        } else {
          await _loadEvents();
          await _loadVenues();
          if (_event == null && _events.isNotEmpty) {
            await _loadEvent('${_events.first['slug']}');
          }
        }
      } else if (_view == 'publication') {
        await _loadAllData();
      }
    } catch (e) {
      _loadErrors[_view] = '$e';
      rethrow;
    }
  }

  // ---------- desk (scratch pad) ----------

  HTMLElement _deskPane() {
    final wrap = _el('div')
      ..style.cssText =
          'flex:1;display:flex;flex-direction:column;min-height:0;';
    final tabs = _el('div')
      ..style.cssText =
          'display:flex;gap:0.4rem;padding:0.55rem 1rem 0;';
    for (final t in [
      ('notes', 'Notes'),
      ('calendar', 'Calendar'),
      ('tasks', 'Tasks'),
    ]) {
      final active = _deskTab == t.$1;
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: t.$2)
        ..style.cssText =
            'font-size:0.78rem;${active ? 'outline:2px solid currentColor;' : 'opacity:0.65;'}';
      b.onClick.listen((_) {
        _deskTab = t.$1;
        if (t.$1 == 'calendar' && !_calLoaded && !_calLoading) {
          _guard(_loadCalendar);
        }
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
      tabs.append(b);
    }
    wrap.append(tabs);
    wrap.append(switch (_deskTab) {
      'calendar' => _deskCalendar(),
      'tasks' => _tasksPane(),
      _ => _deskNotesPane(),
    });
    return wrap;
  }

  HTMLElement _deskNotesPane() {
    final pane = _el('div', className: 'office-split')
      ..style.cssText = 'flex:1;display:flex;min-height:0;';

    // Note list
    final list = _el('div', className: 'office-list-col')
      ..style.cssText =
          'width:280px;flex-shrink:0;border-right:1px solid rgba(0,0,0,0.12);overflow-y:auto;padding:0.5rem;';
    final newBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: '+ Note')
          ..style.cssText = 'font-size:0.78rem;width:100%;margin-bottom:0.5rem;';
    newBtn.onClick.listen((_) => _guard(() async {
          // Notes require a non-empty body (PUT can't empty one
          // either) — seed the blank rich-text paragraph.
          final data = await _api.postJson('/studio/notes', body: {
            'title': '',
            'body': '<p><br></p>',
          });
          final slug = '${(data['note'] as Map?)?['slug'] ?? ''}';
          await _loadNotes();
          if (slug.isNotEmpty) await _loadNote(slug);
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    list.append(newBtn);
    for (final n in _notes) {
      list.append(_noteRow(n));
    }
    if (_notes.isEmpty) {
      list.append(_el('p', text: 'No notes yet — start a scratch pad.')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;padding:0.5rem;');
    }
    pane.append(list);

    // Note editor
    final editor = _el('div')
      ..style.cssText =
          'flex:1;overflow-y:auto;padding:1rem 1.25rem;display:flex;flex-direction:column;';
    final n = _note;
    if (n == null) {
      editor.append(_el('p', text: 'Select a note, or create one.')
        ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      pane.append(editor);
      return pane;
    }

    final slug = '${n['slug']}';
    final titleInput = document.createElement('input') as HTMLInputElement
      ..value = '${n['title'] ?? ''}'
      ..placeholder = 'Title (optional)'
      ..style.cssText =
          '${_inputStyle()}font-size:1.05rem;font-weight:600;width:100%;margin-bottom:0.5rem;';
    editor.append(titleInput);

    final meta = _el('div')
      ..style.cssText =
          'display:flex;gap:0.75rem;align-items:center;margin-bottom:0.75rem;font-size:0.8rem;';
    final pinLabel = _el('label')
      ..style.cssText = 'display:flex;gap:0.35rem;align-items:center;cursor:pointer;';
    final pinBox = document.createElement('input') as HTMLInputElement
      ..type = 'checkbox';
    pinBox.checked = n['pinned'] == true;
    pinLabel
      ..append(pinBox)
      ..append(_el('span', text: 'Pinned'));
    meta.append(pinLabel);
    meta.append(_el('span',
            text: 'updated ${_fmtStamp('${n['updated_at']}')}')
        ..style.cssText = 'opacity:0.6;');
    editor.append(meta);

    final bodyWrap = _richEditor('body', 'Body', '${n['body'] ?? ''}', 320,
        format: 'md');
    editor.append(bodyWrap);

    final actions = _el('div')
      ..style.cssText =
          'display:flex;gap:0.5rem;margin-top:0.75rem;';
    void act(String label, Future<void> Function() fn,
        {bool danger = false}) {
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: label)
        ..style.cssText =
            'font-size:0.82rem;${danger ? 'color:crimson;' : ''}';
      b.onClick.listen((_) => _guard(fn));
      actions.append(b);
    }

    act('Save', () async {
      // Notes can't be emptied server-side — keep the blank-paragraph
      // floor so clearing the editor doesn't 422.
      var noteBody = _richValue(bodyWrap, 'body');
      if (noteBody.trim().isEmpty) noteBody = '<p><br></p>';
      await _api.putJson('/studio/notes/$slug', body: {
        'title': titleInput.value.trim(),
        'body': noteBody,
        'pinned': pinBox.checked,
      });
      await _loadNotes();
      await _loadNote(slug);
      _status('Note saved.');
      _rerender(document.getElementById('app') as HTMLElement,
          _lastUser!);
    });
    act('Delete', () async {
      if (!window.confirm('Delete this note? Its contents are gone for good.')) return;
      await _api.delete('/studio/notes/$slug');
      _note = null;
      await _loadNotes();
      if (_notes.isNotEmpty) await _loadNote('${_notes.first['slug']}');
      _status('Note deleted.');
      _rerender(document.getElementById('app') as HTMLElement,
          _lastUser!);
    }, danger: true);
    editor.append(actions);
    pane.append(editor);
    return pane;
  }

  HTMLElement _noteRow(Map<String, dynamic> n) {
    final slug = '${n['slug']}';
    final selected = slug == '${_note?['slug']}';
    final preview = ('${n['body'] ?? ''}')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final label = ('${n['title'] ?? ''}').isNotEmpty
        ? '${n['title']}'
        : (preview.isEmpty ? '(empty note)' : preview);
    final row = _el('button')
      ..style.cssText =
          'display:block;width:100%;text-align:left;font:inherit;color:inherit;background:transparent;border:none;padding:0.55rem 0.65rem;border-radius:8px;cursor:pointer;margin-bottom:2px;${selected ? 'background:rgba(0,0,0,0.08);' : ''}${n['pinned'] == true ? 'border-left:3px solid currentColor;' : ''}';
    row.onClick.listen((_) {
      _guard(() async {
        await _loadNote(slug);
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
    });
    row
      ..append(_el('div',
              text: '${n['pinned'] == true ? '📌 ' : ''}$label')
        ..style.cssText =
            'font-size:0.85rem;font-weight:600;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;')
      ..append(_el('div', text: _fmtStamp('${n['updated_at']}'))
        ..style.cssText = 'font-size:0.7rem;opacity:0.55;margin-top:2px;');
    return row;
  }

  // ---------- desk calendar ----------

  Future<void> _loadCalendar() async {
    _calLoading = true;
    _calError = null;
    try {
      final data = await _api.getJson('/studio/calendar');
      _calEvents = ((data['events'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      _calFeeds = ((data['feeds'] as List?) ?? const [])
          .map((e) => '$e')
          .toList();
      _calLoaded = true;
    } catch (e) {
      _calError = '$e';
      _status('Calendar load failed: $e', true);
    }
    _calLoading = false;
    // Re-render so the pane leaves the "Loading…" state — success shows
    // the grid, failure shows the error + retry instead of spinning.
    final host = document.getElementById('app') as HTMLElement?;
    if (host != null && _view == 'desk') {
      _rerender(host, _lastUser!);
    }
  }

  /// Day key 'YYYY-M-D' in local time for grouping events.
  static String _calDayKey(DateTime d) =>
      '${d.year}-${d.month}-${d.day}';

  static String _calDayKeyOf(dynamic start) {
    final s = '$start';
    // All-day dates arrive as YYYY-MM-DD; timed events as ISO.
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(s);
    if (m != null && !s.contains('T')) {
      return '${int.parse(m[1]!)}-${int.parse(m[2]!)}-${int.parse(m[3]!)}';
    }
    final dt = DateTime.tryParse(s)?.toLocal();
    if (dt == null) return '';
    return _calDayKey(dt);
  }

  Map<String, List<Map<String, dynamic>>> _calByDay() {
    final map = <String, List<Map<String, dynamic>>>{};
    for (final e in _calEvents) {
      final k = _calDayKeyOf(e['start']);
      if (k.isEmpty) continue;
      map.putIfAbsent(k, () => []).add(e);
    }
    for (final l in map.values) {
      l.sort((a, b) {
        final ad = '${a['start']}'.contains('T') ? 0 : 1;
        final bd = '${b['start']}'.contains('T') ? 0 : 1;
        if (ad != bd) return ad - bd;
        return '${a['start']}'.compareTo('${b['start']}');
      });
    }
    return map;
  }

  static const _calKindColor = {
    'task': '#2e7d32',
    'meeting': '#1565c0',
    'feed': '#6a1b9a',
    'issue-due': '#8a6d1d',
    'issue-release': '#3f3f46',
  };

  static const _calKindIcon = {
    'task': '✓',
    'meeting': '◷',
    'feed': '✦',
    'issue-due': '◔',
    'issue-release': '❑',
  };

  HTMLElement _deskCalendar() {
    final pane = _el('div')
      ..style.cssText =
          'flex:1;overflow-y:auto;padding:1.25rem;display:flex;flex-direction:column;align-items:center;';
    final col = _el('div')
      ..style.cssText = 'width:100%;max-width:880px;';

    if (!_calLoaded && !_calLoading && _calError == null) {
      _guard(_loadCalendar);
    }

    // Toolbar: month nav + today + feed subscribe
    final bar = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.5rem;margin-bottom:0.75rem;flex-wrap:wrap;';
    void navMonth(int delta) {
      _calMonth = DateTime(_calMonth.year, _calMonth.month + delta);
      _rerender(document.getElementById('app') as HTMLElement,
          _lastUser!);
    }

    final prev = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '‹')
      ..style.cssText = 'font-size:0.9rem;padding:0.15rem 0.6rem;';
    prev.onClick.listen((_) => navMonth(-1));
    final next = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '›')
      ..style.cssText = 'font-size:0.9rem;padding:0.15rem 0.6rem;';
    next.onClick.listen((_) => navMonth(1));
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    bar
      ..append(prev)
      ..append(_el('span',
              text: '${months[_calMonth.month - 1]} ${_calMonth.year}')
        ..style.cssText = 'font-weight:700;min-width:150px;text-align:center;')
      ..append(next);
    final todayBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Today')
      ..style.cssText = 'font-size:0.75rem;';
    todayBtn.onClick.listen((_) {
      final n = DateTime.now();
      _calMonth = DateTime(n.year, n.month);
      _calSelected = DateTime(n.year, n.month, n.day);
      _rerender(document.getElementById('app') as HTMLElement,
          _lastUser!);
    });
    bar.append(todayBtn);
    bar.append(_el('span')..style.cssText = 'flex:1;');
    final addFeed = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Add calendar…')
      ..style.cssText = 'font-size:0.75rem;';
    addFeed.title =
        'Subscribe to an online calendar (Google, Apple, or any published .ics/iCal feed)';
    addFeed.onClick.listen((_) => _guard(() async {
          var url = (window.prompt(
                  'Calendar feed URL (iCal/.ics — e.g. a Google "secret address in iCal format")',
                  '') ?? '')
              .trim();
          if (url.isEmpty) return;
          // webcal:// is the calendar-app scheme — fetch as https.
          if (url.startsWith('webcal://')) {
            url = 'https://${url.substring(9)}';
          }
          await _api.putJson('/studio/calendar/feeds',
              body: {'add': url});
          _status('Calendar added.');
          await _loadCalendar();
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    bar.append(addFeed);
    col.append(bar);

    // Subscribed feeds
    if (_calFeeds.isNotEmpty) {
      final feeds = _el('div')
        ..style.cssText =
            'display:flex;gap:0.4rem;flex-wrap:wrap;margin-bottom:0.75rem;';
      for (final f in _calFeeds) {
        final chip = _el('span')
          ..style.cssText =
              'display:inline-flex;align-items:center;gap:0.3rem;font-size:0.72rem;border:1px solid rgba(0,0,0,0.20);border-radius:10px;padding:0.1rem 0.35rem 0.1rem 0.55rem;';
        chip.append(_el('span',
            text: Uri.tryParse(f)?.host.isNotEmpty == true
                ? Uri.parse(f).host
                : f));
        final rm = _el('button', text: '✕')
          ..style.cssText =
              'border:none;background:none;cursor:pointer;font-size:0.65rem;opacity:0.6;padding:0;';
        rm.onClick.listen((_) => _guard(() async {
              await _api.putJson('/studio/calendar/feeds',
                  body: {'remove': f});
              await _loadCalendar();
              _rerender(document.getElementById('app') as HTMLElement,
                  _lastUser!);
            }));
        chip.append(rm);
        feeds.append(chip);
      }
      col.append(feeds);
    }

    if (_calLoading) {
      col.append(_el('p', text: 'Loading calendar…')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;');
      pane.append(col);
      return pane;
    }
    if (!_calLoaded && _calError != null) {
      final err = _el('div')
        ..style.cssText =
            'display:flex;align-items:center;gap:0.6rem;margin-top:1rem;';
      err.append(_el('span', text: 'Calendar failed to load: $_calError')
        ..style.cssText = 'font-size:0.82rem;color:crimson;');
      final retry = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: 'Retry')
        ..style.cssText = 'font-size:0.78rem;';
      retry.onClick.listen((_) => _guard(_loadCalendar));
      err.append(retry);
      col.append(err);
      pane.append(col);
      return pane;
    }

    // Month grid
    final byDay = _calByDay();
    final year = _calMonth.year;
    final month = _calMonth.month;
    final first = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    // Monday-first offset: DateTime.weekday 1=Mon..7=Sun
    final lead = first.weekday - 1;
    final total = lead + daysInMonth;
    final cells = (total / 7).ceil() * 7;
    final todayKey = _calDayKey(DateTime.now());

    final grid = _el('div')
      ..style.cssText =
          'display:grid;grid-template-columns:repeat(7,1fr);gap:3px;margin-bottom:0.9rem;';
    for (final d in ['M', 'T', 'W', 'T', 'F', 'S', 'S']) {
      grid.append(_el('div', text: d)
        ..style.cssText =
            'font-size:0.68rem;font-weight:700;text-align:center;opacity:0.5;padding:0.15rem 0;');
    }
    for (var i = 0; i < cells; i++) {
      final dayNum = i - lead + 1;
      final inMonth = dayNum >= 1 && dayNum <= daysInMonth;
      final date = inMonth ? DateTime(year, month, dayNum) : null;
      final key = date == null ? '' : _calDayKey(date);
      final evs = key.isEmpty ? const <Map<String, dynamic>>[] : (byDay[key] ?? const []);
      final isToday = key == todayKey;
      final isSel = date != null && key == _calDayKey(_calSelected);
      final cell = _el('button')
        ..style.cssText =
            'display:block;width:100%;text-align:left;font:inherit;color:inherit;background:transparent;border:none;min-height:64px;border:1px solid ${isSel ? '#3f3f46' : 'rgba(0,0,0,0.15)'};border-radius:6px;padding:2px 4px;font-size:0.72rem;${inMonth ? '' : 'opacity:0.35;'}${isToday ? 'background:rgba(122,74,33,0.10);' : ''}cursor:pointer;';
      if (date != null) {
        cell.onClick.listen((_) {
          _calSelected = DateTime(year, month, dayNum);
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        });
      }
      cell.append(_el('div', text: inMonth ? '$dayNum' : '')
        ..style.cssText =
            'font-weight:${isToday ? '700' : '400'};${isToday ? 'color:#3f3f46;' : ''}');
      for (final ev in evs.take(2)) {
        final kind = '${ev['kind']}';
        final chip = _el('div',
            text:
                '${_calKindIcon[kind] ?? '•'} ${ev['title'] ?? ''}')
          ..style.cssText =
              'font-size:0.62rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;color:${_calKindColor[kind] ?? '#555'};';
        cell.append(chip);
      }
      if (evs.length > 2) {
        cell.append(_el('div', text: '+${evs.length - 2} more')
          ..style.cssText = 'font-size:0.6rem;opacity:0.55;');
      }
      grid.append(cell);
    }
    col.append(grid);

    // Selected day events
    final selKey = _calDayKey(_calSelected);
    final selEvs = byDay[selKey] ?? const <Map<String, dynamic>>[];
    col.append(_el('div',
            text: '${_calSelected.month}/${_calSelected.day}/${_calSelected.year} — ${selEvs.length} event${selEvs.length == 1 ? '' : 's'}')
        ..style.cssText = 'font-size:0.85rem;font-weight:700;margin-bottom:0.4rem;');
    if (selEvs.isEmpty) {
      col.append(_el('p', text: 'Nothing scheduled this day.')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;');
    }
    for (final ev in selEvs) {
      final kind = '${ev['kind']}';
      final start = '${ev['start']}';
      final time = !('${ev['all_day']}' == true || !start.contains('T'))
          ? _calTimeLabel(start)
          : '';
      final row = _el('div')
        ..style.cssText =
            'display:flex;gap:0.55rem;align-items:baseline;padding:0.4rem 0.6rem;border-bottom:1px solid rgba(0,0,0,0.07);font-size:0.85rem;';
      row.append(_el('span', text: _calKindIcon[kind] ?? '•')
        ..style.cssText = 'color:${_calKindColor[kind] ?? '#555'};');
      row
        ..append(_el('span',
                text: '${ev['title'] ?? 'Event'}${time.isEmpty ? '' : ' · $time'}')
          ..style.cssText = 'flex:1;')
        ..append(_el('span', text: kind)
          ..style.cssText =
              'font-size:0.68rem;opacity:0.55;border:1px solid rgba(0,0,0,0.18);border-radius:8px;padding:0.05rem 0.4rem;');
      final ownerName = '${ev['owner_name'] ?? ''}';
      if (kind == 'task' && ownerName.isNotEmpty) {
        row.append(_el('span', text: ownerName)
          ..style.cssText =
              'font-size:0.68rem;font-weight:600;opacity:0.7;');
      }
      col.append(row);
    }
    pane.append(col);
    return pane;
  }

  static String _calTimeLabel(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return '';
    final hh = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm${dt.hour < 12 ? 'a' : 'p'}';
  }

  // ---------- tasks ----------

  /// Full-pane host for a widget-backed office module (schedule
  /// calendar, availability editor, treatment notes…). Resolution
  /// mirrors OpaWidgetView: `availableWidgets` renderer → dashboard
  /// app config (`template` + data endpoints) → bare template key.
  HTMLElement _widgetPane(String widgetId) {
    final pane = _el('div')
      ..style.cssText =
          'flex:1;display:flex;flex-direction:column;min-height:0;';
    final host = _el('div')
      ..style.cssText =
          'flex:1;min-height:0;overflow:auto;padding:0.75rem;';
    pane.append(host);
    try {
      // interval 0 = no auto-poll (same default as OPA widget tabs);
      // a module's `config.interval` can opt back in.
      final sized = <String, dynamic>{
        'width': '100%',
        'height': '100%',
        'interval': 0,
        ...?_moduleConfigs[widgetId],
      };
      final renderer = availableWidgets[widgetId]?['renderer'];
      if (renderer is Function) {
        host.append(renderer(sized) as HTMLElement);
      } else {
        final app = _siteApps[widgetId];
        Map<String, dynamic>? appConfig;
        if (app is Map) {
          appConfig = <String, dynamic>{};
          if (app['config'] is Map) {
            appConfig.addAll(
                (app['config'] as Map).cast<String, dynamic>());
          }
          if (app['content'] is Map) {
            appConfig.addAll(
                (app['content'] as Map).cast<String, dynamic>());
          }
          appConfig['_widgetId'] = widgetId;
        }
        final tpl = appConfig != null && appConfig['template'] != null
            ? <String, dynamic>{...appConfig, ...sized}
            : <String, dynamic>{
                'template': widgetId,
                ...sized,
                '_widgetId': widgetId,
              };
        host.append(initializeTemplateWidget(tpl));
      }
    } catch (e) {
      host.append(_el('p', text: 'Could not load $widgetId: $e')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;padding:1rem;');
    }
    return pane;
  }

  static const _taskScopes = [
    ('all', 'All'),
    ('today', 'Today'),
    ('upcoming', 'Upcoming'),
    ('done', 'Done'),
  ];

  HTMLElement _tasksPane() {
    final pane = _el('div')
      ..style.cssText =
          'flex:1;overflow-y:auto;padding:1.25rem;display:flex;flex-direction:column;align-items:center;';
    final col = _el('div')
      ..style.cssText = 'width:100%;max-width:680px;';

    // Add-task form
    final addRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;margin-bottom:0.75rem;';
    final textInput = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Add a task…'
      ..style.cssText = '${_inputStyle()}flex:1;';
    final dueInput = document.createElement('input') as HTMLInputElement
      ..type = 'date'
      ..style.cssText = _inputStyle();
    final addBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: 'Add')
          ..style.cssText = 'font-size:0.82rem;';
    Future<void> addTask() async {
      final text = textInput.value.trim();
      if (text.isEmpty) return;
      await _api.postJson('/studio/tasks', body: {
        'text': text,
        'due': dueInput.value.isEmpty ? null : dueInput.value,
      });
      textInput.value = '';
      dueInput.value = '';
      await _loadTasks();
      _rerender(document.getElementById('app') as HTMLElement,
          _lastUser!);
    }

    addBtn.onClick.listen((_) => _guard(addTask));
    textInput.onKeyDown.listen((e) {
      if (e.key == 'Enter') _guard(addTask);
    });
    addRow
      ..append(textInput)
      ..append(dueInput)
      ..append(addBtn);
    col.append(addRow);

    // Scope chips
    final chips = _el('div')
      ..style.cssText =
          'display:flex;gap:0.4rem;margin-bottom:0.75rem;flex-wrap:wrap;';
    for (final s in _taskScopes) {
      final active = _taskScope == s.$1;
      final chip = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: s.$2)
        ..style.cssText =
            'font-size:0.78rem;${active ? 'outline:2px solid currentColor;' : 'opacity:0.65;'}';
      chip.onClick.listen((_) => _guard(() async {
            _taskScope = s.$1;
            await _loadTasks();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      chips.append(chip);
    }
    col.append(chips);

    // Task rows
    if (_tasks.isEmpty) {
      col.append(_el('p',
              text: _taskScope == 'done'
                  ? 'Nothing done yet.'
                  : 'No tasks here — add one above.')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;');
    }
    for (final t in _tasks) {
      col.append(_taskRow(t));
    }
    pane.append(col);
    return pane;
  }

  HTMLElement _taskRow(Map<String, dynamic> t) {
    final slug = '${t['slug']}';
    final done = t['done'] == true;
    final row = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.6rem;padding:0.55rem 0.65rem;border-radius:8px;margin-bottom:2px;${done ? 'opacity:0.55;' : ''}';

    final box = document.createElement('input') as HTMLInputElement
      ..type = 'checkbox';
    box.checked = done;
    box.onChange.listen((_) => _guard(() async {
          await _api.putJson('/studio/tasks/$slug',
              body: {'done': box.checked});
          await _loadTasks();
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    row.append(box);

    final label = _el('span', text: '${t['text']}')
      ..style.cssText =
          'flex:1;font-size:0.9rem;${done ? 'text-decoration:line-through;' : ''}';
    row.append(label);

    final due = '${t['due'] ?? ''}';
    if (due.isNotEmpty) {
      final isToday = due == _todayStr();
      final isOverdue = !done && due.compareTo(_todayStr()) < 0;
      row.append(_el('span',
              text: isToday ? 'today' : _fmtDueDate(due))
        ..style.cssText =
            'font-size:0.72rem;${isOverdue ? 'color:crimson;font-weight:600;' : 'opacity:0.6;'}');
    }
    final list = '${t['list'] ?? ''}';
    if (list.isNotEmpty) {
      row.append(_el('span', text: list)
        ..style.cssText =
            'font-size:0.7rem;opacity:0.5;border:1px solid rgba(0,0,0,0.18);border-radius:10px;padding:0.05rem 0.5rem;');
    }

    final del = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '✕')
      ..style.cssText = 'font-size:0.7rem;opacity:0.6;';
    del.onClick.listen((_) => _guard(() async {
          if (!window.confirm('Delete this task?')) return;
          await _api.delete('/studio/tasks/$slug');
          await _loadTasks();
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    row.append(del);
    return row;
  }

  static String _todayStr() {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${n.year}-${two(n.month)}-${two(n.day)}';
  }

  static String _fmtDueDate(String iso) {
    // "2026-12-19" → "Dec 19"
    try {
      final d = DateTime.parse(iso);
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      return '${months[d.month - 1]} ${d.day}';
    } catch (_) {
      return iso;
    }
  }

  static String _fmtStamp(String ts) {
    // "2026-11-24 19:19:34" → "Nov 24, 19:19"
    try {
      final d = DateTime.parse(ts.replaceFirst(' ', 'T'));
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      String two(int v) => v.toString().padLeft(2, '0');
      return '${months[d.month - 1]} ${d.day}, ${two(d.hour)}:${two(d.minute)}';
    } catch (_) {
      return ts;
    }
  }

  // ---------- meetings ----------

  static const _meetScopes = [
    ('active', 'Upcoming'),
    ('past', 'Past'),
    ('all', 'All'),
  ];

  int _myUid() => (_lastUser?['id'] as num?)?.toInt() ?? 0;

  bool _canDeleteMeeting(Map<String, dynamic> m) {
    final role = '${_lastUser?['role'] ?? ''}';
    return '${m['created_by']}' == '$_myUid' ||
        role == 'admin' ||
        role == 'superAdmin';
  }

  HTMLElement _meetingsPane() {
    final pane = _el('div', className: 'office-split')
      ..style.cssText = 'flex:1;display:flex;min-height:0;';

    // Meeting list
    final list = _el('div', className: 'office-list-col')
      ..style.cssText =
          'width:280px;flex-shrink:0;border-right:1px solid rgba(0,0,0,0.12);overflow-y:auto;padding:0.5rem;';
    final newBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: '+ Meeting')
          ..style.cssText = 'font-size:0.78rem;width:100%;margin-bottom:0.5rem;';
    newBtn.onClick.listen((_) => _guard(() async {
          _meetingFormOpen = true;
          _meeting = null;
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    list.append(newBtn);
    // Scope chips
    final chips = _el('div')
      ..style.cssText =
          'display:flex;gap:0.3rem;margin-bottom:0.5rem;';
    for (final s in _meetScopes) {
      final active = _meetScope == s.$1;
      final chip = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: s.$2)
        ..style.cssText =
            'font-size:0.7rem;padding:0.1rem 0.5rem;${active ? 'outline:2px solid currentColor;' : 'opacity:0.6;'}';
      chip.onClick.listen((_) => _guard(() async {
            _meetScope = s.$1;
            await _loadMeetings();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      chips.append(chip);
    }
    list.append(chips);
    for (final m in _meetings) {
      list.append(_meetingRow(m));
    }
    if (_meetings.isEmpty) {
      list.append(_el('p',
              text: _meetScope == 'past'
                  ? 'No past meetings.'
                  : 'No meetings scheduled — plan the next one.')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;padding:0.5rem;');
    }
    pane.append(list);

    // Detail / create form
    final detail = _el('div')
      ..style.cssText =
          'flex:1;overflow-y:auto;padding:1rem 1.25rem;';
    if (_meetingFormOpen) {
      detail.append(_meetingForm());
    } else {
      detail.append(_meetingDetail());
    }
    pane.append(detail);
    return pane;
  }

  HTMLElement _meetingRow(Map<String, dynamic> m) {
    final slug = '${m['slug']}';
    final selected = slug == '${_meeting?['slug']}' && !_meetingFormOpen;
    final status = '${m['status'] ?? 'planning'}';
    final when = '${m['scheduled_start'] ?? ''}';
    final subtitle = status == 'planning' && when.isEmpty
        ? 'polling for a time · ${((m['slots'] as List?) ?? const []).length} slots'
        : when.isNotEmpty
            ? _fmtSlot(when)
            : status;
    final row = _el('button')
      ..style.cssText =
          'display:block;width:100%;text-align:left;font:inherit;color:inherit;background:transparent;border:none;padding:0.55rem 0.65rem;border-radius:8px;cursor:pointer;margin-bottom:2px;${selected ? 'background:rgba(0,0,0,0.08);' : ''}';
    row.onClick.listen((_) {
      _guard(() async {
        _meetingFormOpen = false;
        await _loadMeeting(slug);
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
    });
    row
      ..append(_el('div', text: '${m['title'] ?? '(untitled)'}')
        ..style.cssText =
            'font-size:0.88rem;font-weight:600;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;')
      ..append(_el('div',
              text: '$subtitle · ${_meetStatusName(status)}')
        ..style.cssText = 'font-size:0.72rem;opacity:0.6;margin-top:2px;');
    return row;
  }

  String _meetStatusName(String s) => switch (s) {
        'scheduled' => 'scheduled',
        'held' => 'held',
        'cancelled' => 'cancelled',
        _ => 'planning',
      };

  // ---------- meeting create form ----------

  bool _meetingFormOpen = false;

  HTMLElement _meetingForm() {
    final form = _el('div')
      ..style.cssText = 'max-width:560px;';
    form.append(_el('h3', text: 'New meeting')
      ..style.cssText = 'margin:0 0 0.75rem;font-size:1rem;');

    final titleInput = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Meeting title (e.g. Weekly sync)'
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.75rem;';
    form.append(titleInput);

    form.append(_el('div', text: 'Proposed times — members vote yes / maybe / no:')
      ..style.cssText = 'font-size:0.82rem;font-weight:600;margin-bottom:0.4rem;');
    final slotRows = _el('div')
      ..style.cssText = 'display:flex;flex-direction:column;gap:0.4rem;margin-bottom:0.4rem;';
    final slotInputs = <HTMLInputElement>[];

    void addSlotRow() {
      final row = _el('div')
        ..style.cssText = 'display:flex;gap:0.4rem;align-items:center;';
      final inp = document.createElement('input') as HTMLInputElement
        ..type = 'datetime-local'
        ..style.cssText = _inputStyle();
      slotInputs.add(inp);
      final rm = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: '✕')
        ..style.cssText = 'font-size:0.7rem;opacity:0.6;';
      rm.onClick.listen((_) {
        slotInputs.remove(inp);
        row.remove();
      });
      row
        ..append(inp)
        ..append(rm);
      slotRows.append(row);
    }

    addSlotRow();
    addSlotRow();
    addSlotRow();
    form.append(slotRows);
    final addSlotBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: '+ Add a time')
          ..style.cssText = 'font-size:0.78rem;margin-bottom:0.9rem;';
    addSlotBtn.onClick.listen((_) => addSlotRow());
    form.append(addSlotBtn);

    form.append(_el('div',
            text: '—or schedule for an exact time (no poll):')
        ..style.cssText = 'font-size:0.82rem;font-weight:600;margin-bottom:0.4rem;');
    final exactInput = document.createElement('input') as HTMLInputElement
      ..type = 'datetime-local'
      ..style.cssText = _inputStyle();
    form.append(exactInput);
    form.append(_el('p',
            text: 'If an exact time is set it wins; otherwise the meeting '
                'opens as a poll over the proposed times.')
        ..style.cssText = 'font-size:0.75rem;opacity:0.55;margin:0.4rem 0 0.9rem;');

    final createBtn =
        _el('button', className: 'trellis-btn', text: 'Create meeting')
          ..style.cssText = 'font-size:0.85rem;';
    createBtn.onClick.listen((_) => _guard(() async {
          final title = titleInput.value.trim();
          if (title.isEmpty) {
            _status('Give the meeting a title.', true);
            return;
          }
          final slots = slotInputs
              .map((i) => i.value)
              .where((v) => v.isNotEmpty)
              .toList();
          final body = <String, dynamic>{'title': title};
          if (exactInput.value.isNotEmpty) {
            body['scheduled_start'] = exactInput.value;
          }
          if (slots.isNotEmpty) body['slots'] = slots;
          // Title-only is fine — opens as a planning meeting; times
          // can be proposed or scheduled later from the detail view.
          final data = await _api.postJson('/studio/meetings', body: body);
          final slug = '${(data['meeting'] as Map?)?['slug'] ?? ''}';
          _meetingFormOpen = false;
          await _loadMeetings();
          if (slug.isNotEmpty) await _loadMeeting(slug);
          _status('Meeting created.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    form.append(createBtn);
    return form;
  }

  // ---------- meeting detail ----------

  HTMLElement _meetingDetail() {
    final detail = _el('div');
    final m = _meeting;
    if (m == null) {
      detail.append(_el('p',
              text: _meetings.isEmpty
                  ? 'No meetings in this view — create one.'
                  : 'Select a meeting, or create a new one.')
        ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      return detail;
    }

    final slug = '${m['slug']}';
    final status = '${m['status'] ?? 'planning'}';

    // Header
    final head = _el('div')
      ..style.cssText =
          'display:flex;align-items:baseline;gap:0.75rem;flex-wrap:wrap;margin-bottom:0.25rem;';
    head.append(_el('h2', text: '${m['title'] ?? '(untitled)'}')
      ..style.cssText = 'margin:0;font-size:1.15rem;');
    head.append(_el('span', text: _meetStatusName(status))
      ..style.cssText =
          'font-size:0.75rem;font-weight:600;opacity:0.75;border:1px solid rgba(0,0,0,0.25);border-radius:10px;padding:0.1rem 0.55rem;');
    detail.append(head);
    detail.append(_el('div',
            text:
                'by ${m['created_by_name'] ?? '—'} · updated ${_fmtStamp('${m['updated_at']}')}')
        ..style.cssText = 'font-size:0.78rem;opacity:0.6;margin-bottom:1rem;');

    // Time section
    final when = '${m['scheduled_start'] ?? ''}';
    if (status == 'planning' || when.isEmpty) {
      final slots = (m['slots'] as List?) ?? const [];
      if (slots.isNotEmpty) {
        detail.append(_el('div', text: 'Proposed times — tap your answer:')
          ..style.cssText =
              'font-size:0.85rem;font-weight:600;margin-bottom:0.5rem;');
        for (var i = 0; i < slots.length; i++) {
          detail.append(_slotRow(slug, i, slots[i] as Map<String, dynamic>));
        }
        detail.append(_el('div')..style.cssText = 'height:0.75rem;');
      }

      // Pick-a-slot / custom time scheduler
      final sched = _el('div')
        ..style.cssText =
            'display:flex;gap:0.5rem;align-items:center;flex-wrap:wrap;margin-bottom:1rem;';
      final dtInput = document.createElement('input') as HTMLInputElement
        ..type = 'datetime-local'
        ..style.cssText = _inputStyle();
      final setBtn =
          _el('button', className: 'trellis-btn trellis-btn-sm', text: 'Set time')
            ..style.cssText = 'font-size:0.8rem;';
      setBtn.onClick.listen((_) => _guard(() async {
            if (dtInput.value.isEmpty) {
              _status('Pick a date and time first.', true);
              return;
            }
            await _api.putJson('/studio/meetings/$slug', body: {
              'scheduled_start': dtInput.value,
              'status': 'scheduled',
            });
            await _loadMeeting(slug);
            _status('Meeting scheduled.');
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      sched
        ..append(dtInput)
        ..append(setBtn);
      detail.append(sched);
    } else {
      detail.append(_el('div', text: 'When: ${_fmtSlot(when)}')
        ..style.cssText =
            'font-size:0.95rem;font-weight:600;margin-bottom:1rem;');
    }

    // Agenda + minutes — shared rich-text documents. Stored as markdown
    // (smaller, portable); legacy HTML content migrates on first save.
    final agendaWrap = _richEditor('agenda', 'Agenda',
        '${m['agenda'] ?? ''}', 110, format: 'md');
    detail.append(agendaWrap);
    detail.append(_el('div')..style.cssText = 'height:0.9rem;');
    final minutesWrap = _richEditor('minutes', 'Minutes',
        '${m['minutes'] ?? ''}', 130, format: 'md');
    detail.append(minutesWrap);

    // Absent members — checked = absent; saved with agenda/minutes.
    final absentWrap = _el('div')
      ..style.cssText =
          'margin-top:0.4rem;border:1px solid rgba(0,0,0,0.12);border-radius:8px;padding:0.55rem 0.7rem;';
    absentWrap.append(_el('div', text: 'Absent members')
      ..style.cssText =
          'font-size:0.8rem;font-weight:600;opacity:0.75;margin-bottom:0.35rem;');
    final absentIds = <int>{
      for (final a in ((m['absent'] as List?) ?? const []))
        if (a is Map && (a['id'] as num?) != null)
          (a['id'] as num).toInt(),
    };
    if (_meetingMembers.isEmpty) {
      absentWrap.append(_el('p', text: 'No members loaded.')
        ..style.cssText = 'font-size:0.78rem;opacity:0.6;');
    } else {
      final grid = _el('div')
        ..style.cssText =
            'display:flex;flex-wrap:wrap;gap:0.2rem 1rem;font-size:0.82rem;';
      for (final mem in _meetingMembers) {
        final uid = (mem['id'] as num?)?.toInt();
        if (uid == null) continue;
        final lbl = _el('label')
          ..style.cssText =
              'display:flex;align-items:center;gap:0.35rem;cursor:pointer;';
        final cb = document.createElement('input') as HTMLInputElement
          ..type = 'checkbox'
          ..checked = absentIds.contains(uid);
        cb.onChange.listen((_) {
          if (cb.checked) {
            absentIds.add(uid);
          } else {
            absentIds.remove(uid);
          }
        });
        lbl
          ..append(cb)
          ..append(_el('span', text: '${mem['name'] ?? 'member $uid'}'));
        grid.append(lbl);
      }
      absentWrap.append(grid);
    }
    detail.append(absentWrap);

    // Save agenda+minutes+absent
    final saveBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: 'Save agenda & minutes')
          ..style.cssText = 'font-size:0.8rem;margin-top:0.6rem;';
    saveBtn.onClick.listen((_) => _guard(() async {
          await _api.putJson('/studio/meetings/$slug', body: {
            'agenda': _richValue(agendaWrap, 'agenda'),
            'minutes': _richValue(minutesWrap, 'minutes'),
            'absent': [
              for (final uid in absentIds)
                {
                  'id': uid,
                  'name': _meetingMembers
                          .where((mm) =>
                              (mm['id'] as num?)?.toInt() == uid)
                          .map((mm) => '${mm['name'] ?? ''}')
                          .firstOrNull ??
                      'member $uid',
                },
            ],
          });
          await _loadMeeting(slug);
          _status('Saved.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    detail.append(saveBtn);

    // Lifecycle actions
    final actions = _el('div')
      ..style.cssText =
          'display:flex;gap:0.5rem;flex-wrap:wrap;margin-top:0.9rem;';
    void act(String label, Future<void> Function() fn,
        {bool danger = false}) {
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: label)
        ..style.cssText =
            'font-size:0.8rem;${danger ? 'color:crimson;' : ''}';
      b.onClick.listen((_) => _guard(fn));
      actions.append(b);
    }

    if (status != 'held') {
      act('Mark held', () async {
        await _api.putJson('/studio/meetings/$slug',
            body: {'status': 'held'});
        await _loadMeetings();
        await _loadMeeting(slug);
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
    }
    if (status == 'cancelled') {
      act('Reopen', () async {
        await _api.putJson('/studio/meetings/$slug',
            body: {'status': 'planning'});
        await _loadMeetings();
        await _loadMeeting(slug);
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
    } else {
      act('Cancel meeting', () async {
        await _api.putJson('/studio/meetings/$slug',
            body: {'status': 'cancelled'});
        await _loadMeetings();
        await _loadMeeting(slug);
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      }, danger: true);
    }
    if (_canDeleteMeeting(m)) {
      act('Delete', () async {
        if (!window.confirm('Delete this meeting?')) return;
        await _api.delete('/studio/meetings/$slug');
        _meeting = null;
        await _loadMeetings();
        _status('Meeting deleted.');
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      }, danger: true);
    }
    detail.append(actions);
    return detail;
  }

  /// Contenteditable rich-text field (OpaRichEditor markup + wiring).
  /// The synced hidden input carries the HTML on save. Stored bodies
  /// may be markdown (older/mobile-authored docs) — toHtml auto-detects
  /// and converts so the editor always shows rendered rich text; saves
  /// then persist HTML.
  HTMLElement _richEditor(String name, String label, String content,
      int minHeightPx,
      {String format = 'html', bool images = true}) {
    final wrap = _el('div');
    wrap.innerHTML = OpaRichEditor.field(label, name,
            html: format == 'html' ? OpaMarkdown.toHtml(content) : content,
            minHeightPx: minHeightPx,
            format: format)
        .toJS;
    OpaRichEditor.mount(
        wrap, onPickImage: images ? _pickRichImage : null);
    return wrap;
  }

  /// Image button for rich editors — picks a file, uploads to
  /// user-assets, resolves to the asset URL for insertImage.
  Future<String?> _pickRichImage() async {
    final input = document.createElement('input') as HTMLInputElement
      ..type = 'file'
      ..accept = 'image/*';
    final completer = Completer<String?>();
    input.onChange.listen((_) async {
      final file = input.files?.item(0);
      input.remove();
      if (file == null) {
        completer.complete(null);
        return;
      }
      // Not _guard — a busy app must not leave the completer pending
      // forever; always resolve and surface failures in the status bar.
      try {
        final raw = await _api.uploadFile('/assets/user', file, 'file');
        final data = (jsonDecode(raw) as Map).cast<String, dynamic>();
        final url = '${data['url'] ?? ''}';
        completer.complete(url.isEmpty ? null : url);
      } catch (e) {
        _status('Image upload failed: $e', true);
        completer.complete(null);
      }
    });
    document.body?.append(input);
    input.click();
    return completer.future;
  }

  String _richValue(HTMLElement wrap, String name) {
    final input = wrap.querySelector('input[name="$name"]');
    return formFieldValue(input) ?? '';
  }

  HTMLElement _slotRow(String slug, int index, Map<String, dynamic> slot) {
    final responses = (slot['responses'] as Map?) ?? const {};
    var yes = 0, maybe = 0, no = 0;
    String? myResponse;
    for (final entry in responses.entries) {
      final r = '${(entry.value as Map?)?['r'] ?? ''}';
      if (r == 'yes') yes++;
      if (r == 'maybe') maybe++;
      if (r == 'no') no++;
      if ('${entry.key}' == '$_myUid') myResponse = r;
    }

    final row = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.6rem;padding:0.5rem 0.65rem;border:1px solid rgba(0,0,0,0.12);border-radius:8px;margin-bottom:0.4rem;flex-wrap:wrap;';
    row.append(_el('span', text: _fmtSlot('${slot['start']}'))
      ..style.cssText = 'font-size:0.88rem;font-weight:600;min-width:130px;');
    row.append(_el('span',
            text: '✓$yes   ?$maybe   ✗$no')
        ..style.cssText = 'font-size:0.78rem;opacity:0.7;');

    // My vote buttons — tapping the active one clears it (server toggles).
    for (final v in [('yes', 'Yes'), ('maybe', 'Maybe'), ('no', 'No')]) {
      final active = myResponse == v.$1;
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: v.$2)
        ..style.cssText =
            'font-size:0.75rem;padding:0.15rem 0.55rem;${active ? 'outline:2px solid currentColor;font-weight:700;' : 'opacity:0.6;'}';
      b.onClick.listen((_) => _guard(() async {
            await _api.postJson('/studio/meetings/$slug/respond',
                body: {'slot': index, 'response': v.$1});
            await _loadMeeting(slug);
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      row.append(b);
    }

    // Pick this slot as the meeting time
    final pick = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Pick')
      ..style.cssText = 'font-size:0.75rem;margin-left:auto;';
    pick.title = 'Schedule the meeting for this time';
    pick.onClick.listen((_) => _guard(() async {
          await _api.putJson('/studio/meetings/$slug', body: {
            'scheduled_start': '${slot['start']}',
            'status': 'scheduled',
          });
          await _loadMeeting(slug);
          await _loadMeetings();
          _status('Meeting scheduled.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    row.append(pick);
    return row;
  }

  static String _fmtSlot(String iso) {
    // Accepts "YYYY-MM-DDTHH:MM" (datetime-local) or "YYYY-MM-DD HH:MM[:SS]"
    try {
      final d = DateTime.parse(iso.replaceFirst(' ', 'T'));
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      var h = d.hour % 12;
      if (h == 0) h = 12;
      final mm = d.minute.toString().padLeft(2, '0');
      final ap = d.hour < 12 ? 'AM' : 'PM';
      final day = d.weekday == DateTime.saturday || d.weekday == DateTime.sunday
          ? ' (weekend)'
          : '';
      return '${months[d.month - 1]} ${d.day}, $h:$mm $ap$day';
    } catch (_) {
      return iso;
    }
  }

  // ---------- ledger ----------

  static const _ledgerKinds = [
    ('income', 'Income'),
    ('expense', 'Expense'),
    ('contribution', 'Contribution'),
    ('inventory_in', 'Restock inventory'),
    ('inventory_out', 'Use inventory'),
    ('inventory_adjust', 'Stock adjustment'),
  ];

  static const _moneyKinds = {'income', 'expense', 'contribution'};

  static String _fmtMoney(int cents, {bool sign = false}) {
    final neg = cents < 0;
    final abs = cents.abs();
    final s = '\$${(abs / 100).toStringAsFixed(2)}';
    if (neg) return '-$s';
    return sign && cents > 0 ? '+$s' : s;
  }

  bool _canModerateEntry(Map<String, dynamic> e) {
    final role = '${_lastUser?['role'] ?? ''}';
    return '${e['created_by']}' == '$_myUid' ||
        role == 'admin' ||
        role == 'superAdmin';
  }

  String _ledgerKindLabel(String kind) => switch (kind) {
        'income' => 'Income',
        'expense' => 'Expense',
        'contribution' => 'Contribution',
        'inventory_in' => 'Restock',
        'inventory_out' => 'Used',
        'inventory_adjust' => 'Adjust',
        _ => kind,
      };

  HTMLElement _ledgerPane() {
    final pane = _el('div')
      ..style.cssText =
          'flex:1;overflow-y:auto;padding:1.25rem;display:flex;flex-direction:column;align-items:center;';
    final col = _el('div')
      ..style.cssText = 'width:100%;max-width:980px;';

    final head = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.5rem;margin-bottom:0.75rem;';
    head
      ..append(_el('strong', text: 'Ledger')
        ..style.cssText = 'font-size:1rem;')
      ..append(_el('span')..style.cssText = 'flex:1;')
      ..append(_helpBtn('ledger'));
    col.append(head);

    // Summary cards
    final s = _ledgerSummary ?? const {};
    final cards = _el('div')
      ..style.cssText =
          'display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:0.6rem;margin-bottom:1rem;';
    for (final c in [
      ('Income', _fmtMoney((s['income_cents'] as num?)?.toInt() ?? 0), false),
      ('Expenses', _fmtMoney((s['expense_cents'] as num?)?.toInt() ?? 0), false),
      ('Contributions', _fmtMoney((s['contribution_cents'] as num?)?.toInt() ?? 0), false),
      ('Net', _fmtMoney((s['net_cents'] as num?)?.toInt() ?? 0), true),
    ]) {
      final card = _el('div')
        ..style.cssText =
            'border:1px solid rgba(0,0,0,0.15);border-radius:10px;padding:0.7rem 0.9rem;';
      card
        ..append(_el('div', text: c.$1)
          ..style.cssText = 'font-size:0.72rem;opacity:0.6;margin-bottom:2px;')
        ..append(_el('div', text: c.$2)
          ..style.cssText =
              'font-size:1.25rem;font-weight:700;${c.$1 == 'Net' && (s['net_cents'] as num? ?? 0) < 0 ? 'color:crimson;' : ''}');
      cards.append(card);
    }
    col.append(cards);

    // Kind filter chips
    final chips = _el('div')
      ..style.cssText =
          'display:flex;gap:0.4rem;margin-bottom:0.75rem;flex-wrap:wrap;';
    for (final f in [('', 'All'), ..._ledgerKinds]) {
      final active = _ledgerKindFilter == f.$1;
      final chip = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: f.$2)
        ..style.cssText =
            'font-size:0.75rem;${active ? 'outline:2px solid currentColor;' : 'opacity:0.65;'}';
      chip.onClick.listen((_) => _guard(() async {
            _ledgerKindFilter = f.$1;
            await _loadLedger();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      chips.append(chip);
    }
    col.append(chips);

    // Date range + CSV export
    final range = _el('div')
      ..style.cssText =
          'display:flex;gap:0.45rem;align-items:center;margin-bottom:0.75rem;flex-wrap:wrap;';
    range.append(_el('span', text: 'from')
      ..style.cssText = 'font-size:0.75rem;opacity:0.6;');
    final fromInput = document.createElement('input') as HTMLInputElement
      ..type = 'date'
      ..value = _ledgerFrom
      ..style.cssText = '${_inputStyle()}width:140px;font-size:0.78rem;';
    fromInput.onChange.listen((_) => _guard(() async {
          _ledgerFrom = fromInput.value;
          await _loadLedger();
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    range.append(fromInput);
    range.append(_el('span', text: 'to')
      ..style.cssText = 'font-size:0.75rem;opacity:0.6;');
    final toInput = document.createElement('input') as HTMLInputElement
      ..type = 'date'
      ..value = _ledgerTo
      ..style.cssText = '${_inputStyle()}width:140px;font-size:0.78rem;';
    toInput.onChange.listen((_) => _guard(() async {
          _ledgerTo = toInput.value;
          await _loadLedger();
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    range.append(toInput);
    final csvBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Export CSV')
      ..style.cssText = 'font-size:0.75rem;margin-left:auto;';
    csvBtn.title = 'Download the listed entries as CSV';
    csvBtn.onClick.listen((_) => _ledgerExportCsv());
    range.append(csvBtn);
    final impBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Import CSV…')
      ..style.cssText = 'font-size:0.75rem;';
    impBtn.title = 'Import entries from a CSV (e.g. Stripe or Sheets export)';
    impBtn.onClick.listen((_) => _ledgerPickCsv());
    range.append(impBtn);
    col.append(range);

    // Entries + side column
    final split = _el('div')
      ..style.cssText = 'display:flex;gap:1rem;align-items:flex-start;flex-wrap:wrap;';

    // Entries list
    final list = _el('div')
      ..style.cssText = 'flex:1;min-width:320px;';
    if (_ledgerEntries.isEmpty) {
      list.append(_el('p', text: 'No entries yet — record the first one.')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;');
    }
    // Running net balance over the displayed entries, oldest → newest.
    final balances = <String, int>{};
    var run = 0;
    for (final e in _ledgerEntries.reversed) {
      final amt = (e['amount_cents'] as num?)?.toInt() ?? 0;
      run += switch ('${e['kind']}') {
        'income' || 'contribution' => amt,
        'expense' || 'inventory_in' => -amt,
        _ => 0,
      };
      balances['${e['slug']}'] = run;
    }
    for (final e in _ledgerEntries) {
      list.append(_ledgerRow(e, balances['${e['slug']}'] ?? 0));
    }
    split.append(list);

    // Right column: add form + inventory
    final side = _el('div')
      ..style.cssText =
          'width:320px;flex-shrink:0;border:1px solid rgba(0,0,0,0.12);border-radius:10px;padding:0.9rem;';
    side.append(_ledgerForm());
    side.append(_el('div')..style.cssText = 'height:1rem;');
    side.append(_ledgerStreams(s));
    side.append(_el('div')..style.cssText = 'height:1rem;');
    side.append(_inventoryPanel(s));
    split.append(side);
    col.append(split);
    pane.append(col);
    return pane;
  }

  HTMLElement _ledgerRow(Map<String, dynamic> e, int balanceCents) {
    final slug = '${e['slug']}';
    final kind = '${e['kind']}';
    final isMoney = _moneyKinds.contains(kind);
    final cents = (e['amount_cents'] as num?)?.toInt() ?? 0;
    final amountLabel = switch (kind) {
      'expense' => '-${_fmtMoney(cents)}',
      'inventory_in' => cents > 0 ? '-${_fmtMoney(cents)}' : '',
      _ => _fmtMoney(cents, sign: true),
    };
    final desc = isMoney
        ? ('${e['category'] ?? ''}'.isEmpty ? '—' : '${e['category']}')
        : '${e['item'] ?? ''}${e['qty'] != null ? ' · ${_fmtQty(e['qty'])} ${e['unit'] ?? ''}'.trim() : ''}';

    final row = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.6rem;padding:0.5rem 0.65rem;border-bottom:1px solid rgba(0,0,0,0.07);font-size:0.85rem;';
    row.append(_el('span', text: _fmtDate('${e['entry_date']}'))
      ..style.cssText = 'font-size:0.75rem;opacity:0.6;min-width:64px;');
    row.append(_el('span', text: _ledgerKindLabel(kind))
      ..style.cssText =
          'font-size:0.7rem;font-weight:600;border:1px solid rgba(0,0,0,0.20);border-radius:9px;padding:0.05rem 0.45rem;min-width:58px;text-align:center;');
    final flag = '${e['flag'] ?? ''}';
    if (flag.isNotEmpty) {
      row.append(_el('span', text: flag)
        ..style.cssText =
            'font-size:0.65rem;font-weight:700;color:crimson;border:1px solid crimson;border-radius:9px;padding:0.05rem 0.4rem;');
    }
    row
      ..append(_el('span', text: desc)
        ..style.cssText = 'flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;')
      ..append(_el('span',
              text: '${e['note'] ?? ''}'.isEmpty ? '' : '· ${e['note']}')
        ..style.cssText = 'font-size:0.75rem;opacity:0.55;max-width:180px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;')
      ..append(_el('span',
              text: amountLabel.isEmpty ? '' : amountLabel)
        ..style.cssText =
            'font-size:0.85rem;font-weight:600;min-width:70px;text-align:right;${kind == 'expense' || kind == 'inventory_in' ? 'color:crimson;' : ''}')
      ..append(_el('span', text: 'bal ${_fmtMoney(balanceCents)}')
        ..style.cssText =
            'font-size:0.68rem;opacity:0.5;min-width:76px;text-align:right;')
      ..append(_el('span', text: '${e['created_by_name'] ?? ''}')
        ..style.cssText = 'font-size:0.7rem;opacity:0.5;min-width:56px;');
    if (_canModerateEntry(e)) {
      final edit = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: '✎')
        ..style.cssText = 'font-size:0.65rem;opacity:0.55;padding:0.1rem 0.4rem;';
      edit.title = 'Edit entry';
      edit.onClick.listen((_) {
        _ledgerEditing = slug;
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
      row.append(edit);
      final del = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: '✕')
        ..style.cssText = 'font-size:0.65rem;opacity:0.55;padding:0.1rem 0.4rem;';
      del.onClick.listen((_) => _guard(() async {
            if (!window.confirm('Delete this ledger entry?')) return;
            await _api.delete('/studio/ledger/entries/$slug');
            await _loadLedger();
            _status('Entry deleted.');
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      row.append(del);
    }
    return row;
  }

  /// CSV export of the currently listed entries (oldest → newest).
  void _ledgerExportCsv() {
    String cell(dynamic v) {
      final t = '$v';
      return t.contains(',') || t.contains('"') || t.contains('\n')
          ? '"${t.replaceAll('"', '""')}"'
          : t;
    }

    final buf = StringBuffer(
        'date,kind,flag,category,item,qty,unit,amount_cents,note,recorded_by\n');
    for (final e in _ledgerEntries.reversed) {
      buf.writeAll([
        cell(e['entry_date']),
        cell(e['kind']),
        cell(e['flag']),
        cell(e['category']),
        cell(e['item']),
        cell(e['qty'] ?? ''),
        cell(e['unit']),
        cell(e['amount_cents'] ?? 0),
        cell(e['note']),
        cell(e['created_by_name']),
      ], ',');
      buf.write('\n');
    }
    final a = document.createElement('a') as HTMLAnchorElement
      ..href =
          'data:text/csv;charset=utf-8,' + Uri.encodeComponent(buf.toString())
      ..download =
          'ledger-${_ledgerFrom.isEmpty ? 'all' : _ledgerFrom}-to-${_ledgerTo.isEmpty ? 'date' : _ledgerTo}.csv';
    document.body?.append(a);
    a.click();
    a.remove();
    _status('CSV exported (${_ledgerEntries.length} entries).');
  }

  // ---------- ledger CSV import ----------

  /// Minimal RFC-4180-ish CSV parser (quoted fields, escaped quotes).
  static List<List<String>> _parseCsv(String text) {
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var inQ = false;
    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (inQ) {
        if (c == '"') {
          if (i + 1 < text.length && text[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            inQ = false;
          }
        } else {
          field.write(c);
        }
      } else if (c == '"') {
        inQ = true;
      } else if (c == ',') {
        row.add(field.toString());
        field.clear();
      } else if (c == '\n' || c == '\r') {
        if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
        row.add(field.toString());
        field.clear();
        if (row.length > 1 || row[0].trim().isNotEmpty) rows.add(row);
        row = [];
      } else {
        field.write(c);
      }
    }
    row.add(field.toString());
    if (row.length > 1 || row[0].trim().isNotEmpty) rows.add(row);
    return rows;
  }

  void _ledgerPickCsv() {
    final input = document.createElement('input') as HTMLInputElement
      ..type = 'file'
      ..accept = '.csv,text/csv';
    input.onChange.listen((_) async {
      final file = input.files?.item(0);
      if (file == null) return;
      final reader = FileReader();
      reader.onLoadEnd.listen((_) {
        final text = '${reader.result ?? ''}';
        final rows = _parseCsv(text);
        if (rows.length < 2) {
          _status('CSV has no data rows.', true);
          return;
        }
        _ledgerImportModal(rows[0], rows.sublist(1));
      });
      reader.readAsText(file);
    });
    input.click();
  }

  /// Column-mapping import dialog: pick date/amount/note columns and
  /// the kind rule, preview, then POST the batch to /ledger/import.
  void _ledgerImportModal(List<String> header, List<List<String>> rows) {
    final overlay = _el('div')
      ..style.cssText =
          'position:fixed;inset:0;background:rgba(30,20,12,0.45);display:flex;align-items:center;justify-content:center;z-index:60;';
    final card = _el('div')
      ..style.cssText =
          'background:#f4f4f4;color:#262626;border-radius:12px;padding:1.1rem 1.25rem;width:min(560px,92vw);max-height:84vh;overflow-y:auto;box-shadow:0 8px 40px rgba(0,0,0,0.3);';
    card.append(_el('div', text: 'Import CSV — ${rows.length} rows')
      ..style.cssText = 'font-size:1rem;font-weight:700;margin-bottom:0.7rem;');

    int guess(List<String> cols, List<String> needles, {int fallback = 0}) {
      for (var i = 0; i < cols.length; i++) {
        final h = cols[i].toLowerCase();
        if (needles.any(h.contains)) return i;
      }
      return fallback.clamp(0, cols.length - 1);
    }

    final dateSel = _mapSelect(header, guess(header,
        ['date', 'created', 'time', 'posted']));
    final amtSel = _mapSelect(header, guess(header,
        ['amount', 'total', 'sum', 'value', 'price']));
    final noteSel = _mapSelect(header, guess(header,
        ['description', 'note', 'memo', 'name', 'statement', 'detail']));
    final kindSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';
    for (final o in [
      ('auto', 'Kind: auto by sign (+income / −expense)'),
      ('income', 'Kind: all income'),
      ('expense', 'Kind: all expense'),
    ]) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = o.$1
        ..text = o.$2
        ..selected = o.$1 == 'auto';
      kindSel.append(opt);
    }
    final centsLbl = _el('label')
      ..style.cssText = 'display:flex;gap:0.45rem;align-items:center;font-size:0.8rem;margin-bottom:0.6rem;';
    final centsChk = document.createElement('input') as HTMLInputElement
      ..type = 'checkbox';
    centsLbl
      ..append(centsChk)
      ..append(_el('span',
          text: 'Amounts are in cents (e.g. Stripe) — otherwise dollars'));

    final preview = _el('div')
      ..style.cssText =
          'font-size:0.75rem;opacity:0.7;margin-bottom:0.7rem;max-height:110px;overflow-y:auto;border:1px solid rgba(0,0,0,0.12);border-radius:8px;padding:0.5rem;';
    final statusEl = _el('div')
      ..style.cssText = 'font-size:0.8rem;min-height:1.1em;margin-bottom:0.5rem;';

    void showPreview() {
      preview.innerHTML = ''.toJS;
      var shown = 0;
      var skipped = 0;
      for (final r in rows) {
        if (shown >= 3) break;
        final e = _csvRowToEntry(r, header.length, dateSel.value,
            amtSel.value, noteSel.value, kindSel.value, centsChk.checked);
        if (e == null) {
          skipped++;
          continue;
        }
        shown++;
        preview.append(_el('div',
                text:
                    '${e['entry_date']} · ${e['kind']} · \$${((e['amount_cents'] as int) / 100).toStringAsFixed(2)} · ${e['note']}')
          ..style.cssText = 'padding:0.1rem 0;');
      }
      statusEl.textContent =
          'Preview: $shown of first rows mappable${skipped > 0 ? ' ($skipped skipped)' : ''} — ${rows.length} total rows.';
    }

    for (final sel in [dateSel, amtSel, noteSel, kindSel]) {
      sel.onChange.listen((_) => showPreview());
    }
    centsChk.onChange.listen((_) => showPreview());
    showPreview();

    final btnRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;justify-content:flex-end;';
    final cancel = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Cancel')
      ..style.cssText = 'font-size:0.8rem;';
    cancel.onClick.listen((_) => overlay.remove());
    final go = _el('button', className: 'trellis-btn', text: 'Import')
      ..style.cssText = 'font-size:0.85rem;';
    go.onClick.listen((_) => _guard(() async {
          go.setAttribute('disabled', '');
          final entries = <Map<String, dynamic>>[];
          var skipped = 0;
          for (final r in rows) {
            final e = _csvRowToEntry(r, header.length, dateSel.value,
                amtSel.value, noteSel.value, kindSel.value, centsChk.checked);
            if (e == null) {
              skipped++;
            } else {
              entries.add(e);
            }
          }
          if (entries.isEmpty) {
            _status('No mappable rows — check the column mapping.', true);
            go.removeAttribute('disabled');
            return;
          }
          try {
            final res = await _api.postJson('/studio/ledger/import',
                body: {'entries': entries});
            final created = (res['created'] as num?)?.toInt() ?? 0;
            final errs = (res['errors'] as List?) ?? const [];
            await _loadLedger();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
            _status('Imported $created entries'
                '${errs.isNotEmpty ? ' — ${errs.length} rejected' : ''}'
                '${skipped > 0 ? ' ($skipped unparseable skipped)' : ''}.');
            overlay.remove();
          } catch (e) {
            statusEl.textContent = 'Import failed: $e';
            statusEl.style.color = 'crimson';
            go.removeAttribute('disabled');
          }
        }));
    btnRow
      ..append(cancel)
      ..append(go);

    card
      ..append(_el('div', text: 'Date column')
        ..style.cssText = 'font-size:0.75rem;opacity:0.6;margin:0.4rem 0 0.15rem;')
      ..append(dateSel)
      ..append(_el('div', text: 'Amount column')
        ..style.cssText = 'font-size:0.75rem;opacity:0.6;margin:0.4rem 0 0.15rem;')
      ..append(amtSel)
      ..append(_el('div', text: 'Note / description column')
        ..style.cssText = 'font-size:0.75rem;opacity:0.6;margin:0.4rem 0 0.15rem;')
      ..append(noteSel)
      ..append(kindSel)
      ..append(centsLbl)
      ..append(preview)
      ..append(statusEl)
      ..append(btnRow);
    overlay.append(card);
    document.body?.append(overlay);
  }

  HTMLSelectElement _mapSelect(List<String> header, int selected) {
    final sel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.15rem;';
    for (var i = 0; i < header.length; i++) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = '$i'
        ..text = header[i]
        ..selected = i == selected;
      sel.append(opt);
    }
    return sel;
  }

  /// Map one CSV row to a ledger entry payload, or null if unparseable.
  Map<String, dynamic>? _csvRowToEntry(List<String> r, int colCount,
      String dateCol, String amtCol, String noteCol, String kindRule,
      bool amountsAreCents) {
    String cell(int i) =>
        i >= 0 && i < r.length && i < colCount ? r[i].trim() : '';
    final dateRaw = cell(int.tryParse(dateCol) ?? -1);
    final amtRaw = cell(int.tryParse(amtCol) ?? -1);
    if (dateRaw.isEmpty || amtRaw.isEmpty) return null;

    // Date: ISO prefix, else DateTime.parse, else skip.
    String date = '';
    if (RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(dateRaw)) {
      date = dateRaw.substring(0, 10);
    } else {
      final dt = DateTime.tryParse(dateRaw);
      if (dt != null) {
        date =
            '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      }
    }
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)) return null;

    final cleaned = amtRaw.replaceAll(RegExp(r'[$,\s]'), '');
    final sign = cleaned.startsWith('-') ? -1 : 1;
    final digits = cleaned.replaceAll(RegExp(r'[^0-9.]'), '');
    final num = double.tryParse(digits);
    if (num == null) return null;
    var cents = amountsAreCents ? (num * sign).round() : (num * sign * 100).round();
    if (cents == 0) return null;

    var kind = kindRule;
    if (kind == 'auto') {
      kind = cents >= 0 ? 'income' : 'expense';
    }
    cents = cents.abs();
    if (kind == 'expense' || kind == 'income') {
      // category left blank — note carries the description
    } else {
      return null; // only money kinds supported by CSV import
    }

    return {
      'kind': kind,
      'amount_cents': cents,
      'note': cell(int.tryParse(noteCol) ?? -1),
      'entry_date': date,
    };
  }

  static String _fmtQty(dynamic qty) {
    final f = (qty as num?)?.toDouble() ?? 0;
    return f == f.roundToDouble() ? f.toInt().toString() : f.toString();
  }

  // ---------- ledger add form ----------

  HTMLElement _ledgerForm() {
    final form = _el('div');
    Map<String, dynamic>? editingEntry;
    if (_ledgerEditing != null) {
      for (final e in _ledgerEntries) {
        if ('${e['slug']}' == _ledgerEditing) {
          editingEntry = e;
          break;
        }
      }
    }
    form.append(_el('div',
            text: editingEntry == null ? 'Record entry' : 'Edit entry')
      ..style.cssText = 'font-size:0.9rem;font-weight:700;margin-bottom:0.6rem;');

    final kindSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';
    for (final k in _ledgerKinds) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = k.$1
        ..text = k.$2;
      kindSel.append(opt);
    }
    form.append(kindSel);

    // Money fields (hidden for pure-inventory kinds)
    final moneyWrap = _el('div');
    final amountInput = document.createElement('input') as HTMLInputElement
      ..type = 'number'
      ..min = '0'
      ..step = '0.01'
      ..placeholder = 'Amount (\$)'
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';
    final catInput = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Category (e.g. subscriptions, printing)'
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';
    moneyWrap
      ..append(amountInput)
      ..append(catInput);
    form.append(moneyWrap);

    // Reconciliation flag (money kinds only)
    final flagSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;display:none;';
    for (final o in [
      ('', 'Flag: none'),
      ('failed', 'Flag: failed'),
      ('refunded', 'Flag: refunded'),
      ('disputed', 'Flag: disputed'),
    ]) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = o.$1
        ..text = o.$2;
      flagSel.append(opt);
    }
    form.append(flagSel);

    // Subscriber link (money kinds) — marks them paid/lapsed.
    final subSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;display:none;';
    final subNone = document.createElement('option') as HTMLOptionElement
      ..value = ''
      ..text = 'Subscriber: none'
      ..selected = true;
    subSel.append(subNone);
    for (final s in _ledgerSubs) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = '${s['slug']}'
        ..text = '${s['name']}${'${s['sub_status']}' == 'lapsed' || s['expired'] == true ? ' (lapsed)' : ''}';
      subSel.append(opt);
    }
    subSel.title = 'Link this payment to a subscriber — updates their status';
    form.append(subSel);

    // Inventory fields (hidden for money kinds)
    final invWrap = _el('div')..style.display = 'none';
    final itemInput = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Item (e.g. Envelopes, Stamps)'
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';
    final qtyRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.4rem;margin-bottom:0.5rem;';
    final qtyInput = document.createElement('input') as HTMLInputElement
      ..type = 'number'
      ..step = 'any'
      ..placeholder = 'Qty'
      ..style.cssText = '${_inputStyle()}width:90px;';
    final unitInput = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Unit (count, sheet…)'
      ..style.cssText = '${_inputStyle()}flex:1;';
    qtyRow
      ..append(qtyInput)
      ..append(unitInput);
    invWrap
      ..append(itemInput)
      ..append(qtyRow);
    form.append(invWrap);

    void syncKind() {
      final k = kindSel.value;
      final isMoney = _moneyKinds.contains(k);
      moneyWrap.style.display = isMoney || k == 'inventory_in' ? 'block' : 'none';
      // category only for money kinds; amount also on restock
      catInput.style.display = isMoney ? 'block' : 'none';
      flagSel.style.display = isMoney ? 'block' : 'none';
      subSel.style.display = isMoney ? 'block' : 'none';
      amountInput.placeholder = k == 'inventory_in' ? 'Cost (\$, optional)' : 'Amount (\$)';
      invWrap.style.display = isMoney ? 'none' : 'block';
      // adjustment qty may be negative
      qtyInput.min = k == 'inventory_adjust' ? '' : '0';
    }

    kindSel.onChange.listen((_) => syncKind());
    syncKind();

    final noteInput = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Note (optional)'
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';
    final dateInput = document.createElement('input') as HTMLInputElement
      ..type = 'date'
      ..value = _todayStr()
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.6rem;';
    form
      ..append(noteInput)
      ..append(dateInput);

    if (editingEntry != null) {
      kindSel.value = '${editingEntry['kind']}';
      syncKind();
      amountInput.value =
          '${((editingEntry['amount_cents'] as num?)?.toInt() ?? 0) / 100}';
      catInput.value = '${editingEntry['category'] ?? ''}';
      itemInput.value = '${editingEntry['item'] ?? ''}';
      qtyInput.value = '${editingEntry['qty'] ?? ''}';
      unitInput.value = '${editingEntry['unit'] ?? ''}';
      noteInput.value = '${editingEntry['note'] ?? ''}';
      dateInput.value = '${editingEntry['entry_date'] ?? ''}';
      flagSel.value = '${editingEntry['flag'] ?? ''}';
      final sub = '${editingEntry['subscriber'] ?? ''}';
      if (sub.isNotEmpty) subSel.value = sub;
    }

    final btnRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.4rem;';
    final submit =
        _el('button',
            className: 'trellis-btn',
            text: editingEntry == null ? 'Record' : 'Save')
          ..style.cssText = 'font-size:0.85rem;flex:1;';
    submit.onClick.listen((_) => _guard(() async {
          final kind = kindSel.value;
          final body = <String, dynamic>{
            'kind': kind,
            'note': noteInput.value.trim(),
            'entry_date': dateInput.value.isEmpty ? null : dateInput.value,
          };
          if (_moneyKinds.contains(kind) || kind == 'inventory_in') {
            final dollars = double.tryParse(amountInput.value) ?? 0;
            if (_moneyKinds.contains(kind) && dollars <= 0) {
              _status('Enter an amount greater than zero.', true);
              return;
            }
            body['amount_cents'] = (dollars * 100).round();
          }
          if (_moneyKinds.contains(kind)) {
            body['category'] = catInput.value.trim();
            if (flagSel.value.isNotEmpty) body['flag'] = flagSel.value;
            body['subscriber'] = subSel.value;
          } else {
            body['item'] = itemInput.value.trim();
            body['qty'] = double.tryParse(qtyInput.value);
            body['unit'] = unitInput.value.trim();
          }
          if (editingEntry == null) {
            await _api.postJson('/studio/ledger/entries', body: body);
            _status('Entry recorded.');
          } else {
            await _api.putJson('/studio/ledger/entries/$_ledgerEditing',
                body: body);
            _ledgerEditing = null;
            _status('Entry updated.');
          }
          await _loadLedger();
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    btnRow.append(submit);
    if (editingEntry != null) {
      final cancel =
          _el('button', className: 'trellis-btn trellis-btn-sm', text: 'Cancel')
            ..style.cssText = 'font-size:0.8rem;';
      cancel.onClick.listen((_) {
        _ledgerEditing = null;
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
      btnRow.append(cancel);
    }
    form.append(btnRow);
    return form;
  }

  /// Income streams — funds-in rollup by category (subscriptions,
  /// merch, events, fundraising…). Reads summary.by_category.
  HTMLElement _ledgerStreams(Map<String, dynamic> s) {
    final panel = _el('div');
    panel.append(_el('div', text: 'Income by source')
      ..style.cssText =
          'font-size:0.9rem;font-weight:700;margin-bottom:0.5rem;');
    final byCat = (s['by_category'] as Map?) ?? const {};
    final streams = <MapEntry<String, int>>[];
    for (final e in byCat.entries) {
      final inc = ((e.value as Map?)?['income'] as num?)?.toInt() ?? 0;
      if (inc > 0) streams.add(MapEntry('${e.key}', inc));
    }
    if (streams.isEmpty) {
      panel.append(_el('p',
              text: 'No income recorded yet — categories appear here.')
        ..style.cssText = 'font-size:0.8rem;opacity:0.6;');
      return panel;
    }
    streams.sort((a, b) => b.value.compareTo(a.value));
    final total = streams.fold<int>(0, (t, e) => t + e.value);
    for (final e in streams) {
      final pct = total > 0 ? (e.value / total * 100).round() : 0;
      final row = _el('div')
        ..style.cssText =
            'display:flex;justify-content:space-between;align-items:baseline;font-size:0.85rem;padding:0.28rem 0;border-bottom:1px solid rgba(0,0,0,0.07);';
      row
        ..append(_el('span',
                text: '${e.key == 'uncategorized' ? 'Uncategorized' : e.key} · $pct%')
          ..style.cssText =
              'overflow:hidden;text-overflow:ellipsis;white-space:nowrap;')
        ..append(_el('span', text: _fmtMoney(e.value))
          ..style.cssText = 'font-weight:600;margin-left:0.5rem;');
      panel.append(row);
    }
    return panel;
  }

  // ---------- inventory panel ----------

  HTMLElement _inventoryPanel(Map<String, dynamic> s) {
    final panel = _el('div');
    panel.append(_el('div', text: 'Inventory on hand')
      ..style.cssText =
          'font-size:0.9rem;font-weight:700;margin-bottom:0.5rem;');
    final stock = (s['inventory'] as Map?) ?? const {};
    if (stock.isEmpty) {
      panel.append(_el('p',
              text: 'No stock tracked yet — restock something above.')
        ..style.cssText = 'font-size:0.8rem;opacity:0.6;');
      return panel;
    }
    final names = stock.keys.map((k) => '$k').toList()..sort();
    for (final name in names) {
      final v = (stock[name] as Map?) ?? const {};
      final onHand = v['on_hand'];
      final unit = '${v['unit'] ?? ''}';
      final low = (onHand is num) && onHand <= 0;
      final row = _el('div')
        ..style.cssText =
            'display:flex;justify-content:space-between;font-size:0.85rem;padding:0.3rem 0;border-bottom:1px solid rgba(0,0,0,0.07);';
      row
        ..append(_el('span', text: name)
          ..style.cssText = 'overflow:hidden;text-overflow:ellipsis;white-space:nowrap;')
        ..append(_el('span',
                text: '${_fmtQty(onHand)}${unit.isEmpty ? '' : ' $unit'}')
            ..style.cssText =
                'font-weight:600;${low ? 'color:crimson;' : ''}');
      panel.append(row);
    }
    return panel;
  }

  // ---------- subscribers (mailing list) ----------

  static String _subAddressLine(Map<String, dynamic> s) {
    final parts = <String>[
      '${s['addr1'] ?? ''}',
      '${s['addr2'] ?? ''}',
      [
        '${s['city'] ?? ''}',
        ['${s['state'] ?? ''}', '${s['zip'] ?? ''}']
            .where((e) => e.isNotEmpty)
            .join(' '),
      ].where((e) => e.isNotEmpty).join(', '),
    ].where((e) => e.trim().isNotEmpty).toList();
    return parts.join(', ');
  }

  /// Multi-line shipping label for a subscriber (shipment order fill).
  static String _subShippingLabel(Map<String, dynamic> s) {
    final lines = <String>['${s['name']}'];
    for (final k in ['addr1', 'addr2']) {
      final v = '${s[k] ?? ''}'.trim();
      if (v.isNotEmpty) lines.add(v);
    }
    final cityLine = [
      '${s['city'] ?? ''}',
      ['${s['state'] ?? ''}', '${s['zip'] ?? ''}']
          .where((e) => e.isNotEmpty)
          .join(' '),
    ].where((e) => e.trim().isNotEmpty).join(', ');
    if (cityLine.isNotEmpty) lines.add(cityLine);
    if (lines.length == 1 &&
        '${s['email'] ?? ''}'.isNotEmpty) {
      lines.add('${s['email']}');
    }
    if (lines.length == 1) lines.add('(no address on file)');
    return lines.join('\n');
  }

  Future<void> _fillShipmentFromSubscribers() async {
    final slug = '${_shipment?['slug'] ?? ''}';
    if (slug.isEmpty) return;
    final data = await _api.getJson('/studio/subscribers?status=active');
    final subs = ((data['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    if (subs.isEmpty) {
      _status('No active subscribers — add some in the Subscribers tab first.',
          true);
      return;
    }
    if (!window.confirm(
        'Add ${subs.length} active subscriber${subs.length == 1 ? '' : 's'} as orders to this shipment?')) {
      return;
    }
    final labels = subs.map(_subShippingLabel).toList();
    await _api.postJson('/studio/shipments/$slug/orders',
        body: {'labels': labels});
    await _loadShipment(slug);
    await _loadShipments();
    _status('Added ${subs.length} subscriber order${subs.length == 1 ? '' : 's'}.');
    _rerender(document.getElementById('app') as HTMLElement, _lastUser!);
  }

  HTMLElement _subscribersPane() {
    final pane = _el('div')
      ..style.cssText =
          'flex:1;overflow-y:auto;padding:1.25rem;display:flex;flex-direction:column;align-items:center;';
    final col = _el('div')
      ..style.cssText = 'width:100%;max-width:980px;';

    final active = _subscribers
        .where((s) =>
            '${s['sub_status']}' != 'lapsed' && s['expired'] != true)
        .length;
    final lapsed = _subscribers.length - active;
    final counts = _el('div')
      ..style.cssText =
          'display:flex;gap:1.25rem;font-size:0.85rem;margin-bottom:0.75rem;';
    counts
      ..append(_el('span',
          text: '${_subscribers.length} shown · $active active · $lapsed lapsed')
        ..style.cssText = 'opacity:0.7;')
      ..append(_el('span', text: '· list is shared — anyone can edit')
        ..style.cssText = 'opacity:0.45;font-size:0.78rem;')
      ..append(_el('span')..style.cssText = 'flex:1;')
      ..append(_helpBtn('subscribers'));
    col.append(counts);

    // Status filter chips + import
    final chips = _el('div')
      ..style.cssText =
          'display:flex;gap:0.4rem;margin-bottom:0.75rem;flex-wrap:wrap;';
    for (final f in [
      ('', 'All'),
      ('active', 'Active'),
      ('lapsed', 'Lapsed'),
    ]) {
      final isActive = _subStatusFilter == f.$1;
      final chip = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: f.$2)
        ..style.cssText =
            'font-size:0.75rem;${isActive ? 'outline:2px solid currentColor;' : 'opacity:0.65;'}';
      chip.onClick.listen((_) => _guard(() async {
            _subStatusFilter = f.$1;
            await _loadSubscribers();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      chips.append(chip);
    }
    final impBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Import CSV…')
      ..style.cssText = 'font-size:0.75rem;';
    impBtn.title = 'Import subscribers from a CSV';
    impBtn.onClick.listen((_) => _subPickCsv());
    chips.append(impBtn);
    col.append(chips);

    // List + side form
    final split = _el('div')
      ..style.cssText = 'display:flex;gap:1rem;align-items:flex-start;flex-wrap:wrap;';
    final list = _el('div')
      ..style.cssText = 'flex:1;min-width:340px;';
    if (_subscribers.isEmpty) {
      list.append(_el('p',
              text: _subStatusFilter.isEmpty
                  ? 'No subscribers yet — add the first one.'
                  : 'No $_subStatusFilter subscribers.')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;');
    }
    for (final s in _subscribers) {
      list.append(_subscriberRow(s));
    }
    split.append(list);

    final side = _el('div')
      ..style.cssText =
          'width:330px;flex-shrink:0;border:1px solid rgba(0,0,0,0.12);border-radius:10px;padding:0.9rem;';
    side.append(_subscriberForm());
    split.append(side);
    col.append(split);
    pane.append(col);
    return pane;
  }

  HTMLElement _subscriberRow(Map<String, dynamic> s) {
    final slug = '${s['slug']}';
    final expired = s['expired'] == true;
    final lapsed = '${s['sub_status']}' == 'lapsed' || expired;
    final addr = _subAddressLine(s);
    final row = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.6rem;padding:0.55rem 0.65rem;border-bottom:1px solid rgba(0,0,0,0.07);font-size:0.85rem;';
    row.append(_el('div')
      ..style.cssText = 'flex:1;min-width:0;'
      ..append(_el('div',
              text: '${s['name']}${lapsed ? '  (lapsed)' : ''}')
            ..style.cssText =
                'font-weight:600;${lapsed ? 'opacity:0.55;' : ''}')
      ..append(_el('div',
              text: [
                addr,
                '${s['email'] ?? ''}',
                '${s['since'] ?? ''}'.isNotEmpty ? 'since ${s['since']}' : '',
                '${s['expires'] ?? ''}'.isNotEmpty
                    ? (expired ? 'ended ${s['expires']}' : 'ends ${s['expires']}')
                    : '',
                '${s['last_payment'] ?? ''}'.isNotEmpty
                    ? 'last paid ${s['last_payment']}'
                    : '',
              ].where((e) => e.isNotEmpty).join(' · '))
            ..style.cssText =
                'font-size:0.75rem;opacity:0.6;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;'));
    if (_canModerateEntry(s)) {
      final edit = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: '✎')
        ..style.cssText = 'font-size:0.65rem;opacity:0.55;padding:0.1rem 0.4rem;';
      edit.title = 'Edit subscriber';
      edit.onClick.listen((_) {
        _subEditing = slug;
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
      row.append(edit);
      final del = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: '✕')
        ..style.cssText = 'font-size:0.65rem;opacity:0.55;padding:0.1rem 0.4rem;';
      del.onClick.listen((_) => _guard(() async {
            if (!window.confirm(
                'Remove ${s['name']} from the subscriber list?')) return;
            await _api.delete('/studio/subscribers/$slug');
            if (_subEditing == slug) _subEditing = null;
            await _loadSubscribers();
            _status('Subscriber removed.');
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      row.append(del);
    }
    return row;
  }

  HTMLElement _subscriberForm() {
    final form = _el('div');
    Map<String, dynamic>? editing;
    if (_subEditing != null) {
      for (final s in _subscribers) {
        if ('${s['slug']}' == _subEditing) {
          editing = s;
          break;
        }
      }
    }
    form.append(_el('div',
            text: editing == null ? 'Add subscriber' : 'Edit subscriber')
      ..style.cssText = 'font-size:0.9rem;font-weight:700;margin-bottom:0.6rem;');

    HTMLElement field(String label, HTMLInputElement input,
        {bool last = false}) {
      final wrap = _el('div')
        ..style.cssText = 'margin-bottom:${last ? '0' : '0.5rem'};';
      wrap
        ..append(_el('div', text: label)
          ..style.cssText = 'font-size:0.72rem;opacity:0.6;margin-bottom:0.15rem;')
        ..append(input);
      return wrap;
    }

    final nameI = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Full name *'
      ..style.cssText = '${_inputStyle()}width:100%;';
    final emailI = document.createElement('input') as HTMLInputElement
      ..type = 'email'
      ..placeholder = 'Email (optional)'
      ..style.cssText = '${_inputStyle()}width:100%;';
    final addr1I = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Street address'
      ..style.cssText = '${_inputStyle()}width:100%;';
    final addr2I = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Apt / line 2'
      ..style.cssText = '${_inputStyle()}width:100%;';
    final cityRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.4rem;margin-bottom:0.5rem;';
    final cityI = document.createElement('input') as HTMLInputElement
      ..placeholder = 'City'
      ..style.cssText = '${_inputStyle()}flex:2;min-width:0;';
    final stateI = document.createElement('input') as HTMLInputElement
      ..placeholder = 'ST'
      ..style.cssText = '${_inputStyle()}width:52px;';
    final zipI = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Zip'
      ..style.cssText = '${_inputStyle()}width:80px;';
    cityRow
      ..append(cityI)
      ..append(stateI)
      ..append(zipI);
    final statusSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';
    for (final o in [('active', 'Status: active'), ('lapsed', 'Status: lapsed')]) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = o.$1
        ..text = o.$2;
      statusSel.append(opt);
    }
    final sinceI = document.createElement('input') as HTMLInputElement
      ..type = 'date'
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';
    // Term presets compute the end date from "member since" (or today);
    // the date field stays editable for odd terms like 18 months.
    final termSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';
    for (final o in [
      ('', 'Term: ongoing'),
      ('3', 'Term: 3 months'),
      ('6', 'Term: 6 months'),
      ('12', 'Term: 1 year'),
      ('24', 'Term: 2 years'),
      ('60', 'Term: 5 years'),
      ('custom', 'Term: custom end date'),
    ]) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = o.$1
        ..text = o.$2;
      termSel.append(opt);
    }
    final expiresI = document.createElement('input') as HTMLInputElement
      ..type = 'date'
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';
    termSel.onChange.listen((_) {
      final m = int.tryParse(termSel.value);
      if (m == null) return; // ongoing/custom — leave the date alone
      final base = DateTime.tryParse(sinceI.value) ?? DateTime.now();
      final end = DateTime(base.year, base.month + m, base.day);
      expiresI.value =
          '${end.year.toString().padLeft(4, '0')}-${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}';
    });
    final noteI = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Note (optional)'
      ..style.cssText = '${_inputStyle()}width:100%;';

    form
      ..append(field('Name', nameI))
      ..append(field('Email', emailI))
      ..append(field('Address', addr1I))
      ..append(field('', addr2I))
      ..append(_el('div', text: 'City / State / Zip')
        ..style.cssText = 'font-size:0.72rem;opacity:0.6;margin-bottom:0.15rem;')
      ..append(cityRow)
      ..append(_el('div', text: 'Subscription')
        ..style.cssText = 'font-size:0.72rem;opacity:0.6;margin-bottom:0.15rem;')
      ..append(statusSel)
      ..append(field('Member since', sinceI))
      ..append(_el('div')
        ..style.cssText =
            'display:flex;align-items:center;gap:0.4rem;margin-bottom:0.15rem;'
        ..append(_el('span', text: 'Subscription term')
          ..style.cssText = 'font-size:0.72rem;opacity:0.6;')
        ..append(_helpBtn('subscriber-term')))
      ..append(termSel)
      ..append(field('Sub ends (blank = ongoing)', expiresI))
      ..append(field('Note', noteI, last: true));

    if (editing != null) {
      nameI.value = '${editing['name'] ?? ''}';
      emailI.value = '${editing['email'] ?? ''}';
      addr1I.value = '${editing['addr1'] ?? ''}';
      addr2I.value = '${editing['addr2'] ?? ''}';
      cityI.value = '${editing['city'] ?? ''}';
      stateI.value = '${editing['state'] ?? ''}';
      zipI.value = '${editing['zip'] ?? ''}';
      statusSel.value = '${editing['sub_status'] ?? 'active'}';
      sinceI.value = '${editing['since'] ?? ''}';
      expiresI.value = '${editing['expires'] ?? ''}';
      // Preselect the matching term preset when since→expires lines up;
      // a non-empty expires that matches nothing is a custom term.
      final ex = DateTime.tryParse('${editing['expires'] ?? ''}');
      final si = DateTime.tryParse('${editing['since'] ?? ''}');
      var termMatched = false;
      if (ex != null && si != null) {
        final months = (ex.year - si.year) * 12 + ex.month - si.month +
            (ex.day == si.day ? 0 : 1);
        for (final m in ['3', '6', '12', '24', '60']) {
          if (months == int.parse(m)) {
            termSel.value = m;
            termMatched = true;
          }
        }
      }
      if (expiresI.value.isNotEmpty && !termMatched) termSel.value = 'custom';
      noteI.value = '${editing['note'] ?? ''}';
    }

    final btnRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;margin-top:0.7rem;';
    final save = _el('button', className: 'trellis-btn', text: 'Save')
      ..style.cssText = 'font-size:0.85rem;';
    save.onClick.listen((_) => _guard(() async {
          final name = nameI.value.trim();
          if (name.isEmpty) {
            _status('Name is required.', true);
            return;
          }
          final body = <String, dynamic>{
            'name': name,
            'email': emailI.value.trim(),
            'addr1': addr1I.value.trim(),
            'addr2': addr2I.value.trim(),
            'city': cityI.value.trim(),
            'state': stateI.value.trim(),
            'zip': zipI.value.trim(),
            'sub_status': statusSel.value,
            'since': sinceI.value,
            'expires': expiresI.value,
            'note': noteI.value.trim(),
          };
          if (_subEditing == null) {
            await _api.postJson('/studio/subscribers', body: body);
            _status('Subscriber added.');
          } else {
            await _api.putJson('/studio/subscribers/$_subEditing',
                body: body);
            _subEditing = null;
            _status('Subscriber updated.');
          }
          await _loadSubscribers();
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    btnRow.append(save);
    if (_subEditing != null) {
      final cancel = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: 'Cancel')
        ..style.cssText = 'font-size:0.8rem;';
      cancel.onClick.listen((_) {
        _subEditing = null;
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
      btnRow.append(cancel);
    }
    form.append(btnRow);
    return form;
  }

  // ---------- subscriber CSV import ----------

  void _subPickCsv() {
    final input = document.createElement('input') as HTMLInputElement
      ..type = 'file'
      ..accept = '.csv,text/csv';
    input.onChange.listen((_) async {
      final file = input.files?.item(0);
      if (file == null) return;
      final reader = FileReader();
      reader.onLoadEnd.listen((_) {
        final rows = _parseCsv('${reader.result ?? ''}');
        if (rows.length < 2) {
          _status('CSV has no data rows.', true);
          return;
        }
        _subImportModal(rows[0], rows.sublist(1));
      });
      reader.readAsText(file);
    });
    input.click();
  }

  /// Map CSV columns onto subscriber fields, preview, batch-import.
  void _subImportModal(List<String> header, List<List<String>> rows) {
    final fields = <String, String>{
      'name': 'Name *',
      'email': 'Email',
      'addr1': 'Street',
      'addr2': 'Street 2',
      'city': 'City',
      'state': 'State',
      'zip': 'Zip',
      'sub_status': 'Status (active/lapsed)',
      'since': 'Since (YYYY-MM-DD)',
      'note': 'Note',
    };
    int guess(String key) {
      final needles = switch (key) {
        'name' => ['name', 'subscriber', 'member', 'customer'],
        'email' => ['email', 'mail'],
        'addr1' => ['addr', 'address', 'street'],
        'addr2' => ['addr2', 'apt', 'unit', 'line2'],
        'city' => ['city', 'town'],
        'state' => ['state', 'province', 'region'],
        'zip' => ['zip', 'postal'],
        'sub_status' => ['status', 'sub'],
        'since' => ['since', 'joined', 'start', 'date'],
        _ => ['note', 'comment', 'memo'],
      };
      for (var i = 0; i < header.length; i++) {
        final h = header[i].toLowerCase();
        if (needles.any(h.contains)) return i;
      }
      // name falls back to first column
      return key == 'name' ? 0 : -1;
    }

    final overlay = _el('div')
      ..style.cssText =
          'position:fixed;inset:0;background:rgba(30,20,12,0.45);display:flex;align-items:center;justify-content:center;z-index:60;';
    final card = _el('div')
      ..style.cssText =
          'background:#f4f4f4;color:#262626;border-radius:12px;padding:1.1rem 1.25rem;width:min(560px,92vw);max-height:84vh;overflow-y:auto;box-shadow:0 8px 40px rgba(0,0,0,0.3);';
    card.append(_el('div', text: 'Import subscribers — ${rows.length} rows')
      ..style.cssText = 'font-size:1rem;font-weight:700;margin-bottom:0.7rem;');

    final sels = <String, HTMLSelectElement>{};
    for (final e in fields.entries) {
      final sel = _mapSelect(header, guess(e.key));
      // allow "(skip)" via an extra option at index -1 → use value '-1'
      final skip = document.createElement('option') as HTMLOptionElement
        ..value = '-1'
        ..text = '— skip —'
        ..selected = guess(e.key) < 0;
      sel.insertBefore(skip, sel.firstChild);
      sels[e.key] = sel;
      card
        ..append(_el('div', text: e.value)
          ..style.cssText = 'font-size:0.72rem;opacity:0.6;margin:0.4rem 0 0.1rem;')
        ..append(sel);
    }

    final preview = _el('div')
      ..style.cssText =
          'font-size:0.75rem;opacity:0.7;margin:0.7rem 0;max-height:100px;overflow-y:auto;border:1px solid rgba(0,0,0,0.12);border-radius:8px;padding:0.5rem;';
    void showPreview() {
      preview.innerHTML = ''.toJS;
      var shown = 0;
      for (final r in rows) {
        if (shown >= 4) break;
        final entry = _csvRowToSubscriber(r, sels);
        if (entry == null) continue;
        shown++;
        preview.append(_el('div',
                text:
                    '${entry['name']} — ${_subAddressLine(entry).isEmpty ? '(no address)' : _subAddressLine(entry)}')
          ..style.cssText = 'padding:0.1rem 0;');
      }
    }

    for (final sel in sels.values) {
      sel.onChange.listen((_) => showPreview());
    }
    showPreview();

    final btnRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;justify-content:flex-end;';
    final cancel = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Cancel')
      ..style.cssText = 'font-size:0.8rem;';
    cancel.onClick.listen((_) => overlay.remove());
    final go = _el('button', className: 'trellis-btn', text: 'Import')
      ..style.cssText = 'font-size:0.85rem;';
    go.onClick.listen((_) => _guard(() async {
          go.setAttribute('disabled', '');
          final entries = <Map<String, dynamic>>[];
          for (final r in rows) {
            final e = _csvRowToSubscriber(r, sels);
            if (e != null) entries.add(e);
          }
          if (entries.isEmpty) {
            _status('No mappable rows — check the column mapping.', true);
            go.removeAttribute('disabled');
            return;
          }
          try {
            final res = await _api.postJson('/studio/subscribers/import',
                body: {'entries': entries});
            final created = (res['created'] as num?)?.toInt() ?? 0;
            final errs = (res['errors'] as List?) ?? const [];
            await _loadSubscribers();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
            _status('Imported $created subscribers'
                '${errs.isNotEmpty ? ' — ${errs.length} rejected' : ''}.');
            overlay.remove();
          } catch (e) {
            _status('Import failed: $e', true);
            go.removeAttribute('disabled');
          }
        }));
    btnRow
      ..append(cancel)
      ..append(go);
    card
      ..append(preview)
      ..append(btnRow);
    overlay.append(card);
    document.body?.append(overlay);
  }

  /// Map one CSV row to a subscriber payload, or null if no name.
  Map<String, dynamic>? _csvRowToSubscriber(
      List<String> r, Map<String, HTMLSelectElement> sels) {
    String cell(String key) {
      final v = int.tryParse(sels[key]?.value ?? '-1') ?? -1;
      return v >= 0 && v < r.length ? r[v].trim() : '';
    }

    final name = cell('name');
    if (name.isEmpty) return null;
    var status = cell('sub_status').toLowerCase();
    if (status != 'lapsed') status = 'active';
    final since = cell('since');
    return {
      'name': name,
      'email': cell('email'),
      'addr1': cell('addr1'),
      'addr2': cell('addr2'),
      'city': cell('city'),
      'state': cell('state'),
      'zip': cell('zip'),
      'sub_status': status,
      'since': RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(since)
          ? since.substring(0, 10)
          : '',
      'note': cell('note'),
    };
  }

  // ---------- shipments (fulfillment) ----------

  static const _shipScopes = [
    ('open', 'Open'),
    ('done', 'Done'),
    ('all', 'All'),
  ];

  HTMLElement _shipmentsPane() {
    final pane = _el('div', className: 'office-split')
      ..style.cssText = 'flex:1;display:flex;min-height:0;';

    final list = _el('div', className: 'office-list-col')
      ..style.cssText =
          'width:280px;flex-shrink:0;border-right:1px solid rgba(0,0,0,0.12);overflow-y:auto;padding:0.5rem;';
    final newBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: '+ Shipment')
          ..style.cssText = 'flex:1;font-size:0.78rem;';
    newBtn.onClick.listen((_) => _guard(() async {
          _shipFormOpen = true;
          _shipment = null;
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    final newRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.35rem;margin-bottom:0.5rem;';
    newRow
      ..append(newBtn)
      ..append(_helpBtn('shipments'));
    list.append(newRow);
    final chips = _el('div')
      ..style.cssText = 'display:flex;gap:0.3rem;margin-bottom:0.5rem;';
    for (final s in _shipScopes) {
      final active = _shipScope == s.$1;
      final chip = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: s.$2)
        ..style.cssText =
            'font-size:0.7rem;padding:0.1rem 0.5rem;${active ? 'outline:2px solid currentColor;' : 'opacity:0.6;'}';
      chip.onClick.listen((_) => _guard(() async {
            _shipScope = s.$1;
            await _loadShipments();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      chips.append(chip);
    }
    list.append(chips);
    for (final s in _shipments) {
      list.append(_shipmentRow(s));
    }
    if (_shipments.isEmpty) {
      list.append(_el('p',
              text: _shipScope == 'done'
                  ? 'No completed shipments.'
                  : 'No shipments yet — create a fulfillment batch.')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;padding:0.5rem;');
    }
    pane.append(list);

    final detail = _el('div')
      ..style.cssText = 'flex:1;overflow-y:auto;padding:1rem 1.25rem;';
    if (_shipFormOpen) {
      detail.append(_shipmentForm());
    } else {
      detail.append(_shipmentDetail());
    }
    pane.append(detail);
    return pane;
  }

  HTMLElement _shipmentRow(Map<String, dynamic> s) {
    final slug = '${s['slug']}';
    final selected = slug == '${_shipment?['slug']}' && !_shipFormOpen;
    final p = (s['progress'] as Map?) ?? const {};
    final total = (p['total'] as num?)?.toInt() ?? 0;
    final shipped = (p['shipped'] as num?)?.toInt() ?? 0;
    final status = '${s['status'] ?? 'open'}';
    final row = _el('button')
      ..style.cssText =
          'display:block;width:100%;text-align:left;font:inherit;color:inherit;background:transparent;border:none;padding:0.55rem 0.65rem;border-radius:8px;cursor:pointer;margin-bottom:2px;${selected ? 'background:rgba(0,0,0,0.08);' : ''}';
    row.onClick.listen((_) {
      _guard(() async {
        _shipFormOpen = false;
        await _loadShipment(slug);
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
    });
    row
      ..append(_el('div',
              text: '${s['title'] ?? '(untitled)'}',
            )
        ..style.cssText =
            'font-size:0.88rem;font-weight:600;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;')
      ..append(_el('div',
              text: '$shipped/$total shipped · ${_shipStatusName(status)}')
        ..style.cssText = 'font-size:0.72rem;opacity:0.6;margin-top:2px;');
    return row;
  }

  String _shipStatusName(String s) => switch (s) {
        'done' => 'done',
        'cancelled' => 'cancelled',
        _ => 'open',
      };

  // ---------- shipment create form ----------

  HTMLElement _shipmentForm() {
    final form = _el('div')
      ..style.cssText = 'max-width:580px;';
    form.append(_el('h3', text: 'New shipment batch')
      ..style.cssText = 'margin:0 0 0.75rem;font-size:1rem;');

    final titleInput = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Title (e.g. Issue 12 mailing)'
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.75rem;';
    form.append(titleInput);

    form.append(_el('div', text: 'Orders — one per line (name + address, or whatever identifies the package):')
      ..style.cssText = 'font-size:0.82rem;font-weight:600;margin-bottom:0.4rem;');
    final ordersArea = document.createElement('textarea') as HTMLTextAreaElement
      ..placeholder = 'Jane D. — 12 Pine St\nBob R. — 44 Oak Ave'
      ..style.cssText =
          '${_inputStyle()}width:100%;min-height:110px;font-family:inherit;font-size:0.85rem;';
    form.append(ordersArea);

    final subBox = document.createElement('input') as HTMLInputElement
      ..type = 'checkbox'
      ..id = 'ship-include-subs';
    final subLabel = document.createElement('label') as HTMLLabelElement
      ..htmlFor = 'ship-include-subs'
      ..style.cssText =
          'font-size:0.82rem;display:flex;gap:0.4rem;align-items:center;margin:0.4rem 0;cursor:pointer;';
    subLabel.append(subBox);
    subLabel.append(_el('span',
        text: 'Also enroll all active subscribers as orders'));
    form.append(subLabel);

    form.append(_el('div',
            text: 'Consumables used per package (packing auto-logs these to the ledger):')
        ..style.cssText =
            'font-size:0.82rem;font-weight:600;margin:0.9rem 0 0.4rem;');
    final consRows = _el('div')
      ..style.cssText = 'display:flex;flex-direction:column;gap:0.4rem;';
    // Consumable picker — suggestions come from ledger stock levels.
    final consList = document.createElement('datalist') as HTMLDataListElement
      ..id = 'ship-consumables';
    for (final name in _shipStock.keys) {
      final stock = _shipStock[name]!;
      final onHand = stock['on_hand'];
      consList.append((document.createElement('option') as HTMLOptionElement)
        ..value = name
        ..label = onHand == null ? name : '$name — $onHand ${stock['unit'] ?? ''} on hand');
    }
    form.append(consList);
    void addConsRow([String item = '', String qty = '1', String unit = 'count']) {
      final row = _el('div')
        ..style.cssText = 'display:flex;gap:0.4rem;align-items:center;';
      final itemInp = document.createElement('input') as HTMLInputElement
        ..placeholder = 'Item'
        ..value = item
        ..setAttribute('list', 'ship-consumables')
        ..style.cssText = '${_inputStyle()}flex:1;';
      final qtyInp = document.createElement('input') as HTMLInputElement
        ..type = 'number'
        ..step = 'any'
        ..min = '0'
        ..value = qty
        ..style.cssText = '${_inputStyle()}width:70px;';
      final unitInp = document.createElement('input') as HTMLInputElement
        ..placeholder = 'unit'
        ..value = unit
        ..style.cssText = '${_inputStyle()}width:90px;';
      // Picking a stocked item fills its ledger unit automatically.
      itemInp.onChange.listen((_) {
        final stock = _shipStock[itemInp.value.trim()];
        final u = '${stock?['unit'] ?? ''}';
        if (u.isNotEmpty) unitInp.value = u;
      });
      final rm = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: '✕')
        ..style.cssText = 'font-size:0.7rem;opacity:0.6;';
      rm.onClick.listen((_) => row.remove());
      row
        ..append(itemInp)
        ..append(qtyInp)
        ..append(unitInp)
        ..append(rm);
      consRows.append(row);
    }

    addConsRow('Envelopes');
    addConsRow('Stamps');
    form.append(consRows);
    final addConsBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: '+ Consumable')
          ..style.cssText = 'font-size:0.75rem;margin:0.4rem 0 0.9rem;';
    addConsBtn.onClick.listen((_) => addConsRow());
    form.append(addConsBtn);

    final createBtn =
        _el('button', className: 'trellis-btn', text: 'Create shipment')
          ..style.cssText = 'font-size:0.85rem;';
    createBtn.onClick.listen((_) => _guard(() async {
          final title = titleInput.value.trim();
          if (title.isEmpty) {
            _status('Give the shipment a title.', true);
            return;
          }
          final orderLines = ordersArea.value
              .split('\n')
              .map((l) => l.trim())
              .where((l) => l.isNotEmpty)
              .toList();
          final consumables = <Map<String, dynamic>>[];
          for (var ri = 0; ri < consRows.children.length; ri++) {
            final row = consRows.children.item(ri);
            if (row == null || !row.isA<HTMLElement>()) continue;
            final rowEl = row as HTMLElement;
            final inputs = rowEl.querySelectorAll('input');
            if (inputs.length < 3) continue;
            final item = (formFieldValue(inputs.item(0)) ?? '').trim();
            final qty =
                double.tryParse(formFieldValue(inputs.item(1)) ?? '') ?? 0;
            final unit = (formFieldValue(inputs.item(2)) ?? '').trim();
            if (item.isNotEmpty && qty > 0) {
              consumables.add({'item': item, 'qty': qty, 'unit': unit});
            }
          }
          final body = <String, dynamic>{
            'title': title,
            'orders': orderLines,
            'consumables': consumables,
            'include_subscribers': subBox.checked,
          };
          final data = await _api.postJson('/studio/shipments', body: body);
          final slug = '${(data['shipment'] as Map?)?['slug'] ?? ''}';
          _shipFormOpen = false;
          await _loadShipments();
          if (slug.isNotEmpty) await _loadShipment(slug);
          _status('Shipment created.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    form.append(createBtn);
    return form;
  }

  // ---------- shipment detail ----------

  HTMLElement _shipmentDetail() {
    final detail = _el('div');
    final s = _shipment;
    if (s == null) {
      detail.append(_el('p',
              text: _shipments.isEmpty
                  ? 'No shipments in this view — create a batch.'
                  : 'Select a shipment, or create a new one.')
        ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      return detail;
    }

    final slug = '${s['slug']}';
    final status = '${s['status'] ?? 'open'}';
    final p = (s['progress'] as Map?) ?? const {};
    final total = (p['total'] as num?)?.toInt() ?? 0;
    final packed = (p['packed'] as num?)?.toInt() ?? 0;
    final shipped = (p['shipped'] as num?)?.toInt() ?? 0;

    // Header + progress
    final head = _el('div')
      ..style.cssText =
          'display:flex;align-items:baseline;gap:0.75rem;flex-wrap:wrap;margin-bottom:0.25rem;';
    head.append(_el('h2', text: '${s['title'] ?? '(untitled)'}')
      ..style.cssText = 'margin:0;font-size:1.15rem;');
    head.append(_el('span', text: _shipStatusName(status))
      ..style.cssText =
          'font-size:0.75rem;font-weight:600;opacity:0.75;border:1px solid rgba(0,0,0,0.25);border-radius:10px;padding:0.1rem 0.55rem;');
    detail.append(head);
    detail.append(_el('div',
            text: 'by ${s['created_by_name'] ?? '—'} · updated ${_fmtStamp('${s['updated_at']}')}')
        ..style.cssText = 'font-size:0.78rem;opacity:0.6;margin-bottom:0.6rem;');

    // Progress bar
    final pct = total == 0 ? 0 : (shipped / total * 100).round();
    final bar = _el('div')
      ..style.cssText =
          'height:8px;border-radius:4px;background:rgba(0,0,0,0.12);overflow:hidden;margin-bottom:0.3rem;';
    final fill = _el('div')
      ..style.cssText =
          'height:100%;width:${pct}%;background:currentColor;opacity:0.7;border-radius:4px;';
    bar.append(fill);
    detail
      ..append(bar)
      ..append(_el('div', text: '$shipped of $total shipped · $packed packed')
        ..style.cssText = 'font-size:0.78rem;opacity:0.65;margin-bottom:0.9rem;');

    // Consumables note
    final cons = (s['consumables'] as List?) ?? const [];
    if (cons.isNotEmpty) {
      final parts = cons.map((c) {
        final m = (c as Map?)?.cast<String, dynamic>() ?? const {};
        return '${_fmtQty(m['qty'])} ${m['unit'] ?? ''} ${m['item'] ?? ''}'.trim();
      }).join(' + ');
      detail.append(_el('div',
              text: 'Each package consumes: $parts — packing logs this to the ledger automatically.')
        ..style.cssText = 'font-size:0.78rem;opacity:0.6;margin-bottom:0.9rem;');
    }

    // Orders checklist
    detail.append(_el('div', text: 'Orders')
      ..style.cssText = 'font-size:0.85rem;font-weight:600;margin-bottom:0.5rem;');
    final orders = (s['orders'] as List?) ?? const [];
    if (orders.isEmpty) {
      detail.append(_el('p', text: 'No orders — add one below.')
        ..style.cssText = 'font-size:0.82rem;opacity:0.6;margin-bottom:0.5rem;');
    }
    for (final o in orders) {
      detail.append(_orderRow(slug, o as Map<String, dynamic>));
    }

    // Add order
    if (status != 'cancelled') {
      final addRow = _el('div')
        ..style.cssText = 'display:flex;gap:0.4rem;margin:0.6rem 0 1rem;';
      final labelInput = document.createElement('input') as HTMLInputElement
        ..placeholder = 'Add an order (name + address…)'
        ..style.cssText = '${_inputStyle()}flex:1;';
      final addBtn =
          _el('button', className: 'trellis-btn trellis-btn-sm', text: 'Add')
            ..style.cssText = 'font-size:0.8rem;';
      Future<void> addOrder() async {
        final label = labelInput.value.trim();
        if (label.isEmpty) return;
        await _api.postJson('/studio/shipments/$slug/orders',
            body: {'label': label});
        labelInput.value = '';
        await _loadShipment(slug);
        await _loadShipments();
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      }

      addBtn.onClick.listen((_) => _guard(addOrder));
      labelInput.onKeyDown.listen((e) {
        if (e.key == 'Enter') _guard(addOrder);
      });
      addRow
        ..append(labelInput)
        ..append(addBtn);
      detail.append(addRow);

      // Bulk-fill orders from the subscriber list (active only).
      final subBtn = _el('button',
          className: 'trellis-btn trellis-btn-sm',
          text: ' subscribers…')
        ..style.cssText = 'font-size:0.78rem;margin:0 0 1rem;opacity:0.85;';
      subBtn.title =
          'Add every active subscriber as an order (name + mailing address)';
      subBtn.onClick.listen((_) =>
          _guard(_fillShipmentFromSubscribers));
      detail.append(subBtn);
    }

    // Batch actions
    final actions = _el('div')
      ..style.cssText =
          'display:flex;gap:0.5rem;flex-wrap:wrap;margin-top:0.5rem;';
    void act(String label, Future<void> Function() fn,
        {bool danger = false}) {
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: label)
        ..style.cssText =
            'font-size:0.8rem;${danger ? 'color:crimson;' : ''}';
      b.onClick.listen((_) => _guard(fn));
      actions.append(b);
    }

    if (status == 'open') {
      act('Mark done', () async {
        await _api.putJson('/studio/shipments/$slug',
            body: {'status': 'done'});
        await _loadShipments();
        await _loadShipment(slug);
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
      act('Cancel shipment', () async {
        await _api.putJson('/studio/shipments/$slug',
            body: {'status': 'cancelled'});
        await _loadShipments();
        await _loadShipment(slug);
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      }, danger: true);
    }
    if (status == 'done' || status == 'cancelled') {
      act('Reopen', () async {
        await _api.putJson('/studio/shipments/$slug',
            body: {'status': 'open'});
        await _loadShipments();
        await _loadShipment(slug);
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
    }
    final role = '${_lastUser?['role'] ?? ''}';
    if ('${s['created_by']}' == '$_myUid' ||
        role == 'admin' ||
        role == 'superAdmin') {
      act('Delete', () async {
        await _api.delete('/studio/shipments/$slug');
        _shipment = null;
        await _loadShipments();
        _status('Shipment deleted.');
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      }, danger: true);
    }
    detail.append(actions);
    return detail;
  }

  HTMLElement _orderRow(String slug, Map<String, dynamic> o) {
    final oid = '${o['id']}';
    final status = '${o['status'] ?? 'pending'}';
    final row = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.6rem;padding:0.5rem 0.65rem;border:1px solid rgba(0,0,0,0.12);border-radius:8px;margin-bottom:0.4rem;flex-wrap:wrap;';

    final chip = _el('span', text: status)
      ..style.cssText =
          'font-size:0.68rem;font-weight:700;text-transform:uppercase;letter-spacing:0.03em;border:1px solid rgba(0,0,0,0.25);border-radius:9px;padding:0.08rem 0.5rem;min-width:56px;text-align:center;${status == 'shipped' ? 'opacity:0.55;' : ''}';
    row.append(chip);
    row.append(_el('span', text: '${o['label']}')
      ..style.cssText =
          'flex:1;min-width:140px;font-size:0.88rem;${status == 'shipped' ? 'opacity:0.55;text-decoration:line-through;' : ''}');

    // Who/when stamps
    if (status == 'packed' || status == 'shipped') {
      row.append(_el('span',
              text: 'packed by ${o['packed_by_name'] ?? '—'}')
        ..style.cssText = 'font-size:0.7rem;opacity:0.55;');
    }
    if (status == 'shipped') {
      row.append(_el('span',
              text: 'shipped by ${o['shipped_by_name'] ?? '—'}')
        ..style.cssText = 'font-size:0.7rem;opacity:0.55;');
    }

    Future<void> transition(String to) async {
      await _api.postJson(
          '/studio/shipments/$slug/orders/$oid/transition',
          body: {'to': to});
      await _loadShipment(slug);
      await _loadShipments();
      _rerender(document.getElementById('app') as HTMLElement,
          _lastUser!);
    }

    void tbtn(String label, String to, {bool primary = false}) {
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: label)
        ..style.cssText =
            'font-size:0.75rem;${primary ? 'font-weight:700;' : 'opacity:0.75;'}';
      b.onClick.listen((_) => _guard(() => transition(to)));
      row.append(b);
    }

    if (status == 'pending') {
      tbtn('Pack', 'packed', primary: true);
    } else if (status == 'packed') {
      tbtn('Mark shipped', 'shipped', primary: true);
      tbtn('Reopen', 'pending');
    } else {
      tbtn('Reopen', 'pending');
    }

    // Delete — pending orders anyone; packed/shipped creator/admin
    // (server enforces; hide for non-privileged on packed+).
    final canDelete = status == 'pending' ||
        '${_shipment?['created_by']}' == '$_myUid' ||
        ['admin', 'superAdmin'].contains('${_lastUser?['role'] ?? ''}');
    if (canDelete) {
      final del = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: '✕')
        ..style.cssText = 'font-size:0.65rem;opacity:0.55;padding:0.1rem 0.4rem;';
      del.onClick.listen((_) => _guard(() async {
            if (!window.confirm('Remove this order from the batch?')) return;
            await _api.delete('/studio/shipments/$slug/orders/$oid');
            await _loadShipment(slug);
            await _loadShipments();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      row.append(del);
    }
    return row;
  }

  // ---------- events ----------

  static const _eventScopes = [
    ('upcoming', 'Upcoming'),
    ('past', 'Past'),
    ('all', 'All'),
  ];

  String _eventStatusName(String s) => switch (s) {
        'confirmed' => 'confirmed',
        'done' => 'done',
        'cancelled' => 'cancelled',
        _ => 'planning',
      };

  String _eventWhen(Map<String, dynamic> e) {
    final date = _fmtDate('${e['event_date']}');
    final st = '${e['start_time'] ?? ''}';
    final et = '${e['end_time'] ?? ''}';
    var t = '';
    if (st.isNotEmpty) {
      t = _fmtClock(st);
      if (et.isNotEmpty) t += '–${_fmtClock(et)}';
    }
    final loc = '${e['location'] ?? ''}';
    return [date, t, loc].where((p) => p.isNotEmpty).join(' · ');
  }

  static String _fmtClock(String hhmm) {
    // "19:00" or "19:00:00" → "7:00 PM"
    try {
      final parts = hhmm.split(':');
      var h = int.parse(parts[0]);
      final m = parts[1].padLeft(2, '0');
      final ap = h >= 12 ? 'PM' : 'AM';
      h = h % 12 == 0 ? 12 : h % 12;
      return '$h:$m $ap';
    } catch (_) {
      return hhmm;
    }
  }

  HTMLElement _eventsPane() {
    if (_eventSection == 'venues') return _venuesPane();

    final pane = _el('div', className: 'office-split')
      ..style.cssText = 'flex:1;display:flex;min-height:0;';

    final list = _el('div', className: 'office-list-col')
      ..style.cssText =
          'width:280px;flex-shrink:0;border-right:1px solid rgba(0,0,0,0.12);overflow-y:auto;padding:0.5rem;';
    final sectionRow = _el('div')
      ..style.cssText =
          'display:flex;gap:0.3rem;margin-bottom:0.5rem;';
    for (final s in [('events', 'Events'), ('venues', 'Venues')]) {
      final active = _eventSection == s.$1;
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: s.$2)
        ..style.cssText =
            'font-size:0.72rem;flex:1;${active ? 'outline:2px solid currentColor;' : 'opacity:0.6;'}';
      b.onClick.listen((_) => _guard(() async {
            _eventSection = s.$1;
            await _loadViewData();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      sectionRow.append(b);
    }
    list.append(sectionRow);
    final newBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: '+ Event')
          ..style.cssText = 'font-size:0.78rem;width:100%;margin-bottom:0.5rem;';
    newBtn.onClick.listen((_) => _guard(() async {
          _eventFormOpen = true;
          _event = null;
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    list.append(newBtn);
    final chips = _el('div')
      ..style.cssText = 'display:flex;gap:0.3rem;margin-bottom:0.5rem;';
    for (final s in _eventScopes) {
      final active = _eventScope == s.$1;
      final chip = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: s.$2)
        ..style.cssText =
            'font-size:0.7rem;padding:0.1rem 0.5rem;${active ? 'outline:2px solid currentColor;' : 'opacity:0.6;'}';
      chip.onClick.listen((_) => _guard(() async {
            _eventScope = s.$1;
            await _loadEvents();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      chips.append(chip);
    }
    list.append(chips);
    for (final e in _events) {
      list.append(_eventRow(e));
    }
    if (_events.isEmpty) {
      list.append(_el('p',
              text: _eventScope == 'past'
                  ? 'No past events.'
                  : 'No events — plan a concert, gig, or fair.')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;padding:0.5rem;');
    }
    pane.append(list);

    final detail = _el('div')
      ..style.cssText = 'flex:1;overflow-y:auto;padding:1rem 1.25rem;';
    if (_eventFormOpen) {
      detail.append(_eventForm());
    } else {
      detail.append(_eventDetail());
    }
    pane.append(detail);
    return pane;
  }

  HTMLElement _eventRow(Map<String, dynamic> e) {
    final slug = '${e['slug']}';
    final selected = slug == '${_event?['slug']}' && !_eventFormOpen;
    final expected = (e['expected_cents'] as num?)?.toInt();
    final row = _el('button')
      ..style.cssText =
          'display:block;width:100%;text-align:left;font:inherit;color:inherit;background:transparent;border:none;padding:0.55rem 0.65rem;border-radius:8px;cursor:pointer;margin-bottom:2px;${selected ? 'background:rgba(0,0,0,0.08);' : ''}';
    row.onClick.listen((_) {
      _guard(() async {
        _eventFormOpen = false;
        await _loadEvent(slug);
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
    });
    row
      ..append(_el('div',
              text: '${e['title'] ?? '(untitled)'}',
            )
        ..style.cssText =
            'font-size:0.88rem;font-weight:600;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;')
      ..append(_el('div',
              text:
                  '${_eventWhen(e)}${expected != null && expected > 0 ? ' · est. ${_fmtMoney(expected)}' : ''} · ${_eventStatusName('${e['status']}')}')
        ..style.cssText = 'font-size:0.72rem;opacity:0.6;margin-top:2px;');
    return row;
  }

  // ---------- event create/edit form ----------

  /// Shared form for create (blank) — detail edits fields inline.
  HTMLElement _eventForm() {
    final form = _el('div')
      ..style.cssText = 'max-width:560px;';
    form.append(_el('h3', text: 'New event')
      ..style.cssText = 'margin:0 0 0.75rem;font-size:1rem;');

    HTMLInputElement input(String placeholder, {String type = 'text', String value = ''}) =>
        (document.createElement('input') as HTMLInputElement)
          ..type = type
          ..placeholder = placeholder
          ..value = value
          ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';

    final titleInput = input('Title (e.g. Winter benefit concert)');
    final dateInput = input('Date', type: 'date');
    final timeRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;margin-bottom:0.5rem;';
    final startInput = input('Start', type: 'time')
      ..style.cssText = '${_inputStyle()}flex:1;margin-bottom:0;';
    final endInput = input('End', type: 'time')
      ..style.cssText = '${_inputStyle()}flex:1;margin-bottom:0;';
    timeRow
      ..append(startInput)
      ..append(endInput);
    final venueSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';
    venueSel.append((document.createElement('option') as HTMLOptionElement)
      ..value = ''
      ..text = 'Venue — none / other location');
    for (final v in _venues) {
      venueSel.append((document.createElement('option') as HTMLOptionElement)
        ..value = '${v['slug']}'
        ..text = '${v['name']}${(v['rating_avg'] as num?) != null ? ' ★${v['rating_avg']}' : ''}');
    }
    final locInput = input('Location detail (room, address…)');
    final expInput = input('Expected income (\$ — fundraising events)', type: 'number');
    form
      ..append(titleInput)
      ..append(dateInput)
      ..append(timeRow)
      ..append(venueSel)
      ..append(_venueAddRow(venueSel))
      ..append(locInput)
      ..append(expInput);

    form.append(_el('div', text: 'Notes')
      ..style.cssText = 'font-size:0.82rem;font-weight:600;margin:0.4rem 0 0.35rem;');
    final notesWrap = _richEditor('notes', 'Notes', '', 120, format: 'md');
    form.append(notesWrap);

    final createBtn =
        _el('button', className: 'trellis-btn', text: 'Create event')
          ..style.cssText = 'font-size:0.85rem;margin-top:0.8rem;';
    createBtn.onClick.listen((_) => _guard(() async {
          final title = titleInput.value.trim();
          final date = dateInput.value;
          if (title.isEmpty || date.isEmpty) {
            _status('Title and date are required.', true);
            return;
          }
          final dollars = double.tryParse(expInput.value);
          final data = await _api.postJson('/studio/events', body: {
            'title': title,
            'event_date': date,
            'start_time': startInput.value.isEmpty ? null : startInput.value,
            'end_time': endInput.value.isEmpty ? null : endInput.value,
            'location': locInput.value.trim(),
            'venue_slug': venueSel.value.isEmpty ? null : venueSel.value,
            'expected_cents': dollars == null ? null : (dollars * 100).round(),
            'notes': _richValue(notesWrap, 'notes'),
          });
          final slug = '${(data['event'] as Map?)?['slug'] ?? ''}';
          _eventFormOpen = false;
          await _loadEvents();
          if (slug.isNotEmpty) await _loadEvent(slug);
          _status('Event created.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    form.append(createBtn);
    return form;
  }

  // ---------- event detail ----------

  HTMLElement _eventDetail() {
    final detail = _el('div');
    final e = _event;
    if (e == null) {
      detail.append(_el('p',
              text: _events.isEmpty
                  ? 'No events in this view — plan one.'
                  : 'Select an event, or create a new one.')
        ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      return detail;
    }

    final slug = '${e['slug']}';
    final status = '${e['status'] ?? 'planning'}';

    // Header
    final head = _el('div')
      ..style.cssText =
          'display:flex;align-items:baseline;gap:0.75rem;flex-wrap:wrap;margin-bottom:0.25rem;';
    head.append(_el('h2', text: '${e['title'] ?? '(untitled)'}')
      ..style.cssText = 'margin:0;font-size:1.15rem;');
    head.append(_el('span', text: _eventStatusName(status))
      ..style.cssText =
          'font-size:0.75rem;font-weight:600;opacity:0.75;border:1px solid rgba(0,0,0,0.25);border-radius:10px;padding:0.1rem 0.55rem;');
    detail.append(head);
    detail.append(_el('div', text: _eventWhen(e))
      ..style.cssText = 'font-size:0.9rem;font-weight:600;margin-bottom:0.25rem;');
    detail.append(_el('div',
            text: 'by ${e['created_by_name'] ?? '—'} · updated ${_fmtStamp('${e['updated_at']}')}')
        ..style.cssText = 'font-size:0.78rem;opacity:0.6;margin-bottom:1rem;');

    final expected = (e['expected_cents'] as num?)?.toInt();
    final venue = (e['venue'] as Map?)?.cast<String, dynamic>();
    if (venue != null) {
      final vavg = venue['rating_avg'];
      detail.append(_el('div',
              text: 'Venue: ${venue['name']}'
                  '${vavg != null ? ' ★$vavg (${venue['rating_count'] ?? 0})' : ''}'
                  '${'${venue['location'] ?? ''}'.isNotEmpty ? ' — ${venue['location']}' : ''}')
        ..style.cssText = 'font-size:0.85rem;margin-bottom:0.9rem;');
    }
    if (expected != null && expected > 0) {
      detail.append(_el('div', text: 'Expected to raise: ${_fmtMoney(expected)}')
        ..style.cssText =
            'font-size:0.85rem;font-weight:600;margin-bottom:0.9rem;');
    }

    // Editable fields row — each control gets a visible label so the
    // bare inputs (location, expected $) aren't cryptic.
    final fields = _el('div')
      ..style.cssText =
          'display:grid;grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:0.5rem;margin-bottom:0.9rem;';
    HTMLElement field(String label, HTMLElement control) {
      final wrap = _el('div');
      wrap.append(_el('div', text: label)
        ..style.cssText =
            'font-size:0.72rem;font-weight:600;opacity:0.6;margin-bottom:0.2rem;');
      wrap.append(control);
      return wrap;
    }

    HTMLInputElement mkInput(String type, String value) =>
        (document.createElement('input') as HTMLInputElement)
          ..type = type
          ..value = value
          ..style.cssText = _inputStyle();
    final dateI = mkInput('date', '${e['event_date']}');
    final startI = mkInput('time', '${e['start_time'] ?? ''}');
    final endI = mkInput('time', '${e['end_time'] ?? ''}');
    final venueSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = _inputStyle();
    venueSel.append((document.createElement('option') as HTMLOptionElement)
      ..value = ''
      ..text = 'No venue');
    for (final v in _venues) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = '${v['slug']}'
        ..text = '${v['name']}';
      if ('${v['slug']}' == '${e['venue_slug'] ?? ''}') opt.selected = true;
      venueSel.append(opt);
    }
    final locI = mkInput('text', '${e['location'] ?? ''}')
      ..placeholder = 'Location detail';
    final expI = mkInput('number', expected == null ? '' : '${expected ~/ 100}')
      ..placeholder = 'Expected \$';
    fields
      ..append(field('Date', dateI))
      ..append(field('Start', startI))
      ..append(field('End', endI))
      ..append(field('Venue', venueSel))
      ..append(field('Location detail', locI))
      ..append(field('Expected to raise (\$)', expI));
    detail.append(fields);
    // "+ New venue" sits under the fields row.
    detail.append(_venueAddRow(venueSel));

    // Notes rich editor
    final notesWrap = _richEditor('notes', 'Notes', '${e['notes'] ?? ''}', 140,
        format: 'md');
    detail.append(notesWrap);

    // Save fields + notes
    final saveBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: 'Save details')
          ..style.cssText = 'font-size:0.8rem;margin-top:0.6rem;';
    saveBtn.onClick.listen((_) => _guard(() async {
          final dollars = double.tryParse(expI.value);
          await _api.putJson('/studio/events/$slug', body: {
            'event_date': dateI.value,
            'start_time': startI.value.isEmpty ? null : startI.value,
            'end_time': endI.value.isEmpty ? null : endI.value,
            'location': locI.value.trim(),
            'venue_slug': venueSel.value.isEmpty ? null : venueSel.value,
            'expected_cents': dollars == null ? null : (dollars * 100).round(),
            'notes': _richValue(notesWrap, 'notes'),
          });
          await _loadEvent(slug);
          await _loadEvents();
          _status('Event saved.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    detail.append(saveBtn);

    // Lifecycle actions
    final actions = _el('div')
      ..style.cssText =
          'display:flex;gap:0.5rem;flex-wrap:wrap;margin-top:0.9rem;';
    void act(String label, String to, {bool danger = false}) {
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: label)
        ..style.cssText =
            'font-size:0.8rem;${danger ? 'color:crimson;' : ''}';
      b.onClick.listen((_) => _guard(() async {
            await _api.putJson('/studio/events/$slug', body: {'status': to});
            await _loadEvent(slug);
            await _loadEvents();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      actions.append(b);
    }

    if (status == 'planning') {
      act('Confirm', 'confirmed');
    }
    if (status == 'confirmed') {
      act('Mark done', 'done');
      act('Cancel event', 'cancelled', danger: true);
    }
    if (status == 'done' || status == 'cancelled') {
      act('Reopen', 'planning');
    }
    if (['admin', 'superAdmin'].contains('${_lastUser?['role'] ?? ''}') ||
        '${e['created_by']}' == '$_myUid') {
      final del = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: 'Delete')
        ..style.cssText = 'font-size:0.8rem;color:crimson;';
      del.onClick.listen((_) => _guard(() async {
            if (!window.confirm('Delete this event?')) return;
            await _api.delete('/studio/events/$slug');
            _event = null;
            await _loadEvents();
            _status('Event deleted.');
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      actions.append(del);
    }
    detail.append(actions);
    return detail;
  }

  // ---------- venues ----------

  bool get _isAdmin =>
      ['admin', 'superAdmin'].contains('${_lastUser?['role'] ?? ''}');

  String _stars(num? avg) {
    if (avg == null) return '—';
    final full = avg.round();
    return '★' * full.clamp(0, 5) + '☆' * (5 - full.clamp(0, 5)) +
        ' ${avg.toStringAsFixed(1)}';
  }

  HTMLElement _venuesPane() {
    final pane = _el('div', className: 'office-split')
      ..style.cssText = 'flex:1;display:flex;min-height:0;';

    final list = _el('div', className: 'office-list-col')
      ..style.cssText =
          'width:280px;flex-shrink:0;border-right:1px solid rgba(0,0,0,0.12);overflow-y:auto;padding:0.5rem;';
    final sectionRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.3rem;margin-bottom:0.5rem;';
    for (final s in [('events', 'Events'), ('venues', 'Venues')]) {
      final active = _eventSection == s.$1;
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: s.$2)
        ..style.cssText =
            'font-size:0.72rem;flex:1;${active ? 'outline:2px solid currentColor;' : 'opacity:0.6;'}';
      b.onClick.listen((_) => _guard(() async {
            _eventSection = s.$1;
            await _loadViewData();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      sectionRow.append(b);
    }
    list.append(sectionRow);
    if (_isAdmin) {
      final newBtn = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: '+ Venue')
        ..style.cssText = 'font-size:0.78rem;width:100%;margin-bottom:0.5rem;';
      newBtn.onClick.listen((_) => _guard(() async {
            _venueFormOpen = true;
            _venue = null;
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      list.append(newBtn);
    }
    for (final v in _venues) {
      list.append(_venueRow(v));
    }
    if (_venues.isEmpty) {
      list.append(_el('p',
              text: _isAdmin
                  ? 'No venues yet — add the first one.'
                  : 'No venues yet.')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;padding:0.5rem;');
    }
    pane.append(list);

    final detail = _el('div')
      ..style.cssText = 'flex:1;overflow-y:auto;padding:1rem 1.25rem;';
    if (_venueFormOpen) {
      detail.append(_venueForm());
    } else {
      detail.append(_venueDetail());
    }
    pane.append(detail);
    return pane;
  }

  HTMLElement _venueRow(Map<String, dynamic> v) {
    final slug = '${v['slug']}';
    final selected = slug == '${_venue?['slug']}' && !_venueFormOpen;
    final row = _el('button')
      ..style.cssText =
          'display:block;width:100%;text-align:left;font:inherit;color:inherit;background:transparent;border:none;padding:0.55rem 0.65rem;border-radius:8px;cursor:pointer;margin-bottom:2px;${selected ? 'background:rgba(0,0,0,0.08);' : ''}';
    row.onClick.listen((_) {
      _guard(() async {
        _venueFormOpen = false;
        await _loadVenue(slug);
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
    });
    final avg = v['rating_avg'] as num?;
    final count = (v['rating_count'] as num?)?.toInt() ?? 0;
    row
      ..append(_el('div',
              text: '${v['name'] ?? '(unnamed)'}',
            )
        ..style.cssText =
            'font-size:0.88rem;font-weight:600;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;')
      ..append(_el('div',
              text: '${v['location'] ?? ''}'
                  '${avg != null ? ' · ${_stars(avg)} ($count)' : ''}')
        ..style.cssText = 'font-size:0.72rem;opacity:0.6;margin-top:2px;');
    return row;
  }

  HTMLElement _venueDetail() {
    final detail = _el('div');
    final v = _venue;
    if (v == null) {
      detail.append(_el('p',
              text: _venues.isEmpty
                  ? 'No venues in this view.'
                  : 'Select a venue.')
        ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      return detail;
    }

    final slug = '${v['slug']}';
    final avg = v['rating_avg'] as num?;
    final count = (v['rating_count'] as num?)?.toInt() ?? 0;
    final myRating = (v['my_rating'] as num?)?.toInt();

    final head = _el('div')
      ..style.cssText =
          'display:flex;align-items:baseline;gap:0.75rem;flex-wrap:wrap;margin-bottom:0.25rem;';
    head.append(_el('h2', text: '${v['name']}')
      ..style.cssText = 'margin:0;font-size:1.15rem;');
    head.append(_el('span',
            text: avg != null ? '${_stars(avg)} · $count rating${count == 1 ? '' : 's'}' : 'No ratings yet')
      ..style.cssText = 'font-size:0.8rem;opacity:0.7;');
    detail.append(head);

    for (final line in [
      '${v['location'] ?? ''}',
      '${v['address'] ?? ''}',
    ]) {
      if (line.trim().isNotEmpty) {
        detail.append(_el('div', text: line)
          ..style.cssText = 'font-size:0.88rem;margin-bottom:0.2rem;');
      }
    }
    // Structured contact: name, email, phone (legacy free-text contact
    // still shows if set).
    final contactParts = [
      '${v['contact_name'] ?? ''}'.trim(),
      '${v['contact_email'] ?? ''}'.trim(),
      '${v['contact_phone'] ?? ''}'.trim(),
      '${v['contact'] ?? ''}'.trim(),
    ].where((p) => p.isNotEmpty).toList();
    if (contactParts.isNotEmpty) {
      detail.append(_el('div', text: 'Contact: ${contactParts.join(' · ')}')
        ..style.cssText = 'font-size:0.85rem;margin-bottom:0.2rem;');
    }

    // Capacity + amenities
    final cap = v['capacity'] as num?;
    final amenities = [
      if (v['has_bar'] == true) 'Bar',
      if (v['has_kitchen'] == true) 'Kitchen',
      if (v['has_stage'] == true) 'Stage',
      if (v['has_pa'] == true) 'PA / sound',
    ];
    final facts = <String>[
      if (cap != null) 'Capacity $cap',
      ...amenities,
    ];
    if (facts.isNotEmpty) {
      detail.append(_el('div',
              text: facts.join(' · '))
        ..style.cssText =
            'font-size:0.82rem;opacity:0.75;margin:0.3rem 0 0.2rem;');
    }

    // Website + social links
    final site = '${v['website'] ?? ''}'.trim();
    final socials = (v['social_media'] as List?) ?? const [];
    if (site.isNotEmpty || socials.isNotEmpty) {
      final linkRow = _el('div')
        ..style.cssText =
            'display:flex;gap:0.75rem;flex-wrap:wrap;margin:0.3rem 0 0.4rem;font-size:0.85rem;';
      if (site.isNotEmpty) {
        linkRow.append(_linkEl(site, site));
      }
      for (final s in socials) {
        linkRow.append(_linkEl('$s', '$s'));
      }
      detail.append(linkRow);
    }

    // Cover + interior images, floor plan link
    final cover = '${v['cover_image'] ?? ''}'.trim();
    if (cover.isNotEmpty) {
      detail.append((_el('img')
            ..setAttribute('src', cover)
            ..style.cssText =
                'max-width:100%;max-height:220px;border-radius:8px;object-fit:cover;margin:0.3rem 0;display:block;'));
    }
    final interiors = (v['interior_images'] as List?) ?? const [];
    if (interiors.isNotEmpty) {
      final row = _el('div')
        ..style.cssText = 'display:flex;gap:0.5rem;flex-wrap:wrap;margin:0.3rem 0;';
      for (final u in interiors) {
        final a = document.createElement('a') as HTMLAnchorElement
          ..href = '$u';
        a.append((_el('img')
          ..setAttribute('src', '$u')
          ..style.cssText =
              'width:110px;height:80px;object-fit:cover;border-radius:6px;'));
        row.append(a);
      }
      detail.append(row);
    }
    final floor = '${v['floor_plan'] ?? ''}'.trim();
    if (floor.isNotEmpty) {
      detail.append(_linkEl(floor, 'Floor plan')
        ..style.cssText = 'font-size:0.85rem;margin:0.2rem 0;display:inline-block;');
    }

    for (final field in [
      ('Notes', '${v['notes'] ?? ''}'),
      ('Load-in / setup', '${v['setup_notes'] ?? ''}'),
      ('Accessibility', '${v['accessibility_notes'] ?? ''}'),
    ]) {
      if (field.$2.trim().isNotEmpty) {
        detail.append(_el('div', text: '${field.$1}: ${field.$2}')
          ..style.cssText = 'font-size:0.85rem;opacity:0.8;margin:0.4rem 0;');
      }
    }

    // Community rating — everyone in the studio can rate a venue
    // they've worked with; one rating per person, re-ratable.
    detail.append(_el('div', text: 'Community rating')
      ..style.cssText =
          'font-size:0.82rem;font-weight:600;margin:1rem 0 0.35rem;');
    if (myRating != null) {
      detail.append(_el('div',
              text: 'Your rating: ${'★' * myRating}${'☆' * (5 - myRating)} — pick again below to change it.')
        ..style.cssText = 'font-size:0.8rem;opacity:0.7;margin-bottom:0.4rem;');
    }
    final rateRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;align-items:center;flex-wrap:wrap;';
    final starsSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = '${_inputStyle()}width:auto;';
    for (var i = 1; i <= 5; i++) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = '$i'
        ..text = '$i ★';
      if (myRating == i) opt.selected = true;
      starsSel.append(opt);
    }
    final noteI = (document.createElement('input') as HTMLInputElement)
      ..placeholder = 'What was it like? (optional)'
      ..style.cssText = '${_inputStyle()}flex:1;min-width:180px;';
    final rateBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Rate')
      ..style.cssText = 'font-size:0.8rem;';
    rateBtn.onClick.listen((_) => _guard(() async {
          await _api.postJson('/studio/venues/$slug/rate', body: {
            'rating': int.parse(starsSel.value),
            'note': noteI.value.trim(),
          });
          await _loadVenue(slug);
          await _loadVenues();
          _status('Rating saved.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    rateRow
      ..append(starsSel)
      ..append(noteI)
      ..append(rateBtn);
    detail.append(rateRow);

    final ratings = ((v['ratings'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    if (ratings.isNotEmpty) {
      detail.append(_el('div', text: 'Ratings')
        ..style.cssText =
            'font-size:0.82rem;font-weight:600;margin:1rem 0 0.35rem;');
      for (final r in ratings) {
        final rn = (r['rating'] as num?)?.toInt() ?? 0;
        final note = '${r['note'] ?? ''}'.trim();
        detail.append(_el('div',
                text: '${r['user_name'] ?? '—'} ${'★' * rn}${'☆' * (5 - rn)}'
                    '${note.isEmpty ? '' : ' — $note'}'
                    ' · ${_fmtStamp('${r['updated_at']}')}')
          ..style.cssText = 'font-size:0.82rem;padding:0.25rem 0;');
      }
    }

    // Admin: edit/archive venue record (community ratings stay).
    if (_isAdmin) {
      final adminRow = _el('div')
        ..style.cssText =
            'display:flex;gap:0.5rem;margin-top:1.25rem;flex-wrap:wrap;';
      final editBtn = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: 'Edit venue')
        ..style.cssText = 'font-size:0.8rem;';
      editBtn.onClick.listen((_) => _guard(() async {
            _venueFormOpen = true;
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      adminRow.append(editBtn);
      if ('${v['status']}' != 'archived') {
        final archBtn = _el('button',
            className: 'trellis-btn trellis-btn-sm', text: 'Archive')
          ..style.cssText = 'font-size:0.8rem;color:crimson;';
        archBtn.onClick.listen((_) => _guard(() async {
              if (!window.confirm('Archive "${v['name']}"? It disappears from pickers and lists.')) {
                return;
              }
              await _api.putJson('/admin/venues/${v['id']}',
                  body: {'status': 'archived'});
              _venue = null;
              await _loadVenues();
              _status('Venue archived.');
              _rerender(document.getElementById('app') as HTMLElement,
                  _lastUser!);
            }));
        adminRow.append(archBtn);
      }
      detail.append(adminRow);
    }
    return detail;
  }

  /// "+ New venue" button for event forms — opens a modal to create a
  /// venue without leaving the form; the new slug is selected on the
  /// picker automatically. Non-admins get an empty wrapper.
  HTMLElement _venueAddRow(HTMLSelectElement sel) {
    final wrap = _el('div')
      ..style.cssText = 'margin:-0.3rem 0 0.5rem;';
    if (!_isAdmin) return wrap;

    final btn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '+ New venue')
      ..style.cssText = 'font-size:0.75rem;opacity:0.75;';
    btn.onClick.listen((_) {
      // Build lazily on click — _modal's MutationObserver cleans itself
      // up on the first DOM mutation while detached, so it can't be
      // created ahead of time and appended later.
      late final HTMLElement overlay;

      // Image field: URL input + upload button filling it.
      HTMLElement imageField(String key, String label) {
        final group = _el('div')
          ..style.cssText = 'margin-bottom:0.6rem;font-size:0.85rem;';
        group.append(document.createTextNode('$label '));
        final row = _el('div')
          ..style.cssText = 'display:flex;gap:0.4rem;margin-top:0.2rem;';
        final inp = (document.createElement('input') as HTMLInputElement)
          ..type = 'text'
          ..setAttribute('data-field', key)
          ..placeholder = 'Image URL'
          ..style.cssText = '${_inputStyle()}flex:1;';
        final up = _el('button',
            className: 'trellis-btn trellis-btn-sm', text: 'Upload')
          ..style.cssText = 'font-size:0.78rem;white-space:nowrap;';
        up.onClick.listen((_) => _guard(() async {
              final url = await _pickRichImage();
              if (url != null) inp.value = url;
            }));
        row
          ..append(inp)
          ..append(up);
        group.append(row);
        return group;
      }

      // Multi-image field: textarea (one URL per line) + upload button
      // that appends each picked file as a new line.
      HTMLElement imagesField(String key, String label) {
        final group = _el('div')
          ..style.cssText = 'margin-bottom:0.6rem;font-size:0.85rem;';
        group.append(document.createTextNode('$label '));
        final ta = (document.createElement('textarea') as HTMLTextAreaElement)
          ..rows = 3
          ..setAttribute('data-field', key)
          ..placeholder = 'One image URL per line'
          ..style.cssText =
              'display:block;width:100%;margin-top:0.2rem;${_inputStyle()}font-size:0.85rem;box-sizing:border-box;';
        final up = _el('button',
            className: 'trellis-btn trellis-btn-sm', text: 'Upload images')
          ..style.cssText = 'font-size:0.78rem;margin-top:0.3rem;';
        up.onClick.listen((_) => _guard(() async {
              final input = document.createElement('input') as HTMLInputElement
                ..type = 'file'
                ..accept = 'image/*'
                ..multiple = true;
              final completer = Completer<List<String>>();
              input.onChange.listen((_) async {
                final files = input.files;
                input.remove();
                final urls = <String>[];
                if (files != null) {
                  for (var i = 0; i < files.length; i++) {
                    final f = files.item(i);
                    if (f == null) continue;
                    try {
                      final raw = await _api.uploadFile('/assets/user', f, 'file');
                      final data = (jsonDecode(raw) as Map).cast<String, dynamic>();
                      final url = '${data['url'] ?? ''}';
                      if (url.isNotEmpty) urls.add(url);
                    } catch (_) {/* skip failed file */}
                  }
                }
                completer.complete(urls);
              });
              document.body?.append(input);
              input.click();
              final urls = await completer.future;
              if (urls.isNotEmpty) {
                final existing = ta.value.trim();
                ta.value = existing.isEmpty
                    ? urls.join('\n')
                    : '$existing\n${urls.join('\n')}';
              }
            }));
        group
          ..append(ta)
          ..append(up);
        return group;
      }

      // Amenity checkboxes — read by id in the submit action.
      HTMLElement amenitiesField() {
        final wrap = _el('div')
          ..style.cssText = 'margin-bottom:0.6rem;font-size:0.85rem;';
        wrap.append(document.createTextNode('Amenities '));
        final row = _el('div')
          ..style.cssText =
              'display:flex;gap:0.9rem;flex-wrap:wrap;margin-top:0.25rem;';
        for (final a in [
          ('vn-bar', 'Bar'),
          ('vn-kitchen', 'Kitchen'),
          ('vn-stage', 'Stage'),
          ('vn-pa', 'PA / sound'),
        ]) {
          final cb = document.createElement('input') as HTMLInputElement
            ..type = 'checkbox'
            ..id = a.$1;
          final lab = document.createElement('label') as HTMLLabelElement
            ..htmlFor = a.$1
            ..style.cssText = 'display:flex;gap:0.3rem;align-items:center;cursor:pointer;';
          lab
            ..append(cb)
            ..append(document.createTextNode(a.$2));
          row.append(lab);
        }
        wrap.append(row);
        return wrap;
      }

      List<String> lines(String? raw) => (raw ?? '')
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();

      overlay = _modal('New venue', [
        _field('Name', 'name', '', hint: 'e.g. The Rusty Nail'),
        _field('Address', 'address', ''),
        _field('Location / town', 'location', ''),
        _field('Contact name', 'contact_name', '',
            hint: 'Who to talk to'),
        _field('Contact email', 'contact_email', '', type: 'email'),
        _field('Contact phone', 'contact_phone', '', type: 'tel'),
        _field('Capacity', 'capacity', '', type: 'number'),
        amenitiesField(),
        _field('Website', 'website', ''),
        _field('Social media — one URL per line', 'social_media', '',
            area: true),
        imageField('floor_plan', 'Floor plan'),
        imageField('cover_image', 'Cover image'),
        imagesField('interior_images', 'Interior images'),
      ], [
        ('Add venue', () async {
          final vals = _modalValues(overlay);
          final name = (vals['name'] ?? '').trim();
          if (name.isEmpty) {
            _status('Venue name is required.', true);
            return;
          }
          bool checked(String id) =>
              (overlay.querySelector('#$id') as HTMLInputElement?)
                  ?.checked ==
              true;
          final cap = int.tryParse((vals['capacity'] ?? '').trim());
          final res = await _api.postJson('/admin/venues', body: {
            'name': name,
            'address': (vals['address'] ?? '').trim(),
            'location': (vals['location'] ?? '').trim(),
            'contact_name': (vals['contact_name'] ?? '').trim(),
            'contact_email': (vals['contact_email'] ?? '').trim(),
            'contact_phone': (vals['contact_phone'] ?? '').trim(),
            'capacity': cap,
            'has_bar': checked('vn-bar'),
            'has_kitchen': checked('vn-kitchen'),
            'has_stage': checked('vn-stage'),
            'has_pa': checked('vn-pa'),
            'website': (vals['website'] ?? '').trim(),
            'social_media': lines(vals['social_media']),
            'floor_plan': (vals['floor_plan'] ?? '').trim(),
            'cover_image': (vals['cover_image'] ?? '').trim(),
            'interior_images': lines(vals['interior_images']),
          });
          final venue = (res['venue'] as Map?)?.cast<String, dynamic>();
          final slug = '${venue?['slug'] ?? ''}';
          await _loadVenues();
          if (slug.isNotEmpty) {
            sel.append((document.createElement('option') as HTMLOptionElement)
              ..value = slug
              ..text = name);
            sel.value = slug;
          }
          overlay.remove();
          _status('Venue added.');
        }),
      ]);
      (document.getElementById('app') as HTMLElement).append(overlay);
    });
    wrap.append(btn);
    return wrap;
  }

  HTMLElement _venueForm() {
    final form = _el('div')
      ..style.cssText = 'max-width:560px;';
    final v = _venue;
    form.append(_el('h3',
            text: v == null ? 'New venue' : 'Edit venue')
      ..style.cssText = 'margin:0 0 0.75rem;font-size:1rem;');

    HTMLInputElement input(String placeholder, {String value = ''}) =>
        (document.createElement('input') as HTMLInputElement)
          ..placeholder = placeholder
          ..value = value
          ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';

    final nameI = input('Name (e.g. The Rusty Nail)', value: '${v?['name'] ?? ''}');
    final locI = input('Location / town', value: '${v?['location'] ?? ''}');
    final addrI = input('Street address', value: '${v?['address'] ?? ''}');
    final contactNameI = input('Contact name', value: '${v?['contact_name'] ?? ''}');
    final contactEmailI = input('Contact email', value: '${v?['contact_email'] ?? ''}');
    final contactPhoneI = input('Contact phone', value: '${v?['contact_phone'] ?? ''}');
    final capI = input('Capacity', value: v?['capacity'] == null ? '' : '${v?['capacity']}')
      ..type = 'number';
    final websiteI = input('Website', value: '${v?['website'] ?? ''}');
    final notesI = input('Notes', value: '${v?['notes'] ?? ''}');
    final setupI = input('Load-in / setup notes', value: '${v?['setup_notes'] ?? ''}');
    final accI = input('Accessibility notes', value: '${v?['accessibility_notes'] ?? ''}');

    // Amenity checkboxes
    final amenRow = _el('div')
      ..style.cssText =
          'display:flex;gap:0.9rem;flex-wrap:wrap;margin:0.2rem 0 0.6rem;font-size:0.85rem;';
    final amenBoxes = <String, HTMLInputElement>{};
    for (final a in [
      ('has_bar', 'Bar'),
      ('has_kitchen', 'Kitchen'),
      ('has_stage', 'Stage'),
      ('has_pa', 'PA / sound'),
    ]) {
      final cb = document.createElement('input') as HTMLInputElement
        ..type = 'checkbox'
        ..id = 'vf-${a.$1}';
      if (v?[a.$1] == true) cb.checked = true;
      final lab = document.createElement('label') as HTMLLabelElement
        ..htmlFor = 'vf-${a.$1}'
        ..style.cssText = 'display:flex;gap:0.3rem;align-items:center;cursor:pointer;';
      lab
        ..append(cb)
        ..append(document.createTextNode(a.$2));
      amenRow.append(lab);
      amenBoxes[a.$1] = cb;
    }

    // Social media — one URL per line
    String listToText(dynamic raw) => raw is List
        ? raw.map((e) => '$e').join('\n')
        : '';
    final socialI = (document.createElement('textarea') as HTMLTextAreaElement)
      ..rows = 3
      ..value = listToText(v?['social_media'])
      ..placeholder = 'One URL per line'
      ..style.cssText =
          '${_inputStyle()}width:100%;margin-bottom:0.5rem;font-size:0.85rem;';
    final interiorsI = (document.createElement('textarea') as HTMLTextAreaElement)
      ..rows = 3
      ..value = listToText(v?['interior_images'])
      ..placeholder = 'One image URL per line'
      ..style.cssText =
          '${_inputStyle()}width:100%;margin-bottom:0.5rem;font-size:0.85rem;';

    // Single-image URL field with upload button
    (HTMLElement, HTMLInputElement) imgRow(String placeholder, String value) {
      final row = _el('div')
        ..style.cssText = 'display:flex;gap:0.4rem;margin-bottom:0.5rem;';
      final inp = (document.createElement('input') as HTMLInputElement)
        ..type = 'text'
        ..placeholder = placeholder
        ..value = value
        ..style.cssText = '${_inputStyle()}flex:1;';
      final up = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: 'Upload')
        ..style.cssText = 'font-size:0.78rem;white-space:nowrap;';
      up.onClick.listen((_) => _guard(() async {
            final url = await _pickRichImage();
            if (url != null) inp.value = url;
          }));
      row
        ..append(inp)
        ..append(up);
      return (row, inp);
    }

    final (floorRow, floorUrlI) =
        imgRow('Floor plan image URL', '${v?['floor_plan'] ?? ''}');
    final (coverRow, coverUrlI) =
        imgRow('Cover image URL', '${v?['cover_image'] ?? ''}');
    // Interior upload appends a URL line to the textarea
    final intUp = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Upload images')
      ..style.cssText = 'font-size:0.78rem;margin:0.2rem 0 0.6rem;';
    intUp.onClick.listen((_) => _guard(() async {
          final input = document.createElement('input') as HTMLInputElement
            ..type = 'file'
            ..accept = 'image/*'
            ..multiple = true;
          final completer = Completer<List<String>>();
          input.onChange.listen((_) async {
            final files = input.files;
            input.remove();
            final urls = <String>[];
            if (files != null) {
              for (var i = 0; i < files.length; i++) {
                final f = files.item(i);
                if (f == null) continue;
                try {
                  final raw = await _api.uploadFile('/assets/user', f, 'file');
                  final data = (jsonDecode(raw) as Map).cast<String, dynamic>();
                  final url = '${data['url'] ?? ''}';
                  if (url.isNotEmpty) urls.add(url);
                } catch (_) {/* skip failed file */}
              }
            }
            completer.complete(urls);
          });
          document.body?.append(input);
          input.click();
          final urls = await completer.future;
          if (urls.isNotEmpty) {
            final existing = interiorsI.value.trim();
            interiorsI.value = existing.isEmpty
                ? urls.join('\n')
                : '$existing\n${urls.join('\n')}';
          }
        }));

    form
      ..append(nameI)
      ..append(locI)
      ..append(addrI)
      ..append(contactNameI)
      ..append(contactEmailI)
      ..append(contactPhoneI)
      ..append(capI)
      ..append(amenRow)
      ..append(websiteI)
      ..append(socialI)
      ..append(floorRow)
      ..append(coverRow)
      ..append(interiorsI)
      ..append(intUp)
      ..append(notesI)
      ..append(setupI)
      ..append(accI);

    final saveBtn = _el('button',
        className: 'trellis-btn',
        text: v == null ? 'Create venue' : 'Save venue')
      ..style.cssText = 'font-size:0.85rem;margin-top:0.4rem;';
    saveBtn.onClick.listen((_) => _guard(() async {
          final name = nameI.value.trim();
          if (name.isEmpty) {
            _status('Name is required.', true);
            return;
          }
          List<String> lines(String raw) => raw
              .split('\n')
              .map((l) => l.trim())
              .where((l) => l.isNotEmpty)
              .toList();
          final body = {
            'name': name,
            'location': locI.value.trim(),
            'address': addrI.value.trim(),
            'contact_name': contactNameI.value.trim(),
            'contact_email': contactEmailI.value.trim(),
            'contact_phone': contactPhoneI.value.trim(),
            'capacity': int.tryParse(capI.value.trim()),
            'has_bar': amenBoxes['has_bar']?.checked == true,
            'has_kitchen': amenBoxes['has_kitchen']?.checked == true,
            'has_stage': amenBoxes['has_stage']?.checked == true,
            'has_pa': amenBoxes['has_pa']?.checked == true,
            'website': websiteI.value.trim(),
            'social_media': lines(socialI.value),
            'floor_plan': floorUrlI.value.trim(),
            'cover_image': coverUrlI.value.trim(),
            'interior_images': lines(interiorsI.value),
            'notes': notesI.value.trim(),
            'setup_notes': setupI.value.trim(),
            'accessibility_notes': accI.value.trim(),
          };
          if (v == null) {
            final res = await _api.postJson('/admin/venues', body: body);
            final slug = '${(res['venue'] as Map?)?['slug'] ?? ''}';
            _venueFormOpen = false;
            await _loadVenues();
            if (slug.isNotEmpty) await _loadVenue(slug);
            _status('Venue created.');
          } else {
            await _api.putJson('/admin/venues/${v['id']}', body: body);
            _venueFormOpen = false;
            await _loadVenue('${v['slug']}');
            await _loadVenues();
            _status('Venue saved.');
          }
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    form.append(saveBtn);
    if (v != null) {
      final cancel = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: 'Cancel')
        ..style.cssText = 'font-size:0.8rem;margin-left:0.5rem;';
      cancel.onClick.listen((_) => _guard(() async {
            _venueFormOpen = false;
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      form.append(cancel);
    }
    return form;
  }

  // ---------- projects ----------

  static const _projScopes = [
    ('active', 'Active'),
    ('paused', 'Paused'),
    ('done', 'Done'),
    ('all', 'All'),
  ];
  static const _projStages = ['active', 'paused', 'done', 'archived'];
  static const _linkTypes = ['task', 'note', 'meeting', 'event', 'doc'];

  HTMLElement _projectsPane() {
    final pane = _el('div', className: 'office-split')
      ..style.cssText = 'flex:1;display:flex;min-height:0;';

    final list = _el('div', className: 'office-list-col')
      ..style.cssText =
          'width:280px;flex-shrink:0;border-right:1px solid rgba(0,0,0,0.12);overflow-y:auto;padding:0.5rem;';
    final newBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: '+ Project')
          ..style.cssText = 'font-size:0.78rem;width:100%;margin-bottom:0.5rem;';
    newBtn.onClick.listen((_) => _guard(() async {
          _projFormOpen = true;
          _project = null;
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    list.append(newBtn);
    final chips = _el('div')
      ..style.cssText = 'display:flex;gap:0.3rem;flex-wrap:wrap;margin-bottom:0.5rem;';
    for (final s in _projScopes) {
      final active = _projScope == s.$1;
      final chip = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: s.$2)
        ..style.cssText =
            'font-size:0.7rem;padding:0.1rem 0.5rem;${active ? 'outline:2px solid currentColor;' : 'opacity:0.6;'}';
      chip.onClick.listen((_) => _guard(() async {
            _projScope = s.$1;
            await _loadProjects();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      chips.append(chip);
    }
    list.append(chips);
    for (final p in _projects) {
      list.append(_projectRow(p));
    }
    if (_projects.isEmpty) {
      list.append(_el('p',
              text: 'No projects — group related tasks, notes, and articles.')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;padding:0.5rem;');
    }
    pane.append(list);

    final detail = _el('div')
      ..style.cssText = 'flex:1;overflow-y:auto;padding:1rem 1.25rem;';
    if (_projFormOpen) {
      detail.append(_projectForm());
    } else {
      detail.append(_projectDetail());
    }
    pane.append(detail);
    return pane;
  }

  HTMLElement _projectRow(Map<String, dynamic> p) {
    final slug = '${p['slug']}';
    final selected = slug == '${_project?['slug']}' && !_projFormOpen;
    final links = (p['links'] as List?) ?? const [];
    final series = '${p['series'] ?? ''}';
    final due = p['due_date'] != null ? '${p['due_date']}' : '';
    final row = _el('button')
      ..style.cssText =
          'display:block;width:100%;text-align:left;font:inherit;color:inherit;background:transparent;border:none;padding:0.55rem 0.65rem;border-radius:8px;cursor:pointer;margin-bottom:2px;${selected ? 'background:rgba(0,0,0,0.08);' : ''}';
    row.onClick.listen((_) {
      _guard(() async {
        _projFormOpen = false;
        await _loadProject(slug);
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
    });
    row
      ..append(_el('div',
              text: '${p['title'] ?? '(untitled)'}',
            )
        ..style.cssText =
            'font-size:0.88rem;font-weight:600;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;')
      ..append(_el('div',
              text:
                  '${series.isNotEmpty ? '$series · ' : ''}${due.isNotEmpty ? 'due $due · ' : ''}${'${p['stage'] ?? 'active'}'} · ${links.length} link${links.length == 1 ? '' : 's'}')
        ..style.cssText = 'font-size:0.72rem;opacity:0.6;margin-top:2px;');
    return row;
  }

  // ---------- project create form ----------

  HTMLElement _projectForm() {
    final form = _el('div')
      ..style.cssText = 'max-width:560px;';
    form.append(_el('h3', text: 'New project')
      ..style.cssText = 'margin:0 0 0.75rem;font-size:1rem;');

    HTMLInputElement input(String placeholder, {String value = ''}) =>
        (document.createElement('input') as HTMLInputElement)
          ..type = 'text'
          ..placeholder = placeholder
          ..value = value
          ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.5rem;';

    final titleInput = input('Title (e.g. Issue 12 coverage)');
    final row = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;margin-bottom:0.5rem;';
    final seriesInput = input('Series (optional, e.g. Monthly issues)')
      ..style.cssText = '${_inputStyle()}flex:1;margin-bottom:0;';
    final dueInput = (document.createElement('input') as HTMLInputElement)
      ..type = 'date'
      ..style.cssText = '${_inputStyle()}flex:1;margin-bottom:0;';
    row
      ..append(seriesInput)
      ..append(dueInput);
    form
      ..append(titleInput)
      ..append(row);

    form.append(_el('div', text: 'Notes')
      ..style.cssText = 'font-size:0.82rem;font-weight:600;margin:0.4rem 0 0.35rem;');
    final bodyWrap = _richEditor('body', 'Notes', '', 120, format: 'md');
    form.append(bodyWrap);

    final createBtn =
        _el('button', className: 'trellis-btn', text: 'Create project')
          ..style.cssText = 'font-size:0.85rem;margin-top:0.8rem;';
    createBtn.onClick.listen((_) => _guard(() async {
          final title = titleInput.value.trim();
          if (title.isEmpty) {
            _status('Title is required.', true);
            return;
          }
          final data = await _api.postJson('/studio/projects', body: {
            'title': title,
            'series': seriesInput.value.trim(),
            'due_date': dueInput.value.isEmpty ? null : dueInput.value,
            'body': _richValue(bodyWrap, 'body'),
          });
          final slug = '${(data['project'] as Map?)?['slug'] ?? ''}';
          _projFormOpen = false;
          await _loadProjects();
          if (slug.isNotEmpty) await _loadProject(slug);
          _status('Project created.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    form.append(createBtn);
    return form;
  }

  // ---------- project detail ----------

  HTMLElement _projectDetail() {
    final detail = _el('div');
    final p = _project;
    if (p == null) {
      detail.append(_el('p',
              text: _projects.isEmpty
                  ? 'No projects in this view — create one.'
                  : 'Select a project, or create a new one.')
        ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      return detail;
    }

    final slug = '${p['slug']}';
    final stage = '${p['stage'] ?? 'active'}';

    final head = _el('div')
      ..style.cssText =
          'display:flex;align-items:baseline;gap:0.75rem;flex-wrap:wrap;margin-bottom:0.25rem;';
    head.append(_el('h2', text: '${p['title'] ?? '(untitled)'}')
      ..style.cssText = 'margin:0;font-size:1.15rem;');
    head.append(_el('span', text: stage)
      ..style.cssText =
          'font-size:0.75rem;font-weight:600;opacity:0.75;border:1px solid rgba(0,0,0,0.25);border-radius:10px;padding:0.1rem 0.55rem;');
    detail.append(head);
    detail.append(_el('div',
            text: 'updated ${_fmtStamp('${p['updated_at']}')}')
        ..style.cssText = 'font-size:0.78rem;opacity:0.6;margin-bottom:1rem;');

    // Editable fields: title, series, due, stage
    final fields = _el('div')
      ..style.cssText =
          'display:grid;grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:0.5rem;margin-bottom:0.9rem;';
    HTMLInputElement mkInput(String type, String value, [String ph = '']) =>
        (document.createElement('input') as HTMLInputElement)
          ..type = type
          ..value = value
          ..placeholder = ph
          ..style.cssText = _inputStyle();
    final titleI = mkInput('text', '${p['title'] ?? ''}', 'Title');
    final seriesI = mkInput('text', '${p['series'] ?? ''}', 'Series');
    final dueI = mkInput('date', '${p['due_date'] ?? ''}');
    final stageSel = (document.createElement('select') as HTMLSelectElement)
      ..style.cssText = _inputStyle();
    for (final s in _projStages) {
      stageSel.append((document.createElement('option') as HTMLOptionElement)
        ..value = s
        ..text = s
        ..selected = s == stage);
    }
    fields
      ..append(titleI)
      ..append(seriesI)
      ..append(dueI)
      ..append(stageSel);
    detail.append(fields);

    final bodyWrap = _richEditor('body', 'Notes', '${p['body'] ?? ''}', 140,
        format: 'md');
    detail.append(bodyWrap);

    final saveBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: 'Save details')
          ..style.cssText = 'font-size:0.8rem;margin-top:0.6rem;';
    saveBtn.onClick.listen((_) => _guard(() async {
          final title = titleI.value.trim();
          if (title.isEmpty) {
            _status('Title is required.', true);
            return;
          }
          await _api.putJson('/studio/projects/$slug', body: {
            'title': title,
            'series': seriesI.value.trim(),
            'due_date': dueI.value.isEmpty ? null : dueI.value,
            'stage': stageSel.value,
            'body': _richValue(bodyWrap, 'body'),
          });
          await _loadProject(slug);
          await _loadProjects();
          _status('Project saved.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    detail.append(saveBtn);

    // Linked items
    detail.append(_el('div', text: 'Linked items')
      ..style.cssText =
          'font-size:0.82rem;font-weight:600;margin:1.1rem 0 0.4rem;');
    final items = (p['items'] as List?) ?? const [];
    if (items.isEmpty) {
      detail.append(_el('p', text: 'Nothing linked yet.')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;');
    }
    final linksWrap = _el('div')
      ..style.cssText = 'display:flex;flex-direction:column;gap:0.3rem;';
    for (final it in items.whereType<Map>()) {
      final m = it.cast<String, dynamic>();
      final type = '${m['type']}';
      final itemSlug = '${m['slug']}';
      final chip = _el('div')
        ..style.cssText =
            'display:flex;align-items:center;gap:0.5rem;padding:0.4rem 0.6rem;border:1px solid rgba(0,0,0,0.15);border-radius:8px;font-size:0.85rem;';
      chip.append(_el('span', text: type)
        ..style.cssText =
            'font-size:0.68rem;font-weight:700;text-transform:uppercase;opacity:0.55;width:52px;flex-shrink:0;');
      chip.append(_el('span', text: '${m['title'] ?? '(untitled)'}')
        ..style.cssText = 'flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;');
      chip.append(_el('span', text: '${m['sub'] ?? ''}')
        ..style.cssText = 'font-size:0.72rem;opacity:0.6;');
      final rm = _el('button', text: '✕')
        ..style.cssText =
            'background:none;border:none;cursor:pointer;font-size:0.8rem;opacity:0.5;padding:0 0.2rem;';
      rm.onClick.listen((_) => _guard(() async {
            final raw = ((p['links'] as List?) ?? const [])
                .whereType<Map>()
                .map((e) => e.cast<String, dynamic>())
                .where((l) =>
                    !('${l['type']}' == type && '${l['slug']}' == itemSlug))
                .map((l) => {'type': l['type'], 'slug': l['slug']})
                .toList();
            await _api.putJson('/studio/projects/$slug',
                body: {'links': raw});
            await _loadProject(slug);
            await _loadProjects();
            _rerender(document.getElementById('app') as HTMLElement,
                _lastUser!);
          }));
      chip.append(rm);
      linksWrap.append(chip);
    }
    detail.append(linksWrap);

    // Add-link picker
    final picker = _el('div')
      ..style.cssText =
          'display:flex;gap:0.4rem;align-items:center;margin-top:0.6rem;flex-wrap:wrap;';
    final typeSel = (document.createElement('select') as HTMLSelectElement)
      ..style.cssText = _inputStyle();
    for (final t in _linkTypes) {
      typeSel.append((document.createElement('option') as HTMLOptionElement)
        ..value = t
        ..text = t
        ..selected = t == _linkPickerType);
    }
    final itemSel = (document.createElement('select') as HTMLSelectElement)
      ..style.cssText = _inputStyle();
    void fillItems() {
      final type = _linkPickerType;
      final cands = _linkCandidates[type] ?? const [];
      itemSel.textContent = '';
      var picked = false;
      for (final c in cands) {
        final opt = (document.createElement('option') as HTMLOptionElement)
          ..value = '${c['slug']}'
          ..text =
              '${c['title']}${(c['sub'] ?? '').toString().isNotEmpty ? ' — ${c['sub']}' : ''}';
        if ('${c['slug']}' == _linkPickerSlug) {
          opt.selected = true;
          picked = true;
        }
        itemSel.append(opt);
      }
      if (!picked && itemSel.options.length > 0) {
        itemSel.selectedIndex = 0;
      }
    }

    typeSel.onChange.listen((_) => _guard(() async {
          _linkPickerType = typeSel.value;
          _linkPickerSlug = '';
          await _ensureLinkCandidates(_linkPickerType);
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    picker.append(typeSel);
    picker.append(itemSel);
    final addBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: 'Link')
          ..style.cssText = 'font-size:0.78rem;';
    addBtn.onClick.listen((_) => _guard(() async {
          final type = _linkPickerType;
          await _ensureLinkCandidates(type);
          fillItems();
          final itemSlug = itemSel.value;
          _linkPickerSlug = itemSlug;
          if (itemSlug.isEmpty) {
            _status('Pick an item to link.', true);
            return;
          }
          final raw = ((p['links'] as List?) ?? const [])
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .map((l) => {'type': l['type'], 'slug': l['slug']})
              .toList();
          final exists = raw.any((l) =>
              '${l['type']}' == type && '${l['slug']}' == itemSlug);
          if (!exists) {
            raw.add({'type': type, 'slug': itemSlug});
          }
          await _api.putJson('/studio/projects/$slug',
              body: {'links': raw});
          await _loadProject(slug);
          await _loadProjects();
          _status('Link added.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    picker.append(addBtn);
    detail.append(picker);
    // Kick off candidate load for the current picker type if needed.
    if (!_linkCandidates.containsKey(_linkPickerType)) {
      _ensureLinkCandidates(_linkPickerType).then((_) {
        fillItems();
      });
    } else {
      fillItems();
    }

    // Delete (owner or admin — API enforces)
    final actions = _el('div')
      ..style.cssText = 'margin-top:1rem;';
    final del = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Delete project')
      ..style.cssText = 'font-size:0.8rem;color:crimson;';
    del.onClick.listen((_) => _guard(() async {
          if (!window.confirm('Delete this project and its links?')) return;
          await _api.delete('/studio/projects/$slug');
          _project = null;
          await _loadProjects();
          _status('Project deleted.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    actions.append(del);
    detail.append(actions);
    return detail;
  }

  // ---------- docs list ----------

  /// Kind · status meta line for a doc row, with the status color-coded:
  /// amber = needs review, green = approved, graphite = published, grey = draft.
  HTMLElement _docMeta(String kind, String status) {
    final color = switch (status) {
      'in_review' => '#b45309',
      'approved' => '#15803d',
      'published' => '#3f3f46',
      _ => 'rgba(0,0,0,0.45)',
    };
    final meta = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.35rem;font-size:0.72rem;opacity:0.85;margin-top:2px;';
    meta.append(_el('span')
      ..style.cssText =
          'width:7px;height:7px;border-radius:50%;background:$color;flex-shrink:0;');
    meta.append(_el('span', text: Flatplan.kindLabel(kind))
      ..style.cssText = 'opacity:0.75;');
    meta.append(_el('span', text: '·')..style.cssText = 'opacity:0.5;');
    meta.append(_el('span', text: Flatplan.statusName(status))
      ..style.cssText = 'color:$color;font-weight:600;');
    return meta;
  }

  HTMLElement _docRow(Map<String, dynamic> d) {
    final slug = '${d['slug']}';
    final selected = slug == '${_doc?['slug']}';
    final row = _el('button')
      ..style.cssText =
          'display:block;width:100%;text-align:left;font:inherit;color:inherit;background:transparent;border:none;padding:0.55rem 0.65rem;border-radius:8px;cursor:pointer;margin-bottom:2px;${selected ? 'background:rgba(0,0,0,0.08);' : ''}';
    row.onClick.listen((_) {
      _guard(() async {
        await _loadDoc(slug);
        _rightTab = 'editor';
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
    });
    final docKind = '${d['kind'] ?? 'other'}';
    final docStatus = '${d['status'] ?? 'draft'}';
    row
      ..append(_el('div', text: '${d['title'] ?? '(untitled)'}')
        ..style.cssText = 'font-size:0.88rem;font-weight:600;')
      ..append(_docMeta(docKind, docStatus));
    final tags = (d['tags'] as List?)?.whereType<String>().toList() ??
        const <String>[];
    if (tags.isNotEmpty) {
      row.append(_el('div', text: tags.take(3).join(' · '))
        ..style.cssText =
            'font-size:0.68rem;opacity:0.5;margin-top:2px;');
    }
    return row;
  }

  // ---------- right tabs ----------

  HTMLElement _rightTabs() {
    final tabs = _el('div', className: 'office-tabs')
      ..style.cssText =
          'display:flex;gap:0.25rem;padding:0.5rem 1rem 0;border-bottom:1px solid rgba(0,0,0,0.12);';
    for (final t in [
      ('editor', 'Document'),
      ('assembly', 'Issue assembly'),
      ('flatplan', 'Flatplan'),
    ]) {
      final active = _rightTab == t.$1;
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: t.$2)
        ..style.cssText =
            'font-size:0.8rem;border-radius:6px 6px 0 0;${active ? 'background:rgba(0,0,0,0.09);' : 'opacity:0.6;'}';
      b.onClick.listen((_) {
        _rightTab = t.$1;
        if (t.$1 != 'flatplan') _fpFocus = false;
        _rerender(document.getElementById('app') as HTMLElement, _lastUser!);
      });
      tabs.append(b);
    }
    tabs.append(_el('span')..style.cssText = 'flex:1;');
    tabs.append(_helpBtn(switch (_rightTab) {
      'editor' => 'documents',
      'assembly' => 'assembly',
      _ => 'flatplan',
    }));
    return tabs;
  }

  // ---------- editor pane ----------

  HTMLElement _editorPane() {
    final pane = _el('div')
      ..style.cssText =
          'flex:1;overflow-y:auto;padding:1rem 1.25rem;';
    final d = _doc;
    if (d == null) {
      pane.append(_el('p',
              text: _docs.isEmpty
                  ? 'No documents yet — add a submission or create a draft.'
                  : 'Select a document to edit.')
          ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      final btn =
          _el('button', className: 'trellis-btn trellis-btn-sm', text: '+ New document')
            ..style.cssText = 'font-size:0.8rem;margin-top:0.5rem;';
      btn.onClick.listen((_) => _showDocForm(
          document.getElementById('app') as HTMLElement));
      pane.append(btn);
      return pane;
    }

    final slug = '${d['slug']}';
    final status = '${d['status'] ?? 'draft'}';
    // Published = printed. The whole editor goes read-only; corrections
    // are new retraction documents, never edits.
    final published = status == 'published';

    // Title + meta row
    final titleInput = document.createElement('input') as HTMLInputElement
      ..value = '${d['title'] ?? ''}'
      ..placeholder = 'Title'
      ..disabled = published
      ..style.cssText =
          '${_inputStyle()}font-size:1.05rem;font-weight:600;width:100%;margin-bottom:0.5rem;';
    pane.append(titleInput);

    final meta = _el('div')
      ..style.cssText =
          'display:flex;gap:0.75rem;flex-wrap:wrap;align-items:center;margin-bottom:0.75rem;font-size:0.8rem;';
    meta.append(_el('span',
        text: 'Status: ${Flatplan.statusName(status)}')
      ..style.cssText = 'font-weight:600;');
    meta.append(_el('span',
        text: '${d['word_count'] ?? 0} words · by ${d['by_name'] ?? '—'}')
      ..style.cssText = 'opacity:0.6;');
    if ('${d['reviewed_by'] ?? ''}'.isNotEmpty) {
      meta.append(_el('span', text: '✓ ${d['reviewed_by']}')
        ..style.cssText = 'opacity:0.6;');
    }
    pane.append(meta);

    // Kind + assignee
    final kindSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = _inputStyle();
    for (final k in _kinds) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = k
        ..text = Flatplan.kindLabel(k);
      if (k == '${d['kind'] ?? 'article'}') opt.selected = true;
      kindSel.append(opt);
    }
    kindSel.disabled = published;
    final assignInput = document.createElement('input') as HTMLInputElement
      ..value = '${d['assigned_to'] ?? ''}'
      ..placeholder = 'Assign to (name/email)'
      ..disabled = published
      ..style.cssText = _inputStyle() + 'flex:1;min-width:160px;';
    final tagsInput = document.createElement('input') as HTMLInputElement
      ..value = ((d['tags'] as List?) ?? const [])
          .whereType<String>()
          .join(', ')
      ..placeholder = 'Tags (comma-separated — song, recipe, poem…)'
      ..disabled = published
      ..style.cssText = _inputStyle() + 'flex:1;min-width:160px;';
    final metaRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;margin-bottom:0.75rem;';
    metaRow
      ..append(kindSel)
      ..append(assignInput);
    pane.append(metaRow);
    final tagsRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;margin-bottom:0.75rem;';
    tagsRow.append(tagsInput);
    pane.append(tagsRow);

    // Body — articles are text; images are placed as flatplan frames.
    final bodyWrap = _richEditor('body', 'Body', '${d['body'] ?? ''}', 420,
        images: false);
    if (published) {
      // Lock the contenteditable body + hide the formatting toolbar;
      // text stays selectable for copying.
      bodyWrap.querySelector('.opa-rich-body')
          ?.setAttribute('contenteditable', 'false');
      bodyWrap.querySelector('.opa-rich-toolbar')
          ?.setAttribute('style', 'display:none;');
    }
    pane.append(bodyWrap);

    // Attached media — surfaced at the top of the flatplan asset picker.
    final mediaList = <String>[
      for (final m in (d['media'] as List?) ?? const []) '${m}',
    ];
    final mediaGrid = _el('div')
      ..style.cssText =
          'display:flex;gap:0.4rem;flex-wrap:wrap;margin:0.25rem 0 0.75rem;';
    void renderMedia() {
      mediaGrid.textContent = '';
      for (var i = 0; i < mediaList.length; i++) {
        final thumb = _el('div')
          ..style.cssText =
              'position:relative;width:64px;height:64px;border:1px solid rgba(0,0,0,0.25);border-radius:4px;overflow:hidden;';
        final img = _el('img')
          ..setAttribute('src', mediaList[i])
          ..style.cssText =
              'width:100%;height:100%;object-fit:cover;display:block;';
        thumb.append(img);
        if (!published) {
          final rm = _el('button', text: '✕')
            ..style.cssText =
                'position:absolute;top:1px;right:1px;width:16px;height:16px;padding:0;'
                'font-size:0.65rem;line-height:16px;border:none;border-radius:50%;'
                'background:rgba(0,0,0,0.7);color:#f4f4f4;cursor:pointer;';
          rm.onClick.listen((_) {
            mediaList.removeAt(i);
            renderMedia();
          });
          thumb.append(rm);
        }
        mediaGrid.append(thumb);
      }
      if (mediaList.isEmpty) {
        mediaGrid.append(_el('span',
                text: 'No media attached — images are placed in the flatplan')
            ..style.cssText = 'font-size:0.75rem;opacity:0.6;align-self:center;');
      }
    }

    final mediaHead = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.6rem;margin:0.5rem 0 0.25rem;';
    mediaHead.append(_el('span', text: 'Attached media')
      ..style.cssText =
          'font-size:0.75rem;font-weight:700;letter-spacing:0.04em;text-transform:uppercase;opacity:0.7;');
    final addMedia = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '🖼 Add media…')
      ..style.cssText = 'font-size:0.72rem;';
    addMedia.onClick.listen((_) {
      OpaImagePicker.open(assetType: 'image', onSelect: (url) {
        if (!mediaList.contains(url)) mediaList.add(url);
        renderMedia();
      });
    });
    if (published) addMedia.style.display = 'none';
    mediaHead.append(addMedia);
    renderMedia();
    pane
      ..append(mediaHead)
      ..append(mediaGrid);

    // Action bar
    final actions = _el('div')
      ..style.cssText =
          'display:flex;gap:0.5rem;flex-wrap:wrap;margin-top:0.75rem;';
    void act(String label, Future<void> Function() fn,
        {bool danger = false}) {
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: label)
        ..style.cssText =
            'font-size:0.82rem;${danger ? 'color:crimson;' : ''}';
      b.onClick.listen((_) => _guard(fn));
      actions.append(b);
    }

    Future<void> save() async {
      await _api.putJson('/pencraft/docs/$slug', body: {
        'title': titleInput.value.trim(),
        'kind': kindSel.value,
        'assigned_to': assignInput.value.trim(),
        'tags': tagsInput.value.trim(),
        'media': mediaList,
        'body': _richValue(bodyWrap, 'body'),
      });
      await _loadDoc(slug);
      await _loadDocs();
      _status('Saved.');
      _rerender(document.getElementById('app') as HTMLElement, _lastUser!);
    }

    if (published) {
      actions.append(_el('div',
              text: 'Published — locked for print. File a retraction to correct it.')
          ..style.cssText =
              'font-size:0.82rem;opacity:0.65;align-self:center;');
    } else {
      act('Save', save);
    }
    switch (status) {
      case 'draft':
        act('Submit for review', () async {
          await save();
          await _api.postJson('/pencraft/docs/$slug/submit');
          await _afterAction(slug);
        });
        act('Delete', () async {
          if (!window.confirm('Delete this draft?')) return;
          await _api.delete('/pencraft/docs/$slug');
          _doc = null;
          await _loadDocs();
          _status('Deleted.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }, danger: true);
      case 'in_review':
        act('Approve', () async {
          await save();
          await _api.postJson('/pencraft/docs/$slug/approve');
          await _afterAction(slug);
        });
        act('Request changes', () async {
          _docSendBackModal(slug, save,
              title: 'Request changes',
              action: 'request-changes',
              button: 'Send back to draft');
        });
      case 'approved':
        // Editors can mistap approve — send it back to draft with an
        // optional note. Real publishing stays lock-driven.
        act('Send back to draft', () async {
          _docSendBackModal(slug, save,
              title: 'Send back to draft',
              action: 'unapprove',
              button: 'Send back',
              noteLabel: 'Reason (optional)',
              footnote: 'The document returns to draft and can be edited.');
        });
    }
    pane.append(actions);

    // Review notes — standalone comments accumulate here without moving
    // the doc through the pipeline; request-changes notes are tagged too.
    final notes = (d['revision_notes'] as List?) ?? const [];
    final card = _el('div')
      ..style.cssText =
          'margin-top:1.25rem;border:1px solid rgba(200,160,40,0.4);border-radius:8px;padding:0.75rem 1rem;';
    card.append(_el('div', text: 'Review notes')
      ..style.cssText =
          'font-size:0.75rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;margin-bottom:0.4rem;');
    if (notes.isEmpty) {
      card.append(_el('p', text: 'No notes yet — start the discussion below.')
        ..style.cssText = 'font-size:0.82rem;opacity:0.55;margin:0 0 0.5rem;');
    }
    for (final n in notes.whereType<Map>()) {
      final isChanges = '${n['kind'] ?? ''}' == 'changes';
      final row = _el('div')
        ..style.cssText = 'font-size:0.82rem;padding:0.15rem 0;';
      row.append(_el('span',
              text: isChanges ? '⚑ ' : '• ',
            )
          ..style.cssText = isChanges ? 'color:#8a6d1a;' : '');
      row.append(_el('span', text: '${n['note']}')
        ..style.cssText = 'white-space:pre-wrap;');
      row.append(_el('span',
              text: ' — ${n['by'] ?? ''} · ${_fmtDate('${n['at']}')}')
          ..style.cssText = 'opacity:0.55;font-size:0.78rem;');
      card.append(row);
    }
    // Add-note composer — visible to author and admins (server enforces).
    final noteRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.4rem;margin-top:0.5rem;';
    final noteI = document.createElement('input') as HTMLInputElement
      ..placeholder = 'Add a review note…'
      ..style.cssText = '${_inputStyle()}flex:1;';
    final noteBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Add note')
      ..style.cssText = 'font-size:0.78rem;';
    Future<void> postNote() async {
      final note = noteI.value.trim();
      if (note.isEmpty) return;
      await _api.postJson('/pencraft/docs/$slug/notes', body: {'note': note});
      await _afterAction(slug);
    }

    noteBtn.onClick.listen((_) => _guard(postNote));
    noteI.onKeyDown.listen((KeyboardEvent e) {
      if (e.key == 'Enter') {
        e.preventDefault();
        _guard(postNote);
      }
    });
    noteRow
      ..append(noteI)
      ..append(noteBtn);
    card.append(noteRow);
    pane.append(card);

    return pane;
  }

  /// Send-back modal shared by request-changes (in_review → draft) and
  /// unapprove (approved → draft): optional note, saves pending edits,
  /// POSTs the transition, reloads.
  void _docSendBackModal(
    String slug,
    Future<void> Function() save, {
    required String title,
    required String action,
    required String button,
    String noteLabel = 'What needs to change?',
    String hint = 'Shown to the author as a revision note — optional.',
    String footnote = 'The document goes back to draft.',
  }) {
    late final HTMLElement overlay;
    overlay = _modal(title, [
      _field(noteLabel, 'note', '', area: true, hint: hint),
      _el('p', text: footnote)
        ..style.cssText = 'font-size:0.78rem;opacity:0.6;margin:0 0 0.4rem;',
    ], [
      (button, () async {
        final note = _modalValues(overlay)['note'] ?? '';
        overlay.remove();
        await save();
        await _api.postJson('/pencraft/docs/$slug/$action',
            body: {'note': note});
        await _afterAction(slug);
      }),
    ]);
    (document.getElementById('app') as HTMLElement).append(overlay);
  }

  Future<void> _afterAction(String slug) async {
    await _loadDoc(slug);
    await _loadDocs();
    await _loadIssueDetail();
    _status('Updated — ${Flatplan.statusName('${_doc?['status']}')}.');
    _rerender(document.getElementById('app') as HTMLElement, _lastUser!);
  }

  // ---------- assembly pane ----------

  HTMLElement _assemblyPane() {
    final pane = _el('div')
      ..style.cssText =
          'flex:1;overflow-y:auto;padding:1rem 1.25rem;';
    final issue = _issueDetail;
    if (issue == null) {
      pane.append(_el('p', text: 'No issue selected.')
        ..style.cssText = 'opacity:0.65;');
      return pane;
    }

    // Issue meta
    final meta = _el('div')
      ..style.cssText =
          'display:flex;gap:0.75rem;align-items:center;flex-wrap:wrap;margin-bottom:1rem;font-size:0.85rem;';
    meta.append(_el('strong', text: '${issue['title']}'));
    meta.append(_el('span',
        text: '${issue['status']}${'${issue['release_date'] ?? ''}'.isNotEmpty ? ' · pub ${issue['release_date']}' : ''}${'${issue['submissions_due'] ?? ''}'.isNotEmpty ? ' · due ${issue['submissions_due']}' : ''}${'${issue['edition'] ?? ''}'.isNotEmpty ? ' · ${issue['edition']}' : ''}')
      ..style.cssText = 'opacity:0.65;');
    pane.append(meta);

    // Contents list — drag + buttons reorder
    final resolved = ((issue['resolved'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    final listEl = _el('div')
      ..id = 'issue-contents'
      ..style.cssText =
          'border:1px dashed rgba(0,0,0,0.20);border-radius:8px;min-height:60px;margin-bottom:0.75rem;';

    for (var i = 0; i < resolved.length; i++) {
      final doc = resolved[i];
      listEl.append(_assemblyRow(issue, doc, i));
    }
    if (resolved.isEmpty) {
      listEl.append(_el('div',
              text: 'No documents in this issue yet — add approved pieces below.')
          ..style.cssText =
              'padding:1rem;font-size:0.85rem;opacity:0.6;text-align:center;');
    }
    pane.append(listEl);

    // Add doc select
    final avail = ((issue['available'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    if (avail.isNotEmpty) {
      final sel = document.createElement('select') as HTMLSelectElement
        ..style.cssText = _inputStyle() + 'width:100%;margin-bottom:0.75rem;';
      final opt0 = document.createElement('option') as HTMLOptionElement
        ..value = ''
        ..text = '+ Add document to issue…';
      sel.append(opt0);
      for (final a in avail) {
        final opt = document.createElement('option') as HTMLOptionElement
          ..value = '${a['slug']}'
          ..text = '${a['title']} (${a['kind']})';
        sel.append(opt);
      }
      sel.onChange.listen((_) {
        final doc = sel.value;
        if (doc.isEmpty) return;
        _guard(() async {
          await _api.postJson(
              '/pencraft/issues/${issue['slug']}/items',
              body: {'doc': doc});
          await _loadIssueDetail();
          _status('Added to issue.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        });
      });
      pane.append(sel);
    }

    // Order save + status
    final foot = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;align-items:center;';

    final statusSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = _inputStyle();
    for (final s in _issueStatuses) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = s
        ..text = s;
      if (s == '${issue['status']}') opt.selected = true;
      statusSel.append(opt);
    }
    foot.append(statusSel);

    final saveBtn =
        _el('button', className: 'trellis-btn trellis-btn-sm', text: 'Save order + status')
          ..style.cssText = 'font-size:0.82rem;';
    saveBtn.onClick.listen((_) => _guard(() async {
          // DOM order is authoritative — drag and arrows already
          // persist, this captures anything not yet saved.
          final rows = document.querySelectorAll('#issue-contents [data-sort-item]');
          final order = <String>[];
          for (var i = 0; i < rows.length; i++) {
            final node = rows.item(i);
            final v = node != null && node.isA<Element>()
                ? ((node as Element).getAttribute('data-sort-item') ?? '')
                : '';
            if (v.isNotEmpty) order.add(v);
          }
          await _api.putJson('/pencraft/issues/${issue['slug']}', body: {
            'items': order,
            'status': statusSel.value,
          });
          await _loadIssueDetail();
          _status('Issue saved.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    foot.append(saveBtn);
    pane.append(foot);

    if ('${issue['notes'] ?? ''}'.isNotEmpty) {
      pane.append(_el('p', text: 'Notes: ${issue['notes']}')
        ..style.cssText = 'font-size:0.8rem;opacity:0.6;margin-top:1rem;');
    }

    return pane;
  }

  HTMLElement _assemblyRow(Map<String, dynamic> issue,
      Map<String, dynamic> doc, int index) {
    final issueSlug = '${issue['slug']}';
    final docSlug = '${doc['slug']}';
    final row = _el('div')
      ..setAttribute('data-sort-item', docSlug)
      ..setAttribute('draggable', 'true')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.5rem;padding:0.5rem 0.65rem;border-bottom:1px solid rgba(0,0,0,0.07);font-size:0.85rem;cursor:grab;';
    row.append(_el('span', text: '${index + 1}.')
      ..style.cssText = 'opacity:0.5;min-width:1.4em;');
    final asmKind = '${doc['kind'] ?? 'other'}';
    final asmStatus = '${doc['status'] ?? 'draft'}';
    row.append(_el('span',
            text:
                '${doc['title'] ?? '(untitled)'} · ${Flatplan.kindLabel(asmKind)} · ${Flatplan.statusName(asmStatus)}')
        ..style.cssText = 'flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;');

    void move(int dir) {
      _guard(() async {
        final items = ((issue['items'] as List?) ?? const [])
            .map((e) => '$e')
            .toList();
        final from = items.indexOf(docSlug);
        final to = from + dir;
        if (from < 0 || to < 0 || to >= items.length) return;
        final v = items.removeAt(from);
        items.insert(to, v);
        await _api.putJson('/pencraft/issues/$issueSlug',
            body: {'items': items});
        await _loadIssueDetail();
        _rerender(document.getElementById('app') as HTMLElement, _lastUser!);
      });
    }

    for (final (label, dir) in [('\u2191', -1), ('\u2193', 1)]) {
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: label)
        ..style.cssText = 'font-size:0.75rem;padding:0.15rem 0.4rem;';
      b.onClick.listen((_) => move(dir));
      row.append(b);
    }
    final rm = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '\u2715')
      ..style.cssText = 'font-size:0.75rem;padding:0.15rem 0.4rem;color:crimson;';
    rm.onClick.listen((_) => _guard(() async {
          await _api.delete(
              '/pencraft/issues/$issueSlug/items/$docSlug');
          await _loadIssueDetail();
          _status('Removed from issue.');
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        }));
    row.append(rm);

    // HTML5 drag reorder — persists immediately on drop.
    row.addEventListener('dragstart', ((DragEvent e) {
      _dragDocSlug = docSlug;
      e.dataTransfer?.setData('text/plain', docSlug);
      e.dataTransfer?.effectAllowed = 'move';
      row.style.opacity = '0.4';
    }).toJS);
    row.addEventListener('dragend', ((Event e) {
      row.style.opacity = '';
      _dragDocSlug = null;
    }).toJS);
    row.addEventListener('dragover', ((DragEvent e) {
      if (_dragDocSlug == null) return;
      e.preventDefault();
      if (e.dataTransfer != null) e.dataTransfer!.dropEffect = 'move';
    }).toJS);
    row.addEventListener('drop', ((DragEvent e) {
      if (_dragDocSlug == null || _dragDocSlug == docSlug) return;
      e.preventDefault();
      final fromSlug = _dragDocSlug!;
      _dragDocSlug = null;
      _guard(() async {
        final items = ((issue['items'] as List?) ?? const [])
            .map((e) => '$e')
            .toList();
        final from = items.indexOf(fromSlug);
        var to = items.indexOf(docSlug);
        if (from < 0 || to < 0) return;
        final v = items.removeAt(from);
        if (from < to) to -= 1;
        items.insert(to, v);
        await _api.putJson('/pencraft/issues/$issueSlug',
            body: {'items': items});
        await _loadIssueDetail();
        _status('Order saved.');
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
    }).toJS);

    return row;
  }

  // ---------- flatplan (page layout) ----------

  HTMLElement _flatplanPane() {
    final pane = _el('div')
      ..style.cssText = _fpFocus
          ? 'flex:1;min-height:0;display:flex;flex-direction:column;overflow:hidden;padding:0.6rem 1rem;'
          : 'flex:1;overflow-y:auto;padding:1rem 1.25rem;';
    final issue = _issueDetail;
    if (issue == null) {
      pane.append(_el('p',
              text: 'Select an issue in the assembly tab to work on its flatplan.')
        ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      return pane;
    }
    final slug = '${issue['slug']}';
    final fp = ((issue['flatplan'] as Map?)?.cast<String, dynamic>()) ??
        Map<String, dynamic>.from(Flatplan.defaultFlatplan);
    final pages = (fp['pages'] as List?) ?? const [];
    final sheetLabel = Flatplan.sheetInfo(fp).label;

    // Toolbar: sheet/pages summary + edit toggle
    final bar = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.75rem;margin-bottom:0.9rem;font-size:0.85rem;';
    bar.append(_el('strong', text: 'Flatplan')
      ..style.cssText = 'font-size:0.95rem;');
    bar.append(_el('span',
            text: '$sheetLabel · ${pages.length} page${pages.length == 1 ? '' : 's'}')
        ..style.cssText = 'opacity:0.6;');
    bar.append(_el('span')..style.cssText = 'flex:1;');
    if (!_fpEditor.editing) {
      // View switcher: individual pages vs folded physical sheets.
      final viewSeg = _el('div')
        ..style.cssText =
            'display:flex;border:1px solid rgba(0,0,0,0.25);border-radius:6px;overflow:hidden;';
      for (final (label, fold) in [
        ('Pages', false),
        ('Fold (sheets)', true),
      ]) {
        final active = _flatplanFold == fold;
        final vb = _el('button', text: label)
          ..style.cssText =
              'font-size:0.75rem;padding:0.28rem 0.7rem;border:none;cursor:pointer;'
              '${active ? 'background:#3f3f46;color:#f4f4f4;' : 'background:transparent;color:inherit;opacity:0.65;'}';
        vb.onClick.listen((_) {
          _flatplanFold = fold;
          _rerender(document.getElementById('app') as HTMLElement,
              _lastUser!);
        });
        viewSeg.append(vb);
      }
      viewSeg.title =
          'Pages: each flatplan page as a sheet face · Fold: physical sheets with front/back pairing';
      bar.append(viewSeg);
      final framesBtn = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: 'Edit layout')
        ..style.cssText = 'font-size:0.78rem;';
      framesBtn.onClick.listen((_) {
        _fpEditor.editing = true;
        _rerender(document.getElementById('app') as HTMLElement,
            _lastUser!);
      });
      bar.append(framesBtn);
      final printBtn = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: 'Print / PDF')
        ..style.cssText = 'font-size:0.78rem;';
      printBtn.onClick.listen((_) => _guard(() async {
            _flatplanPrint();
          }));
      bar.append(printBtn);
      final duplexPrintBtn = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: 'Print fold order')
        ..style.cssText = 'font-size:0.78rem;';
      duplexPrintBtn.title =
          'Print in press order: each sheet\'s front then back (1,12,2,11…)';
      duplexPrintBtn.onClick.listen((_) => _guard(() async {
            _flatplanPrint(duplex: true);
          }));
      bar.append(duplexPrintBtn);
      final linkBtn = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: 'Copy link')
        ..style.cssText = 'font-size:0.78rem;';
      linkBtn.title =
          'Copy a link that opens this flatplan view directly';
      linkBtn.onClick.listen((_) async {
        final url = Uri.base.replace(queryParameters: {
          'view': 'publication',
          'issue': slug,
          'tab': 'flatplan',
        }).toString();
        try {
          await window.navigator.clipboard.writeText(url).toDart;
          _status('Flatplan link copied.');
        } catch (_) {
          _status('Could not copy — link: $url', true);
        }
      });
      bar.append(linkBtn);
    }
    final focusBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm',
        text: _fpFocus ? '✕ Exit focus' : '⛶ Focus')
      ..style.cssText = 'font-size:0.78rem;';
    focusBtn.title =
        'Distraction-free flatplan — hides the office chrome and moves layers left';
    focusBtn.onClick.listen((_) {
      _fpFocus = !_fpFocus;
      _rerender(document.getElementById('app') as HTMLElement,
          _lastUser!);
    });
    bar.append(focusBtn);
    pane.append(bar);

    if (_fpEditor.editing) {
      _fpEditor.pane(pane, slug, issue, fp,
          toolsLeft: _fpFocus, fill: _fpFocus);
      return pane;
    }

    if (pages.isEmpty) {
      pane.append(_el('p',
              text: 'No pages yet — hit "Edit layout" and add a page with frames.')
        ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      return pane;
    }

    final docs = Flatplan.docLookup(_docs, issue);
    if (_flatplanFold) {
      pane.append(Flatplan.foldView(pages, docs, fp));
    } else {
      var pi = 0;
      for (final p in pages.whereType<Map>()) {
        final sh =
            Flatplan.sheet(p.cast<String, dynamic>(), docs, fp, index: pi++);
        FlatplanExport.attachButtons(sh, fp, status: _status);
        pane.append(sh);
      }
    }
    // Auto-fit typeset fonts once the pane has been laid out.
    Future.delayed(const Duration(milliseconds: 150),
        () => Flatplan.autoFitAll(pane));
    return pane;
  }

  /// Print/PDF export: injects a .flatplan-print area at body level
  /// with each page as an inch-sized sheet, then window.print(). The
  /// print stylesheet hides everything else. "Save as PDF" in the
  /// print dialog produces the PDF — no server round-trip.
  Future<void> _flatplanPrint({bool duplex = false}) async {
    final issue = _issueDetail;
    if (issue == null) return;
    final fp = ((issue['flatplan'] as Map?)?.cast<String, dynamic>()) ??
        Map<String, dynamic>.from(Flatplan.defaultFlatplan);
    final allPages = ((fp['pages'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    if (allPages.isEmpty) {
      _status('Nothing to print — the flatplan has no pages.', true);
      return;
    }
    // Duplex/fold order: sheet i prints page i (front) then page
    // N-1-i (back) consecutively — 1,12,2,11,… for a 12-page issue.
    final pages = <Map<String, dynamic>>[];
    if (duplex) {
      final n = allPages.length;
      for (var i = 0; i < n; i++) {
        final b = n - 1 - i;
        if (b <= i) break;
        pages.add(allPages[i]);
        pages.add(allPages[b]);
      }
      if (n.isOdd) pages.add(allPages[n ~/ 2]);
    } else {
      pages.addAll(allPages);
    }
    final docs = Flatplan.docLookup(_docs, issue);
    final info = Flatplan.sheetInfo(fp);

    // Size the sheet to the physical page and hint @page so the
    // browser's print dialog defaults to matching paper.
    final pageStyle = _el('style')
      ..textContent =
          '@page{size:${info.w}in ${info.h}in;margin:0;}';
    document.head?.append(pageStyle);

    final root = _el('div')..className = 'flatplan-print';
    for (final p in pages.whereType<Map>()) {
      final pm = p.cast<String, dynamic>();
      final sheet = _el('div')
        ..className = 'fp-sheet'
        ..style.cssText =
            'position:relative;width:${info.w}in;aspect-ratio:${info.w / info.h};'
            'background:#fff;color:#222;border:1px solid #ccc;overflow:hidden;';
      for (final f in ((pm['frames'] as List?) ?? const [])
          .whereType<Map>()) {
        sheet.append(Flatplan.frame(f.cast<String, dynamic>(), docs));
      }
      root.append(sheet);
    }
    document.body?.append(root);

    // Measure offscreen before printing so doc frames auto-fit their
    // typeset fonts at print-sheet size (display:none can't be
    // measured, so briefly render it laid-out but invisible).
    root.style.display = 'block';
    root.style.position = 'fixed';
    root.style.left = '-10000px';
    root.style.top = '0';
    root.style.visibility = 'hidden';
    await Flatplan.autoFitAll(root);
    // Restore stylesheet control so @media print rules apply.
    root.style.display = '';
    root.style.position = '';
    root.style.left = '';
    root.style.top = '';
    root.style.visibility = '';

    var cleaned = false;
    void cleanup() {
      if (cleaned) return;
      cleaned = true;
      root.remove();
      pageStyle.remove();
    }

    window.addEventListener('afterprint', ((Event _) => cleanup()).toJS);
    // Fallback if afterprint never fires (some browsers/dialogs).
    Timer(const Duration(seconds: 90), cleanup);
    window.print();
  }


  // ---------- forms ----------



  // ---------- chat (MessagingApi) ----------

  /// Chat tab: conversation list + thread + composer, same data flow the
  /// old floating panel used. Rebuilt on each visit; conversation state
  /// (_chatConvId/_chatDetail) survives tab switches via _resetChatDom.
  HTMLElement _chatTabPane(Map<String, dynamic> user) {
    _resetChatDom();
    _chatUserId = (user['id'] as num?)?.toInt() ?? 0;
    _chatUser = user;

    final pane = _el('div')
      ..style.cssText =
          'flex:1;display:flex;flex-direction:column;min-height:0;';

    final bar = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.5rem;padding:0.55rem 1.25rem;border-bottom:1px solid rgba(0,0,0,0.12);';
    bar.append(_el('strong', text: 'Chat')
      ..style.cssText = 'font-size:0.95rem;');
    bar.append(_el('span')..style.cssText = 'flex:1;');
    final newBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'New')
      ..style.cssText = 'font-size:0.78rem;';
    newBtn.onClick.listen((_) => _showMemberPicker());
    bar.append(newBtn);
    final callBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '📞 Call')
      ..style.cssText = 'font-size:0.78rem;';
    callBtn.onClick.listen((_) => _showCallPanel(
        document.getElementById('app') as HTMLElement, user));
    bar.append(callBtn);
    pane.append(bar);

    final box = _el('div')
      ..style.cssText =
          'flex:1;display:flex;flex-direction:column;min-height:0;';
    final listBox = _el('div')
      ..style.cssText =
          'flex:1;overflow-y:auto;padding:0.75rem 1.25rem;';
    final threadBox = _el('div')
      ..style.cssText =
          'flex:1;overflow-y:auto;padding:0.75rem 1.25rem;display:none;flex-direction:column;gap:6px;';
    box.append(listBox);
    box.append(threadBox);

    // "Replying to…" banner — shown above the composer while a reply
    // target is set; _paintChat fills/clears it.
    final replyBar = _el('div')
      ..style.cssText =
          'display:none;gap:0.5rem;align-items:center;padding:0.4rem 1.25rem;font-size:0.78rem;border-top:1px solid rgba(0,0,0,0.09);';
    box.append(replyBar);

    final inputRow = _el('div')
      ..style.cssText =
          'display:none;gap:0.5rem;padding:0.6rem 1.25rem;border-top:1px solid rgba(0,0,0,0.12);';
    final input = document.createElement('textarea') as HTMLTextAreaElement
      ..placeholder = 'Message…'
      ..rows = 1
      ..style.cssText =
          'flex:1;resize:none;padding:0.45rem 0.6rem;border-radius:8px;border:1px solid rgba(0,0,0,0.20);background:transparent;color:inherit;font:inherit;font-size:0.85rem;';

    // Attachment picker — image or short video, uploaded to user-assets
    // then sent as its own message (current text becomes the caption).
    final fileInput = document.createElement('input') as HTMLInputElement
      ..type = 'file'
      ..accept = 'image/*,video/*'
      ..style.display = 'none';
    fileInput.onChange.listen((_) {
      final files = fileInput.files;
      final file = files != null && files.length > 0 ? files.item(0) : null;
      fileInput.value = '';
      if (file == null) return;
      final convId = _chatConvId;
      final caption = input.value.trim();
      if (convId == null) return;
      _guard(() async {
        _status('Uploading…');
        try {
          final raw = await _api.uploadFile('/assets/user', file, 'file');
          final data = (jsonDecode(raw) as Map).cast<String, dynamic>();
          final url = '${data['url'] ?? ''}';
          if (url.isEmpty) {
            _status('Upload failed — no URL returned.', true);
            return;
          }
          input.value = '';
          await _api.postJson('/conversations/$convId/messages', body: {
            'message_type': '${file.type}'.startsWith('video/') ? 'video' : 'image',
            'attachment_url': url,
            'body': caption.isEmpty ? null : caption,
            'reply_to_id': _chatReplyTo?['id'],
          });
          _chatReplyTo = null;
          await _chatRefresh();
          _status('Sent.');
        } catch (e) {
          _status('Upload failed: $e', true);
        }
      });
    });
    final attachBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '📎')
      ..style.cssText = 'font-size:0.85rem;';
    attachBtn.title = 'Send an image or video';
    attachBtn.onClick.listen((_) => fileInput.click());

    final pollBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '📊')
      ..style.cssText = 'font-size:0.85rem;';
    pollBtn.title = 'Start a poll';
    pollBtn.onClick.listen((_) => _showPollComposer());

    final sendBtn = _el('button', className: 'trellis-btn', text: 'Send')
      ..style.cssText = 'font-size:0.85rem;';
    void send() {
      final bodyText = input.value.trim();
      final convId = _chatConvId;
      if (bodyText.isEmpty || convId == null) return;
      input.value = '';
      _guard(() async {
        await _api.postJson('/conversations/$convId/messages', body: {
          'body': bodyText,
          'reply_to_id': _chatReplyTo?['id'],
        });
        _chatReplyTo = null;
        await _chatRefresh();
      });
    }

    sendBtn.onClick.listen((_) => send());
    input.onKeyDown.listen((KeyboardEvent e) {
      if (e.key == 'Enter' && !e.shiftKey) {
        e.preventDefault();
        send();
      }
    });
    inputRow
      ..append(attachBtn)
      ..append(pollBtn)
      ..append(fileInput)
      ..append(input)
      ..append(sendBtn);
    box.append(inputRow);

    _chatPanel = box;
    _chatListBox = listBox;
    _chatThreadBox = threadBox;
    _chatInputRow = inputRow;
    _chatReplyBar = replyBar;
    pane.append(box);

    unawaited(_chatRefresh());
    _chatLiveOn();
    _chatTimer = Timer.periodic(const Duration(seconds: 4), (_) => _chatRefresh());
    return pane;
  }

  /// Stop chat polling/DOM refs without discarding conversation state —
  /// used when leaving the Chat tab so a return visit resumes instantly.
  void _resetChatDom() {
    _chatTimer?.cancel();
    _chatTimer = null;
    _chatLiveSub?.cancel();
    _chatLiveSub = null;
    _chatPanel = null;
    _chatListBox = null;
    _chatThreadBox = null;
    _chatInputRow = null;
    _chatReplyBar = null;
  }

  void _chatLiveOn() {
    final ws = _ensureWs();
    if (ws == null || _siteDomain.isEmpty) return;
    final channel = 'social-updates.$_siteDomain';
    ws.subscribe(channel);
    _chatLiveSub ??= ws.configUpdates.listen((ev) {
      if (_chatPanel == null) return;
      if ('${ev['channel']}' == channel && '${ev['event']}' == 'message.new') {
        _chatRefresh();
      }
    });
  }

  /// App-wide social channel listener — incoming calls and message
  /// notifications work even when the chat panel is closed. Chat-open
  /// refresh stays on _chatLiveSub; this only adds what the panel
  /// can't see.
  void _liveOn() {
    // Presence heartbeat — keeps last_activity fresh so chat shows us
    // online. Independent of the websocket: a dead socket must not
    // mark us away. 45s cadence vs the server's 120s online window.
    if (_presenceTimer == null) {
      _presenceTimer = Timer.periodic(const Duration(seconds: 45), (_) {
        unawaited(_guard(() async {
          await _api.postJson('/presence/ping');
        }));
      });
      unawaited(_guard(() async {
        await _api.postJson('/presence/ping');
      }));
    }
    final ws = _ensureWs();
    if (ws == null || _siteDomain.isEmpty) return;
    final channel = 'social-updates.$_siteDomain';
    ws.subscribe(channel);
    _liveSub ??= ws.configUpdates.listen((ev) {
      if ('${ev['channel']}' != channel) return;
      final raw = ev['data'];
      var data = const <String, dynamic>{};
      if (raw is String && raw.isNotEmpty) {
        try {
          data = (jsonDecode(raw) as Map).cast<String, dynamic>();
        } catch (_) {}
      } else if (raw is Map) {
        data = raw.cast<String, dynamic>();
      }
      switch ('${ev['event']}') {
        case 'call.incoming':
          _onCallIncoming(data);
        case 'call.ended':
          _onCallEnded(data);
        case 'message.new':
          _onMessageNew();
      }
    });

    // Content mutations — the node broadcasts `content.updated` on
    // content-updates.{domain} for every mutating /api call, so other
    // users' edits appear without a manual refresh.
    final contentChannel = 'content-updates.$_siteDomain';
    ws.subscribe(contentChannel);
    _liveContentSub ??= ws.configUpdates.listen((ev) {
      if ('${ev['channel']}' != contentChannel ||
          '${ev['event']}' != 'content.updated') {
        return;
      }
      final raw = ev['data'];
      var data = const <String, dynamic>{};
      if (raw is String && raw.isNotEmpty) {
        try {
          data = (jsonDecode(raw) as Map).cast<String, dynamic>();
        } catch (_) {}
      } else if (raw is Map) {
        data = raw.cast<String, dynamic>();
      }
      _onContentUpdated(data);
    });
  }

  /// Reload the datasets a content.updated path touches, then rerender
  /// if the affected view is on screen. Inactive views still get fresh
  /// caches (desk/calendar lazy-load flags included) so switching tabs
  /// never shows stale data.
  void _onContentUpdated(Map<String, dynamic> data) {
    final path = '${data['path'] ?? ''}';
    if (path.isEmpty) return;
    unawaited(_guard(() async {
      final views = <String>{};
      if (path.startsWith('/api/pencraft/')) {
        await _loadAllData();
        final d = _doc;
        if (d != null) await _loadDoc('${d['slug']}');
        views.add('publication');
      } else if (path.startsWith('/api/studio/notes')) {
        await _loadNotes();
        final n = _note;
        if (n != null) await _loadNote('${n['slug']}');
        views.add('desk');
      } else if (path.startsWith('/api/studio/tasks')) {
        await _loadTasks();
        views.add('desk');
      } else if (path.startsWith('/api/studio/meetings')) {
        await _loadMeetings();
        final m = _meeting;
        if (m != null) await _loadMeeting('${m['slug']}');
        views.add('meetings');
      } else if (path.startsWith('/api/studio/ledger')) {
        await _loadLedger();
        views.add('ledger');
      } else if (path.startsWith('/api/studio/subscribers')) {
        await _loadSubscribers();
        await _loadLedger(); // the ledger pane embeds subscriber data
        views.add('subscribers');
        views.add('ledger');
      } else if (path.startsWith('/api/studio/shipments')) {
        await _loadShipments();
        final s = _shipment;
        if (s != null) await _loadShipment('${s['slug']}');
        views.add('shipments');
      } else if (path.startsWith('/api/studio/events')) {
        await _loadEvents();
        final e = _event;
        if (e != null) await _loadEvent('${e['slug']}');
        views.add('events');
      } else if (path.startsWith('/api/studio/projects')) {
        await _loadProjects();
        final p = _project;
        if (p != null) await _loadProject('${p['slug']}');
        views.add('projects');
      } else if (path.startsWith('/api/studio/calendar')) {
        await _loadCalendar();
        views.add('desk');
      } else {
        return;
      }
      if (!views.contains(_view)) return;
      if (_view == 'desk') {
        // Desk hosts three datasets — only repaint the visible tab.
        final tab = path.startsWith('/api/studio/calendar')
            ? 'calendar'
            : path.startsWith('/api/studio/tasks')
                ? 'tasks'
                : 'notes';
        if (_deskTab != tab) return;
      }
      _liveRerender();
    }));
  }

  /// Rerender for a live update — but never blow away an open dialog
  /// or in-progress typing; the fresh data paints on the next natural
  /// render instead.
  void _liveRerender() {
    if (_lastUser == null) return;
    if (document.querySelector('[role="dialog"]') != null) return;
    final ae = document.activeElement;
    if (ae != null && ae.isA<HTMLElement>()) {
      final h = ae as HTMLElement;
      if (h.tagName == 'INPUT' ||
          h.tagName == 'TEXTAREA' ||
          h.isContentEditable) {
        return;
      }
    }
    _rerender(document.getElementById('app') as HTMLElement, _lastUser!);
  }

  void _onMessageNew() {
    // Panel open → _chatLiveSub already refreshes; closed → nudge.
    if (_chatPanel != null) return;
    _status('New message — open the Chat tab to read.', false);
  }

  void _onCallIncoming(Map<String, dynamic> data) {
    if (_videoRoom != null || _ringOverlay != null) return;
    final me = (_lastUser?['id'] as num?)?.toInt() ?? 0;
    final user = (data['user'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final from = (user['user_id'] as num?)?.toInt() ?? 0;
    if (from == me) return; // own ring echo
    final slug = '${data['room'] ?? ''}';
    if (slug.isEmpty) return;

    final name = '${user['name'] ?? 'Someone'}';
    final roomName = '${data['room_name'] ?? ''}';
    final host =
        (document.getElementById('app') as HTMLElement?) ?? document.body!;

    final overlay = _el('div')
      ..style.cssText =
          'position:fixed;inset:0;background:rgba(0,0,0,0.55);display:flex;align-items:center;justify-content:center;z-index:80;';
    final card = _el('div')
      ..style.cssText =
          'background:var(--surface,#1a1a22);color:inherit;border-radius:14px;padding:1.5rem 1.75rem;width:min(380px,92vw);text-align:center;box-shadow:0 10px 50px rgba(0,0,0,0.5);';
    card.append(_el('div', text: '📞')
      ..style.cssText = 'font-size:2rem;margin-bottom:0.4rem;');
    card.append(_el('h2', text: 'Incoming call')
      ..style.cssText = 'font-size:1.05rem;margin:0 0 0.35rem;');
    card.append(_el('p',
            text: roomName.isEmpty
                ? '$name is calling…'
                : '$name is calling — $roomName')
        ..style.cssText = 'font-size:0.9rem;opacity:0.8;margin:0 0 1.1rem;');

    final bar = _el('div')
      ..style.cssText =
          'display:flex;gap:0.6rem;justify-content:center;';
    void dismiss() {
      _ringOverlay = null;
      _ringSlug = '';
      overlay.remove();
    }

    final decline =
        _el('button', className: 'trellis-btn', text: 'Decline')
          ..style.cssText = 'font-size:0.9rem;';
    decline.onClick.listen((_) => dismiss());
    bar.append(decline);

    final answer = _el('button',
        className: 'trellis-btn trellis-btn-primary', text: 'Answer')
      ..style.cssText = 'font-size:0.9rem;';
    answer.onClick.listen((_) {
      dismiss();
      final me = _lastUser;
      if (me != null) unawaited(_joinCall(slug, me));
    });
    bar.append(answer);
    card.append(bar);
    overlay.append(card);
    host.append(overlay);
    _ringOverlay = overlay;
    _ringSlug = slug;
  }

  void _onCallEnded(Map<String, dynamic> data) {
    final overlay = _ringOverlay;
    if (overlay != null && '${data['room']}' == _ringSlug) {
      _ringOverlay = null;
      _ringSlug = '';
      overlay.remove();
    }
  }

  Future<void> _chatRefresh() async {
    if (_chatPanel == null) return;
    try {
      final data = await _api.getJson('/conversations?status=all');
      _chatConvos = ((data['data'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      final convId = _chatConvId;
      if (convId != null) {
        final detail = await _api.getJson('/conversations/$convId');
        _chatDetail = detail;
        // Mark read so the badge clears.
        unawaited(() async {
          try {
            await _api.postJson('/conversations/$convId/read');
          } catch (_) {}
        }());
      }
      _paintChat();
    } catch (e) {
      TrellisLogger.debug('Office chat refresh failed: $e');
    }
  }

  String _convTitle(Map<String, dynamic> c) {
    final peer = '${c['peer_name'] ?? ''}';
    if (peer.isNotEmpty) return peer;
    final subject = '${c['subject'] ?? ''}';
    if (subject.isNotEmpty) return subject;
    return 'Conversation #${c['id']}';
  }

  void _paintChat() {
    final listBox = _chatListBox;
    if (listBox == null) return;
    final inThread = _chatConvId != null;

    // Conversation list
    listBox.style.display = inThread ? 'none' : '';
    listBox.textContent = '';
    for (final c in _chatConvos) {
      final id = (c['id'] as num?)?.toInt() ?? 0;
      final row = _el('button',
          className: 'office-conv-row'
              '${id == _chatConvId ? ' office-conv-row-active' : ''}')
        ..style.cssText =
            'display:block;width:100%;text-align:left;font:inherit;padding:0.55rem 0.6rem;border:none;border-radius:8px;cursor:pointer;margin-bottom:2px;background:transparent;color:inherit;${id == _chatConvId ? 'background:rgba(0,0,0,0.09);' : ''}';
      final unread = (c['unread_count'] as num?)?.toInt() ?? 0;
      row.onClick.listen((_) {
        _chatConvId = id;
        _chatRefresh();
      });
      final top = _el('div')
        ..style.cssText = 'display:flex;justify-content:space-between;gap:0.5rem;';
      top.append(_el('span', text: _convTitle(c))
        ..style.cssText = 'font-weight:600;font-size:0.88rem;');
      if (unread > 0) {
        top.append(_el('span', text: '$unread')
          ..style.cssText =
              'font-size:0.7rem;background:#c0392b;color:#fff;border-radius:9px;padding:0 6px;line-height:18px;');
      }
      row.append(top);
      final preview = '${c['last_message'] ?? ''}';
      if (preview.isNotEmpty) {
        row.append(_el('div',
                text: preview.length > 60 ? '${preview.substring(0, 60)}…' : preview)
            ..style.cssText = 'font-size:0.75rem;opacity:0.6;margin-top:2px;');
      }
      listBox.append(row);
    }
    if (_chatConvos.isEmpty) {
      listBox.append(_el('p',
              text: 'No conversations yet — start one with New.')
          ..style.cssText = 'opacity:0.6;font-size:0.85rem;padding:0.5rem;');
    }

    // Thread
    final threadBox = _chatThreadBox;
    if (threadBox == null) return;
    threadBox.style.display = inThread ? 'flex' : 'none';
    threadBox.textContent = '';

    // Composer row — stored ref, toggled directly (the old panel-scan
    // approach could never match since the row starts display:none).
    final inputRow = _chatInputRow;
    if (inputRow != null) {
      inputRow.style.display = inThread ? 'flex' : 'none';
    }

    if (!inThread) return;

    // Back button row
    final header = _el('div')
      ..style.cssText = 'display:flex;gap:0.4rem;align-items:center;';
    final back = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '‹')
      ..style.cssText = 'font-size:0.78rem;';
    back.onClick.listen((_) {
      _chatConvId = null;
      _chatDetail = null;
      _paintChat();
    });
    header.append(back);
    final callBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '📞 Call')
      ..style.cssText = 'font-size:0.78rem;';
    callBtn.onClick.listen((_) => _startConvCall());
    header.append(callBtn);
    threadBox.append(header);

    final detail = _chatDetail;

    // Reply banner — visible while a reply target is set.
    final replyBar = _chatReplyBar;
    if (replyBar != null) {
      final rt = _chatReplyTo;
      replyBar.style.display = (inThread && rt != null) ? 'flex' : 'none';
      if (rt != null) {
        replyBar.textContent = '';
        replyBar.append(_el('span',
                text: 'Replying to ${rt['sender_name'] ?? 'message'}: ${(rt['body'] ?? rt['preview'] ?? '').toString().length > 60 ? '${(rt['body'] ?? '').toString().substring(0, 60)}…' : (rt['body'] ?? '')}')
            ..style.cssText = 'flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;opacity:0.8;');
        final cancel = _el('button',
            className: 'trellis-btn trellis-btn-sm', text: '✕')
          ..style.cssText = 'font-size:0.7rem;padding:0.05rem 0.4rem;';
        cancel.onClick.listen((_) {
          _chatReplyTo = null;
          _paintChat();
        });
        replyBar.append(cancel);
      }
    }

    if (detail == null) {
      threadBox.append(_el('p', text: 'Loading…')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;');
      return;
    }

    // Members strip — who's in this conversation, with online dots.
    final parts = ((detail['participants'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    if (parts.length > 1 || (parts.isNotEmpty && '${parts.first['user_id']}' != '$_chatUserId')) {
      final strip = _el('div')
        ..style.cssText =
            'display:flex;gap:0.9rem;flex-wrap:wrap;padding:0.4rem 0.2rem 0.7rem;border-bottom:1px solid rgba(0,0,0,0.07);margin-bottom:0.6rem;';
      for (final p in parts) {
        final chip = _el('div')
          ..style.cssText =
              'display:flex;flex-direction:column;align-items:center;gap:3px;min-width:52px;';
        final online = p['is_online'] == true;
        final avWrap = _el('div')
          ..style.cssText = 'position:relative;';
        avWrap.append(_avatarEl('${p['avatar_url'] ?? ''}', '${p['name'] ?? '?'}', 30));
        if (online) {
          avWrap.append(_el('span')
            ..style.cssText =
                'position:absolute;bottom:0;right:0;width:9px;height:9px;border-radius:50%;background:#2e9e5b;border:2px solid #f4f4f4;');
        }
        chip.append(avWrap);
        chip.append(_el('span', text: '${p['name'] ?? '?'}')
          ..style.cssText =
              'font-size:0.68rem;max-width:64px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;${online ? 'font-weight:600;' : 'opacity:0.65;'}');
        strip.append(chip);
      }
      threadBox.append(strip);
    }

    final messages = ((detail['messages'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    for (final m in messages) {
      threadBox.append(_chatMsgRow(m));
    }
    if (messages.isEmpty) {
      threadBox.append(_el('p', text: 'No messages yet — say hello.')
        ..style.cssText = 'opacity:0.6;font-size:0.85rem;margin:auto;');
    }
    // Scroll to bottom on next frame.
    Timer.run(() {
      threadBox.scrollTop = threadBox.scrollHeight.toDouble();
    });
  }

  /// Avatar: image when avatar_url is set, otherwise an initial disc.
  HTMLElement _avatarEl(String url, String name, double size) {
    if (url.isNotEmpty) {
      return (document.createElement('img') as HTMLImageElement)
        ..src = url
        ..style.cssText =
            'width:${size}px;height:${size}px;border-radius:50%;object-fit:cover;flex-shrink:0;';
    }
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return _el('div', text: initial)
      ..style.cssText =
          'width:${size}px;height:${size}px;border-radius:50%;background:rgba(0,0,0,0.28);color:inherit;display:flex;align-items:center;justify-content:center;font-size:${(size * 0.45).round()}px;font-weight:700;flex-shrink:0;';
  }

  /// One chat message: avatar + sender meta + typed content (text bubble,
  /// image/video attachment, poll card) + reply action.
  HTMLElement _chatMsgRow(Map<String, dynamic> m) {
    final mine = (m['sender_id'] as num?)?.toInt() == _chatUserId;
    final senderName = '${m['sender_name'] ?? ''}';
    final type = '${m['message_type'] ?? 'text'}';

    final row = _el('div')
      ..style.cssText =
          'display:flex;gap:0.55rem;align-items:flex-start;${mine ? '' : ''}';
    row.append(_avatarEl('${m['sender_avatar'] ?? ''}', senderName, 30));

    final col = _el('div')
      ..style.cssText = 'flex:1;min-width:0;';

    // Meta line: name · time · reply action
    final meta = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.45rem;font-size:0.72rem;margin-bottom:2px;';
    meta.append(_el('span', text: senderName)
      ..style.cssText = 'font-weight:600;${mine ? 'opacity:0.85;' : ''}');
    meta.append(_el('span', text: _fmtTime('${m['created_at']}'))
      ..style.cssText = 'opacity:0.5;');
    final replyBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '↩')
      ..style.cssText = 'font-size:0.65rem;padding:0 0.35rem;opacity:0.55;';
    replyBtn.title = 'Reply';
    replyBtn.onClick.listen((_) {
      _chatReplyTo = m;
      _paintChat();
    });
    meta.append(replyBtn);
    final reactBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '☺')
      ..style.cssText = 'font-size:0.65rem;padding:0 0.35rem;opacity:0.55;';
    reactBtn.title = 'React';
    reactBtn.onClick.listen((_) => _toggleChatReactBar(col, m));
    meta.append(reactBtn);
    col.append(meta);

    // Reply quote
    final rt = m['reply_to'];
    if (rt is Map) {
      final rtm = rt.cast<String, dynamic>();
      col.append(_el('div',
              text: '↳ ${rtm['sender_name'] ?? ''}: ${rtm['body'] ?? ''}')
        ..style.cssText =
            'font-size:0.75rem;opacity:0.65;border-left:2px solid rgba(0,0,0,0.25);padding:0.1rem 0.5rem;margin-bottom:3px;max-width:100%;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;');
    }

    // Typed content
    if (type == 'poll') {
      col.append(_chatPollCard(m));
    } else {
      final attUrl = '${m['attachment_url'] ?? ''}';
      if (attUrl.isNotEmpty) {
        if ('${m['attachment_type']}' == 'video') {
          col.append((document.createElement('video') as HTMLVideoElement)
            ..src = attUrl
            ..controls = true
            ..style.cssText =
                'max-width:280px;max-height:320px;border-radius:10px;display:block;margin-bottom:4px;');
        } else {
          final img = (document.createElement('img') as HTMLImageElement)
            ..src = attUrl
            ..style.cssText =
                'max-width:280px;max-height:320px;border-radius:10px;display:block;margin-bottom:4px;cursor:pointer;';
          img.onClick.listen((_) => window.open(attUrl, '_blank'));
          col.append(img);
        }
      }
      final body = '${m['body'] ?? ''}';
      if (body.isNotEmpty) {
        col.append(_el('div', text: body)
          ..style.cssText =
              'max-width:82%;padding:0.45rem 0.65rem;border-radius:10px;font-size:0.85rem;line-height:1.4;${mine ? 'background:rgba(70,110,200,0.35);' : 'background:rgba(0,0,0,0.08);'}');
      }
    }
    // Reaction chips — one pill per emoji, highlighted when mine.
    final reactions = ((m['reactions'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    if (reactions.isNotEmpty) {
      final chips = _el('div')
        ..style.cssText =
            'display:flex;flex-wrap:wrap;gap:0.25rem;margin-top:0.25rem;';
      for (final r in reactions) {
        final count = (r['count'] as num?)?.toInt() ?? 0;
        final mineRx = r['reacted_by_me'] == true;
        final chip = _el('button',
            text: '${r['emoji']}${count > 1 ? ' $count' : ''}')
          ..style.cssText =
              'font-size:0.78rem;padding:0.05rem 0.45rem;border-radius:999px;cursor:pointer;border:1px solid ${mineRx ? 'rgba(70,110,200,0.8)' : 'rgba(0,0,0,0.20)'};background:${mineRx ? 'rgba(70,110,200,0.18)' : 'rgba(0,0,0,0.05)'};';
        chip.title = 'Toggle reaction';
        chip.onClick.listen((_) => _guard(() async {
              final cid = _chatConvId;
              final mid = (m['id'] as num?)?.toInt();
              final emoji = '${r['emoji'] ?? ''}';
              if (cid == null || mid == null || emoji.isEmpty) return;
              await _api.postJson(
                  '/conversations/$cid/messages/$mid/react',
                  body: {'emoji': emoji});
              await _chatRefresh();
            }));
        chips.append(chip);
      }
      col.append(chips);
    }
    row.append(col);
    return row;
  }

  /// ☺ button on a message — toggles a quick-react emoji bar under the
  /// message content; picking one posts the toggle and refreshes.
  void _toggleChatReactBar(HTMLElement col, Map<String, dynamic> m) {
    final existing = col.querySelector('.chat-react-bar');
    if (existing != null) {
      existing.remove();
      return;
    }
    final convId = _chatConvId;
    final mid = (m['id'] as num?)?.toInt();
    if (convId == null || mid == null) return;
    final bar = _el('div')
      ..className = 'chat-react-bar'
      ..style.cssText =
          'display:flex;gap:0.15rem;margin-top:0.25rem;padding:0.2rem;border-radius:10px;background:rgba(0,0,0,0.06);';
    for (final emoji in kQuickReactions) {
      final opt = _el('button', text: emoji)
        ..style.cssText =
            'border:none;background:transparent;font-size:1.05rem;cursor:pointer;padding:0.1rem 0.3rem;border-radius:6px;';
      opt.onClick.listen((_) => _guard(() async {
            bar.remove();
            await _api.postJson(
                '/conversations/$convId/messages/$mid/react',
                body: {'emoji': emoji});
            await _chatRefresh();
          }));
      bar.append(opt);
    }
    col.append(bar);
  }

  /// Poll card: question (message body) + option rows with tallies.
  /// Clicking an option casts/changes the vote (same option again does
  /// nothing server-side beyond refresh; retract isn't exposed in UI yet).
  HTMLElement _chatPollCard(Map<String, dynamic> m) {
    final card = _el('div')
      ..style.cssText =
          'border:1px solid rgba(0,0,0,0.20);border-radius:10px;padding:0.6rem 0.75rem;max-width:340px;background:rgba(0,0,0,0.06);';
    card.append(_el('div', text: '${m['body'] ?? 'Poll'}')
      ..style.cssText = 'font-size:0.85rem;font-weight:700;margin-bottom:0.45rem;');
    final poll = (m['poll'] as Map?)?.cast<String, dynamic>() ?? const {};
    final options = ((poll['options'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    final convId = _chatConvId;
    for (final o in options) {
      final oid = (o['id'] as num?)?.toInt() ?? 0;
      final mine = o['voted_by_me'] == true;
      final votes = (o['votes'] as num?)?.toInt() ?? 0;
      final btn = _el('button',
          className: 'trellis-btn trellis-btn-sm',
          text: '${o['label']}  ·  $votes')
        ..style.cssText =
            'display:flex;justify-content:space-between;width:100%;font-size:0.8rem;margin-bottom:0.3rem;text-align:left;${mine ? 'outline:2px solid #2e9e5b;' : ''}';
      btn.onClick.listen((_) => _guard(() async {
            if (convId == null) return;
            await _api.postJson(
                '/conversations/$convId/messages/${m['id']}/vote',
                body: {'option_id': oid});
            await _chatRefresh();
          }));
      card.append(btn);
    }
    return card;
  }

  /// Poll composer modal: question + option rows.
  void _showPollComposer() {
    final convId = _chatConvId;
    if (convId == null) return;
    HTMLInputElement mkInput(String placeholder) =>
        (document.createElement('input') as HTMLInputElement)
          ..placeholder = placeholder
          ..style.cssText = _inputStyle() + 'width:100%;margin-bottom:0.45rem;';
    final q = mkInput('Question (e.g. When should we meet?)');
    final opts = [mkInput('Option 1'), mkInput('Option 2'), mkInput('Option 3 (optional)')];
    late final HTMLElement overlay;
    overlay = _modal('New poll', [q, ...opts], [
      ('Post poll', () async {
        final question = q.value.trim();
        final labels = opts
            .map((o) => o.value.trim())
            .where((s) => s.isNotEmpty)
            .toList();
        if (question.isEmpty || labels.length < 2) {
          _status('Question and at least 2 options are required.', true);
          return;
        }
        await _api.postJson('/conversations/$convId/messages', body: {
          'message_type': 'poll',
          'body': question,
          'poll_options': labels,
        });
        overlay.remove();
        await _chatRefresh();
        _status('Poll posted.');
      }),
    ]);
    (document.getElementById('app') as HTMLElement).append(overlay);
  }

  /// Profile modal — same surface as the mobile app: avatar, display
  /// name, chat nickname, bio, email, password. Header avatar button
  /// opens it on every tab.
  void _showProfile(Map<String, dynamic> user) {
    final prefs = (user['preferences'] as Map?)?.cast<String, dynamic>() ?? const {};

    // Avatar preview + change/remove
    final avatarPrev = _avatarEl('${user['avatar_path'] ?? ''}',
        '${user['name'] ?? '?'}', 56);
    final avatarRow = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.9rem;margin-bottom:0.9rem;';
    avatarRow.append(avatarPrev);
    final avatarI = document.createElement('input') as HTMLInputElement
      ..type = 'file'
      ..accept = 'image/*'
      ..style.display = 'none';
    final changeBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Change photo')
      ..style.cssText = 'font-size:0.8rem;';
    changeBtn.onClick.listen((_) => avatarI.click());
    avatarI.onChange.listen((_) {
      final files = avatarI.files;
      final file = files != null && files.length > 0 ? files.item(0) : null;
      avatarI.value = '';
      if (file == null) return;
      _guard(() async {
        _status('Uploading avatar…');
        final raw = await _api.uploadFile('/profile/avatar', file, 'avatar');
        final data = (jsonDecode(raw) as Map).cast<String, dynamic>();
        final path = '${data['avatar_url'] ?? ''}';
        // _avatarEl returns <img> when a url was set, a div otherwise —
        // rebuild the preview node entirely for simplicity.
        avatarPrev.replaceWith(
            _avatarEl(path, '${user['name'] ?? '?'}', 56));
        _status('Avatar updated.');
      });
    });
    final removeBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Remove')
      ..style.cssText = 'font-size:0.8rem;opacity:0.7;';
    removeBtn.onClick.listen((_) => _guard(() async {
          await _api.delete('/profile/avatar');
          avatarPrev.replaceWith(
              _avatarEl('', '${user['name'] ?? '?'}', 56));
          _status('Avatar removed.');
        }));
    avatarRow
      ..append(changeBtn)
      ..append(removeBtn)
      ..append(avatarI);

    HTMLElement field(String label, HTMLInputElement input) {
      final wrap = _el('div')
        ..style.cssText = 'margin-bottom:0.6rem;';
      wrap
        ..append(_el('div', text: label)
          ..style.cssText = 'font-size:0.72rem;opacity:0.6;margin-bottom:0.15rem;')
        ..append(input);
      return wrap;
    }

    final nameI = document.createElement('input') as HTMLInputElement
      ..value = '${user['name'] ?? ''}'
      ..placeholder = 'Display name'
      ..style.cssText = _inputStyle() + 'width:100%;';
    final nickI = document.createElement('input') as HTMLInputElement
      ..value = '${prefs['chat_name'] ?? ''}'
      ..placeholder = 'Chat nickname (blank = display name)'
      ..style.cssText = _inputStyle() + 'width:100%;';
    final bioI = document.createElement('input') as HTMLInputElement
      ..value = '${user['bio'] ?? ''}'
      ..placeholder = 'Bio (optional)'
      ..style.cssText = _inputStyle() + 'width:100%;';
    final emailI = document.createElement('input') as HTMLInputElement
      ..type = 'email'
      ..value = '${user['email'] ?? ''}'
      ..placeholder = 'Email'
      ..style.cssText = _inputStyle() + 'width:100%;';
    final passI = document.createElement('input') as HTMLInputElement
      ..type = 'password'
      ..placeholder = 'New password (blank = keep current)'
      ..style.cssText = _inputStyle() + 'width:100%;';
    // new-password tells password managers this is a fresh credential —
    // without it the browser autofills your login password and every
    // save would change it (and sign out other sessions).
    passI.setAttribute('autocomplete', 'new-password');
    passI.setAttribute('data-1p-ignore', '');
    final passHint = _el('p',
            text: 'Changing your password signs out every other session.')
        ..style.cssText =
            'font-size:0.72rem;opacity:0.55;margin:-0.3rem 0 0.6rem;';

    late final HTMLElement overlay;
    overlay = _modal('Profile', [
      avatarRow,
      field('Display name', nameI),
      field('Chat nickname', nickI),
      field('Bio', bioI),
      field('Email', emailI),
      passI,
      passHint,
    ], [
      ('Save', () async {
        final body = <String, dynamic>{
          'name': nameI.value.trim(),
          'email': emailI.value.trim(),
          'bio': bioI.value.trim(),
          'preferences': {'chat_name': nickI.value.trim()},
        };
        if (passI.value.isNotEmpty) body['password'] = passI.value;
        await _api.putJson('/auth/profile', body: body);
        overlay.remove();
        _lastUser = await _auth.getCurrentUser();
        _status('Profile saved.');
        _rerender(document.getElementById('app') as HTMLElement, _lastUser!);
      }),
    ]);
    (document.getElementById('app') as HTMLElement).append(overlay);
  }

  Future<void> _startConvCall() async {
    final convId = _chatConvId;
    final user = _chatUser;
    if (convId == null || user == null) return;

    // Title: peer name for direct, subject/participants for groups.
    var title = '';
    final detail = _chatDetail;
    if (detail != null) {
      final parts = ((detail['participants'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .where((p) => (p['user_id'] as num?)?.toInt() != _chatUserId)
          .map((p) => '${p['name']}')
          .toList();
      title = parts.length == 1
          ? parts.first
          : ('${detail['subject'] ?? 'Group chat'}');
    }
    if (title.isEmpty) title = 'Chat $convId';

    try {
      final data = await _api.postJson('/video/rooms', body: {
        'name': 'Chat · $title',
        'ref': 'conv-$convId',
      });
      final slug = '${(data['room'] as Map?)?['slug'] ?? ''}';
      if (slug.isNotEmpty) {
        if (await _joinCall(slug, user)) {
          // Ring the conversation's other members.
          unawaited(_api.postJson('/video/rooms/$slug/ring',
              body: {'conversation_id': convId}));
        }
      }
    } catch (e) {
      _status('Could not start call: $e', true);
    }
  }

  void _showMemberPicker() {
    late final HTMLElement overlay;
    overlay = _modal('New conversation', [
      _el('p', text: 'Pick one person for a direct chat, or several for a group.')
        ..style.cssText = 'font-size:0.85rem;opacity:0.7;margin:0 0 0.5rem;',
    ], []);
    final listBox = _el('div');
    // overlay > card > [h2, intro, bar]; insert the picker before the bar.
    final card = overlay.children.item(0) as HTMLElement;
    final bar = card.children.item(card.children.length - 1) as HTMLElement;
    card.insertBefore(listBox, bar);

    _guard(() async {
      final data = await _api.getJson('/members');
      final members = ((data['data'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .where((m) => (m['id'] as num?)?.toInt() != _chatUserId)
          .toList();
      for (final m in members) {
        final label = _el('label')
          ..style.cssText =
              'display:flex;align-items:center;gap:0.5rem;padding:0.3rem 0;font-size:0.9rem;cursor:pointer;';
        final cb = document.createElement('input') as HTMLInputElement
          ..type = 'checkbox';
        cb.dataset['uid'] = '${m['id']}';
        label
          ..append(cb)
          ..append(_el('span',
              text: '${m['name']}${'${m['role']}' == 'admin' ? ' ★' : ''}'));
        listBox.append(label);
      }
    });

    // Inject a create button into the modal's action bar.
    final createBtn = _el('button', className: 'trellis-btn', text: 'Start')
      ..style.cssText = 'font-size:0.85rem;';
    createBtn.onClick.listen((_) => _guard(() async {
          final ids = <int>[];
          for (final cb in queryAllElements(listBox, 'input[type="checkbox"]')) {
            if (cb.isA<HTMLInputElement>()) {
              final cbi = cb as HTMLInputElement;
              if (cbi.checked) {
                ids.add(int.parse(cbi.dataset['uid']));
              }
            }
          }
          if (ids.isEmpty) return;
          final data = await _api.postJson('/conversations', body: {
            'type': ids.length > 1 ? 'group' : 'direct',
            'participant_ids': ids,
            'subject': ids.length > 1 ? 'Group chat' : null,
          });
          final conv = (data['conversation'] as Map?)?.cast<String, dynamic>();
          final id = (conv?['id'] as num?)?.toInt();
          overlay.remove();
          if (id != null) {
            _chatConvId = id;
            await _chatRefresh();
          }
        }));
    bar.insertBefore(createBtn, bar.children.length > 0 ? bar.children.item(0) : null);
    (document.getElementById('app') as HTMLElement).append(overlay);
  }

  String _fmtTime(String iso) {
    if (iso.length < 16) return iso;
    return iso.substring(11, 16);
  }

  // ---------- video calls (WebRTC mesh) ----------

  WebSocketClient? _ensureWs() {
    if (_wsUrl.isEmpty) return null;
    return _wsClient ??=
        WebSocketClient(url: _wsUrl, urls: _wsUrls);
  }

  void _showCallPanel(HTMLElement host, Map<String, dynamic> user) {
    final overlay = _el('div')
      ..style.cssText =
          'position:fixed;inset:0;background:rgba(0,0,0,0.45);display:flex;align-items:center;justify-content:center;z-index:50;';
    final card = _el('div')
      ..style.cssText =
          'background:var(--surface,#fff);color:inherit;border-radius:12px;padding:1.25rem 1.5rem;width:min(480px,92vw);max-height:85vh;overflow-y:auto;box-shadow:0 8px 40px rgba(0,0,0,0.3);';
    card.append(_el('h2', text: 'Video calls')
      ..style.cssText = 'font-size:1rem;margin:0 0 0.75rem;');
    card.append(_el('p',
            text: 'Small-group calls run peer-to-peer between board '
                'members — nothing is recorded or routed through the server.')
        ..style.cssText = 'font-size:0.82rem;opacity:0.65;margin:0 0 0.75rem;');

    final roomsBox = _el('div');
    card.append(roomsBox);

    void loadRooms() {
      roomsBox.textContent = '';
      _guard(() async {
        try {
          final data = await _api.getJson('/video/rooms');
          final rooms = ((data['rooms'] as List?) ?? const [])
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .toList();
          roomsBox.textContent = '';
          if (rooms.isEmpty) {
            roomsBox.append(_el('p', text: 'No rooms yet — start one below.')
              ..style.cssText = 'font-size:0.85rem;opacity:0.6;');
          }
          for (final r in rooms) {
            final row = _el('div')
              ..style.cssText =
                  'display:flex;align-items:center;gap:0.6rem;padding:0.5rem 0.25rem;border-bottom:1px solid rgba(0,0,0,0.09);';
            row.append(_el('span',
                    text: '${r['name']} · ${r['member_count']} in call')
                ..style.cssText = 'flex:1;font-size:0.9rem;');
            final join = _el('button',
                className: 'trellis-btn trellis-btn-sm', text: 'Join')
              ..style.cssText = 'font-size:0.8rem;';
            join.onClick.listen((_) {
              overlay.remove();
              _joinCall('${r['slug']}', user);
            });
            row.append(join);
            roomsBox.append(row);
          }
        } catch (e) {
          roomsBox.textContent = '';
          roomsBox.append(_el('p', text: 'Could not load rooms: $e')
            ..style.cssText = 'font-size:0.85rem;color:crimson;');
        }
      });
    }

    loadRooms();

    final bar = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;justify-content:flex-end;margin-top:1rem;';
    final newBtn =
        _el('button', className: 'trellis-btn', text: 'Start a call')
          ..style.cssText = 'font-size:0.85rem;';
    newBtn.onClick.listen((_) => _guard(() async {
          final data = await _api.postJson('/video/rooms',
              body: {'name': 'Board call', 'ref': 'board'});
          final slug = '${(data['room'] as Map?)?['slug'] ?? ''}';
          overlay.remove();
          if (slug.isNotEmpty && await _joinCall(slug, user)) {
            unawaited(
                _api.postJson('/video/rooms/$slug/ring', body: const {}));
          }
        }));
    bar.append(newBtn);
    final cancel =
        _el('button', className: 'trellis-btn', text: 'Close')
          ..style.cssText = 'font-size:0.85rem;opacity:0.7;';
    cancel.onClick.listen((_) => overlay.remove());
    bar.append(cancel);
    card.append(bar);
    overlay.append(card);
    overlay.addEventListener('click', ((MouseEvent e) {
      if (e.target == overlay) overlay.remove();
    }).toJS);
    host.append(overlay);
  }

  /// Returns true once the local media pipeline is up — callers use
  /// that to decide whether ringing the room makes sense.
  Future<bool> _joinCall(String slug, Map<String, dynamic> user) async {
    final ws = _ensureWs();
    if (ws == null) {
      _status('Realtime is not configured on this node — calls unavailable.', true);
      return false;
    }
    final userId = (user['id'] as num?)?.toInt() ?? 0;
    final room = MeshVideoRoom(
        api: _api,
        ws: ws,
        selfUserId: userId,
        iceServers: _iceServers);
    try {
      await room.join(slug);
    } catch (e) {
      _status('Could not join call: $e', true);
      return false;
    }
    _videoRoom = room;
    _callUser = user;
    _videoSub = room.events.listen((ev) {
      if (ev.type == VideoRoomEventType.closed) {
        _teardownCall();
      } else {
        if (ev.type == VideoRoomEventType.error && ev.message != null) {
          _status(ev.message!, false);
        }
        _renderCallOverlay();
      }
    });
    _renderCallOverlay();
    _status('In call — ${room.room?.name ?? slug}');
    return true;
  }

  void _teardownCall() {
    _videoSub?.cancel();
    _videoSub = null;
    _callOverlay?.remove();
    _callOverlay = null;
    _videoRoom = null;
    _callUser = null;
    _status('Call ended.');
    _rerender(document.getElementById('app') as HTMLElement, _lastUser!);
  }

  void _renderCallOverlay() {
    final room = _videoRoom;
    if (room == null || !room.inCall) return;

    _callOverlay?.remove();
    final overlay = _el('div')
      ..style.cssText =
          'position:fixed;inset:0;background:rgba(10,10,14,0.92);z-index:60;display:flex;flex-direction:column;';

    // Header
    final head = _el('div')
      ..style.cssText =
          'display:flex;align-items:center;gap:0.75rem;padding:0.6rem 1rem;color:#eee;font-size:0.9rem;';
    head.append(_el('strong', text: '📞 ${room.room?.name ?? 'Call'}'));
    final count = (room.room?.members.length ?? 0);
    head.append(_el('span', text: '$count in call')
      ..style.cssText = 'opacity:0.6;font-size:0.8rem;');
    final spacer = _el('span')..style.cssText = 'flex:1;';
    head.append(spacer);
    final leaveBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Leave')
      ..style.cssText = 'font-size:0.8rem;';
    leaveBtn.onClick.listen((_) async {
      await _videoRoom?.leave();
      _teardownCall();
    });
    head.append(leaveBtn);
    overlay.append(head);

    // Video grid
    final grid = _el('div')
      ..style.cssText =
          'flex:1;display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:8px;padding:0.75rem;overflow-y:auto;';
    final members = room.room?.members ?? const <VideoPeer>[];
    String nameFor(int uid) => members
            .where((m) => m.userId == uid)
            .map((m) => m.name)
            .firstOrNull ??
        'Peer';

    // Local tile (mirrored)
    grid.append(_videoTile(room.localStream, 'You', mirror: true));

    // Remote tiles
    room.remoteStreams.forEach((uid, stream) {
      grid.append(_videoTile(stream, nameFor(uid)));
    });
    for (final m in members) {
      if (m.userId != (_callUser?['id'] as num?)?.toInt() &&
          !room.remoteStreams.containsKey(m.userId)) {
        grid.append(_videoTile(null, '${m.name} (connecting…)'));
      }
    }
    overlay.append(grid);

    // Controls
    final ctr = _el('div')
      ..style.cssText =
          'display:flex;gap:0.75rem;justify-content:center;padding:0.75rem;color:#eee;';
    bool micOn = true, camOn = true;
    void ctl(String label, bool Function() get, void Function(bool) set) {
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: label)
        ..style.cssText =
            'font-size:0.85rem;background:rgba(255,255,255,0.12);color:#eee;';
      void refresh() => b.textContent = '$label ${get() ? 'on' : 'off'}';
      refresh();
      b.onClick.listen((_) {
        final next = !get();
        set(next);
        refresh();
      });
      ctr.append(b);
    }

    ctl('Mic', () => micOn, (v) {
      micOn = v;
      room.setMicEnabled(v);
    });
    ctl('Camera', () => camOn, (v) {
      camOn = v;
      room.setCameraEnabled(v);
    });
    overlay.append(ctr);

    _callOverlay = overlay;
    (document.body as HTMLElement).append(overlay);
  }

  HTMLElement _videoTile(MediaStream? stream, String label, {bool mirror = false}) {
    final tile = _el('div')
      ..style.cssText =
          'position:relative;border-radius:10px;overflow:hidden;background:#000;aspect-ratio:4/3;';
    final v = document.createElement('video') as HTMLVideoElement
      ..autoplay = true
      ..playsInline = true
      ..muted = mirror
      ..style.cssText =
          'width:100%;height:100%;object-fit:cover;${mirror ? 'transform:scaleX(-1);' : ''}';
    if (stream != null) {
      v.srcObject = stream;
    }
    tile.append(v);
    tile.append(_el('span', text: label)
      ..style.cssText =
          'position:absolute;left:8px;bottom:6px;font-size:0.75rem;color:#fff;text-shadow:0 1px 3px #000;');
    return tile;
  }

  /// Contextual help. [topic] null → sections for the active view,
  /// then the big picture. A topic key (view name or finer area like
  /// 'flatplan', 'ledger') → just that area's sections.
  /// Tech-support ticket — subject/details plus category and priority,
  /// POSTed to /api/support/tickets. Members see their own tickets;
  /// admins triage them in the dashboard's Support tab.
  void _showSupportTicket() {
    const categories = {
      'general': 'General',
      'bug': 'Bug report',
      'feature': 'Feature request',
      'performance': 'Performance',
      'security': 'Security',
      'other': 'Other',
    };
    const priorities = {
      'low': 'Low',
      'normal': 'Normal',
      'high': 'High',
      'urgent': 'Urgent',
    };

    HTMLElement selectField(String label, String key, Map<String, String> options,
        String initial) {
      final group = _el('label')
        ..style.cssText = 'display:block;margin-bottom:0.6rem;font-size:0.85rem;';
      group.append(document.createTextNode('$label '));
      final sel = document.createElement('select') as HTMLSelectElement
        ..setAttribute('data-field', key)
        ..style.cssText =
            'display:block;margin-top:0.2rem;${_inputStyle()}width:100%;';
      for (final e in options.entries) {
        final opt = document.createElement('option') as HTMLOptionElement
          ..value = e.key
          ..text = e.value;
        sel.append(opt);
      }
      sel.value = initial;
      group.append(sel);
      return group;
    }

    late final HTMLElement overlay;
    overlay = _modal('Report a problem', [
      _field('Subject', 'subject', '', hint: 'One-line summary'),
      selectField('Category', 'category', categories, 'general'),
      selectField('Priority', 'priority', priorities, 'normal'),
      _field('Details', 'body', '', area: true,
          hint: 'What happened, what you expected, and how to reproduce it.'),
    ], [
      ('Submit ticket', () async {
        final v = _modalValues(overlay);
        final subject = (v['subject'] ?? '').trim();
        final body = (v['body'] ?? '').trim();
        if (subject.isEmpty || body.isEmpty) {
          _status('Subject and details are required.');
          return;
        }
        overlay.remove();
        try {
          await _api.postJson('/support/tickets', body: {
            'subject': subject,
            'body': body,
            'category': v['category'] ?? 'general',
            'priority': v['priority'] ?? 'normal',
          });
          _status('Ticket submitted — an admin will take a look.');
        } catch (e) {
          _status('Could not submit ticket: $e');
        }
      }),
    ]);
    (document.getElementById('app') as HTMLElement).append(overlay);
  }

  void _showHelp(HTMLElement host, [String? topic]) {
    final body = _el('div')
      ..style.cssText = 'font-size:0.88rem;line-height:1.55;';

    void section(String title, List<String> lines) {
      body.append(_el('h3', text: title)
        ..style.cssText =
            'font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.65;margin:1rem 0 0.3rem;');
      for (final line in lines) {
        body.append(_el('p', text: line)
          ..style.cssText = 'margin:0.2rem 0;');
      }
    }

    final sections = topic == null
        ? [..._helpViewSections(_view), _helpBigPicture]
        : _helpSectionsFor(topic);
    for (final (title, lines) in sections) {
      section(title, lines);
    }

    late final HTMLElement overlay;
    overlay = _modal('Help', [body], [
      ('Close', () async => overlay.remove()),
    ], showCancel: false);
    host.append(overlay);
  }

  /// Sections for the active top-level view, in order. 'The big picture'
  /// is appended by the caller so it always comes last.
  List<(String, List<String>)> _helpViewSections(String view) => switch (view) {
      'desk' => [
          ('Desk', [
            'Your scratch pad — notes, tasks, and anything worth keeping but not yet a document.',
            'Notes are rich text saved as markdown: bold, lists, links, and inline images (🖼 uploads to your media library).',
            'Tasks live on their own tab: capture work, set due dates, and move items through statuses.',
            'Tasks can be linked into Projects to gather everything a piece of work touches.',
            'Click a note to edit; changes save with Save.',
          ]),
        ],
      'meetings' => [
          ('Meetings', [
            'Schedule meetings with a poll so everyone can vote on a time, then write the agenda and minutes.',
            'Agenda and minutes are markdown rich text — they support inline images.',
          ]),
        ],
      'ledger' => [
          ('Ledger', [
            'Money in and out — record transactions, track balances, and manage inventory stock.',
            'Link a money entry to a subscriber to update their status and last payment automatically.',
            'Shipments automatically decrement inventory when they are fulfilled.',
          ]),
        ],
      'shipments' => [
          ('Shipments', [
            'Outgoing orders/packages. Marking a shipment fulfilled draws down the matching inventory stock.',
            '"Add active subscribers" enrolls everyone whose subscription hasn\'t lapsed — check the Subscribers tab for end dates.',
          ]),
        ],
      'subscribers' => [
          ('Subscribers', [
            'The mailing list — everyone who gets the paper. The list is shared: any member can edit.',
            'Status is active or lapsed. Set an end date for termed subscriptions (1yr, 2yr, 5yr…) — expired subs count as lapsed automatically in lists, filters, and shipment auto-enroll.',
            'Record payments in the Ledger and link them to a subscriber to mark them active again.',
            '"Import CSV…" bulk-loads a list; "Import newsletter…" pulls in public signups (admins).',
          ]),
        ],
      'events' => [
          ('Events', [
            'Calendar events for the collective — dates, notes, and reminders.',
            'Event notes are markdown rich text.',
          ]),
        ],
      'projects' => [
          ('Projects', [
            'Long-running containers — a recording project, a zine issue, a venue booking.',
            'Link tasks, notes, meetings, events, and pencraft documents into a project so everything for the work lives in one place.',
            'Use the stage chips to keep active / paused / done / archived tidy.',
          ]),
        ],
      'chat' => [
          ('Chat', [
            'Team chat with the rest of the collective — presence dots show who is around.',
            'Messages support replies (long-press / ↩), emoji reactions (☺), polls (📊), and photo/video attachments (📎).',
            'The avatar button in the header sets your chat nickname, photo, and profile — your avatar shows on messages and in the member list.',
            '📞 starts a video call; the ring reaches phones even when the app is closed.',
          ]),
        ],
      'publication' => [
          ('Issues', [
            'An issue is one edition of the publication. It has a release date (which drives the public countdown), an edition label (e.g. b&w, colour, special), and an ordered list of documents.',
            'Create one with "+ Issue". The picker jumps to the first unfinished issue automatically.',
          ]),
          ('Documents', [
            'Everything a publication might run lives here as a document: articles, artwork, letters, photos, columns.',
            'The lifecycle is: draft → in review → approved → published. Authors submit their own drafts; reviewers approve or send back with notes. There\'s no manual publish — approved pieces go live when their issue is locked for print (whether slotted into the issue or placed on its flatplan), and published pieces can\'t be edited (file a retraction to correct them).',
            '"Request changes" bounces a document back to draft and records a note the author can see.',
            'Use the filter chips to focus on one stage at a time.',
            'Tags classify pieces (song, recipe, poem…) and kind labels cover issue-level pieces like want ads, crosswords, and doodles.',
            'The body stays text — attach photos via "Attached media" and place them on the sheet in the flatplan.',
          ]),
          ('Issue assembly', [
            'Open the "Issue assembly" tab to build the edition: only approved or published documents can go in.',
            'Reorder the contents by dragging rows, using the up/down arrows, or Alt+Up/Down on a focused row. Changes save immediately — "Save order + status" is mainly for locking or releasing the issue.',
            'When the contents are final, set the status to locked, then released once it is out the door.',
          ]),
          ('Submissions', [
            '"+ Submission" turns something that arrived by email or chat into a draft document so it enters the pipeline instead of getting lost.',
          ]),
          ('Flatplan', [
            'The flatplan is the sheet layout for an issue — a page of positioned frames on a real sheet size (BMH fold is 17″×23″).',
            'Frames reference content, never copy it: doc frames typeset an article into the cell, asset frames hold an image, text frames hold free text.',
            '"Edit layout" lets you drag frames, resize from the corner handle, reorder with Send back / Bring forward, and pick the sheet size. Click a frame for its properties.',
            'The Pages / Fold (sheets) switcher shows individual pages or the physical folded sheets — each sheet pairs a front page with its back (1&12, 2&11…). "Print fold order" outputs pages in press order.',
            'Doc frames shrink their type to fit; attached article media appears first in the asset picker.',
            '"Print / PDF" produces a proof — each flatplan page prints on its own sheet at real size.',
          ]),
        ],
      _ => [
          (_moduleLabel(view), [
            'A workspace tool configured for this site — it loads and manages its own data.',
          ]),
        ],
    };

  (String, List<String>) get _helpBigPicture => ('The big picture', [
        'Office is the editorial workspace: pick the issue you are working on at the top, move documents through the pipeline, and assemble the edition.',
        'Only signed-in editors can see this — nothing here is part of the public site.',
        'The ? buttons open help for the area you are in — the header one covers the whole tab.',
      ]);

  /// Resolves a fine-grained topic key to help sections. View names return
  /// the full view sections; publication sub-areas return just their own.
  List<(String, List<String>)> _helpSectionsFor(String topic) {
    const views = {
      'desk', 'meetings', 'ledger', 'shipments', 'subscribers',
      'events', 'projects', 'chat', 'publication',
    };
    if (views.contains(topic)) return _helpViewSections(topic);
    final pub = _helpViewSections('publication');
    return switch (topic) {
      'issues' => [pub[0]],
      'documents' || 'editor' => [pub[1]],
      'assembly' => [pub[2]],
      'submissions' => [pub[3]],
      'flatplan' => [pub[4]],
      'subscriber-term' => [
          ('Subscription terms', [
            'Pick a preset and the end date is computed from "member since" (or today if blank).',
            'Blank end date = ongoing/lifetime. Once the end date passes, the sub counts as lapsed automatically — shipments and the Active filter handle it, no manual status flip needed.',
            'To renew, record a payment in the Ledger linked to the subscriber — that marks them active again.',
          ]),
        ],
      _ => _helpViewSections(_view),
    };
  }

  /// Small inline ? button that opens help for [topic] only.
  HTMLElement _helpBtn(String topic) {
    final b = _el('button', className: 'trellis-btn trellis-btn-sm', text: '?')
      ..style.cssText =
          'font-size:0.8rem;padding:0.05rem 0.45rem;opacity:0.6;';
    b.title = 'Help';
    b.onClick.listen((_) => _showHelp(
        document.getElementById('app') as HTMLElement, topic));
    return b;
  }

  void _showIssueForm(HTMLElement host) {
    late final HTMLElement overlay;
    overlay = _modal('New issue', [
      _field('Title', 'title', ''),
      _field('Release date', 'release_date', '', type: 'date'),
      _field('Submissions due', 'submissions_due', '', type: 'date',
          hint: 'Deadline for draft submissions'),
      _field('Edition', 'edition', '', hint: 'e.g. b&w, colour, special'),
      _field('Notes', 'notes', '', hint: 'Printer / layout notes'),
    ], [
      ('Create', () async {
        final vals = _modalValues(overlay);
        await _api.postJson('/pencraft/issues', body: {
          'title': vals['title'],
          'release_date': vals['release_date'],
          'submissions_due': vals['submissions_due'],
          'edition': vals['edition'],
          'notes': vals['notes'],
        });
        await _loadAllData();
        _rerender(host, _lastUser!);
      }),
    ]);
    host.append(overlay);
  }

  void _showDocForm(HTMLElement host, {bool isSubmission = false}) {
    late final HTMLElement overlay;
    // Rich-text body — same WYSIWYG editor as the doc pane. The hidden
    // input carries data-field so _modalValues picks it up on submit.
    final bodyWrap = _richEditor('body', 'Body', '', 240, images: false);
    bodyWrap
        .querySelector('input[type="hidden"]')
        ?.setAttribute('data-field', 'body');
    overlay = _modal(isSubmission ? 'New submission' : 'New document', [
      _field('Title', 'title', ''),
      _kindField(),
      _field('Tags', 'tags', '',
          hint: 'Comma-separated — song, recipe, poem, series…'),
      _field('Assign to', 'assigned_to', '',
          hint: 'Who should pick this up (optional)'),
      bodyWrap,
    ], [
      ('Create draft', () async {
        final vals = _modalValues(overlay);
        await _api.postJson('/pencraft/docs', body: {
          'title': vals['title'],
          'kind': vals['kind'],
          'tags': vals['tags'],
          'assigned_to': vals['assigned_to'],
          'body': vals['body'],
        });
        await _loadDocs();
        _status('Draft created.');
        overlay.remove();
        _rerender(host, _lastUser!);
      }),
    ]);
    host.append(overlay);
  }

  HTMLElement _kindField() {
    final label = _el('label')
      ..style.cssText = 'display:block;margin-bottom:0.6rem;font-size:0.85rem;';
    label.append(document.createTextNode('Kind '));
    final sel = document.createElement('select') as HTMLSelectElement
      ..setAttribute('data-field', 'kind')
      ..style.cssText =
          'display:block;margin-top:0.2rem;${_inputStyle()}width:100%;';
    for (final k in _kinds) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = k
        ..text = Flatplan.kindLabel(k);
      sel.append(opt);
    }
    label.append(sel);
    return label;
  }

  HTMLElement _field(String label, String key, String initial,
      {String type = 'text', String hint = '', bool area = false}) {
    final group = _el('label')
      ..style.cssText = 'display:block;margin-bottom:0.6rem;font-size:0.85rem;';
    group.append(document.createTextNode('$label '));
    late HTMLElement input;
    if (area) {
      final ta = document.createElement('textarea') as HTMLTextAreaElement
        ..rows = 6
        ..style.cssText =
            'display:block;width:100%;margin-top:0.2rem;${_inputStyle()}font-family:Georgia,serif;resize:vertical;box-sizing:border-box;';
      input = ta;
    } else {
      input = document.createElement('input') as HTMLInputElement
        ..type = type
        ..style.cssText =
            'display:block;width:100%;margin-top:0.2rem;${_inputStyle()}box-sizing:border-box;';
    }
    input.setAttribute('data-field', key);
    group.append(input);
    if (hint.isNotEmpty) {
      group.append(_el('span', text: hint)
        ..style.cssText =
            'display:block;font-size:0.75rem;opacity:0.55;margin-top:0.15rem;');
    }
    return group;
  }

  HTMLElement _modal(String title, List<HTMLElement> fields,
      List<(String, Future<void> Function())> actions,
      {bool showCancel = true}) {
    final overlay = _el('div')
      ..style.cssText =
          'position:fixed;inset:0;background:rgba(0,0,0,0.45);display:flex;align-items:center;justify-content:center;z-index:50;';
    final card = _el('div')
      ..style.cssText =
          'background:var(--surface,#fff);color:inherit;border-radius:12px;padding:1.25rem 1.5rem;width:min(560px,92vw);max-height:85vh;overflow-y:auto;box-shadow:0 8px 40px rgba(0,0,0,0.3);';
    card.append(_el('h2', text: title)
      ..style.cssText = 'font-size:1rem;margin:0 0 0.75rem;');
    for (final f in fields) {
      card.append(f);
    }
    final bar = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;justify-content:flex-end;';
    for (final (label, fn) in actions) {
      final b = _el('button', className: 'trellis-btn', text: label)
        ..style.cssText = 'font-size:0.85rem;';
      b.onClick.listen((_) => _guard(fn));
      bar.append(b);
    }
    if (showCancel) {
      final cancel =
          _el('button', className: 'trellis-btn', text: 'Cancel')
            ..style.cssText = 'font-size:0.85rem;opacity:0.7;';
      cancel.onClick.listen((_) => overlay.remove());
      bar.append(cancel);
    }
    card.append(bar);
    overlay.append(card);
    overlay.addEventListener('click', ((MouseEvent e) {
      if (e.target == overlay) overlay.remove();
    }).toJS);

    // Dialog semantics + focus management: role/aria, focus moves into
    // the card, Tab cycles inside, Escape closes, focus returns to the
    // opener. A MutationObserver cleans up when the overlay is removed
    // by any call site (they all call overlay.remove() directly).
    overlay.setAttribute('role', 'dialog');
    overlay.setAttribute('aria-modal', 'true');
    overlay.setAttribute('aria-label', title);
    card.tabIndex = -1;
    final prevFocus = document.activeElement;
    Timer.run(() {
      if (!overlay.isConnected) return;
      final first = overlay.querySelector('input, textarea, select, button');
      (first != null && first.isA<HTMLElement>()
              ? first as HTMLElement
              : card)
          .focus();
    });

    late final JSFunction keyJs;
    late final MutationObserver mo;
    void cleanup() {
      document.removeEventListener('keydown', keyJs);
      mo.disconnect();
      if (prevFocus != null && prevFocus.isA<HTMLElement>()) {
        (prevFocus as HTMLElement).focus();
      }
    }

    void onKey(KeyboardEvent e) {
      if (!overlay.isConnected) {
        cleanup();
        return;
      }
      if (e.key == 'Escape') {
        e.preventDefault();
        overlay.remove();
        return;
      }
      if (e.key != 'Tab') return;
      final nodes = overlay.querySelectorAll(
          'a[href], button:not([disabled]), input:not([disabled]), '
          'select:not([disabled]), textarea:not([disabled]), '
          '[tabindex]:not([tabindex="-1"])');
      final focusables = <HTMLElement>[];
      for (var i = 0; i < nodes.length; i++) {
        final el = nodes.item(i);
        if (el != null && el.isA<HTMLElement>()) {
          focusables.add(el as HTMLElement);
        }
      }
      if (focusables.isEmpty) {
        e.preventDefault();
        card.focus();
        return;
      }
      final first = focusables.first;
      final last = focusables.last;
      final active = document.activeElement;
      if (e.shiftKey &&
          (identical(active, first) || !overlay.contains(active))) {
        e.preventDefault();
        last.focus();
      } else if (!e.shiftKey &&
          (identical(active, last) || !overlay.contains(active))) {
        e.preventDefault();
        first.focus();
      }
    }
    keyJs = onKey.toJS;
    document.addEventListener('keydown', keyJs);

    mo = MutationObserver(((JSArray<MutationRecord> mutations,
        MutationObserver observer) {
      if (!overlay.isConnected) cleanup();
    }).toJS);
    mo.observe(document.body as Node, MutationObserverInit(
        childList: true, subtree: true));
    return overlay;
  }

  Map<String, String> _modalValues(HTMLElement overlay) {
    final out = <String, String>{};
    final inputs = overlay.querySelectorAll('[data-field]');
    for (var i = 0; i < inputs.length; i++) {
      final el = inputs.item(i);
      if (el == null || !el.isA<Element>()) continue;
      final v = formFieldValue(el);
      if (v != null) {
        out[(el as Element).getAttribute('data-field')!] = v;
      }
    }
    return out;
  }

  String _fmtDate(String iso) {
    if (iso.length <= 10) return iso;
    final end = iso.length < 16 ? iso.length : 16;
    return iso.substring(0, end).replaceAll('T', ' ');
  }
}

import 'dart:async';
import 'dart:math' as math;

import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

import 'dart:convert';

import 'village_avatar_agent.dart';
import 'village_prefs.dart';

/// Village dashboard widget — membership standing, village stats, and the
/// caller's pending vouches with resolve actions.
///
/// Mounts into the `village` dashboard category via `availableWidgets`
/// (`village_overview` key). Polls `/api/village/*` through [VillageService];
/// [autoRefreshWidget] keeps it fresh with the shared WidgetPoller.
HTMLDivElement initializeVillageRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '720px';
  final String h = config['height'] != null ? '${config['height']}px' : '480px';

  final service = VillageService();
  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  // Avatar prefs + dashboard wander-mode presence poster + journal.
  var prefs = VillagePrefs.load();
  final agent = VillageAvatarAgent(service: service);

  // Journal: narrative of what the wandering avatar did, persisted per
  // village slug in localStorage.
  String? journalSlug;
  final List<Map<String, dynamic>> journal = [];
  final Map<String, int> _meetCooldown = {};
  final Set<String> _seenOrigins = {};
  final Set<String> _seenGaps = {};
  String? _currentZone;
  String? _currentTile;
  String? _atlasSelfName;
  List<Map<String, dynamic>> _atlasVillages = const [];
  Timer? journalTimer;
  HTMLDivElement? _journalBox;

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card village-overview $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  final header = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-header';
  header.append(document.createElement('span') as HTMLSpanElement
    ..innerText = 'THE VILLAGE');
  final refresh = document.createElement('button') as HTMLButtonElement
    ..className = 'diagnostics-refresh'
    ..type = 'button'
    ..textContent = 'Refresh';
  header.append(refresh);
  card.append(header);

  final pane = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-content';
  pane.style.flex = '1';
  pane.style.overflowY = 'auto';
  pane.style.padding = '16px';
  card.append(pane);

  String _journalKey() =>
      'trellis.village.journal.${journalSlug ?? 'default'}';

  void _journalLoad() {
    journal.clear();
    try {
      final raw = window.localStorage.getItem(_journalKey());
      if (raw != null) {
        final list = jsonDecode(raw);
        if (list is List) {
          for (final e in list.whereType<Map>()) {
            journal.add(e.cast<String, dynamic>());
          }
        }
      }
    } catch (_) {}
  }

  void _journalAdd(String text, {double? x, double? z}) {
    journal.add({
      'ts': DateTime.now().millisecondsSinceEpoch,
      'text': text,
      'x': x,
      'z': z,
    });
    if (journal.length > 60) journal.removeRange(0, journal.length - 60);
    try {
      window.localStorage.setItem(_journalKey(), jsonEncode(journal));
    } catch (_) {}
  }

  /// Non-member standing: petition status or the join button. Joining
  /// files a petition — an elder/reeve approves before membership.
  void renderPetitionState(
      Map<String, dynamic> me, Future<void> Function() reload) {
    final petition = me['petition'] as Map?;
    final status = petition?['status']?.toString();
    final row = document.createElement('div') as HTMLDivElement
      ..className = 'village-standing';

    if (status == 'pending') {
      row.append(document.createElement('span') as HTMLSpanElement
        ..className = 'village-hint'
        ..textContent = 'Petition pending — the elders will decide.');
      pane.append(row);
      return;
    }

    row.append(document.createElement('span') as HTMLSpanElement
      ..className = 'village-hint'
      ..textContent = status == 'denied'
          ? 'You are not a villager yet (last petition was denied).'
          : 'You are not a villager yet.');
    final join = document.createElement('button') as HTMLButtonElement
      ..className = 'village-btn'
      ..type = 'button'
      ..textContent = 'Petition to Join';
    join.onClick.listen((_) async {
      join.disabled = true;
      final res = await service.join();
      if (res == null) {
        join.disabled = false;
        return;
      }
      if (res['member'] != null) {
        _journalAdd('My petition was granted — I am a villager now.');
        await reload();
      } else {
        _journalAdd('I petitioned to join the village.');
        await reload();
      }
    });
    row.append(join);
    pane.append(row);
  }

  /// Elder/reeve queue: pending join petitions with approve/deny.
  void renderPetitionQueue(Future<void> Function() reload) {
    service.petitions().then((res) {
      if (!card.isConnected) return;
      final list = (res['petitions'] as List? ?? const [])
          .whereType<Map>()
          .toList();
      if (list.isEmpty) return;
      final box = document.createElement('div') as HTMLDivElement
        ..className = 'village-avatar-settings';
      box.append(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Petition queue');
      for (final p in list) {
        final row = document.createElement('div') as HTMLDivElement
          ..className = 'village-petition';
        final who = p['user_name']?.toString() ?? 'a visitor';
        final msg = p['message']?.toString() ?? '';
        row.append(document.createElement('span') as HTMLSpanElement
          ..className = 'village-hint'
          ..textContent = msg.isEmpty ? who : '$who — "$msg"');
        for (final action in ['approve', 'deny']) {
          final btn = document.createElement('button') as HTMLButtonElement
            ..className = 'village-btn'
            ..type = 'button'
            ..textContent = action == 'approve' ? 'Approve' : 'Deny';
          btn.onClick.listen((_) async {
            btn.disabled = true;
            final ok = await service.resolvePetition(
                (p['id'] as num).toInt(), action);
            if (ok) {
              _journalAdd(action == 'approve'
                  ? 'I approved $who\'s petition to join.'
                  : 'I denied $who\'s petition to join.');
              await reload();
            } else {
              btn.disabled = false;
            }
          });
          row.append(btn);
        }
        box.append(row);
      }
      pane.append(box);
    }).catchError((_) {
      // Petitions endpoint unavailable — queue simply doesn't render.
    });
  }

  void renderStanding(Future<void> Function() reload) {
    service.me().then((res) {
      if (!card.isConnected) return;
      final member = res['member'] as Map?;
      if (member == null) {
        renderPetitionState(res, reload);
        return;
      }
      // Elder/reeve queue: pending join petitions awaiting a decision.
      if (((res['role_rank'] as num?)?.toInt() ?? 0) >= 4) {
        renderPetitionQueue(reload);
      }
      final standing = document.createElement('div') as HTMLDivElement
        ..className = 'village-standing';
      standing.append(document.createElement('span') as HTMLSpanElement
        ..className = 'village-role'
        ..textContent =
            '${member['role']} · ${(member['reputation'] as num?)?.toStringAsFixed(0) ?? '0'} village rep');
      pane.append(standing);
    }).catchError((_) {
      // Anonymous or unreachable — show join prompt handled on next load.
    });
  }

  void renderVouches(Future<void> Function() reload) {
    service.vouches().then((res) {
      if (!card.isConnected) return;
      final vouches = (res['vouches'] as List? ?? const [])
          .whereType<Map>()
          .where((v) => v['status']?.toString() == 'pending')
          .toList();
      if (vouches.isEmpty) return;

      pane.append(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Pending vouches');
      for (final v in vouches) {
        final row = document.createElement('div') as HTMLDivElement
          ..className = 'village-card village-vouch-row';
        row.append(document.createElement('span') as HTMLSpanElement
          ..textContent = 'Stake ${v['amount']} — awaiting resolution');
        for (final resolution in ['fulfilled', 'betrayed']) {
          final btn = document.createElement('button') as HTMLButtonElement
            ..className = 'village-btn'
            ..type = 'button'
            ..textContent = resolution;
          btn.onClick.listen((_) async {
            btn.disabled = true;
            if (await service.resolveVouch(
                int.tryParse('${v['id']}') ?? 0, resolution)) {
              await reload();
            } else {
              btn.disabled = false;
            }
          });
          row.append(btn);
        }
        pane.append(row);
      }
    }).catchError((_) {});
  }

  void startWander() => agent.sync();

  // ------------------------------------------------------------------
  // Avatar journal — narrative of the wandering avatar's exploits
  // ------------------------------------------------------------------

  /// Named places the avatar can "visit" (world coords, matching the
  /// first-person scene's buildings).
  const _zones = <(String, double, double, double)>[
    ('the Bulletin Board', -6, -10, 3.6),
    ('the Hall', 0, -11, 4.2),
    ('the Commons', -10, 1, 3.8),
    ('the Guild Hall', 10, 1, 3.8),
    ('the village well', 0, -2, 1.6),
  ];

  void renderJournal() {
    // Find or create the journal container appended after settings.
    var box = _journalBox;
    if (box == null || !box.isConnected) {
      box = document.createElement('div') as HTMLDivElement
        ..className = 'village-avatar-settings village-journal';
      box.append(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Avatar journal');
      _journalBox = box;
      pane.append(box);
    }
    box.textContent = '';
    box.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Avatar journal');

    if (!agent.running) {
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent =
            'Enable wander or sleepwalk mode and your avatar will keep a journal of its adventures.');
      return;
    }

    // Current location + go-to link.
    final loc = document.createElement('p') as HTMLParagraphElement
      ..className = 'village-hint';
    final zoneName = _currentZone ?? 'the open plaza';
    loc.append(document.createTextNode('Now near $zoneName — '));
    final go = document.createElement('a') as HTMLAnchorElement
      ..className = 'village-journal-go'
      ..href = '/village?at=${agent.absX.toStringAsFixed(1)},${agent.absZ.toStringAsFixed(1)}'
      ..textContent = 'go there →';
    loc.append(go);
    box.append(loc);

    if (journal.isEmpty) {
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = 'No adventures yet — watch this space.');
      return;
    }
    final list = document.createElement('div') as HTMLDivElement
      ..className = 'village-journal-list';
    for (final e in journal.reversed.take(10)) {
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'village-journal-entry';
      final ts = DateTime.fromMillisecondsSinceEpoch(
              (e['ts'] as num?)?.toInt() ?? 0)
          .toLocal();
      final hh = ts.hour.toString().padLeft(2, '0');
      final mm = ts.minute.toString().padLeft(2, '0');
      row.append(document.createElement('span') as HTMLSpanElement
        ..className = 'village-journal-time'
        ..textContent = '$hh:$mm');
      final text = document.createElement('span') as HTMLSpanElement
        ..textContent = (e['text'] ?? '').toString();
      row.append(text);
      final ex = (e['x'] as num?)?.toDouble();
      final ez = (e['z'] as num?)?.toDouble();
      if (ex != null && ez != null) {
        final link = document.createElement('a') as HTMLAnchorElement
          ..className = 'village-journal-go'
          ..href =
              '/village?at=${ex.toStringAsFixed(1)},${ez.toStringAsFixed(1)}'
          ..textContent = 'go';
        row.append(link);
      }
      list.append(row);
    }
    box.append(list);
  }

  void renderAvatarSettings() {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'village-avatar-settings';
    box.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Your avatar');

    final appearance = prefs['appearance'] as Map? ?? {};
    final behaviour = prefs['behaviour'] as Map? ?? {};

    // Avatar name — blank means auto-generate from the village theme.
    final nameRow = document.createElement('div') as HTMLDivElement
      ..className = 'village-body-row';
    nameRow.append(document.createElement('span') as HTMLSpanElement
      ..className = 'village-hint'
      ..textContent = 'Name:');
    final nameInput = document.createElement('input') as HTMLInputElement
      ..className = 'village-input'
      ..type = 'text'
      ..maxLength = 24
      ..placeholder = 'auto'
      ..value = prefs['name']?.toString() ?? '';
    nameInput.onChange.listen((_) async {
      prefs = VillagePrefs.withName(prefs, nameInput.value);
      await service.savePrefs(prefs);
      startWander();
    });
    nameRow.append(nameInput);
    final dice = document.createElement('button') as HTMLButtonElement
      ..className = 'village-btn'
      ..type = 'button'
      ..textContent = '⚄';
    dice.title = 'Random name';
    dice.onClick.listen((_) async {
      prefs = VillagePrefs.withName(prefs, '');
      prefs = VillagePrefs.withName(
          prefs, VillagePrefs.avatarName(agent.theme));
      nameInput.value = prefs['name']?.toString() ?? '';
      await service.savePrefs(prefs);
      startWander();
    });
    nameRow.append(dice);
    box.append(nameRow);

    // Coat colour swatches.
    final coatRow = document.createElement('div') as HTMLDivElement
      ..className = 'village-coats';
    for (final color in VillagePrefs.coatColors) {
      final swatch = document.createElement('button') as HTMLButtonElement
        ..className =
            'village-swatch${appearance['coat'] == color ? ' active' : ''}'
        ..type = 'button'
        ..style.backgroundColor = color;
      swatch.title = color;
      swatch.onClick.listen((_) async {
        prefs = VillagePrefs.withAppearance(
            prefs, color, appearance['body']?.toString() ?? 'average');
        await service.savePrefs(prefs);
        renderAvatarSettings();
      });
      coatRow.append(swatch);
    }
    box.append(coatRow);

    // Body type select.
    final bodyRow = document.createElement('div') as HTMLDivElement
      ..className = 'village-body-row';
    bodyRow.append(document.createElement('span') as HTMLSpanElement
      ..className = 'village-hint'
      ..textContent = 'Build:');
    final select = document.createElement('select') as HTMLSelectElement
      ..className = 'village-input';
    for (final b in VillagePrefs.bodyTypes) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = b
        ..textContent = b;
      if (appearance['body'] == b) opt.selected = true;
      select.append(opt);
    }
    select.onChange.listen((_) async {
      prefs = VillagePrefs.withAppearance(
          prefs, appearance['coat']?.toString() ?? VillagePrefs.coatColors.first,
          select.value);
      await service.savePrefs(prefs);
      startWander();
    });
    bodyRow.append(select);
    box.append(bodyRow);

    // Behaviour toggles.
    for (final toggle in [
      ('wander', 'Wander while on dashboard'),
      ('sleepwalk', 'Sleepwalk mode'),
    ]) {
      final label = document.createElement('label') as HTMLLabelElement
        ..className = 'village-toggle';
      final cb = document.createElement('input') as HTMLInputElement
        ..type = 'checkbox'
        ..checked = behaviour[toggle.$1] == true;
      cb.onChange.listen((_) async {
        prefs = VillagePrefs.withBehaviour(prefs, toggle.$1, cb.checked);
        await service.savePrefs(prefs);
        startWander();
      });
      label.append(cb);
      label.append(document.createElement('span') as HTMLSpanElement
        ..textContent = ' ${toggle.$2}');
      box.append(label);
    }

    // Known lands — atlas cells this avatar has explored.
    final known = VillagePrefs.exploredCount();
    box.append(document.createElement('div') as HTMLDivElement
      ..className = 'village-known'
      ..textContent = 'Known lands: $known ${known == 1 ? 'place' : 'places'}');

    pane.append(box);
  }

  /// Probe presence + position every 10s and narrate what happened.
  Future<void> _journalTick() async {
    if (!agent.running || !card.isConnected) return;
    final px = agent.x, pz = agent.z;
    final ax = agent.absX, az = agent.absZ;

    // Atlas tile crossing: which village tile is the avatar standing in?
    String? tileName;
    for (final v in _atlasVillages) {
      final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      final ox = ((geo['x'] as num?)?.toInt() ?? 0) *
          VillageAvatarAgent.tilePitch;
      final oz = ((geo['y'] as num?)?.toInt() ?? 0) *
          VillageAvatarAgent.tilePitch;
      if ((ax - ox).abs() <= 22 && (az - oz).abs() <= 22) {
        tileName = v['name']?.toString() ?? 'a village';
        break;
      }
    }
    if (tileName != null && tileName != _currentTile) {
      _journalAdd(tileName == _atlasSelfName
          ? 'returned to $tileName'
          : 'crossed into $tileName',
          x: ax, z: az);
      _currentTile = tileName;
    }

    // Zone transitions.
    String? zone;
    for (final z in _zones) {
      final d = math.sqrt((px - z.$2) * (px - z.$2) + (pz - z.$3) * (pz - z.$3));
      if (d < z.$4) {
        zone = z.$1;
        break;
      }
    }
    if (zone != _currentZone) {
      if (zone != null) {
        _journalAdd('wandered into $zone', x: ax, z: az);
      } else if (_currentZone != null) {
        _journalAdd('stepped back into the open', x: ax, z: az);
      }
      _currentZone = zone;
    }

    // Presence: meetings, origin discoveries, gap reports.
    final data = await service.presence();
    if (!card.isConnected) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final list = (data['presence'] as List? ?? const []).whereType<Map>();
    for (final e in list) {
      final m = e.cast<String, dynamic>();
      final ex = (m['x'] as num?)?.toDouble() ?? 99;
      final ez = (m['z'] as num?)?.toDouble() ?? 99;
      final d = math.sqrt((ax - ex) * (ax - ex) + (az - ez) * (az - ez));
      // Skip ourselves (same spot = our own echoed presence).
      if (d < 0.6) continue;
      final name = (m['name'] ?? 'Someone').toString();
      final origin = m['origin']?.toString();
      final label = origin == null ? name : '$name from $origin';

      if (d < 2.6) {
        final key = 'meet:${m['key']}';
        final last = _meetCooldown[key] ?? 0;
        if (now - last > 90000) {
          _meetCooldown[key] = now;
          _journalAdd('crossed paths with $label', x: ex, z: ez);
        }
      }
      if (origin != null && _seenOrigins.add(origin)) {
        _journalAdd('discovered a new village: $origin', x: ex, z: ez);
      }
    }

    // Gap reports (admin-readable on the node).
    final gapsData = await service.gaps();
    if (gapsData != null && card.isConnected) {
      final gaps = (gapsData['gaps'] as List? ?? const []).whereType<Map>();
      for (final g in gaps) {
        final msg = (g['msg'] ?? g['message'])?.toString() ?? '';
        if (msg.isNotEmpty && _seenGaps.add(msg)) {
          _journalAdd('world gap reported: $msg');
        }
      }
    }

    if (card.isConnected) renderJournal();
  }

  void renderVillageConfig(Future<void> Function() reload) {
    // Node admins (and village elders/reeves) can rename + restyle.
    String? role;
    try {
      role = locator.get<AuthService>().userRole?.name;
    } catch (_) {}
    service.me().then((res) {
      final vRole = res['member']?['role']?.toString() ?? '';
      final isAdmin = vRole == 'reeve' ||
          vRole == 'elder' ||
          role == 'admin' ||
          role == 'superAdmin' ||
          role == 'superadmin';
      if (!isAdmin || !card.isConnected) return;
      final box = document.createElement('div') as HTMLDivElement
        ..className = 'village-avatar-settings';
      box.append(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Village settings');
      final nameInput = document.createElement('input') as HTMLInputElement
        ..className = 'village-input'
        ..placeholder = 'Village name';
      final themeSelect = document.createElement('select') as HTMLSelectElement
        ..className = 'village-input';
      for (final t in ['meadow', 'fairy']) {
        final opt = document.createElement('option') as HTMLOptionElement
          ..value = t
          ..textContent = t;
        themeSelect.append(opt);
      }
      final save = document.createElement('button') as HTMLButtonElement
        ..className = 'village-btn'
        ..type = 'button'
        ..textContent = 'Save';
      save.onClick.listen((_) async {
        save.disabled = true;
        if (await service.saveConfig(
            name: nameInput.value.trim().isEmpty ? null : nameInput.value.trim(),
            theme: themeSelect.value)) {
          await reload();
        }
        save.disabled = false;
      });
      box.append(nameInput);
      box.append(themeSelect);
      box.append(save);
      pane.append(box);
    }).catchError((_) {});
  }

  Future<void> load() async {
    pane.textContent = '';
    try {
      final info = await service.info();
      if (!card.isConnected) return;
      final village = info['village'] as Map? ?? {};
      journalSlug = village['slug']?.toString();
      _journalLoad();
      pane.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent =
            '${village['name'] ?? 'The Village'} — ${info['member_count'] ?? 0} villagers');

      // Enter-village link.
      final enter = document.createElement('a') as HTMLAnchorElement
        ..className = 'village-btn'
        ..href = '/village'
        ..textContent = 'Enter the village →';
      pane.append(enter);

      final roles = info['roles'] as Map? ?? {};
      final chips = document.createElement('div') as HTMLDivElement
        ..className = 'village-stats';
      for (final entry in roles.entries) {
        final chip = document.createElement('span') as HTMLSpanElement
          ..className = 'village-chip'
          ..textContent = '${entry.key}: ${entry.value}';
        chips.append(chip);
      }
      pane.append(chips);

      // Village atlas: position the agent's tile on the shared grid and
      // give it the peer list for commute excursions.
      try {
        final atlas = await service.atlas();
        if (!card.isConnected) return;
        final villages = (atlas['villages'] as List? ?? const [])
            .whereType<Map>()
            .map((v) => v.cast<String, dynamic>())
            .toList();
        _atlasVillages = villages;
        agent.villages = villages;
        for (final v in villages) {
          if (v['self'] == true) {
            _atlasSelfName = v['name']?.toString();
            final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
            agent.offX = ((geo['x'] as num?)?.toInt() ?? 0) *
                VillageAvatarAgent.tilePitch;
            agent.offZ = ((geo['y'] as num?)?.toInt() ?? 0) *
                VillageAvatarAgent.tilePitch;
            agent.theme = v['theme']?.toString() ?? 'meadow';
            _currentTile = _atlasSelfName;
            break;
          }
        }
      } catch (_) {}

      renderStanding(load);
      renderVouches(load);
      renderAvatarSettings();
      renderVillageConfig(load);
      renderJournal();
      unawaited(_journalTick());
    } catch (e) {
      if (card.isConnected) {
        pane.textContent = 'Village unavailable.';
      }
      TrellisLogger.debug('Village widget load failed: $e');
    }
  }

  refresh.onClick.listen((_) => load());
  load();
  startWander();
  journalTimer ??= Timer.periodic(
      const Duration(seconds: 10), (_) => unawaited(_journalTick()));
  onWidgetRemoved(card, () {
    agent.stop();
    journalTimer?.cancel();
  });

  // Poll fallback — village broadcasts aren't covered by liveUpdateWidget's
  // content-updates prefixes, so the shared poller keeps this card fresh.
  autoRefreshWidget(card, 'village-overview', const Duration(seconds: 30),
      load);

  return card;
}

import 'dart:async';

import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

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

  // Avatar prefs + dashboard wander-mode presence poster.
  var prefs = VillagePrefs.load();
  Timer? wanderTimer;
  final wanderStart = DateTime.now().millisecondsSinceEpoch;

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

  void renderStanding(Future<void> Function() reload) {
    service.me().then((res) {
      if (!card.isConnected) return;
      final member = res['member'] as Map?;
      if (member == null) {
        final row = document.createElement('div') as HTMLDivElement
          ..className = 'village-standing';
        row.append(document.createElement('span') as HTMLSpanElement
          ..className = 'village-hint'
          ..textContent = 'You are not a villager yet.');
        final join = document.createElement('button') as HTMLButtonElement
          ..className = 'village-btn'
          ..type = 'button'
          ..textContent = 'Join the Village';
        join.onClick.listen((_) async {
          join.disabled = true;
          if (await service.join()) {
            await reload();
          } else {
            join.disabled = false;
          }
        });
        row.append(join);
        pane.append(row);
        return;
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

  void startWander() {
    wanderTimer?.cancel();
    final sleep = VillagePrefs.sleepwalkEnabled();
    if (!VillagePrefs.wanderEnabled() && !sleep) return;
    // Deterministic loop around the plaza so every window agrees on the
    // avatar's position; sleepwalkers drift slower.
    const loop = [
      (0.0, 0.0), (4.0, 0.0), (4.0, 4.0), (0.0, 4.0), (-4.0, 4.0),
      (-4.0, 0.0), (-4.0, -4.0), (0.0, -4.0), (4.0, -4.0),
    ];
    wanderTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (!card.isConnected) {
        wanderTimer?.cancel();
        return;
      }
      final t = (DateTime.now().millisecondsSinceEpoch - wanderStart) /
          (sleep ? 14000 : 6000);
      final seg = t.floor() % loop.length;
      final f = t - t.floor();
      final a = loop[seg], b = loop[(seg + 1) % loop.length];
      await service.reportPresence({
        'x': a.$1 + (b.$1 - a.$1) * f,
        'z': a.$2 + (b.$2 - a.$2) * f,
        'ry': 0,
      });
    });
  }

  void renderAvatarSettings() {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'village-avatar-settings';
    box.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Your avatar');

    final appearance = prefs['appearance'] as Map? ?? {};
    final behaviour = prefs['behaviour'] as Map? ?? {};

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

    pane.append(box);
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

      renderStanding(load);
      renderVouches(load);
      renderAvatarSettings();
      renderVillageConfig(load);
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

  // Poll fallback — village broadcasts aren't covered by liveUpdateWidget's
  // content-updates prefixes, so the shared poller keeps this card fresh.
  autoRefreshWidget(card, 'village-overview', const Duration(seconds: 30),
      load);

  return card;
}

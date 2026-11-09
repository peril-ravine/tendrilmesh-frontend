import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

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
    } catch (e) {
      if (card.isConnected) {
        pane.textContent = 'Village unavailable.';
      }
      TrellisLogger.debug('Village widget load failed: $e');
    }
  }

  refresh.onClick.listen((_) => load());
  load();

  // Poll fallback — village broadcasts aren't covered by liveUpdateWidget's
  // content-updates prefixes, so the shared poller keeps this card fresh.
  autoRefreshWidget(card, 'village-overview', const Duration(seconds: 30),
      load);

  return card;
}

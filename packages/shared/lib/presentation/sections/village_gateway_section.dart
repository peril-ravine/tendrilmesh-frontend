library trellis_shared.presentation.sections.village_gateway;

import 'dart:async';

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/widget_lifecycle.dart';
import '../village/village_first_person.dart' show VillageFpApi, VillageTheme;
import '../village/village_tavern.dart';
import 'client_portal_common.dart';

/// The Village gateway — embeds the tavern first-person scene on the
/// public page when the configured Village hub is reachable.
///
/// Preflights `GET /village/tavern` first; on 503/502/network failure the
/// section renders a compact offline note instead of a dead canvas, so a
/// Village outage never breaks the surrounding page.
///
/// Content keys: title, subtitle, theme, village, height, atlasHref,
/// offlineText.
Element renderVillageGatewaySection(
    Section section, DesignTokens? designTokens) {
  return _VillageGateway(section).mount();
}

class _VillageGateway {
  _VillageGateway(this.section);

  final Section section;
  late final ApiClient _client;
  late final HTMLDivElement _stage;
  late final HTMLParagraphElement _note;

  Element mount() {
    final content = _content();

    final container = document.createElement('div') as HTMLDivElement
      ..className = 'village-gateway trellis-widget-content';

    final header = document.createElement('div') as HTMLDivElement
      ..className = 'village-gateway-header';
    final title = content['title']?.toString() ?? '';
    if (title.isNotEmpty) {
      header.appendChild(document.createElement('h2') as HTMLHeadingElement
        ..className = 'village-gateway-title'
        ..textContent = title);
    }
    final subtitle = content['subtitle']?.toString() ?? '';
    if (subtitle.isNotEmpty) {
      header.appendChild(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-gateway-subtitle'
        ..textContent = subtitle);
    }
    container.appendChild(header);

    _note = document.createElement('p') as HTMLParagraphElement
      ..className = 'village-gateway-note'
      ..textContent = 'Looking for the tavern…';
    container.appendChild(_note);

    _stage = document.createElement('div') as HTMLDivElement
      ..className = 'village-gateway-stage';
    final height = content['height']?.toString();
    if (height != null && height.isNotEmpty) {
      _stage.style.height = height;
    }
    container.appendChild(_stage);

    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) {
      _showOffline(content);
      return container;
    }
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();

    unawaited(_load(content));
    return container;
  }

  Map<String, dynamic> _content() {
    return section.content is Map
        ? (section.content as Map).cast<String, dynamic>()
        : <String, dynamic>{};
  }

  Future<void> _load(Map<String, dynamic> content) async {
    final village = content['village']?.toString();
    final qs = village == null || village.isEmpty
        ? ''
        : '?village=${Uri.encodeQueryComponent(village)}';

    try {
      await _client.getJson('/village/tavern$qs');
    } catch (_) {
      _showOffline(content);
      return;
    }

    _note.style.display = 'none';
    _stage.style.display = '';
    final tavern = VillageTavern(
      api: _GatewayApi(_client),
      villageSlug: village,
      theme: VillageTheme.byName(content['theme']?.toString()),
      atlasHref: content['atlasHref']?.toString() ?? '/map',
      showAuthControls: true,
    );
    tavern.mount(_stage);
    onWidgetRemoved(_stage, tavern.dispose);
  }

  void _showOffline(Map<String, dynamic> content) {
    _note.style.display = '';
    _note.textContent = content['offlineText']?.toString() ??
        'The Village tavern is offline right now — the rest of the mesh is still up.';
    _stage.style.display = 'none';
  }
}

/// [VillageFpApi] over this section's own [ApiClient] — failures surface
/// to the tavern as exceptions it already handles quietly.
class _GatewayApi implements VillageFpApi {
  _GatewayApi(this._client);

  final ApiClient _client;

  @override
  Future<Map<String, dynamic>> getJson(String path) {
    return _client.getJson(path);
  }

  @override
  Future<Map<String, dynamic>?> post(String path,
      {Map<String, dynamic>? body}) async {
    try {
      return await _client.postJson(path, body: body ?? const {});
    } catch (_) {
      return null;
    }
  }

  @override
  bool get isAuthenticated => _client.token != null;

  @override
  void Function()? get logout => () => portalSignOut(_client);
}

import 'package:trellis_shared/trellis_shared.dart';

import 'bundled_templates.dart';

/// Result of resolving a widget template.
class TemplateResult {
  const TemplateResult(this.html, this.source);

  /// Null when neither server nor bundle has the template.
  final String? html;

  /// Where the template came from: `site`, `file`, `cache`, `peer`,
  /// `bundled`, or `none`.
  final String source;
}

/// Fetches server-driven widget templates (G.1).
///
/// The node resolves site-definition overrides → local files → trusted
/// peers; this service falls back to the WASM-bundled copies so widgets
/// still render offline or against nodes that don't know the template.
class TemplateService {
  late final ApiClient _apiClient;

  TemplateService() {
    _apiClient = locator.get<ApiClient>();
  }

  /// Fetch [key]'s template HTML. Never throws — misses degrade to the
  /// bundled copy, then to a null html with source `none`.
  Future<TemplateResult> fetch(String key) async {
    try {
      final data = await _apiClient.getJson('/templates/$key');
      final html = data['html'];
      if (html is String && html.isNotEmpty) {
        return TemplateResult(html, data['source']?.toString() ?? 'server');
      }
    } catch (_) {
      // Node unreachable or template unknown — try the bundle.
    }
    final bundled = bundledTemplates[key];
    if (bundled != null) {
      return TemplateResult(bundled, 'bundled');
    }
    return const TemplateResult(null, 'none');
  }
}

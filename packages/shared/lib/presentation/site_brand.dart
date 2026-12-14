library tendrilmesh_shared.presentation.site_brand;

import '../application/services/config_service.dart';
import '../application/services/service_locator.dart';

/// Public-site accessors for the centralized brand configuration saved
/// in OPA → Site → Brand (`site.brand` / `site.social` in the site
/// definition). Sections use these as fallbacks so one place controls
/// the brand everywhere — footer identity, social links, booking CTA.

/// `site.brand` map, or empty when config isn't loaded yet.
Map<String, dynamic> siteBrand() {
  try {
    return locator.get<ConfigService>().cachedConfig.brand;
  } catch (_) {
    return const {};
  }
}

/// Enabled `site.social` entries that have a URL — the platforms the
/// brand chose to show publicly. Each entry keeps its stored fields
/// (name/handle/url/avatar/enabled).
List<Map<String, dynamic>> siteSocialLinks() {
  try {
    final social = locator.get<ConfigService>().cachedConfig.social;
    final out = <Map<String, dynamic>>[];
    social.forEach((plat, raw) {
      if (raw is! Map) return;
      final e = raw.map((k, v) => MapEntry(k.toString(), v));
      if (e['enabled'] == false) return;
      final url = e['url']?.toString() ?? '';
      if (url.isEmpty) return;
      out.add({...e, 'platform': plat});
    });
    return out;
  } catch (_) {
    return const [];
  }
}

/// Display label for a social entry — configured name, then handle,
/// then the platform id.
String socialLabel(Map<String, dynamic> entry) {
  for (final key in ['name', 'handle', 'platform']) {
    final v = entry[key]?.toString() ?? '';
    if (v.isNotEmpty) return v;
  }
  return '';
}

/// The booking call-to-action (`site.brand.booking_cta`), or null when
/// disabled or unset. Returns `{label, url}`.
Map<String, String>? siteBookingCta() {
  final cta = siteBrand()['booking_cta'];
  if (cta is! Map) return null;
  final m = cta.map((k, v) => MapEntry(k.toString(), v));
  if (m['enabled'] == false) return null;
  final url = m['url']?.toString() ?? '';
  if (url.isEmpty) return null;
  return {
    'label': m['label']?.toString() ?? 'Book now',
    'url': url,
  };
}

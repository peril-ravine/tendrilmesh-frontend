library tendrilmesh_shared.presentation.sections.service_menu;

import 'dart:async';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';

/// Treatment/menu listing.
///
/// Content keys:
/// - `title` — heading
/// - `treatments` — static list of {name|title, duration, pricing,
///   description}
/// - `source: 'booking'` — instead of static treatments, load live
///   booking services (first active provider) so the public menu always
///   matches what clients can actually book. Duration/price come from
///   the service record; `emptyText` shows when nothing is available.
/// - `emptyText` — shown when the list is empty
Element renderServiceMenuSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div') as HTMLElement;
  container.className = 'service-menu';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'services-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final treatmentsList = document.createElement('div') as HTMLElement;
  treatmentsList.className = 'treatments-list';
  container.appendChild(treatmentsList);

  final emptyText = content['emptyText'] as String? ?? '';
  void showEmpty() {
    treatmentsList.textContent = '';
    if (emptyText.isNotEmpty) {
      final p = document.createElement('p');
      p.className = 'service-menu-empty';
      p.textContent = emptyText;
      treatmentsList.appendChild(p);
    }
  }

  if (content['source'] == 'booking') {
    unawaited(_loadBookingServices(container, treatmentsList, content));
    if (emptyText.isNotEmpty) showEmpty();
    return container;
  }

  final treatments = content['treatments'] as List<dynamic>? ?? [];
  if (treatments.isEmpty) {
    showEmpty();
    return container;
  }
  for (var treatment in treatments) {
    final treatmentData = treatment as Map<String, dynamic>?;
    if (treatmentData == null) continue;
    treatmentsList.appendChild(_treatmentEl({
      'name': treatmentData['name'] ?? treatmentData['title'],
      'duration': treatmentData['duration'],
      'pricing': treatmentData['pricing'],
      'description': treatmentData['description'],
    }));
  }

  return container;
}

/// Fetch live booking services for the first active provider and render
/// them as treatment cards. Falls back to [emptyText] on any failure.
Future<void> _loadBookingServices(HTMLElement container,
    HTMLElement list, Map<String, dynamic> content) async {
  final meta =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (meta == null) return;
  final client = ApiClient(baseUrl: meta.content);
  client.initializeFromStorage();
  try {
    final providers = await client.getJsonList('/booking/providers');
    if (providers.isEmpty) return;
    final pid = (providers.first as Map)['id'];
    final services =
        await client.getJsonList('/booking/services?provider_id=$pid');
    list.textContent = '';
    if (services.isEmpty) {
      final emptyText = content['emptyText'] as String? ?? '';
      if (emptyText.isNotEmpty) {
        final p = document.createElement('p');
        p.className = 'service-menu-empty';
        p.textContent = emptyText;
        list.appendChild(p);
      }
      return;
    }
    for (final raw in services) {
      if (raw is! Map) continue;
      final s = raw.cast<String, dynamic>();
      final dur = (s['duration_min'] as num?)?.toInt();
      final price = s['price_cents'] as num?;
      list.appendChild(_treatmentEl({
        'name': s['name'],
        'duration': dur != null ? '$dur min' : null,
        'pricing': price != null
            ? '\$${(price / 100).toStringAsFixed(price % 100 == 0 ? 0 : 2)}'
            : null,
        'description': s['description'],
      }));
    }
  } catch (_) {
    // Leave the emptyText placeholder in place.
  }
}

HTMLElement _treatmentEl(Map<String, dynamic> data) {
  final name = data['name'] as String? ?? '';
  final duration = data['duration'] as String? ?? '';
  final pricing = data['pricing'] as String? ?? '';
  final description = data['description'] as String? ?? '';

  final treatmentEl = document.createElement('div') as HTMLElement;
  treatmentEl.className = 'treatment-item';

  if (name.isNotEmpty) {
    final nameEl = document.createElement('h3');
    nameEl.className = 'treatment-name';
    nameEl.textContent = name;
    treatmentEl.appendChild(nameEl);
  }

  final header = document.createElement('div');
  header.className = 'treatment-header';

  if (duration.isNotEmpty) {
    final durationEl = document.createElement('span');
    durationEl.className = 'treatment-duration';
    durationEl.textContent = duration;
    header.appendChild(durationEl);
  }

  if (pricing.isNotEmpty) {
    final pricingEl = document.createElement('span');
    pricingEl.className = 'treatment-pricing';
    pricingEl.textContent = pricing;
    header.appendChild(pricingEl);
  }

  treatmentEl.appendChild(header);

  if (description.isNotEmpty) {
    final descEl = document.createElement('p');
    descEl.className = 'treatment-description';
    descEl.textContent = description;
    treatmentEl.appendChild(descEl);
  }

  return treatmentEl;
}

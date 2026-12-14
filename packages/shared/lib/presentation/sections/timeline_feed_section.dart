library tendrilmesh_shared.presentation.sections.timeline_feed;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

/// Timeline feed — port of PerilRavine's TimelineSection.vue +
/// TimelineFilterBar.vue. Fetches `/api/timeline`, groups entries by
/// year (descending), and renders filter chips for era and tech stack.
///
/// Content options:
///   title       — heading (default 'Timeline')
///   showFilters — set false to hide the filter bar (default true)
Element renderTimelineFeedSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'timeline-feed';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final title = (content['title'] ?? 'Timeline').toString();
  final showFilters = content['showFilters'] != false;
  final anchorId = (content['anchorId'] ?? '').toString();
  if (anchorId.isNotEmpty) container.id = anchorId;

  final heading = document.createElement('h2') as HTMLElement
    ..className = 'timeline-title'
    ..textContent = title;
  container.appendChild(heading);

  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (apiUrl == null) return container;
  final client = ApiClient(baseUrl: apiUrl.content);

  final filterBar = document.createElement('div') as HTMLElement
    ..className = 'timeline-filters';
  final listEl = document.createElement('div') as HTMLElement
    ..className = 'timeline-list';
  container.appendChild(filterBar);
  container.appendChild(listEl);

  String selectedEra = '';
  String selectedTech = '';
  List<Map<String, dynamic>> allEntries = [];

  void render() {
    final filtered = allEntries.where((e) {
      final era = (e['era'] ?? '').toString();
      final tech = e['tech_stack'] is List
          ? (e['tech_stack'] as List).map((t) => '$t').toList()
          : <String>[];
      final matchesEra = selectedEra.isEmpty || era == selectedEra;
      final matchesTech =
          selectedTech.isEmpty || tech.contains(selectedTech);
      return matchesEra && matchesTech;
    }).toList();

    // Group by year descending.
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final e in filtered) {
      final year = (e['start_date'] ?? '').toString().length >= 4
          ? (e['start_date'] as String).substring(0, 4)
          : 'Unknown';
      groups.putIfAbsent(year, () => []).add(e);
    }
    final years = groups.keys.toList()
      ..sort((a, b) => b == 'Unknown' ? -1 : (a == 'Unknown' ? 1 : b.compareTo(a)));

    listEl.textContent = '';
    if (years.isEmpty) {
      final empty = document.createElement('p') as HTMLElement
        ..className = 'timeline-empty'
        ..textContent = 'No timeline entries yet.';
      listEl.appendChild(empty);
      return;
    }

    for (final year in years) {
      final yearEl = document.createElement('h3') as HTMLElement
        ..className = 'timeline-year'
        ..textContent = year;
      listEl.appendChild(yearEl);

      for (final entry in groups[year]!) {
        listEl.appendChild(_entryCard(entry));
      }
    }
  }

  void renderFilters() {
    if (!showFilters) {
      filterBar.style.display = 'none';
      return;
    }
    filterBar.textContent = '';

    final eras = allEntries
        .map((e) => (e['era'] ?? '').toString())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
    final techs = <String>{};
    for (final e in allEntries) {
      if (e['tech_stack'] is List) {
        techs.addAll((e['tech_stack'] as List).map((t) => '$t'));
      }
    }

    void chip(String label, bool active, void Function() onTap) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'timeline-chip${active ? ' active' : ''}'
        ..textContent = label;
      btn.addEventListener('click', ((Event e) => onTap()).toJS);
      filterBar.appendChild(btn);
    }

    if (eras.isNotEmpty) {
      chip('All eras', selectedEra.isEmpty, () {
        selectedEra = '';
        renderFilters();
        render();
      });
      for (final era in eras) {
        chip(era, selectedEra == era, () {
          selectedEra = selectedEra == era ? '' : era;
          renderFilters();
          render();
        });
      }
    }
    if (techs.isNotEmpty) {
      final sep = document.createElement('span') as HTMLElement
        ..className = 'timeline-chip-sep'
        ..textContent = '·';
      filterBar.appendChild(sep);
      for (final tech in techs) {
        chip(tech, selectedTech == tech, () {
          selectedTech = selectedTech == tech ? '' : tech;
          renderFilters();
          render();
        });
      }
    }
  }

  client.getJson('/timeline').then((data) {
    if (container.parentNode == null) return;
    final raw = data['data'] is List ? data['data'] as List : const [];
    allEntries = raw
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    renderFilters();
    render();
  }).catchError((Object e) {
    TendrilMeshLogger.error('timelineFeed fetch failed', e);
    final err = document.createElement('p') as HTMLElement
      ..className = 'timeline-empty'
      ..textContent = 'Could not load timeline.';
    listEl.appendChild(err);
  });

  return container;
}

Element _entryCard(Map<String, dynamic> entry) {
  final card = document.createElement('article') as HTMLElement
    ..className = 'timeline-entry';

  if (entry['featured'] == true) {
    card.classList.add('featured');
  }

  final image = (entry['featured_image'] ??
          (entry['metadata'] is Map ? entry['metadata']['image'] : null) ??
          '')
      .toString();
  if (image.isNotEmpty) {
    final img = document.createElement('img') as HTMLImageElement
      ..className = 'timeline-entry-image'
      ..src = image
      ..alt = ''
      ..loading = 'lazy';
    card.appendChild(img);
  }

  final body = document.createElement('div') as HTMLElement
    ..className = 'timeline-entry-body';

  final company = (entry['company_or_project'] ??
          entry['client_or_company'] ??
          '')
      .toString();
  final role = (entry['role'] ?? '').toString();
  final dates = [
    (entry['start_date'] ?? '').toString(),
    (entry['end_date'] ?? '').toString(),
  ].where((d) => d.isNotEmpty).join(' — ');

  final meta = document.createElement('div') as HTMLElement
    ..className = 'timeline-entry-meta';
  meta.textContent = [company, role, dates]
      .where((s) => s.isNotEmpty)
      .join(' · ');
  body.appendChild(meta);

  final title = document.createElement('h4') as HTMLElement
    ..className = 'timeline-entry-title'
    ..textContent = (entry['title'] ?? '').toString();
  body.appendChild(title);

  final tagline = (entry['tagline'] ?? '').toString();
  if (tagline.isNotEmpty) {
    final tag = document.createElement('p') as HTMLElement
      ..className = 'timeline-entry-tagline'
      ..textContent = tagline;
    body.appendChild(tag);
  }

  final description = (entry['description'] ?? '').toString();
  if (description.isNotEmpty) {
    final desc = document.createElement('p') as HTMLElement
      ..className = 'timeline-entry-desc'
      ..textContent = description;
    body.appendChild(desc);
  }

  if (entry['tech_stack'] is List &&
      (entry['tech_stack'] as List).isNotEmpty) {
    final chips = document.createElement('div') as HTMLElement
      ..className = 'timeline-tech';
    for (final tech in entry['tech_stack'] as List) {
      final chip = document.createElement('span') as HTMLElement
        ..className = 'timeline-tech-chip'
        ..textContent = '$tech';
      chips.appendChild(chip);
    }
    body.appendChild(chips);
  }

  card.appendChild(body);
  return card;
}

library tendrilmesh_shared.presentation.sections.event_timeline;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderEventTimelineSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'event-timeline';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final events = content['events'] as List<dynamic>? ?? [];

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'timeline-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final timeline = document.createElement('div');
  timeline.className = 'timeline';

  for (var event in events) {
    final eventData = event as Map<String, dynamic>?;
    if (eventData == null) continue;

    final name = eventData['name'] as String? ??
        eventData['title'] as String? ??
        '';
    final date = eventData['date'] as String? ?? '';
    final venue = eventData['venue'] as String? ?? '';
    final ticketUrl = eventData['ticketUrl'] as String? ?? '';

    final eventEl = document.createElement('div');
    eventEl.className = 'timeline-event';

    if (name.isNotEmpty) {
      final nameEl = document.createElement('div');
      nameEl.className = 'event-name';
      nameEl.textContent = name;
      eventEl.appendChild(nameEl);
    }

    final dateEl = document.createElement('div');
    dateEl.className = 'event-date';
    dateEl.textContent = date;
    eventEl.appendChild(dateEl);

    final venueEl = document.createElement('div');
    venueEl.className = 'event-venue';
    venueEl.textContent = venue;
    eventEl.appendChild(venueEl);

    if (ticketUrl.isNotEmpty) {
      final ticketLink = document.createElement('a') as HTMLAnchorElement;
      ticketLink.href = ticketUrl;
      ticketLink.textContent = 'Get Tickets';
      ticketLink.className = 'event-ticket-link';
      ticketLink.target = '_blank';
      eventEl.appendChild(ticketLink);
    }

    timeline.appendChild(eventEl);
  }

  container.appendChild(timeline);

  return container;
}

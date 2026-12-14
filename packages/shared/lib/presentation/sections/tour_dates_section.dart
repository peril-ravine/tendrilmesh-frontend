library tendrilmesh_shared.presentation.sections.tour_dates;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderTourDatesSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'tour-dates';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final dates = content['dates'] as List<dynamic>? ?? [];

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'tour-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final datesList = document.createElement('div');
  datesList.className = 'tour-list';

  for (var date in dates) {
    final dateData = date as Map<String, dynamic>?;
    if (dateData == null) continue;

    final venue = dateData['venue'] as String? ?? '';
    final city = dateData['city'] as String? ?? '';
    final ticketUrl = dateData['ticketUrl'] as String? ?? '';

    final dateEl = document.createElement('div');
    dateEl.className = 'tour-date';

    final venueEl = document.createElement('div');
    venueEl.className = 'tour-venue';
    venueEl.textContent = venue;
    dateEl.appendChild(venueEl);

    final cityEl = document.createElement('div');
    cityEl.className = 'tour-city';
    cityEl.textContent = city;
    dateEl.appendChild(cityEl);

    if (ticketUrl.isNotEmpty) {
      final ticketLink = document.createElement('a') as HTMLAnchorElement;
      ticketLink.href = ticketUrl;
      ticketLink.textContent = 'Tickets';
      ticketLink.className = 'tour-ticket-link';
      ticketLink.target = '_blank';
      dateEl.appendChild(ticketLink);
    }

    datesList.appendChild(dateEl);
  }

  container.appendChild(datesList);

  return container;
}

library tendrilmesh_shared.presentation.sections.member_cards;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderMemberCardsSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'member-cards';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final members = content['members'] as List<dynamic>? ?? [];

  // Logo-cloud variant — a wrapping row of linked partner/client logos.
  // members[] items use {name, logo|image, url}; no bio/card chrome.
  if ((section.config['variant'] ?? content['variant']) == 'logos') {
    if (title.isNotEmpty) {
      final heading = document.createElement('h2');
      heading.className = 'members-title';
      heading.textContent = title;
      container.appendChild(heading);
    }
    final cloud = document.createElement('div');
    cloud.className = 'logo-cloud';
    for (var member in members) {
      final m = member as Map<String, dynamic>?;
      if (m == null) continue;
      final src = (m['logo'] ?? m['image'] ?? '') as String;
      if (src.isEmpty) continue;
      final item = document.createElement('a') as HTMLAnchorElement;
      item.className = 'logo-cloud-item';
      item.href = m['url'] as String? ?? '#';
      if (m['name'] != null) item.title = m['name'] as String;
      final img = document.createElement('img') as HTMLImageElement;
      img.src = src;
      img.alt = m['name'] as String? ?? '';
      img.loading = 'lazy';
      item.appendChild(img);
      cloud.appendChild(item);
    }
    container.appendChild(cloud);
    return container;
  }

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'members-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final grid = document.createElement('div');
  grid.className = 'members-grid';

  for (var member in members) {
    final memberData = member as Map<String, dynamic>?;
    if (memberData == null) continue;

    final avatar = memberData['avatar'] as String? ?? '';
    final bio = memberData['bio'] as String? ?? '';
    final links = memberData['links'] as Map<String, dynamic>? ?? {};

    final card = document.createElement('div');
    card.className = 'member-card';

    if (avatar.isNotEmpty) {
      final img = document.createElement('img') as HTMLImageElement;
      img.src = avatar;
      img.alt = 'Member avatar';
      img.className = 'member-avatar';
      img.loading = 'lazy';
      card.appendChild(img);
    }

    if (bio.isNotEmpty) {
      final bioEl = document.createElement('p');
      bioEl.className = 'member-bio';
      bioEl.textContent = bio;
      card.appendChild(bioEl);
    }

    if (links.isNotEmpty) {
      final linksEl = document.createElement('div');
      linksEl.className = 'member-links';
      links.forEach((key, value) {
        final link = document.createElement('a') as HTMLAnchorElement;
        link.href = value.toString();
        link.textContent = key.toString();
        link.target = '_blank';
        linksEl.appendChild(link);
      });
      card.appendChild(linksEl);
    }

    grid.appendChild(card);
  }

  container.appendChild(grid);

  return container;
}

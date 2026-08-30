library trellis_shared.presentation.sections.member_cards;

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

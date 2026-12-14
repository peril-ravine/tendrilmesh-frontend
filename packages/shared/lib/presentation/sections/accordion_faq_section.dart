library tendrilmesh_shared.presentation.sections.accordion_faq;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderAccordionFAQSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'accordion-faq';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final faqs = content['faqs'] as List<dynamic>? ?? [];

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'faq-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final accordion = document.createElement('div');
  accordion.className = 'accordion';

  for (var i = 0; i < faqs.length; i++) {
    final faqData = faqs[i] as Map<String, dynamic>?;
    if (faqData == null) continue;

    final question = faqData['question'] as String? ?? '';
    final answer = faqData['answer'] as String? ?? '';

    final item = document.createElement('div');
    item.className = 'accordion-item';

    final header = document.createElement('button') as HTMLButtonElement;
    header.className = 'accordion-header';
    header.textContent = question;
    header.setAttribute('data-accordion-index', i.toString());

    final contentEl = document.createElement('div') as HTMLElement;
    contentEl.className = 'accordion-content';
    contentEl.textContent = answer;
    contentEl.setAttribute('data-accordion-index', i.toString());

    item.appendChild(header);
    item.appendChild(contentEl);
    accordion.appendChild(item);
  }

  container.appendChild(accordion);

  return container;
}

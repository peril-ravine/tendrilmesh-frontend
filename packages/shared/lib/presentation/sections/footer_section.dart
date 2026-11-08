library trellis_shared.presentation.sections.footer;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

/// Footer section renderer
Element renderFooterSection(Section section, DesignTokens? designTokens) {
  // Noir variant — the 3-column brand/newsletter/bottom-bar footer from
  // perilravine.com's public.blade.php.
  final sectionContent = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : const <String, dynamic>{};
  final footerOpts = <String, dynamic>{...sectionContent, ...section.config};
  if (footerOpts['variant'] == 'noir') {
    return _renderNoirFooter(section);
  }

  final footer = document.createElement('footer');
  footer.className = 'footer-section';

  final config = section.config;
  final content = section.content as Map<String, dynamic>?;
  final styles = section.styles;

  // Apply styles from section configuration
  if (styles != null) {
    final footerElement = footer as HTMLElement;
    if (styles['backgroundColor'] != null) {
      footerElement.style.backgroundColor = styles['backgroundColor'] as String;
    }
    if (styles['textColor'] != null) {
      footerElement.style.color = styles['textColor'] as String;
    }
    if (styles['paddingY'] != null) {
      final paddingY = styles['paddingY'] as String;
      footerElement.style.paddingTop = paddingY;
      footerElement.style.paddingBottom = paddingY;
    }
  }

  // Create container
  final container = document.createElement('div');
  container.className = 'footer-container';

  // Add columns if specified
  final columns = config['columns'] as int? ?? 1;
  (container as HTMLElement).style.display = 'grid';
  (container).style.gridTemplateColumns =
      'repeat($columns, 1fr)';
  (container).style.gap = '20px';

  // Add content
  if (content != null) {
    if (content['text'] != null) {
      final text = document.createElement('p');
      text.innerHTML = (content['text'] as String).toJS;
      container.append(text);
    }

    // Add links if present
    if (content['links'] != null) {
      final linksList = document.createElement('ul');
      final links = content['links'] as List<dynamic>;
      for (final link in links) {
        final linkItem = document.createElement('li');
        final anchor = document.createElement('a') as HTMLAnchorElement;
        anchor.href = link['url'] as String? ?? '#';
        anchor.textContent = link['text'] as String? ?? 'Link';
        linkItem.append(anchor);
        linksList.append(linkItem);
      }
      container.append(linksList);
    }
  }

  footer.append(container);
  return footer;
}

/// Noir footer — port of public.blade.php's footer: brand column with
/// tagline, newsletter opt-in posting to /api/newsletter/subscribe, and a
/// bottom bar with copyright + links.
Element _renderNoirFooter(Section section) {
  final footer = document.createElement('footer') as HTMLElement
    ..className = 'footer-noir';
  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final grid = document.createElement('div') as HTMLElement
    ..className = 'footer-noir-grid';

  // Brand column
  final brand = content['brand'] is Map
      ? (content['brand'] as Map).cast<String, dynamic>()
      : <String, dynamic>{};
  final brandCol = document.createElement('div');
  final brandName = (brand['name'] ?? 'PERIL RAVINE').toString();
  final brandLogo = brand['logo']?.toString() ?? '';
  final brandLink = document.createElement('a') as HTMLAnchorElement
    ..className = 'footer-brand'
    ..href = '/';
  if (brandLogo.isNotEmpty) {
    brandLink.appendChild(document.createElement('img') as HTMLImageElement
      ..src = brandLogo
      ..alt = '');
  }
  brandLink.appendChild(document.createElement('span')
    ..textContent = brandName);
  brandCol.appendChild(brandLink);
  final tagline = (brand['tagline'] ?? '').toString();
  if (tagline.isNotEmpty) {
    brandCol.appendChild(document.createElement('p') as HTMLElement
      ..className = 'footer-brand-tagline'
      ..textContent = tagline);
  }
  grid.appendChild(brandCol);

  // Spacer column (matches the original's empty middle column)
  grid.appendChild(document.createElement('div'));

  // Newsletter column
  final newsletter = content['newsletter'] is Map
      ? (content['newsletter'] as Map).cast<String, dynamic>()
      : <String, dynamic>{};
  if (newsletter.isNotEmpty) {
    final col = document.createElement('div');
    col.appendChild(document.createElement('h4') as HTMLElement
      ..className = 'footer-newsletter-title'
      ..textContent =
          (newsletter['title'] ?? 'Stay Connected').toString());
    final nlText = (newsletter['text'] ?? '').toString();
    if (nlText.isNotEmpty) {
      col.appendChild(document.createElement('p') as HTMLElement
        ..className = 'footer-newsletter-text'
        ..textContent = nlText);
    }

    final form = document.createElement('form') as HTMLFormElement
      ..className = 'footer-newsletter-form';
    final email = document.createElement('input') as HTMLInputElement
      ..type = 'email'
      ..name = 'email'
      ..required = true
      ..placeholder =
          (newsletter['placeholder'] ?? 'you@example.com').toString()
      ..className = 'footer-newsletter-input';
    final button = document.createElement('button') as HTMLButtonElement
      ..type = 'submit'
      ..className = 'footer-newsletter-button'
      ..textContent = (newsletter['button'] ?? 'Subscribe').toString();
    final status = document.createElement('p') as HTMLElement
      ..className = 'footer-newsletter-status';
    form.appendChild(email);
    form.appendChild(button);
    form.appendChild(status);
    col.appendChild(form);

    form.onSubmit.listen((event) async {
      event.preventDefault();
      final apiUrl = document
          .querySelector('meta[name="api-url"]') as HTMLMetaElement?;
      if (apiUrl == null) return;
      status.textContent = 'Subscribing…';
      try {
        await ApiClient(baseUrl: apiUrl.content).postJson(
          '/newsletter/subscribe',
          body: {'email': email.value, 'source': 'footer'},
        );
        status.textContent = 'Subscribed!';
        status.style.color = 'var(--color-terminal-green, #39ff14)';
        form.reset();
      } catch (e) {
        TrellisLogger.error('newsletter subscribe failed', e);
        status.textContent = 'Could not subscribe.';
        status.style.color = '#f87171';
      }
    });

    grid.appendChild(col);
  }

  footer.appendChild(grid);

  // Bottom bar
  final bottom = document.createElement('div') as HTMLElement
    ..className = 'footer-bottom';
  final bottomConf = content['bottom'] is Map
      ? (content['bottom'] as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final copyright = document.createElement('p') as HTMLElement
    ..className = 'footer-copyright';
  final copyLogo = bottomConf['logo']?.toString() ?? brandLogo;
  if (copyLogo.isNotEmpty) {
    copyright.appendChild(document.createElement('img') as HTMLImageElement
      ..src = copyLogo
      ..alt = '');
  }
  copyright.appendChild(document.createTextNode(
      (bottomConf['copyright'] ?? '© Peril Ravine. All rights reserved.')
          .toString()));
  bottom.appendChild(copyright);

  final links = bottomConf['links'];
  if (links is List && links.isNotEmpty) {
    final linksDiv = document.createElement('div') as HTMLElement
      ..className = 'footer-bottom-links';
    for (final l in links) {
      if (l is! Map) continue;
      final a = document.createElement('a') as HTMLAnchorElement
        ..href = '${l['link'] ?? '#'}'
        ..textContent = '${l['text'] ?? 'Link'}';
      linksDiv.appendChild(a);
    }
    bottom.appendChild(linksDiv);
  }

  footer.appendChild(bottom);
  return footer;
}

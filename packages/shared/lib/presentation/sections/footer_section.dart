library tendrilmesh_shared.presentation.sections.footer;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import '../site_brand.dart';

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

    // Social presence + booking CTA — centralized in Site → Brand.
    final social = siteSocialLinks();
    if (social.isNotEmpty) {
      final socialList = document.createElement('ul')
        ..className = 'footer-social-links';
      for (final e in social) {
        final label = socialLabel(e);
        if (label.isEmpty) continue;
        final item = document.createElement('li');
        final a = document.createElement('a') as HTMLAnchorElement
          ..href = e['url']!.toString()
          ..textContent = label
          ..rel = 'noopener';
        if (e['url']!.toString().startsWith('http')) {
          a.target = '_blank';
        }
        item.append(a);
        socialList.append(item);
      }
      if (socialList.hasChildNodes()) container.append(socialList);
    }
    final cta = siteBookingCta();
    if (cta != null) {
      final a = document.createElement('a') as HTMLAnchorElement
        ..className = 'cta-button footer-cta'
        ..href = cta['url']!
        ..textContent = cta['label']!;
      container.append(a);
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

  // Brand column — section content wins, site.brand fills the gaps so
  // OPA → Site → Brand controls identity in one place.
  final brand = content['brand'] is Map
      ? (content['brand'] as Map).cast<String, dynamic>()
      : <String, dynamic>{};
  final siteB = siteBrand();
  String brandField(String key) {
    final v = brand[key]?.toString() ?? '';
    if (v.isNotEmpty) return v;
    return siteB[key]?.toString() ?? '';
  }

  final brandCol = document.createElement('div');
  final brandName = brandField('name').isNotEmpty
      ? brandField('name')
      : 'PERIL RAVINE';
  final brandLogo = brandField('logo');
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
  final tagline = brandField('tagline');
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
      status.classList.remove('is-ok');
      status.classList.remove('is-error');
      try {
        await ApiClient(baseUrl: apiUrl.content).postJson(
          '/newsletter/subscribe',
          body: {'email': email.value, 'source': 'footer'},
        );
        status.textContent = 'Subscribed!';
        status.classList.add('is-ok');
        form.reset();
      } catch (e) {
        TendrilMeshLogger.error('newsletter subscribe failed', e);
        status.textContent = 'Could not subscribe.';
        status.classList.add('is-error');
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

  // Social presence + booking CTA — centralized in OPA → Site → Brand.
  final social = siteSocialLinks();
  if (social.isNotEmpty) {
    final socialDiv = document.createElement('div') as HTMLElement
      ..className = 'footer-social-links';
    for (final e in social) {
      final label = socialLabel(e);
      if (label.isEmpty) continue;
      final a = document.createElement('a') as HTMLAnchorElement
        ..href = e['url']!.toString()
        ..textContent = label
        ..rel = 'noopener';
      if (e['url']!.toString().startsWith('http')) {
        a.target = '_blank';
      }
      socialDiv.appendChild(a);
    }
    if (socialDiv.hasChildNodes()) bottom.appendChild(socialDiv);
  }
  final cta = siteBookingCta();
  if (cta != null) {
    final a = document.createElement('a') as HTMLAnchorElement
      ..className = 'cta-button footer-cta'
      ..href = cta['url']!
      ..textContent = cta['label']!;
    bottom.appendChild(a);
  }

  footer.appendChild(bottom);
  return footer;
}

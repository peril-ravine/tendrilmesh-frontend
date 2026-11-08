import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// A single editable field in a section-content form.
class _Field {
  final String key;
  final String label;
  final _FieldKind kind;
  const _Field(this.key, this.label, [this.kind = _FieldKind.text]);
}

enum _FieldKind { text, multiline, url, number, boolean }

/// Per-type content field maps, mirroring the backend `ModuleContentParser`
/// shapes. Types not listed here (or `hero`/`header`, which are freeform on the
/// backend) fall back to a generic key/value editor seeded from existing data.
///
/// Only scalar/top-level fields are edited here; list-of-object types
/// (galleries, grids, FAQs) expose their `title` plus a raw-JSON escape hatch
/// via the generic editor so nothing is un-editable.
const Map<String, List<_Field>> _typeFields = {
  'hero': [
    _Field('variant', 'Variant (banner for the noir title block)'),
    _Field('eyebrow', 'Eyebrow (banner variant)'),
    _Field('heading', 'Heading'),
    _Field('subheading', 'Subheading'),
    _Field('backgroundImage', 'Background image URL', _FieldKind.url),
    _Field('buttonText', 'Button text'),
    _Field('buttonLink', 'Button link', _FieldKind.url),
    _Field('cta', 'CTA (JSON object {text,link})'),
  ],
  'header': [
    _Field('title', 'Title'),
    _Field('logoText', 'Brand text'),
    _Field('logo', 'Logo URL', _FieldKind.url),
    _Field('tagline', 'Tagline'),
    _Field('showLogin', 'Show login/dashboard button', _FieldKind.boolean),
    _Field('sticky', 'Sticky header', _FieldKind.boolean),
  ],
  'ctaBlock': [
    _Field('title', 'Title'),
    _Field('description', 'Description', _FieldKind.multiline),
    _Field('buttonText', 'Button text'),
    _Field('buttonLink', 'Button link', _FieldKind.url),
  ],
  'alertBanner': [
    _Field('message', 'Message', _FieldKind.multiline),
    _Field('type', 'Type (info/warning/error/success)'),
    _Field('dismissible', 'Dismissible', _FieldKind.boolean),
  ],
  'newsletterForm': [
    _Field('title', 'Title'),
    _Field('description', 'Description', _FieldKind.multiline),
    _Field('submitText', 'Submit button text'),
  ],
  'businessInfo': [
    _Field('name', 'Business name'),
    _Field('address', 'Address', _FieldKind.multiline),
    _Field('phone', 'Phone'),
    _Field('email', 'Email'),
    _Field('hours', 'Hours'),
  ],
  'mediaModal': [
    _Field('title', 'Title'),
    _Field('mediaUrl', 'Media URL', _FieldKind.url),
    _Field('mediaType', 'Media type (image/video)'),
    _Field('description', 'Description', _FieldKind.multiline),
  ],
  'videoEmbed': [
    _Field('title', 'Title'),
    _Field('videoUrl', 'Video URL', _FieldKind.url),
    _Field('autoplay', 'Autoplay', _FieldKind.boolean),
  ],
  'searchBar': [
    _Field('placeholder', 'Placeholder'),
  ],
  // PerilRavine-parity sections. Variant/options are read from content with
  // config override, so they are editable here.
  'footer': [
    _Field('variant', 'Variant (noir for the 3-column footer)'),
    _Field('brand', 'Brand (JSON {name,tagline,logo})'),
    _Field('newsletter', 'Newsletter (JSON {title,text,button})'),
    _Field('bottom', 'Bottom bar (JSON {copyright,links})'),
  ],
  'postDetail': [
    _Field('variant', 'Variant (noir for PerilRavine detail chrome)'),
    _Field('backPath', 'Back link path'),
    _Field('backLabel', 'Back link label'),
    _Field('enrichPath', 'Enrich API path (e.g. /songs)'),
    _Field('emptyText', 'Empty text'),
  ],
  'feedList': [
    _Field('title', 'Heading (optional)'),
    _Field('collections', 'Collections override (JSON map)'),
  ],
  'seriesList': [
    _Field('title', 'Heading (optional)'),
  ],
  'seriesDetail': [
    _Field('backPath', 'Back link path'),
    _Field('backLabel', 'Back link label'),
  ],
  'trackList': [
    _Field('title', 'Heading'),
  ],
  'timelineFeed': [
    _Field('title', 'Heading'),
  ],
  'cartPanel': [
    _Field('title', 'Heading'),
  ],
  'commercePanel': [
    _Field('title', 'Heading'),
  ],
  'donationForm': [
    _Field('title', 'Heading'),
  ],
  'comments': [
    _Field('title', 'Heading'),
  ],
  'fanJoin': [
    _Field('title', 'Heading'),
  ],
  'bioPage': [
    _Field('title', 'Title'),
    _Field('intro', 'Intro paragraph'),
    _Field('blocks', 'Content blocks (JSON list of {heading, html})'),
    _Field('hireLabel', 'Hire button label'),
    _Field('hireUrl', 'Hire button URL'),
    _Field('timelineLabel', 'Timeline link label'),
    _Field('timelineHref', 'Timeline link target'),
    _Field('showHire', 'Show hire button (true/false)'),
    _Field('showTimeline', 'Show timeline link (true/false)'),
  ],
};

/// Opens a modal to edit the content of a single section. Prefills from the
/// existing content row (if one exists for this section_id) and saves via the
/// service (POST for new, PUT for existing). Calls [onSaved] on success.
void openSectionContentEditor({
  required String pageSlug,
  required Map<String, dynamic> section,
  required SiteConfiguratorService service,
  required void Function() onSaved,
}) {
  final notify = locator.get<NotificationService>();
  final sectionId = section['id']?.toString() ?? '';
  final type = section['type']?.toString() ?? 'unknown';

  // Overlay + modal shell.
  final overlay = document.createElement('div') as HTMLDivElement;
  overlay.style.position = 'fixed';
  overlay.style.inset = '0';
  overlay.style.background = 'rgba(0,0,0,0.5)';
  overlay.style.zIndex = '9999';
  overlay.style.display = 'flex';
  overlay.style.alignItems = 'center';
  overlay.style.justifyContent = 'center';

  final modal = document.createElement('div') as HTMLDivElement;
  modal.className = 'trellis-widget-card';
  modal.style.width = 'min(560px, 92vw)';
  modal.style.maxHeight = '85vh';
  modal.style.overflowY = 'auto';
  modal.style.padding = '20px';
  overlay.appendChild(modal);

  final heading = document.createElement('h3') as HTMLHeadingElement
    ..textContent = 'Edit content — $type'
    ..style.marginTop = '0';
  modal.appendChild(heading);

  final subtitle = document.createElement('div') as HTMLDivElement
    ..className = 'content-item-meta'
    ..textContent = 'Section: $sectionId'
    ..style.marginBottom = '12px';
  modal.appendChild(subtitle);

  void closeModal() => overlay.remove();

  // Close on backdrop click.
  overlay.addEventListener(
      'click',
      ((Event e) {
        if (e.target == overlay) closeModal();
      }).toJS);

  final formHost = document.createElement('div') as HTMLDivElement
    ..textContent = 'Loading…';
  modal.appendChild(formHost);

  document.body?.appendChild(overlay);

  // Inline content from the site-definition (used as a prefill fallback when
  // no database content row exists yet for this section).
  final inlineData = (section['content'] is Map)
      ? (section['content'] as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  service.getPageContent(pageSlug).then((bySection) {
    final existing = bySection[sectionId];
    // Prefer the DB content row's data; otherwise seed from the section's
    // inline definition content so the form reflects what's on the page.
    final existingData = (existing?['data'] is Map)
        ? (existing!['data'] as Map).cast<String, dynamic>()
        : Map<String, dynamic>.from(inlineData);
    final contentId = existing?['id'] is int
        ? existing!['id'] as int
        : int.tryParse('${existing?['id']}');

    formHost.textContent = '';

    final fields = _typeFields[type];
    final inputs = <String, HTMLElement>{};

    if (fields != null) {
      for (final f in fields) {
        formHost.appendChild(
            _buildField(f, existingData[f.key], inputs));
      }
    } else {
      // Generic editor: one row per existing key, plus a raw JSON note.
      final note = document.createElement('div') as HTMLDivElement
        ..className = 'content-item-meta'
        ..textContent =
            'No structured form for "$type" — editing raw fields.'
        ..style.marginBottom = '8px';
      formHost.appendChild(note);

      if (existingData.isEmpty) {
        final hint = document.createElement('div') as HTMLDivElement
          ..className = 'content-item-meta'
          ..textContent = 'No content yet. Add a field below.';
        formHost.appendChild(hint);
      }
      existingData.forEach((k, v) {
        formHost.appendChild(_buildField(
            _Field(k, k, _FieldKind.text), v, inputs));
      });
    }

    // Actions.
    final actions = document.createElement('div') as HTMLDivElement;
    actions.style.display = 'flex';
    actions.style.gap = '8px';
    actions.style.marginTop = '16px';

    final saveBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary'
      ..textContent = 'Save content';
    saveBtn.addEventListener(
        'click',
        ((Event e) {
          saveBtn.disabled = true;
          saveBtn.textContent = 'Saving…';

          // Collect values back into a data map. Start from existingData so
          // untouched keys (e.g. nested lists) are preserved on update.
          final data = <String, dynamic>{...existingData};
          inputs.forEach((key, el) {
            data[key] = _readValue(el);
          });

          service
              .saveSectionContent(
            pageSlug: pageSlug,
            sectionId: sectionId,
            type: type,
            data: data,
            contentId: contentId,
          )
              .then((_) {
            notify.announce('Content saved for "$sectionId".');
            closeModal();
            onSaved();
          }).catchError((err) {
            saveBtn.disabled = false;
            saveBtn.textContent = 'Save content';
            notify.announce('Failed to save content: $err');
          });
        }).toJS);

    final cancelBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-small'
      ..textContent = 'Cancel';
    cancelBtn.addEventListener('click', ((Event e) => closeModal()).toJS);

    actions.appendChild(saveBtn);
    actions.appendChild(cancelBtn);
    formHost.appendChild(actions);
  }).catchError((e) {
    formHost.textContent = 'Failed to load content: $e';
  });
}

HTMLDivElement _buildField(
    _Field f, dynamic value, Map<String, HTMLElement> inputs) {
  final group = document.createElement('div') as HTMLDivElement;
  group.style.display = 'flex';
  group.style.flexDirection = 'column';
  group.style.gap = '4px';
  group.style.marginBottom = '10px';

  final label = document.createElement('label') as HTMLLabelElement
    ..textContent = f.label
    ..style.fontSize = '0.82rem'
    ..style.fontWeight = 'bold';
  group.appendChild(label);

  HTMLElement control;
  switch (f.kind) {
    case _FieldKind.multiline:
      final ta = document.createElement('textarea') as HTMLTextAreaElement
        ..className = 'form-input'
        ..value = value?.toString() ?? '';
      ta.style.width = '100%';
      ta.rows = 3;
      control = ta;
      break;
    case _FieldKind.boolean:
      final cb = document.createElement('input') as HTMLInputElement
        ..type = 'checkbox';
      cb.checked = value == true || value?.toString() == 'true';
      control = cb;
      break;
    case _FieldKind.number:
      final inp = document.createElement('input') as HTMLInputElement
        ..className = 'form-input'
        ..type = 'number'
        ..value = value?.toString() ?? '';
      inp.style.width = '100%';
      control = inp;
      break;
    case _FieldKind.url:
    case _FieldKind.text:
      final inp = document.createElement('input') as HTMLInputElement
        ..className = 'form-input'
        ..type = 'text'
        ..value = value?.toString() ?? '';
      inp.style.width = '100%';
      control = inp;
      break;
  }

  inputs[f.key] = control;
  group.appendChild(control);
  return group;
}

dynamic _readValue(HTMLElement el) {
  if (el is HTMLInputElement) {
    if (el.type == 'checkbox') return el.checked;
    if (el.type == 'number') {
      final n = num.tryParse(el.value);
      return n ?? el.value;
    }
    return el.value;
  }
  if (el is HTMLTextAreaElement) return el.value;
  return null;
}

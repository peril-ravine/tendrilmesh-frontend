library tendrilmesh_shared.presentation.sections.ui_kit;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

/// Interactive micro-UI atoms — Linear.app style "live UI inside cards".
///
/// Renders a wrapping strip of small functional widgets driven entirely
/// by JSON. Atom types:
///   keycap    {keys:"⌘K"} or {keys:["⌘","K"]} — keyboard shortcut badge
///   dropdown  {label, options[], value} — styled select, live label
///   toggle    {label, on} — switch that flips state on click
///   progress  {label, value:0-100} — animated bar
///   status    {label, tone:neutral|success|warn|danger} — pill
///   tooltip   {label, tip} — hover hint
///
/// Content shape:
/// ```json
/// {"title":"Shortcuts","items":[
///   {"type":"keycap","keys":["⌘","K"]},
///   {"type":"dropdown","label":"Priority","options":["Low","High"],"value":"High"},
///   {"type":"toggle","label":"Notifications","on":true},
///   {"type":"progress","label":"Sprint","value":64},
///   {"type":"status","label":"In progress","tone":"warn"}
/// ]}
/// ```
Element renderUiKitSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'uikit';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) return container;

  final title = content['title'] as String? ?? '';
  final items = content['items'] as List<dynamic>? ?? [];

  if (title.isNotEmpty) {
    final h = document.createElement('h3');
    h.className = 'uikit-title';
    h.textContent = title;
    container.appendChild(h);
  }

  final strip = document.createElement('div') as HTMLElement;
  strip.className = 'uikit-strip';
  container.appendChild(strip);

  for (final raw in items) {
    final item = raw as Map<String, dynamic>?;
    if (item == null) continue;
    strip.appendChild(_atom(item));
  }

  return container;
}

HTMLElement _atom(Map<String, dynamic> item) {
  final type = item['type'] as String? ?? 'status';
  final wrap = document.createElement('span') as HTMLElement;
  wrap.className = 'uikit-atom uikit-atom--$type';

  switch (type) {
    case 'keycap':
      final keys = item['keys'];
      final list = keys is List
          ? keys.map((e) => '$e').toList()
          : '${item['keys'] ?? item['label'] ?? ''}'
              .split('+')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();
      for (final k in list) {
        final cap = document.createElement('kbd') as HTMLElement;
        cap.className = 'uikit-key';
        cap.textContent = k;
        wrap.appendChild(cap);
      }
    case 'dropdown':
      final label = item['label'] as String? ?? '';
      final select = document.createElement('select') as HTMLSelectElement;
      select.className = 'uikit-select';
      final options =
          (item['options'] as List<dynamic>? ?? []).map((e) => '$e').toList();
      final current = item['value'] as String? ?? '';
      for (final o in options) {
        final opt = document.createElement('option') as HTMLOptionElement;
        opt.value = o;
        opt.textContent = o;
        if (o == current) opt.selected = true;
        select.appendChild(opt);
      }
      if (label.isNotEmpty) {
        final l = document.createElement('span') as HTMLElement;
        l.className = 'uikit-label';
        l.textContent = label;
        wrap.appendChild(l);
      }
      wrap.appendChild(select);
    case 'toggle':
      final on = item['on'] == true;
      final btn = document.createElement('button') as HTMLButtonElement;
      btn.type = 'button';
      btn.className = 'uikit-toggle ${on ? 'uikit-toggle--on' : ''}';
      btn.setAttribute('role', 'switch');
      btn.setAttribute('aria-checked', '$on');
      btn.addEventListener('click', ((Event _) {
        final nowOn = btn.classList.toggle('uikit-toggle--on');
        btn.setAttribute('aria-checked', '$nowOn');
      }).toJS);
      final knob = document.createElement('span') as HTMLElement;
      knob.className = 'uikit-toggle-knob';
      btn.appendChild(knob);
      wrap.appendChild(btn);
      final label = item['label'] as String?;
      if (label != null && label.isNotEmpty) {
        final l = document.createElement('span') as HTMLElement;
        l.className = 'uikit-label';
        l.textContent = label;
        wrap.appendChild(l);
      }
    case 'progress':
      final label = item['label'] as String? ?? '';
      final value = ((item['value'] as num?) ?? 0).clamp(0, 100).toDouble();
      if (label.isNotEmpty) {
        final l = document.createElement('span') as HTMLElement;
        l.className = 'uikit-label';
        l.textContent = label;
        wrap.appendChild(l);
      }
      final bar = document.createElement('span') as HTMLElement;
      bar.className = 'uikit-progress';
      final fill = document.createElement('span') as HTMLElement;
      fill.className = 'uikit-progress-fill';
      fill.style.width = '${value}%';
      bar.appendChild(fill);
      wrap.appendChild(bar);
    case 'tooltip':
      final label = item['label'] as String? ?? '';
      final tip = item['tip'] as String? ?? '';
      final trigger = document.createElement('span') as HTMLElement;
      trigger.className = 'uikit-tooltip-trigger';
      trigger.textContent = label.isNotEmpty ? label : '?';
      final tipEl = document.createElement('span') as HTMLElement;
      tipEl.className = 'uikit-tooltip';
      tipEl.textContent = tip;
      trigger.appendChild(tipEl);
      wrap.appendChild(trigger);
    default: // status pill
      final tone = item['tone'] as String? ?? 'neutral';
      final pill = document.createElement('span') as HTMLElement;
      pill.className = 'uikit-pill uikit-pill--$tone';
      pill.textContent = item['label'] as String? ?? '';
      wrap.appendChild(pill);
  }

  return wrap;
}

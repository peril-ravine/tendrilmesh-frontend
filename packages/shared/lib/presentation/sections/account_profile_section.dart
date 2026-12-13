library trellis_shared.presentation.sections.account_profile;

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import 'member_section_common.dart';

/// Account + profile editor. Initial values arrive through the
/// `profile` bind key (map handler, focus-guarded input writes);
/// saving goes directly through the auth API and then busts the
/// bind cache so the rest of the member space re-reads the member.
Element renderAccountProfileSection(
    Section section, DesignTokens? designTokens) {
  final card = memberCard('Account', id: 'member-account');
  final body = card.querySelector('.trellis-member-card-body') as HTMLElement;

  HTMLInputElement field(String label, String key,
      {String type = 'text', String hint = ''}) {
    final wrap = document.createElement('label') as HTMLElement;
    wrap.className = 'trellis-member-field';
    final l = document.createElement('span') as HTMLElement;
    l.className = 'trellis-member-field-label';
    l.textContent = label;
    wrap.appendChild(l);
    final input = document.createElement('input') as HTMLInputElement;
    input.type = type;
    input.className = 'trellis-member-input';
    input.setAttribute('data-field', key);
    input.autocomplete = switch (key) {
      'email' => 'email',
      'password' => 'new-password',
      _ => 'name'
    };
    wrap.appendChild(input);
    if (hint.isNotEmpty) {
      final h = document.createElement('span') as HTMLElement;
      h.className = 'trellis-member-field-hint';
      h.textContent = hint;
      wrap.appendChild(h);
    }
    body.appendChild(wrap);
    return input;
  }

  final roleLine = memberRow('Role')
    ..className = 'trellis-member-row trellis-member-role';
  body.appendChild(roleLine);

  final name = field('Display name', 'name');
  final email = field('Email', 'email', type: 'email');
  final bioWrap = document.createElement('label') as HTMLElement;
  bioWrap.className = 'trellis-member-field';
  final bioLabel = document.createElement('span') as HTMLElement;
  bioLabel.className = 'trellis-member-field-label';
  bioLabel.textContent = 'Bio';
  bioWrap.appendChild(bioLabel);
  final bio = document.createElement('textarea') as HTMLTextAreaElement;
  bio.className = 'trellis-member-input trellis-member-bio';
  bio.setAttribute('data-field', 'bio');
  bioWrap.appendChild(bio);
  body.appendChild(bioWrap);
  final pass = field('New password (optional)', 'password',
      type: 'password', hint: 'Leave blank to keep your current password');

  final actions = document.createElement('div') as HTMLElement;
  actions.className = 'trellis-member-actions';
  body.appendChild(actions);
  final save = document.createElement('button') as HTMLButtonElement;
  save.type = 'button';
  save.className = 'trellis-btn';
  save.textContent = 'Save changes';
  final status = document.createElement('span') as HTMLElement;
  status.className = 'trellis-member-status';
  actions
    ..appendChild(save)
    ..appendChild(status);

  final svc = domicileService();

  // Profile values — bind channel, focus-guarded.
  body.appendChild(bindAnchor('profile'));
  svc.bind.registerMapHandler('profile', (p) {
    final roleEl = roleLine.querySelector('.trellis-member-row-value');
    if (roleEl != null) {
      writeText(roleEl, (p['role'] ?? 'member').toString());
    }
    writeInput(name, (p['name'] ?? '').toString());
    writeInput(email, (p['email'] ?? '').toString());
    if (body.ownerDocument?.activeElement != bio) {
      final text = (p['bio'] ?? '').toString();
      if (bio.value != text) bio.value = text;
    }
  });

  save.onClick.listen((_) async {
    save.disabled = true;
    status.textContent = '';
    try {
      final api = svc.client;
      if (api == null) throw StateError('no api client');
      final bodyOut = <String, dynamic>{};
      final nameV = name.value.trim();
      final emailV = email.value.trim();
      final passV = pass.value;
      final bioV = bio.value.trim();
      if (nameV.isNotEmpty) bodyOut['name'] = nameV;
      if (emailV.isNotEmpty) bodyOut['email'] = emailV;
      if (passV.isNotEmpty) bodyOut['password'] = passV;
      if (bioV.isNotEmpty) bodyOut['bio'] = bioV;
      if (bodyOut.isEmpty) {
        status.textContent = 'Nothing to update.';
        return;
      }
      await api.putJson('/auth/profile', body: bodyOut);
      pass.value = '';
      status.textContent = 'Saved.';
      await svc.refreshKey('profile');
    } catch (e) {
      status.textContent = 'Save failed: $e';
    } finally {
      save.disabled = false;
    }
  });

  return card;
}

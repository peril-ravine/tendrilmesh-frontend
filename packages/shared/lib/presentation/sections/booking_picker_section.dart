library trellis_shared.presentation.sections.booking_picker;

import 'dart:async';
import 'dart:math';

import 'package:web/web.dart';
import 'dart:js_interop';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import 'client_portal_common.dart'
    show parseApiUtc, showPortalSignIn;

/// Multi-step appointment booking: service → day → time → details → confirm.
///
/// Backed by the node's `/api/booking/*` endpoints. Requires an
/// authenticated client — anonymous visitors get a sign-in prompt.
/// Config: `providerId` (optional; defaults to the first active provider),
/// `daysAhead` (default 14), `slotStepMin` (default 15).
Element renderBookingPickerSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div') as HTMLElement;
  container.className = 'booking-picker';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};
  final config = section.config;

  final meta = document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (meta == null) {
    container.textContent = 'Booking is unavailable.';
    return container;
  }
  final client = ApiClient(baseUrl: meta.content);
  client.initializeFromStorage();

  final state = <String, dynamic>{
    'step': 'service',
    'provider': null,
    'service': null,
    'date': null,
    'start': null,
    'end': null,
    'notes': '',
    'policyAck': false,
    'policyAckRequired': false,
    'policiesUrl': '/policies',
    // One key per picker session — retries/double-clicks replay the
    // original booking server-side instead of duplicating it.
    'idempotencyKey':
        'bk-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-${Random().nextInt(1 << 32).toRadixString(36)}',
  };

  void render() {
    container.innerHTML = ''.toJS;
    switch (state['step'] as String) {
      case 'loading':
        _el(container, 'p', 'booking-picker-note', 'Loading available appointments…');
      case 'signin':
        _signinPrompt(container, content);
      case 'service':
        _stepTitle(container, 'Choose a treatment');
        _serviceStep(container, client, config, state, render);
      case 'day':
        _stepTitle(container, 'Pick a day');
        _dayStep(container, client, config, state, render);
      case 'time':
        _stepTitle(container, 'Pick a time');
        _timeStep(container, client, config, state, render);
      case 'details':
        _stepTitle(container, 'Confirm booking');
        _detailsStep(container, client, state, render);
      case 'done':
        _doneStep(container, state);
    }
  }

  state['step'] = 'loading';
  render();
  _boot(client, config, state, render, content);

  return container;
}

Future<void> _boot(ApiClient client, Map<String, dynamic> config,
    Map<String, dynamic> state, void Function() render,
    [Map<String, dynamic> content = const {}]) async {
  // Guests book without an account unless the site requires one —
  // the API accepts guest_name/guest_email and returns a manage link.
  if (client.token == null) {
    if (content['requireAccount'] == true) {
      state['step'] = 'signin';
      render();
      return;
    }
    state['guest'] = true;
  }
  try {
    final providers = await client.getJsonList('/booking/providers');
    if (providers.isEmpty) {
      state['step'] = 'done';
      state['doneMessage'] = 'Online booking is not available yet — please check back soon.';
      render();
      return;
    }
    var provider = providers.first as Map<String, dynamic>;
    final wanted = config['providerId'];
    if (wanted != null) {
      for (final p in providers) {
        if ((p as Map)['id'] == wanted) {
          provider = p.cast<String, dynamic>();
          break;
        }
      }
    }
    state['provider'] = provider;
    state['policyAckRequired'] = provider['policy_ack_required'] == true;
    state['policiesUrl'] = provider['policies_url'] as String? ?? '/policies';
    state['step'] = 'service';
  } catch (_) {
    state['step'] = 'done';
    state['doneMessage'] = 'Booking is temporarily unavailable.';
  }
  render();
}

void _signinPrompt(HTMLElement container, Map<String, dynamic> content) {
  _stepTitle(container, content['signinTitle'] as String? ?? 'Book an appointment');
  final box = document.createElement('div') as HTMLElement;
  box.className = 'booking-picker-signin';
  final p = document.createElement('p');
  p.textContent = content['signinText'] as String? ??
      'Please sign in or create an account to book an appointment.';
  final cta = document.createElement('button') as HTMLButtonElement;
  cta.className = 'cta-button';
  cta.textContent = content['signinButton'] as String? ?? 'Sign in / Create account';
  cta.onClick.listen((event) => showPortalSignIn());
  box.appendChild(p);
  box.appendChild(cta);
  container.appendChild(box);
}

void _stepTitle(HTMLElement container, String title) {
  final h = document.createElement('h2') as HTMLElement;
  h.className = 'booking-picker-title';
  h.textContent = title;
  container.appendChild(h);
}

void _backRow(HTMLElement container, Map<String, dynamic> state, void Function() render) {
  final back = document.createElement('button') as HTMLButtonElement;
  back.className = 'booking-picker-back';
  back.textContent = '← Back';
  back.onClick.listen((event) {
    final order = ['service', 'day', 'time', 'details'];
    final i = order.indexOf(state['step'] as String);
    if (i > 0) {
      state['step'] = order[i - 1];
    }
    render();
  });
  container.appendChild(back);
}

Future<void> _serviceStep(HTMLElement container, ApiClient client,
    Map<String, dynamic> config, Map<String, dynamic> state, void Function() render) async {
  final provider = state['provider'] as Map<String, dynamic>;
  List<dynamic> services;
  try {
    services = await client.getJsonList(
        '/booking/services?provider_id=${provider['id']}');
  } catch (_) {
    services = [];
  }
  if (services.isEmpty) {
    _el(container, 'p', 'booking-picker-note',
        'No treatments are available for online booking yet.');
    return;
  }
  final grid = document.createElement('div') as HTMLElement;
  grid.className = 'booking-picker-options';
  for (final raw in services) {
    final s = (raw as Map).cast<String, dynamic>();
    final btn = document.createElement('button') as HTMLButtonElement;
    btn.className = 'booking-picker-option';
    final name = document.createElement('strong');
    name.textContent = s['name'] as String? ?? '';
    btn.appendChild(name);
    final meta = document.createElement('span');
    meta.className = 'booking-picker-option-meta';
    final bits = <String>[
      if ((s['duration_min'] as num?) != null) '${s['duration_min']} min',
      if ((s['slot_min'] as num?) != null &&
          (s['slot_min'] as num) != (s['duration_min'] as num?))
        'incl. ${s['slot_min']} min slot',
      if (s['price_cents'] != null)
        '\$${((s['price_cents'] as num) / 100).toStringAsFixed(0)}',
    ];
    if (bits.isNotEmpty) meta.textContent = bits.join(' · ');
    btn.appendChild(meta);
    if ((s['description'] as String?)?.isNotEmpty ?? false) {
      final d = document.createElement('small');
      d.textContent = s['description'] as String;
      btn.appendChild(d);
    }
    btn.onClick.listen((event) {
      state['service'] = s;
      state['step'] = 'day';
      render();
    });
    grid.appendChild(btn);
  }
  container.appendChild(grid);
}

Future<void> _dayStep(HTMLElement container, ApiClient client,
    Map<String, dynamic> config, Map<String, dynamic> state,
    void Function() render) async {
  _backRow(container, state, render);
  final note = _el(container, 'p', 'booking-picker-note', 'Checking availability…');
  final provider = state['provider'] as Map<String, dynamic>;
  final service = state['service'] as Map<String, dynamic>;
  final daysAhead = (config['daysAhead'] as num?)?.toInt() ?? 14;
  final now = DateTime.now();
  final from = now.toIso8601String().substring(0, 10);
  final to = now
      .add(Duration(days: daysAhead))
      .toIso8601String()
      .substring(0, 10);
  Map<String, dynamic> avail;
  try {
    avail = await client.getJson(
        '/booking/availability?provider_id=${provider['id']}'
        '&service_id=${service['id']}&from=$from&to=$to');
  } catch (_) {
    note.textContent = 'Could not load availability — please try again.';
    final retry = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'booking-picker-option'
      ..textContent = 'Retry';
    retry.onClick.listen((_) {
      state['step'] = 'day';
      render();
    });
    container.appendChild(retry);
    return;
  }
  note.remove();
  final dates = (avail['dates'] as List?) ?? [];
  final grid = document.createElement('div') as HTMLElement;
  grid.className = 'booking-picker-options booking-picker-days';
  var any = false;
  for (final raw in dates) {
    final d = (raw as Map).cast<String, dynamic>();
    final windows = (d['windows'] as List?) ?? [];
    if (windows.isEmpty) continue;
    any = true;
    final btn = document.createElement('button') as HTMLButtonElement;
    btn.className = 'booking-picker-option booking-picker-day';
    btn.textContent = _formatDay(d['date'] as String);
    // Show when the day opens instead of a bare count — windows can run
    // to midnight, so the start time is the useful signal.
    final times = document.createElement('small');
    final w0 = windows.isNotEmpty ? (windows.first as Map) : null;
    final wStart = w0?['start'] as String? ?? '';
    times.textContent = wStart.isEmpty ? 'open' : 'opens ${_formatTime(wStart)}';
    btn.appendChild(times);
    btn.onClick.listen((event) {
      state['date'] = d['date'];
      state['windows'] = windows;
      state['step'] = 'time';
      render();
    });
    grid.appendChild(btn);
  }
  if (!any) {
    _el(container, 'p', 'booking-picker-note',
        'No openings in the next $daysAhead days — please check back soon.');
  }
  container.appendChild(grid);
}

void _timeStep(HTMLElement container, ApiClient client,
    Map<String, dynamic> config, Map<String, dynamic> state,
    void Function() render) {
  _backRow(container, state, render);
  final service = state['service'] as Map<String, dynamic>;
  // Bookings occupy the full slot (treatment + reset + notes); the API
  // exposes it as slot_min, falling back to duration_min for older data.
  final duration = ((service['slot_min'] as num?) ??
          (service['duration_min'] as num?) ??
          60)
      .toInt();
  final stepMin = (config['slotStepMin'] as num?)?.toInt() ?? 15;
  final slots = <Map<String, String>>[];
  for (final raw in (state['windows'] as List)) {
    final w = (raw as Map).cast<String, dynamic>();
    var cursor = parseApiUtc(w['start'] as String);
    final winEnd = parseApiUtc(w['end'] as String);
    while (!cursor.add(Duration(minutes: duration)).isAfter(winEnd)) {
      slots.add({
        'start': cursor.toIso8601String(),
        'end': cursor.add(Duration(minutes: duration)).toIso8601String(),
      });
      cursor = cursor.add(Duration(minutes: stepMin));
    }
  }
  if (slots.isEmpty) {
    _el(container, 'p', 'booking-picker-note', 'No times fit this treatment length.');
    return;
  }
  final grid = document.createElement('div') as HTMLElement;
  grid.className = 'booking-picker-options booking-picker-times';
  for (final slot in slots) {
    final btn = document.createElement('button') as HTMLButtonElement;
    btn.className = 'booking-picker-option booking-picker-time';
    btn.textContent = _formatTime(slot['start']!);
    btn.onClick.listen((event) {
      state['start'] = slot['start'];
      state['end'] = slot['end'];
      state['step'] = 'details';
      render();
    });
    grid.appendChild(btn);
  }
  container.appendChild(grid);
}

void _detailsStep(HTMLElement container, ApiClient client,
    Map<String, dynamic> state, void Function() render) {
  _backRow(container, state, render);
  final provider = state['provider'] as Map<String, dynamic>;
  final service = state['service'] as Map<String, dynamic>;

  final summary = document.createElement('div') as HTMLElement;
  summary.className = 'booking-picker-summary';
  final serviceName = _esc(service['name'] as String? ?? '');
  final dayLabel = _esc(_formatDay(state['date'] as String));
  final timeLabel = _esc(_formatTime(state['start'] as String));
  final priceLabel = service['price_cents'] != null
      ? ' · \$${((service['price_cents'] as num) / 100).toStringAsFixed(0)}'
      : '';
  summary.innerHTML =
      '<strong>$serviceName</strong><br>$dayLabel · $timeLabel$priceLabel'
          .toJS;
  container.appendChild(summary);

  // Guest identity — required when booking without an account. The
  // confirmation email + manage link go to this address.
  HTMLInputElement? guestNameInput;
  HTMLInputElement? guestEmailInput;
  if (state['guest'] == true) {
    final nameLabel = document.createElement('label') as HTMLLabelElement;
    nameLabel.className = 'booking-picker-field';
    nameLabel.textContent = 'Your name';
    guestNameInput = document.createElement('input') as HTMLInputElement;
    guestNameInput.className = 'booking-picker-notes';
    guestNameInput.autocomplete = 'name';
    nameLabel.appendChild(guestNameInput);
    container.appendChild(nameLabel);

    final emailLabel = document.createElement('label') as HTMLLabelElement;
    emailLabel.className = 'booking-picker-field';
    emailLabel.textContent = 'Email for your confirmation';
    guestEmailInput = document.createElement('input') as HTMLInputElement;
    guestEmailInput.className = 'booking-picker-notes';
    guestEmailInput.type = 'email';
    guestEmailInput.autocomplete = 'email';
    guestEmailInput.placeholder = 'you@example.com';
    emailLabel.appendChild(guestEmailInput);
    container.appendChild(emailLabel);

    final guestNote = document.createElement('p') as HTMLElement;
    guestNote.className = 'booking-picker-note';
    guestNote.textContent =
        'Booking as a guest — no account needed. We\'ll email you a link to view, reschedule, or cancel.';
    container.appendChild(guestNote);
  }

  final label = document.createElement('label') as HTMLLabelElement;
  label.className = 'booking-picker-field';
  label.textContent = 'Notes for your practitioner (optional)';
  final area = document.createElement('textarea') as HTMLTextAreaElement;
  area.className = 'booking-picker-notes';
  area.rows = 3;
  area.placeholder = 'Anything we should know before your visit?';
  label.appendChild(area);
  container.appendChild(label);

  // Policy acknowledgement — required when the site config demands it.
  // The accepted policy version + timestamp are recorded server-side.
  late HTMLInputElement ackBox;
  if (state['policyAckRequired'] == true) {
    final ackLabel = document.createElement('label') as HTMLLabelElement;
    ackLabel.className = 'booking-picker-field booking-picker-ack';
    ackBox = document.createElement('input') as HTMLInputElement
      ..type = 'checkbox';
    ackBox.onChange.listen((_) => state['policyAck'] = ackBox.checked);
    final ackText = document.createElement('span');
    ackText.textContent = 'I have read and agree to the ';
    final policiesLink = document.createElement('a') as HTMLAnchorElement
      ..href = state['policiesUrl'] as String? ?? '/policies'
      ..target = '_blank'
      ..textContent = 'practice policies';
    ackText.appendChild(policiesLink);
    ackLabel.appendChild(ackBox);
    ackLabel.appendChild(ackText);
    container.appendChild(ackLabel);
  }

  final error = document.createElement('p') as HTMLElement;
  error.className = 'booking-picker-error';
  error.style.display = 'none';

  final btn = document.createElement('button') as HTMLButtonElement;
  btn.className = 'cta-button booking-picker-confirm';
  btn.textContent = 'Confirm appointment';
  btn.onClick.listen((event) async {
    if (state['policyAckRequired'] == true && state['policyAck'] != true) {
      error.textContent = 'Please read and acknowledge the practice policies to continue.';
      error.style.display = '';
      return;
    }
    if (state['guest'] == true) {
      final gName = guestNameInput?.value.trim() ?? '';
      final gEmail = guestEmailInput?.value.trim() ?? '';
      if (gName.isEmpty || gName.length > 120) {
        error.textContent = 'Please enter your name.';
        error.style.display = '';
        return;
      }
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(gEmail)) {
        error.textContent = 'Please enter a valid email address for your confirmation.';
        error.style.display = '';
        return;
      }
      state['guestName'] = gName;
      state['guestEmail'] = gEmail;
    }
    btn.disabled = true;
    btn.textContent = 'Booking…';
    error.style.display = 'none';
    try {
      final body = <String, dynamic>{
        'provider_id': provider['id'],
        'service_id': service['id'],
        'starts_at': state['start'],
        'ends_at': state['end'],
        'notes': area.value,
        'policy_acknowledged': state['policyAck'] == true,
        'idempotency_key': state['idempotencyKey'],
      };
      if (state['guest'] == true) {
        body['guest_name'] = state['guestName'];
        body['guest_email'] = state['guestEmail'];
      }
      final res = await client.postJson('/booking/appointments', body: body);
      state['step'] = 'done';
      final appt = res['appointment'];
      final needsIntake = appt is Map &&
          appt['intake_status'] == 'required';
      state['needsIntake'] = needsIntake;
      if (state['guest'] == true && appt is Map) {
        state['manageToken'] = appt['manage_token'];
      }
      state['doneMessage'] = needsIntake
          ? 'Appointment booked! Since this is your first visit, please complete your health intake form — online now or printed and brought to your appointment.'
          : (state['guest'] == true
              ? 'Appointment booked — we\'ve emailed you a confirmation with a link to manage it.'
              : 'Appointment booked — see you soon! Manage it anytime under My Account.');
      render();
    } catch (e) {
      error.textContent = e.toString().contains('409')
          ? 'That time was just taken — please pick another.'
          : 'Booking failed — please try again.';
      error.style.display = '';
      btn.disabled = false;
      btn.textContent = 'Confirm appointment';
    }
  });
  container.appendChild(btn);
  container.appendChild(error);
}

void _doneStep(HTMLElement container, Map<String, dynamic> state) {
  _el(container, 'p', 'booking-picker-note',
      state['doneMessage'] as String? ?? 'Done.');
  final manageToken = state['manageToken'] as String?;
  if (manageToken != null && manageToken.isNotEmpty) {
    final manageLink = document.createElement('a') as HTMLAnchorElement;
    manageLink.href = '/book/manage/$manageToken';
    manageLink.className = 'cta-button';
    manageLink.textContent = 'Manage this appointment';
    container.appendChild(manageLink);
  }
  if (state['needsIntake'] == true) {
    final intakeLink = document.createElement('a') as HTMLAnchorElement;
    intakeLink.href = '/account';
    intakeLink.className = 'cta-button';
    intakeLink.textContent = 'Complete intake form';
    container.appendChild(intakeLink);
  }
  final link = document.createElement('a') as HTMLAnchorElement;
  link.href = '/account';
  link.className = 'cta-button';
  link.textContent = 'Go to My Account';
  container.appendChild(link);
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

HTMLElement _el(HTMLElement parent, String tag, String className, String text) {
  final el = document.createElement(tag) as HTMLElement;
  el.className = className;
  el.textContent = text;
  parent.appendChild(el);
  return el;
}

String _formatDay(String isoDate) {
  final d = DateTime.parse('${isoDate}T00:00:00Z');
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  // 2026-11-20 is a Friday → index via DateTime.weekday (Mon=1)
  return '${days[d.weekday - 1]} ${months[d.month - 1]} ${d.day}';
}

String _formatTime(String iso) {
  final d = parseApiUtc(iso).toLocal();
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  final ap = d.hour < 12 ? 'am' : 'pm';
  return '$h:$m$ap';
}

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

library trellis_frontend.wizard;

import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// "Build a Website" wizard — anonymous multi-step lead-capture form.
///
/// Steps: 1) contact + business details, 2) website type, 3) desired pages +
/// features, 4) plan selection (pricing from `GET /plans`), 5) review + submit
/// to `POST /wizard/submit`. baseUrl includes `/api`, so paths are `/plans`
/// and `/wizard/submit`.
///
/// Rendered by the public app when the visitor navigates to `/build`.
class BuildWebsiteWizard {
  final ApiClient _apiClient;

  BuildWebsiteWizard(this._apiClient);

  // Collected state
  final Map<String, String> _details = {
    'contact_name': '',
    'contact_email': '',
    'business_name': '',
  };
  String _websiteType = 'single';
  final List<String> _pages = [];
  final List<String> _features = [];
  String? _selectedPlanSlug;

  List<Map<String, dynamic>> _plans = [];

  int _step = 0;
  static const _totalSteps = 5;

  late HTMLDivElement _root;
  late HTMLDivElement _body;

  /// Build the wizard element. Kicks off a background `/plans` fetch.
  HTMLDivElement render() {
    _root = document.createElement('div') as HTMLDivElement
      ..className = 'trellis-wizard';
    _root.style.maxWidth = '720px';
    _root.style.margin = '40px auto';
    _root.style.padding = '24px';

    final title = document.createElement('h1') as HTMLHeadingElement
      ..textContent = 'Build your website';
    _root.append(title);

    // Progress indicator
    final progress = document.createElement('div') as HTMLDivElement
      ..className = 'wizard-progress'
      ..id = 'wizard-progress';
    progress.style.margin = '12px 0 24px';
    _root.append(progress);

    _body = document.createElement('div') as HTMLDivElement
      ..className = 'wizard-body';
    _root.append(_body);

    // Fetch plans in the background so step 4 has data ready.
    _apiClient.getJson('/plans').then((data) {
      final raw = data['plans'];
      if (raw is List) {
        _plans = raw
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
      }
      if (_step == 3) _renderStep(); // refresh if user is already on plans step
    }).catchError((e) {
      TrellisLogger.debug('Wizard: failed to load plans: $e');
    });

    _renderStep();
    return _root;
  }

  void _renderProgress() {
    final progress = document.getElementById('wizard-progress');
    if (progress == null) return;
    progress.textContent = 'Step ${_step + 1} of $_totalSteps';
  }

  void _renderStep() {
    _renderProgress();
    _body.innerHTML = ''.toJS;

    switch (_step) {
      case 0:
        _renderDetailsStep();
        break;
      case 1:
        _renderTypeStep();
        break;
      case 2:
        _renderConfigStep();
        break;
      case 3:
        _renderPlanStep();
        break;
      case 4:
        _renderReviewStep();
        break;
    }
  }

  // --- Step 1: contact + business details ---
  void _renderDetailsStep() {
    final nameInput = _textInput('Your name', _details['contact_name']!);
    final emailInput = _textInput('Email', _details['contact_email']!)
      ..type = 'email';
    final bizInput = _textInput('Business name', _details['business_name']!);

    _body.append(_field('Your name', nameInput));
    _body.append(_field('Email', emailInput));
    _body.append(_field('Business name', bizInput));

    _body.append(_nav(onNext: () {
      _details['contact_name'] = nameInput.value.trim();
      _details['contact_email'] = emailInput.value.trim();
      _details['business_name'] = bizInput.value.trim();
      if (_details.values.any((v) => v.isEmpty)) {
        _toast('Please fill in all fields.');
        return false;
      }
      if (!emailInput.value.contains('@')) {
        _toast('Please enter a valid email.');
        return false;
      }
      return true;
    }));
  }

  // --- Step 2: website type ---
  void _renderTypeStep() {
    final options = <String, String>{
      'single': 'Single-page site — one scrolling page',
      'cms': 'Content site — blog / multiple editable pages',
      'corporate': 'Corporate — full multi-section business site',
    };

    options.forEach((value, label) {
      final wrap = document.createElement('label') as HTMLLabelElement;
      wrap.style.display = 'flex';
      wrap.style.gap = '8px';
      wrap.style.alignItems = 'center';
      wrap.style.margin = '8px 0';

      final radio = document.createElement('input') as HTMLInputElement
        ..type = 'radio'
        ..name = 'website_type'
        ..value = value;
      if (_websiteType == value) radio.checked = true;
      radio.addEventListener('change', ((Event e) {
        _websiteType = value;
      }).toJS);

      final span = document.createElement('span') as HTMLSpanElement
        ..textContent = label;
      wrap.append(radio);
      wrap.append(span);
      _body.append(wrap);
    });

    _body.append(_nav(onBack: () => true, onNext: () => true));
  }

  // --- Step 3: pages + features ---
  void _renderConfigStep() {
    final pagesInput =
        _textInput('Pages (comma-separated)', _pages.join(', '))
          ..placeholder = 'Home, About, Contact';
    _body.append(_field('Desired pages', pagesInput));

    final featureList = <String>[
      'analytics',
      'custom_domain',
      'blog',
      'ecommerce',
      'contact_form',
      'newsletter',
    ];
    final featuresWrap = document.createElement('div') as HTMLDivElement;
    featuresWrap.style.display = 'flex';
    featuresWrap.style.flexWrap = 'wrap';
    featuresWrap.style.gap = '10px';
    for (final f in featureList) {
      final wrap = document.createElement('label') as HTMLLabelElement;
      wrap.style.display = 'flex';
      wrap.style.gap = '6px';
      wrap.style.alignItems = 'center';
      final cb = document.createElement('input') as HTMLInputElement
        ..type = 'checkbox'
        ..value = f;
      if (_features.contains(f)) cb.checked = true;
      cb.addEventListener('change', ((Event e) {
        if (cb.checked) {
          if (!_features.contains(f)) _features.add(f);
        } else {
          _features.remove(f);
        }
      }).toJS);
      final span = document.createElement('span') as HTMLSpanElement
        ..textContent = f.replaceAll('_', ' ');
      wrap.append(cb);
      wrap.append(span);
      featuresWrap.append(wrap);
    }
    _body.append(_field('Features', featuresWrap));

    _body.append(_nav(onBack: () => true, onNext: () {
      _pages
        ..clear()
        ..addAll(pagesInput.value
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty));
      return true;
    }));
  }

  // --- Step 4: plan selection ---
  void _renderPlanStep() {
    if (_plans.isEmpty) {
      final loading = document.createElement('p') as HTMLParagraphElement
        ..textContent = 'Loading plans…';
      _body.append(loading);
      _body.append(_nav(onBack: () => true, onNext: () => true));
      return;
    }

    final grid = document.createElement('div') as HTMLDivElement;
    grid.style.display = 'grid';
    grid.style.gridTemplateColumns = 'repeat(auto-fit, minmax(180px, 1fr))';
    grid.style.gap = '12px';

    for (final plan in _plans) {
      final slug = plan['slug']?.toString() ?? '';
      final cardEl = document.createElement('div') as HTMLDivElement
        ..className = 'content-item';
      cardEl.style.cursor = 'pointer';
      cardEl.style.border = _selectedPlanSlug == slug
          ? '2px solid var(--primary)'
          : '1px solid var(--surface-2, #ddd)';

      final name = document.createElement('div') as HTMLDivElement
        ..className = 'content-item-title'
        ..textContent = plan['name']?.toString() ?? slug;
      final price = document.createElement('div') as HTMLDivElement
        ..style.fontSize = '1.3rem'
        ..style.fontWeight = 'bold'
        ..textContent = _formatPrice(plan['price_cents']);
      final desc = document.createElement('div') as HTMLDivElement
        ..className = 'content-item-meta'
        ..textContent = plan['description']?.toString() ?? '';

      cardEl.append(name);
      cardEl.append(price);
      cardEl.append(desc);

      final features = plan['features'];
      if (features is List && features.isNotEmpty) {
        final ul = document.createElement('ul') as HTMLUListElement;
        ul.style.fontSize = '0.8rem';
        ul.style.marginTop = '8px';
        for (final f in features) {
          final li = document.createElement('li') as HTMLLIElement
            ..textContent = f.toString().replaceAll('_', ' ');
          ul.append(li);
        }
        cardEl.append(ul);
      }

      cardEl.addEventListener('click', ((Event e) {
        _selectedPlanSlug = slug;
        _renderStep();
      }).toJS);

      grid.append(cardEl);
    }
    _body.append(grid);

    _body.append(_nav(onBack: () => true, onNext: () {
      if (_selectedPlanSlug == null) {
        _toast('Please choose a plan.');
        return false;
      }
      return true;
    }));
  }

  // --- Step 5: review + submit ---
  void _renderReviewStep() {
    final summary = document.createElement('div') as HTMLDivElement;
    summary.style.lineHeight = '1.8';
    summary.innerHTML = '''
      <strong>Contact:</strong> ${_esc(_details['contact_name'])} (${_esc(_details['contact_email'])})<br>
      <strong>Business:</strong> ${_esc(_details['business_name'])}<br>
      <strong>Type:</strong> ${_esc(_websiteType)}<br>
      <strong>Pages:</strong> ${_esc(_pages.join(', '))}<br>
      <strong>Features:</strong> ${_esc(_features.join(', '))}<br>
      <strong>Plan:</strong> ${_esc(_selectedPlanSlug)}
    '''
        .toJS;
    _body.append(summary);

    final submitBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary'
      ..textContent = 'Submit request'
      ..style.marginTop = '16px';

    final backBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-small'
      ..textContent = 'Back'
      ..style.marginTop = '16px'
      ..style.marginRight = '8px';
    backBtn.addEventListener('click', ((Event e) {
      _step--;
      _renderStep();
    }).toJS);

    submitBtn.addEventListener('click', ((Event e) {
      submitBtn.disabled = true;
      submitBtn.textContent = 'Submitting…';
      _submit().then((token) {
        _renderSuccess(token);
      }).catchError((err) {
        submitBtn.disabled = false;
        submitBtn.textContent = 'Submit request';
        _toast('Submission failed: $err');
      });
    }).toJS);

    final navRow = document.createElement('div') as HTMLDivElement;
    navRow.append(backBtn);
    navRow.append(submitBtn);
    _body.append(navRow);
  }

  Future<String?> _submit() async {
    final requestedConfig = <String, dynamic>{
      'pages': _pages,
      'features': _features,
      if (_selectedPlanSlug != null) 'plan': _selectedPlanSlug,
    };
    final response = await _apiClient.postJson('/wizard/submit', body: {
      'contact_name': _details['contact_name'],
      'contact_email': _details['contact_email'],
      'business_name': _details['business_name'],
      'website_type': _websiteType,
      'requested_config': requestedConfig,
    });
    return response['token']?.toString();
  }

  void _renderSuccess(String? token) {
    _body.innerHTML = ''.toJS;
    final done = document.createElement('div') as HTMLDivElement;
    done.innerHTML = '''
      <h2>Thank you!</h2>
      <p>Your request has been received. Check your email for a confirmation.</p>
      ${token != null ? '<p><strong>Reference:</strong> ${_esc(token)}</p>' : ''}
    '''
        .toJS;
    _body.append(done);
    final progress = document.getElementById('wizard-progress');
    progress?.textContent = '';
  }

  // --- shared UI helpers ---

  HTMLDivElement _nav({bool Function()? onBack, bool Function()? onNext}) {
    final row = document.createElement('div') as HTMLDivElement;
    row.style.marginTop = '20px';
    row.style.display = 'flex';
    row.style.gap = '8px';

    if (_step > 0) {
      final back = document.createElement('button') as HTMLButtonElement
        ..className = 'btn-small'
        ..textContent = 'Back';
      back.addEventListener('click', ((Event e) {
        if (onBack == null || onBack()) {
          _step--;
          _renderStep();
        }
      }).toJS);
      row.append(back);
    }

    final next = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary'
      ..textContent = _step == _totalSteps - 2 ? 'Review' : 'Next';
    next.addEventListener('click', ((Event e) {
      if (onNext == null || onNext()) {
        _step++;
        _renderStep();
      }
    }).toJS);
    row.append(next);

    return row;
  }

  HTMLInputElement _textInput(String placeholder, String value) {
    final input = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..placeholder = placeholder
      ..value = value;
    input.style.width = '100%';
    return input;
  }

  HTMLDivElement _field(String label, HTMLElement control) {
    final group = document.createElement('div') as HTMLDivElement;
    group.style.display = 'flex';
    group.style.flexDirection = 'column';
    group.style.gap = '4px';
    group.style.margin = '10px 0';
    final lbl = document.createElement('label') as HTMLLabelElement
      ..textContent = label
      ..style.fontSize = '0.85rem'
      ..style.fontWeight = 'bold';
    group.append(lbl);
    group.append(control);
    return group;
  }

  String _formatPrice(dynamic cents) {
    if (cents is! num || cents == 0) return 'Free';
    final dollars = cents / 100;
    return '\$${dollars.toStringAsFixed(dollars == dollars.roundToDouble() ? 0 : 2)}/mo';
  }

  void _toast(String msg) {
    TrellisLogger.warn('Wizard: $msg');
    window.alert(msg);
  }

  String _esc(String? s) {
    if (s == null || s.isEmpty) return '—';
    return s
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
  }
}

library tendrilmesh_frontend.wizard;

import 'dart:js_interop';

import 'package:web/web.dart';
import 'package:tendrilmesh_shared/tendrilmesh_shared.dart';

/// "Get a TendrilMesh powered site!" builder — anonymous multi-step wizard that
/// produces a complete site-definition and submits it as a website request.
/// An admin reviews and provisions it from the dashboard, so the visitor
/// never touches JSON, hosting, or deploys.
///
/// Steps: 1) basics, 2) layout, 3) theme, 4) purpose, 5) plan,
/// 6) review + submit to `POST /wizard/submit`.
class BuildWebsiteWizard {
  final ApiClient _apiClient;

  BuildWebsiteWizard(this._apiClient);

  // Collected state
  final Map<String, String> _details = {
    'contact_name': '',
    'contact_email': '',
    'business_name': '',
    'domain': '',
  };
  String _layoutId = 'classic';
  String _themeId = 'tendrilmesh';
  String _primaryPurpose = 'brochure';
  final Set<String> _secondary = {};
  String? _selectedPlanSlug;

  List<Map<String, dynamic>> _plans = [];
  bool _plansLoaded = false;
  bool _plansFailed = false;

  int _step = 0;
  static const _totalSteps = 6;

  late HTMLDivElement _root;
  late HTMLDivElement _body;

  /// Build the wizard element. Kicks off a background `/plans` fetch.
  HTMLDivElement render() {
    _root = document.createElement('div') as HTMLDivElement
      ..className = 'tendrilmesh-wizard';
    _root.style.maxWidth = '780px';
    _root.style.margin = '40px auto';
    _root.style.padding = '24px';

    final title = document.createElement('h1') as HTMLHeadingElement
      ..textContent = 'Get a TendrilMesh powered site!';
    _root.append(title);

    final subtitle = document.createElement('p') as HTMLParagraphElement
      ..textContent =
          'Answer a few questions and we will shape a complete website for you — pages, look, and tools included.';
    _root.append(subtitle);

    final progress = document.createElement('div') as HTMLDivElement
      ..className = 'wizard-progress'
      ..id = 'wizard-progress';
    progress.style.margin = '12px 0 24px';
    _root.append(progress);

    _body = document.createElement('div') as HTMLDivElement
      ..className = 'wizard-body';
    _root.append(_body);

    _loadPlans();

    _renderStep();
    return _root;
  }

  void _loadPlans() {
    _plansLoaded = false;
    _plansFailed = false;
    _apiClient.getJson('/plans').then((data) {
      final raw = data['plans'];
      if (raw is List) {
        _plans = raw
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
      }
      _plansLoaded = true;
      if (_step == 4) _renderStep();
    }).catchError((e) {
      TendrilMeshLogger.debug('Wizard: failed to load plans: $e');
      _plansFailed = true;
      if (_step == 4) _renderStep();
    });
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
        _renderBasicsStep();
        break;
      case 1:
        _renderLayoutStep();
        break;
      case 2:
        _renderThemeStep();
        break;
      case 3:
        _renderPurposeStep();
        break;
      case 4:
        _renderPlanStep();
        break;
      case 5:
        _renderReviewStep();
        break;
    }
  }

  // --- Step 1: basics ---
  void _renderBasicsStep() {
    final nameInput = _textInput('Your name', _details['contact_name']!);
    final emailInput = _textInput('Email', _details['contact_email']!)
      ..type = 'email';
    final bizInput = _textInput('Site / business name', _details['business_name']!);
    final domainInput = _textInput('Web address (optional)', _details['domain']!)
      ..placeholder = 'e.g. joesbakery.com — we can help pick one later';

    _body.append(_field('Your name', nameInput));
    _body.append(_field('Email', emailInput));
    _body.append(_field('Site / business name', bizInput));
    _body.append(_field('Web address', domainInput));

    _body.append(_nav(onNext: () {
      _details['contact_name'] = nameInput.value.trim();
      _details['contact_email'] = emailInput.value.trim();
      _details['business_name'] = bizInput.value.trim();
      _details['domain'] = domainInput.value.trim();
      if (_details['contact_name']!.isEmpty ||
          _details['contact_email']!.isEmpty ||
          _details['business_name']!.isEmpty) {
        _toast('Please fill in your name, email, and site name.');
        return false;
      }
      if (!_details['contact_email']!.contains('@')) {
        _toast('Please enter a valid email.');
        return false;
      }
      return true;
    }));
  }

  // --- Step 2: layout ---
  void _renderLayoutStep() {
    _body.append(_hint(
        'Pick the overall shape of the site — you can change any of this later.'));
    for (final layout in _layouts) {
      _body.append(_choiceCard(
        title: layout.label,
        blurb: layout.blurb,
        selected: _layoutId == layout.id,
        onTap: () {
          _layoutId = layout.id;
          _renderStep();
        },
      ));
    }
    _body.append(_nav(onBack: () => true, onNext: () => true));
  }

  // --- Step 3: theme ---
  void _renderThemeStep() {
    _body.append(_hint('Pick colours that feel right — every section uses them.'));
    for (final theme in _themes) {
      final card = _choiceCard(
        title: theme.label,
        blurb: theme.blurb,
        selected: _themeId == theme.id,
        onTap: () {
          _themeId = theme.id;
          _renderStep();
        },
      );
      // Colour swatch strip under the title.
      final strip = document.createElement('div') as HTMLDivElement;
      strip.style.display = 'flex';
      strip.style.gap = '4px';
      strip.style.marginTop = '8px';
      for (final c in [
        theme.colors['primary'],
        theme.colors['secondary'],
        theme.colors['accent'],
        theme.colors['background'],
        theme.colors['surface'],
      ]) {
        final sw = document.createElement('span') as HTMLSpanElement;
        sw.style.cssText =
            'display:inline-block;width:22px;height:22px;border-radius:4px;border:1px solid rgba(128,128,128,0.4);background:${c ?? '#fff'};';
        strip.append(sw);
      }
      card.append(strip);
      _body.append(card);
    }
    _body.append(_nav(onBack: () => true, onNext: () => true));
  }

  // --- Step 4: purpose ---
  void _renderPurposeStep() {
    _body.append(_hint('What is the site mainly for? This decides which pages and tools it gets.'));
    for (final p in _purposes) {
      final wrap = document.createElement('label') as HTMLLabelElement;
      wrap.style.display = 'flex';
      wrap.style.gap = '8px';
      wrap.style.alignItems = 'flex-start';
      wrap.style.margin = '10px 0';
      wrap.style.padding = '10px 12px';
      wrap.style.border = _primaryPurpose == p.id
          ? '2px solid var(--primary)'
          : '1px solid var(--surface-2, #ddd)';
      wrap.style.borderRadius = '6px';
      wrap.style.cursor = 'pointer';

      final radio = document.createElement('input') as HTMLInputElement
        ..type = 'radio'
        ..name = 'primary_purpose'
        ..value = p.id;
      if (_primaryPurpose == p.id) radio.checked = true;
      radio.addEventListener('change', ((Event e) {
        _primaryPurpose = p.id;
        _renderStep();
      }).toJS);

      final text = document.createElement('span') as HTMLSpanElement;
      text.innerHTML = '<strong>${_esc(p.label)}</strong><br><span style="font-size:0.85rem;opacity:0.75;">${_esc(p.blurb)}</span>'
          .toJS;

      wrap.append(radio);
      wrap.append(text);
      _body.append(wrap);
    }

    _body.append(_hint('Anything else? (optional)'));
    for (final s in _secondaries) {
      final wrap = document.createElement('label') as HTMLLabelElement;
      wrap.style.display = 'flex';
      wrap.style.gap = '8px';
      wrap.style.alignItems = 'center';
      wrap.style.margin = '6px 0';
      final cb = document.createElement('input') as HTMLInputElement
        ..type = 'checkbox'
        ..value = s.id;
      if (_secondary.contains(s.id)) cb.checked = true;
      cb.addEventListener('change', ((Event e) {
        if (cb.checked) {
          _secondary.add(s.id);
        } else {
          _secondary.remove(s.id);
        }
      }).toJS);
      final span = document.createElement('span') as HTMLSpanElement
        ..innerHTML = '<strong>${_esc(s.label)}</strong> <span style="font-size:0.8rem;opacity:0.7;">— ${_esc(s.blurb)}</span>'
            .toJS;
      wrap.append(cb);
      wrap.append(span);
      _body.append(wrap);
    }

    _body.append(_nav(onBack: () => true, onNext: () => true));
  }

  // --- Step 5: plan ---
  void _renderPlanStep() {
    if (!_plansLoaded && !_plansFailed) {
      final loading = document.createElement('p') as HTMLParagraphElement
        ..textContent = 'Loading plans…';
      _body.append(loading);
      _body.append(_nav(onBack: () => true, onNext: () {
        _toast('Plans are still loading — one moment.');
        return false;
      }));
      return;
    }

    if (_plansFailed || _plans.isEmpty) {
      _body.append(_hint('We could not load our plans right now.'));
      final retry = document.createElement('button') as HTMLButtonElement
        ..className = 'btn-primary'
        ..textContent = 'Try again'
        ..style.marginBottom = '16px';
      retry.addEventListener('click', ((Event e) {
        _renderStep();
        _loadPlans();
      }).toJS);
      _body.append(retry);
      _body.append(_nav(onBack: () => true, onNext: () {
        _toast('Please pick a plan to continue.');
        return false;
      }));
      return;
    }

    _body.append(_hint('Pick a plan — you can change it any time.'));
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

  // --- Step 6: review + submit ---
  void _renderReviewStep() {
    final layout = _layouts.firstWhere((l) => l.id == _layoutId);
    final theme = _themes.firstWhere((t) => t.id == _themeId);
    final purpose = _purposes.firstWhere((p) => p.id == _primaryPurpose);

    final summary = document.createElement('div') as HTMLDivElement;
    summary.style.lineHeight = '1.8';
    summary.innerHTML = '''
      <strong>Site:</strong> ${_esc(_details['business_name'])}<br>
      <strong>Contact:</strong> ${_esc(_details['contact_name'])} (${_esc(_details['contact_email'])})<br>
      <strong>Address:</strong> ${_esc((_details['domain'] ?? '').isEmpty ? 'we will suggest one' : _details['domain'])}<br>
      <strong>Layout:</strong> ${_esc(layout.label)}<br>
      <strong>Theme:</strong> ${_esc(theme.label)}<br>
      <strong>Purpose:</strong> ${_esc(purpose.label)}
      ${_secondary.isEmpty ? '' : '<br><strong>Also:</strong> ${_esc(_secondary.map((s) => _secondaries.firstWhere((x) => x.id == s).label).join(', '))}'}<br>
      <strong>Plan:</strong> ${_esc(_plans.where((p) => p['slug'] == _selectedPlanSlug).map((p) => p['name']?.toString() ?? _selectedPlanSlug).firstOrNull ?? 'not chosen')}
    '''
        .toJS;
    _body.append(summary);

    final submitBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary'
      ..textContent = 'Send my site request'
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
      submitBtn.textContent = 'Sending…';
      _submit().then((token) {
        _renderSuccess(token);
      }).catchError((err) {
        submitBtn.disabled = false;
        submitBtn.textContent = 'Send my site request';
        _toast('Submission failed: $err');
      });
    }).toJS);

    final navRow = document.createElement('div') as HTMLDivElement;
    navRow.append(backBtn);
    navRow.append(submitBtn);
    _body.append(navRow);
  }

  Future<String?> _submit() async {
    final response = await _apiClient.postJson('/wizard/submit', body: {
      'contact_name': _details['contact_name'],
      'contact_email': _details['contact_email'],
      'business_name': _details['business_name'],
      'website_type': _websiteType,
      'requested_config': {
        'site_definition': _buildSiteDefinition(),
        'layout': _layoutId,
        'theme': _themeId,
        'purpose': _primaryPurpose,
        'secondary': _secondary.toList(),
        if (_selectedPlanSlug != null) 'plan': _selectedPlanSlug,
      },
    });
    return response['token']?.toString();
  }

  void _renderSuccess(String? token) {
    _body.innerHTML = ''.toJS;
    final done = document.createElement('div') as HTMLDivElement;
    done.innerHTML = '''
      <h2>You're all set!</h2>
      <p>We've received your site request and sent a confirmation to your email. Our team will review it and get your TendrilMesh powered site built — you'll hear from us soon.</p>
      ${token != null ? '<p><strong>Reference:</strong> ${_esc(token)}</p>' : ''}
    '''
        .toJS;
    _body.append(done);
    final progress = document.getElementById('wizard-progress');
    progress?.textContent = '';
  }

  // --- site-definition generation ---

  /// Assemble the complete site-definition JSON the admin will provision.
  /// Layout supplies the page skeleton; purpose adds pages, sections, and
  /// the dashboard configuration; theme supplies design tokens.
  Map<String, dynamic> _buildSiteDefinition() {
    final name = _details['business_name']!;
    final domain = _domainSlug();
    final theme = _themes.firstWhere((t) => t.id == _themeId);
    final pages = <Map<String, dynamic>>[];
    final seenRoutes = <String>{};

    void addPage(_PageSpec spec) {
      if (!seenRoutes.add(spec.route)) return;
      pages.add({
        'slug': spec.slug,
        'title': spec.title,
        'route': spec.route,
        'sections': [for (final s in spec.sections) _section(s)],
      });
    }

    final layoutSpec = _layouts.firstWhere((l) => l.id == _layoutId);
    for (final p in layoutSpec.pages) {
      addPage(p);
    }

    // Purpose-driven pages.
    if (_primaryPurpose == 'bookings' || _secondary.contains('client_area')) {
      addPage(_PageSpec('book', 'Book', '/book', [
        _Sec.header(),
        _Sec.body('book-intro', '<h2>Book an appointment</h2><p>Choose a time that works for you — confirmation and reminders come straight to your email.</p>'),
        _Sec('booking-picker', 'bookingPicker', const {}, const {}),
        _Sec.footer(),
      ]));
      addPage(_PageSpec('account', 'My Account', '/account', [
        _Sec.header(),
        _Sec.body('account-intro', '<h2>My Account</h2><p>Your appointments, forms, and documents in one place.</p>'),
        _Sec('account-appointments', 'clientAppointments', const {}, const {}),
        _Sec('account-intake', 'clientIntake', const {}, const {}),
        _Sec('account-notifications', 'clientNotifications', const {}, const {}),
        _Sec('account-documents', 'clientDocuments', const {}, const {}),
        _Sec('account-profile', 'clientProfile', const {}, const {}),
        _Sec.footer(),
      ]));
      addPage(_PageSpec('policies', 'Policies', '/policies', [
        _Sec.header(),
        _Sec.body('policies-cancellation', '<h2>Cancellation policy</h2><p>Please give us at least 24 hours notice to cancel or reschedule. Cancellations inside 24 hours may be subject to a fee.</p>'),
        _Sec.body('policies-late', '<h2>Late arrivals</h2><p>Please arrive a few minutes early. Sessions start on time so we can give your full appointment the attention it deserves.</p>'),
        _Sec.body('policies-privacy', '<h2>Your privacy</h2><p>Your information is yours. We collect only what we need to look after you and will never sell or share it.</p>'),
        _Sec.footer(),
      ]));
    }
    if (_primaryPurpose == 'shop') {
      addPage(_PageSpec('shop', 'Shop', '/shop', [
        _Sec.header(),
        _Sec('shop-grid', 'productGrid', const {}, const {}),
        _Sec('shop-cart', 'cartPanel', const {}, const {}),
        _Sec.footer(),
      ]));
    }
    if (_primaryPurpose == 'journal') {
      addPage(_PageSpec('journal', 'Journal', '/journal', [
        _Sec.header(),
        _Sec('journal-list', 'blogList', const {}, const {}),
        _Sec.footer(),
      ]));
    }
    // Secondary additions.
    if (_secondary.contains('contact') && !seenRoutes.contains('/contact')) {
      addPage(_PageSpec('contact', 'Contact', '/contact', [
        _Sec.header(),
        _Sec('contact-info', 'businessInfo', const {}, const {}),
        _Sec('contact-form', 'contactForm', const {}, const {}),
        _Sec.footer(),
      ]));
    }
    if (_secondary.contains('newsletter')) {
      for (final p in pages) {
        if (p['route'] == '/') {
          (p['sections'] as List).insert(
            (p['sections'] as List).length - 1,
            _section(_Sec('newsletter', 'newsletterForm', const {},
                {'title': 'Stay in the loop', 'description': 'Occasional news and updates — no spam.'})),
          );
        }
      }
    }
    if (_primaryPurpose == 'community') {
      for (final p in pages) {
        if (p['route'] == '/') {
          (p['sections'] as List).insert(
            (p['sections'] as List).length - 1,
            _section(_Sec('village-gateway', 'villageGateway', const {},
                {'title': 'Our community', 'subtitle': 'A shared space for members — hang out, help each other, belong.'})),
          );
        }
      }
    }

    return {
      'site': {
        'title': name,
        'description': '$name — built with TendrilMesh',
        'theme': 'default',
        'domain': domain,
        'designTokens': {
          'colors': theme.colors,
          'typography': {
            'fontFamily': 'Inter, sans-serif',
            'fontSizeBase': '16px',
            'lineHeightBase': '1.6',
          },
          'spacing': {
            'xs': '4px', 'sm': '8px', 'md': '16px', 'lg': '32px', 'xl': '64px',
          },
          'borderRadius': {
            'small': '4px', 'medium': '8px', 'large': '16px',
          },
        },
        'users': {
          'profileFields': [
            {'name': 'avatar', 'type': 'image', 'required': false, 'label': 'Profile Picture'},
            {'name': 'bio', 'type': 'textarea', 'required': false, 'label': 'About', 'maxLength': 500},
          ],
          'profileType': 'personal',
        },
        'dashboard': _buildDashboard(),
      },
      'pages': pages,
    };
  }

  /// Dashboard configuration matched to the site's purpose — the owner
  /// gets the tools their site actually needs, nothing more.
  Map<String, dynamic> _buildDashboard() {
    final apps = <String, dynamic>{};
    final views = <dynamic>['overview'];

    void app(String key, String title, String icon, String category,
        int width, int height, String template,
        Map<String, String> data, List<dynamic> overview) {
      apps[key] = {
        'permissions': ['admin', 'superAdmin'],
        'category': category,
        'mobile': true,
        'content': {'title': title, 'icon': icon},
        'config': {
          'width': width,
          'height': height,
          'template': template,
          'interval': 60,
          'data': data,
        },
        if (overview.isNotEmpty) 'overview': overview,
      };
    }

    void view(String id, String label, String icon, String widget) {
      views.add({
        'id': id,
        'label': label,
        'icon': icon,
        'widget': widget,
        'roles': ['admin', 'superAdmin'],
      });
    }

    if (_primaryPurpose == 'bookings') {
      app('booking_manager', 'Appointments', 'ph ph-calendar-check', 'scheduling',
          900, 560, 'booking_manager',
          {
            'providers': '/booking/admin/providers',
            'appointments': '/booking/admin/calendar?provider_id={{pid}}&limit=200',
          },
          [
            {'type': 'stat', 'endpoint': '/booking/admin/calendar', 'field': '_total', 'label': 'Appointments', 'icon': '📅', 'target': 'appointments', 'refreshSeconds': 120},
          ]);
      view('appointments', 'Appointments', '📅', 'booking_manager');
      app('schedule_calendar', 'Calendar', 'ph ph-calendar-blank', 'scheduling',
          1100, 640, 'schedule_calendar',
          {
            'providers': '/booking/admin/providers',
            'schedule': '/booking/admin/schedule?provider_id={{pid}}&view={{view}}&cursor={{cursor}}&day={{day}}',
          }, []);
      view('schedule', 'Schedule', '🗓️', 'schedule_calendar');
      app('client_manager', 'Clients', 'ph ph-users-three', 'clients',
          900, 560, 'client_manager',
          {
            'providers': '/booking/admin/providers',
            'clients': '/booking/admin/clients?provider_id={{pid}}',
          },
          [
            {'type': 'stat', 'endpoint': '/booking/admin/clients', 'field': '_total', 'label': 'Clients', 'icon': '👥', 'target': 'clients', 'refreshSeconds': 300},
          ]);
      view('clients', 'Clients', '👥', 'client_manager');
      app('availability_editor', 'Availability', 'ph ph-clock', 'scheduling',
          960, 780, 'availability_editor', {}, []);
      views.add({'id': 'availability', 'label': 'Availability', 'icon': '🕐', 'roles': ['admin', 'superAdmin']});
    }

    if (_primaryPurpose == 'shop') {
      app('catalog_list', 'Catalog', 'ph ph-storefront', 'store',
          1000, 600, 'catalog_list',
          {'products': '/store/catalog'}, []);
      view('catalog', 'Catalog', '🛍️', 'catalog_list');
    }

    // Every site gets member management; content editing lives in the
    // built-in Site tab.
    app('user_management', 'Users', 'ph ph-users', 'website',
        900, 560, 'user_management',
        {'users': '/users?per_page=50&search={{q}}&role={{role}}'}, []);

    views.add('site');
    views.add('settings');

    return {
      'route': '/dashboard',
      'apps': apps,
      'opa': {'views': views, 'default': 'overview'},
    };
  }

  /// Convert a preset section spec into site-definition JSON. `body`
  /// sections carry their HTML as a bare string; everything else is a
  /// content map. Hero headings are filled with the business name.
  Map<String, dynamic> _section(_Sec s) {
    var content = s.content;
    if (s.type == 'hero' && content is Map) {
      content = Map<String, dynamic>.from(content)
        ..['heading'] = 'Welcome to ${_details['business_name']}'
        ..['subheading'] =
            'A beautiful website, crafted and cared for.';
    }
    return {
      'id': s.id,
      'type': s.type,
      'config': s.config,
      'content': content,
    };
  }

  /// Best-guess domain from the business name when none was given.
  String _domainSlug() {
    final explicit = _details['domain']!.trim();
    if (explicit.isNotEmpty) {
      return explicit.replaceAll(RegExp(r'^https?://'), '').split('/').first;
    }
    final slug = _details['business_name']!
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return '$slug.tendrilmesh.site';
  }

  String get _websiteType => switch (_layoutId) {
        'editorial' => 'cms',
        'minimal' || 'portfolio' => 'single',
        _ => 'corporate',
      };

  // --- shared UI helpers ---

  HTMLDivElement _hint(String text) {
    final p = document.createElement('p') as HTMLParagraphElement
      ..textContent = text
      ..style.cssText = 'font-size:0.85rem;opacity:0.7;margin:4px 0 12px;';
    final wrap = document.createElement('div') as HTMLDivElement;
    wrap.append(p);
    return wrap;
  }

  HTMLDivElement _choiceCard(
      {required String title,
      required String blurb,
      required bool selected,
      required void Function() onTap}) {
    final card = document.createElement('div') as HTMLDivElement
      ..className = 'content-item'
      ..style.cursor = 'pointer'
      ..style.border = selected
          ? '2px solid var(--primary)'
          : '1px solid var(--surface-2, #ddd)'
      ..style.borderRadius = '8px'
      ..style.padding = '12px 14px'
      ..style.margin = '8px 0';
    card
      ..append((document.createElement('div') as HTMLDivElement
        ..className = 'content-item-title'
        ..textContent = title))
      ..append((document.createElement('div') as HTMLDivElement
        ..className = 'content-item-meta'
        ..textContent = blurb));
    card.addEventListener('click', ((Event e) => onTap()).toJS);
    return card;
  }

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
    TendrilMeshLogger.warn('Wizard: $msg');
    window.alert(msg);
  }

  String _esc(String? s) {
    if (s == null || s.isEmpty) return '—';
    return s
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
  }
}

// ---------------------------------------------------------------------------
// Builder presets — layouts, themes, purposes. All plain data so the whole
// matrix stays reviewable in one place.
// ---------------------------------------------------------------------------

class _Layout {
  const _Layout(this.id, this.label, this.blurb, this.pages);
  final String id;
  final String label;
  final String blurb;
  final List<_PageSpec> pages;
}

class _PageSpec {
  const _PageSpec(this.slug, this.title, this.route, this.sections);
  final String slug;
  final String title;
  final String route;
  final List<_Sec> sections;
}

class _Sec {
  const _Sec(this.id, this.type, this.config, this.content);
  final String id;
  final String type;
  final Map<String, dynamic> config;
  final Object content;

  static _Sec header() => const _Sec('main-header', 'header',
      {'showLogin': true}, {'navigation': [
        {'text': 'Home', 'link': '/'},
        {'text': 'Contact', 'link': '/contact'},
      ]});
  static _Sec footer() => const _Sec('main-footer', 'footer',
      {'showLogin': true},
      {'text': '<span class="right-floated-item">&copy; 2026. Built with TendrilMesh.</span>'});
  static _Sec body(String id, String html,
          [Map<String, dynamic> config = const {}]) =>
      _Sec(id, 'body', {'layout': 'full-width', ...config}, html);
  static _Sec hero(String businessName) => _Sec('hero-1', 'hero',
      {'overlayOpacity': 0.3}, {
        'heading': 'Welcome to $businessName',
        'subheading': 'A beautiful website, crafted and cared for.',
        'cta': {'text': 'Get in touch', 'link': '/contact'},
      });
}

/// The five common contemporary layouts a non-technical user can pick.
final List<_Layout> _layouts = [
  _Layout('classic', 'Classic business site',
      'Home, about, services, and contact — the reliable all-rounder.', [
    _PageSpec('home', 'Home', '/', [
      _Sec.header(),
      _Sec.hero(''),
      _Sec.body('about-1',
          '<h2>About us</h2><p>Tell visitors who you are and what makes you different. A sentence or two is plenty to start.</p>'),
      _Sec('services-1', 'serviceMenu', const {},
          {'title': 'What we do'}),
      _Sec('stats-1', 'statsCounter', const {}, {}),
      _Sec('quotes-1', 'testimonialsGrid', const {}, {}),
      _Sec('cta-1', 'ctaBlock', const {},
          {'title': 'Ready to talk?', 'buttonText': 'Get in touch', 'buttonLink': '/contact'}),
      _Sec.footer(),
    ]),
    _PageSpec('about', 'About', '/about', [
      _Sec.header(),
      _Sec.body('about', '<h2>Our story</h2><p>Share the story behind the business — the people, the journey, the reason you do what you do.</p>'),
      _Sec('team', 'memberCards', const {}, {'title': 'Meet the team'}),
      _Sec.footer(),
    ]),
    _PageSpec('services', 'Services', '/services', [
      _Sec.header(),
      _Sec('services', 'serviceMenu', const {}, {'title': 'Our services'}),
      _Sec('pricing', 'priceTiers', const {}, {'title': 'Pricing'}),
      _Sec('faq', 'accordionFAQ', const {}, {'title': 'Common questions'}),
      _Sec.footer(),
    ]),
    _PageSpec('contact', 'Contact', '/contact', [
      _Sec.header(),
      _Sec('contact-info', 'businessInfo', const {}, {}),
      _Sec('contact-form', 'contactForm', const {}, {}),
      _Sec.footer(),
    ]),
  ]),
  _Layout('portfolio', 'Portfolio / showcase',
      'Lead with your work — galleries and projects front and centre.', [
    _PageSpec('home', 'Home', '/', [
      _Sec.header(),
      _Sec.hero(''),
      _Sec('work', 'masonryGallery', const {}, {'title': 'Selected work'}),
      _Sec.body('about-1',
          '<h2>About</h2><p>A short introduction to you and your practice.</p>'),
      _Sec('cta-1', 'ctaBlock', const {},
          {'title': 'Like what you see?', 'buttonText': 'Get in touch', 'buttonLink': '/contact'}),
      _Sec.footer(),
    ]),
    _PageSpec('work', 'Work', '/work', [
      _Sec.header(),
      _Sec('gallery', 'showcaseGalleries', const {}, {'title': 'All work'}),
      _Sec.footer(),
    ]),
    _PageSpec('about', 'About', '/about', [
      _Sec.header(),
      _Sec.body('about', '<h2>About</h2><p>Your story, your approach, your process.</p>'),
      _Sec.footer(),
    ]),
    _PageSpec('contact', 'Contact', '/contact', [
      _Sec.header(),
      _Sec('contact-info', 'businessInfo', const {}, {}),
      _Sec('contact-form', 'contactForm', const {}, {}),
      _Sec.footer(),
    ]),
  ]),
  _Layout('storefront', 'Storefront',
      'Products and a cart ready to go — start selling straight away.', [
    _PageSpec('home', 'Home', '/', [
      _Sec.header(),
      _Sec.hero(''),
      _Sec('featured', 'productGrid', const {}, {'title': 'Featured'}),
      _Sec.body('about-1',
          '<h2>Welcome</h2><p>Browse the shop — everything is made with care.</p>'),
      _Sec.footer(),
    ]),
    _PageSpec('shop', 'Shop', '/shop', [
      _Sec.header(),
      _Sec('grid', 'productGrid', const {}, {'title': 'All products'}),
      _Sec('cart', 'cartPanel', const {}, {}),
      _Sec.footer(),
    ]),
    _PageSpec('contact', 'Contact', '/contact', [
      _Sec.header(),
      _Sec('contact-info', 'businessInfo', const {}, {}),
      _Sec('contact-form', 'contactForm', const {}, {}),
      _Sec.footer(),
    ]),
  ]),
  _Layout('editorial', 'Journal / editorial',
      'Articles and posts lead — great for writers, educators, and news.', [
    _PageSpec('home', 'Home', '/', [
      _Sec.header(),
      _Sec.hero(''),
      _Sec('latest', 'blogList', const {}, {'title': 'Latest posts'}),
      _Sec.footer(),
    ]),
    _PageSpec('journal', 'Journal', '/journal', [
      _Sec.header(),
      _Sec('posts', 'blogList', const {}, {}),
      _Sec.footer(),
    ]),
    _PageSpec('about', 'About', '/about', [
      _Sec.header(),
      _Sec.body('about', '<h2>About</h2><p>Who writes here and why.</p>'),
      _Sec.footer(),
    ]),
    _PageSpec('contact', 'Contact', '/contact', [
      _Sec.header(),
      _Sec('contact-info', 'businessInfo', const {}, {}),
      _Sec('contact-form', 'contactForm', const {}, {}),
      _Sec.footer(),
    ]),
  ]),
  _Layout('minimal', 'Minimal one-pager',
      'A single elegant page plus contact — nothing you do not need.', [
    _PageSpec('home', 'Home', '/', [
      _Sec.header(),
      _Sec.hero(''),
      _Sec.body('about-1',
          '<h2>Hello</h2><p>A short, beautiful introduction. Say what you do in a sentence or two.</p>'),
      _Sec('services-1', 'serviceMenu', const {}, {'title': 'What I offer'}),
      _Sec.footer(),
    ]),
    _PageSpec('contact', 'Contact', '/contact', [
      _Sec.header(),
      _Sec('contact-form', 'contactForm', const {}, {}),
      _Sec.footer(),
    ]),
  ]),
];

class _Theme {
  const _Theme(this.id, this.label, this.blurb, this.colors);
  final String id;
  final String label;
  final String blurb;
  final Map<String, String> colors;
}

/// Colour themes — each writes the site's design tokens.
final List<_Theme> _themes = [
  _Theme('tendrilmesh', 'TendrilMesh teal', 'Calm professional blues and greens.', {
    'primary': '#0f5257',
    'secondary': '#0b3c49',
    'accent': '#2b9348',
    'background': '#ffffff',
    'surface': '#f8f9fa',
    'textDark': '#1d2d44',
    'textLight': '#f4f6f7',
  }),
  _Theme('forest', 'Forest', 'Deep greens — grounded and natural.', {
    'primary': '#2d5a3d',
    'secondary': '#1e3d2a',
    'accent': '#7fb069',
    'background': '#fbfaf6',
    'surface': '#f0ede4',
    'textDark': '#22301f',
    'textLight': '#f4f6f0',
  }),
  _Theme('plum', 'Plum', 'Rich purples — creative and warm.', {
    'primary': '#5b3a6e',
    'secondary': '#3d2550',
    'accent': '#c98bb9',
    'background': '#fdfcfb',
    'surface': '#f4eef5',
    'textDark': '#2c1f33',
    'textLight': '#f7f3f8',
  }),
  _Theme('ocean', 'Ocean', 'Clear blues — fresh and open.', {
    'primary': '#1f6f8b',
    'secondary': '#134b5e',
    'accent': '#57b8d6',
    'background': '#ffffff',
    'surface': '#eef7fa',
    'textDark': '#17303d',
    'textLight': '#f2f9fb',
  }),
  _Theme('sunset', 'Sunset', 'Warm oranges — energetic and friendly.', {
    'primary': '#c2571b',
    'secondary': '#8f3d12',
    'accent': '#f2a65a',
    'background': '#fffdf8',
    'surface': '#fdf3e7',
    'textDark': '#33200f',
    'textLight': '#fdf6ec',
  }),
  _Theme('mono', 'Mono', 'Clean black-and-white — timeless minimal.', {
    'primary': '#1a1a1a',
    'secondary': '#333333',
    'accent': '#666666',
    'background': '#ffffff',
    'surface': '#f5f5f5',
    'textDark': '#111111',
    'textLight': '#fafafa',
  }),
];

class _Purpose {
  const _Purpose(this.id, this.label, this.blurb);
  final String id;
  final String label;
  final String blurb;
}

final List<_Purpose> _purposes = [
  _Purpose('brochure', 'Share information',
      'A beautiful site that tells people who you are and what you do.'),
  _Purpose('bookings', 'Take appointments / bookings',
      'Clients pick a time and book themselves — you get a calendar and client tools.'),
  _Purpose('shop', 'Sell products online',
      'A storefront with a product grid and shopping cart.'),
  _Purpose('journal', 'Publish articles / a journal',
      'Write and publish posts for your readers.'),
  _Purpose('community', 'Build a community space',
      'A home for your members to gather, help each other, and belong.'),
];

final List<_Purpose> _secondaries = [
  _Purpose('contact', 'Contact form', 'A page where visitors can reach you directly.'),
  _Purpose('newsletter', 'Email newsletter', 'A signup box for occasional updates.'),
  _Purpose('client_area', 'Client login area',
      'A members-only area for appointments, forms, and documents.'),
];

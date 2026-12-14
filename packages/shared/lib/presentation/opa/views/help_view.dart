library tendrilmesh_shared.presentation.opa.views;

import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../application/services/config_service.dart';
import '../../../application/services/service_locator.dart';
import '../markdown.dart';
import '../opa_view.dart';
import '../ui_kit.dart';

/// Help tab — orientation for the dashboard: what the surfaces are,
/// what the member/admin split means, and how to reach support.
///
/// Content comes from `site.dashboard.opa.help` in the site config —
/// either a markdown string or `{markdown: '...', sections: [...]}`.
/// Sites without config get the generic default below.
class OpaHelpView extends OpaView {
  String _markdown = '';

  static const _defaultMarkdown = '''
## Welcome to the dashboard

This is your node's operations surface. Depending on your role you'll
see different tabs — admins get the site-administration tools, members
get the shared workflow views.

## Office vs Dashboard

- **Office** (`/office`) is the daily workspace — articles, tasks,
  meetings, chat, events, and the publication pipeline.
- **Dashboard** (here) is oversight — traffic, content, theme, users,
  and support tickets.

## Roles

- **Members** can write, submit articles for review, and use the
  shared workflow tools. They only see their own studio items.
- **Admins** additionally see site configuration, user management,
  the mailing list, shipments, and the ledger.

## Need help?

Use the **Support** tab to file a ticket — bugs, feature requests, or
anything broken. Admins triage tickets there; you'll see status
updates on your own submissions.
''';

  @override
  Future<void> load() async {
    try {
      final dash = locator.get<ConfigService>().cachedConfig.dashboard;
      final opa = dash['opa'] as Map?;
      final help = opa?['help'];
      if (help is String && help.trim().isNotEmpty) {
        _markdown = help;
      } else if (help is Map) {
        final md = help['markdown']?.toString() ?? '';
        _markdown = md.isNotEmpty ? md : _defaultMarkdown;
      } else {
        _markdown = _defaultMarkdown;
      }
    } catch (_) {
      _markdown = _defaultMarkdown;
    }
  }

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('❓ Help',
        subtitle: 'How this dashboard works'));
    buf.write('<div class="opa-card opa-help">'
        '${OpaMarkdown.toHtml(_markdown)}</div>');
    return buf.toString();
  }

  @override
  void mount() {
    // Internal tab links written as [tab](opa:tab-id) in help markdown.
    root.addEventListener('click', ((web.Event e) {
      final t = e.target as web.Element?;
      final a = t?.closest('a[href^="opa:"]');
      if (a == null) return;
      e.preventDefault();
      go('${a.getAttribute('href')}'.substring(4));
    }).toJS);
  }
}

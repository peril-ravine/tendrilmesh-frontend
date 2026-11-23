import 'package:test/test.dart';
import 'package:trellis_shared/domain/template_renderer.dart';
import 'package:trellis_shared/widgets/templates/bundled_templates.dart';

void main() {
  test('interpolates escaped variables and dotted paths', () {
    final out = TemplateRenderer.render(
      'Hello {{user.name}} — {{count}}',
      {'user': {'name': 'Ada <L>'}, 'count': 3},
    );
    expect(out, 'Hello Ada &lt;L&gt; — 3');
  });

  test('triple mustache renders raw html', () {
    final out = TemplateRenderer.render('{{{html}}}', {'html': '<b>x</b>'});
    expect(out, '<b>x</b>');
  });

  test('each iterates lists with this and @vars', () {
    final out = TemplateRenderer.render(
      '{{#each items}}[{{@index}}:{{this}}]{{/each}}',
      {'items': ['a', 'b']},
    );
    expect(out, '[0:a][1:b]');
  });

  test('each exposes item fields and @first/@last', () {
    final out = TemplateRenderer.render(
      '{{#each posts}}{{title}}{{#if @first}}*{{/if}}{{#if @last}}!{{/if}};{{/each}}',
      {
        'posts': [
          {'title': 'one'},
          {'title': 'two'},
        ]
      },
    );
    expect(out, 'one*;two!;');
  });

  test('if renders on truthy and supports inverted sections', () {
    final ctx = {'yes': true, 'no': false, 'empty': ''};
    expect(TemplateRenderer.render('{{#if yes}}Y{{/if}}', ctx), 'Y');
    expect(TemplateRenderer.render('{{#if no}}Y{{/if}}', ctx), '');
    expect(TemplateRenderer.render('{{^no}}N{{/no}}', ctx), 'N');
    expect(TemplateRenderer.render('{{#if missing}}Y{{^missing}}M{{/missing}}{{/if}}', ctx), 'M');
  });

  test('generic section pushes map scope; list section iterates', () {
    final ctx = {
      'user': {'name': 'Bo'},
      'tags': ['x', 'y'],
    };
    expect(TemplateRenderer.render('{{#user}}{{name}}{{/user}}', ctx), 'Bo');
    expect(TemplateRenderer.render('{{#tags}}{{this}} {{/tags}}', ctx), 'x y ');
  });

  test('nested sections and parent scope fallback', () {
    final out = TemplateRenderer.render(
      '{{#each rows}}{{#if active}}{{name}}@{{site}}{{/if}}{{/each}}',
      {
        'site': 's',
        'rows': [
          {'name': 'a', 'active': true},
          {'name': 'b', 'active': false},
        ]
      },
    );
    // Parent scope resolves implicitly on miss ({{site}} finds the root).
    expect(out, 'a@s');
  });

  test('unknown variables render empty', () {
    expect(TemplateRenderer.render('[{{missing}}]', {}), '[]');
  });

  test('comments are stripped', () {
    expect(TemplateRenderer.render('a{{! note }}b', {}), 'ab');
  });

  test('unclosed section renders rest as body', () {
    expect(TemplateRenderer.render('{{#if x}}hi', {'x': true}), 'hi');
  });

test('ifeq renders on literal match with else inverse', () {
  final out = TemplateRenderer.render(
    '{{#each items}}{{#ifeq status active}}A{{else}}I{{/ifeq}};{{/each}}',
    {
      'items': [
        {'status': 'active'},
        {'status': 'archived'},
      ],
    },
  );
  expect(out, 'A;I;');
});


test('village_journal_row bundled mini-template renders an item', () {
  final tpl = bundledTemplates['village_journal_row'];
  expect(tpl, isNotNull);
  final out = TemplateRenderer.render(tpl!, {
    'icon': '🧭',
    'text': 'An explorer returned from the wilds.',
    'when': '5m',
  });
  expect(out, contains('village-journal-row'));
  expect(out, contains('🧭'));
  expect(out, contains('An explorer returned from the wilds.'));
  expect(out, contains('>5m<'));
});

test('village_stat_card bundled mini-template renders a stat', () {
  final tpl = bundledTemplates['village_stat_card'];
  expect(tpl, isNotNull);
  final out = TemplateRenderer.render(tpl!, {
    'label': 'Members',
    'value': '42',
  });
  expect(out, contains('village-stat-value'));
  expect(out, contains('>42<'));
  expect(out, contains('>Members<'));
});
}

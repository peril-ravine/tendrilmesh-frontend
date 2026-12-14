import 'package:test/test.dart';
import 'package:tendrilmesh_shared/domain/template_renderer.dart';

void main() {
  test('task row renders', () {
    final html = '''<div class="office-line-row{{#if done}} office-line-row--done{{/if}}">
  <input type="checkbox" data-action="task-toggle" data-slug="{{slug}}"{{#if done}} checked{{/if}}>
  <span class="office-line-label{{#if done}} office-line-label--done{{/if}}">{{text}}</span>
  {{#if due}}<span class="office-due{{#if due_overdue}} office-due--overdue{{else}}{{#if due_today}} office-due--today{{/if}}{{/if}}">{{due_label}}</span>{{/if}}
  {{#if list}}<span class="office-chip">{{list}}</span>{{/if}}
  <span class="office-row-actions"><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-btn-danger-ghost" data-action="task-del" data-slug="{{slug}}">✕</button></span>
</div>''';
    final out = TemplateRenderer.render(html, {
      'slug': 'task-8-abc', 'done': false, 'text': 'Test task',
      'due': true, 'due_label': 'today', 'due_today': true,
      'due_overdue': false, 'list': '',
    });
    print(out);
    expect(out, contains('Test task'));
  });
}

import 'package:tendrilmesh_shared/domain/entities/section.dart';
import 'package:test/test.dart';

void main() {
  group('Section', () {
    test('should create section with required fields', () {
      final section = Section(
        id: 'test-section-1',
        type: SectionType.hero,
        config: {'title': 'Test Hero'},
        content: {'heading': 'Welcome'},
      );

      expect(section.id, 'test-section-1');
      expect(section.type, SectionType.hero);
      expect(section.config['title'], 'Test Hero');
      expect(section.content['heading'], 'Welcome');
    });

    test('should create section with empty content', () {
      final section = Section(
        id: 'test-section-2',
        type: SectionType.body,
        config: {'layout': 'full-width'},
        content: null,
      );

      expect(section.id, 'test-section-2');
      expect(section.type, SectionType.body);
      expect(section.config['layout'], 'full-width');
      expect(section.content, isNull);
    });

    test('should handle empty config', () {
      final section = Section(
        id: 'test-section-3',
        type: SectionType.footer,
        config: {},
        content: {},
      );

      expect(section.id, 'test-section-3');
      expect(section.type, SectionType.footer);
      expect(section.config, isEmpty);
    });

    test('should serialize to JSON correctly', () {
      final section = Section(
        id: 'test-section-4',
        type: SectionType.header,
        config: {'sticky': true},
        content: null,
      );

      final json = section.toJson();

      expect(json['id'], 'test-section-4');
      expect(json['type'], 'header');
      expect(json['config']['sticky'], true);
      expect(json['content'], isNull);
    });

    test('should deserialize from JSON correctly', () {
      final json = {
        'id': 'test-section-5',
        'type': 'hero',
        'config': {'title': 'Test'},
        'content': {'heading': 'Welcome'},
      };

      final section = Section.fromJson(json);

      expect(section.id, 'test-section-5');
      expect(section.type, SectionType.hero);
      expect(section.config['title'], 'Test');
      expect(section.content['heading'], 'Welcome');
    });
  });

  group('SectionType', () {
    test('should parse from string correctly', () {
      expect(SectionType.fromString('hero'), SectionType.hero);
      expect(SectionType.fromString('header'), SectionType.header);
      expect(SectionType.fromString('body'), SectionType.body);
      expect(SectionType.fromString('footer'), SectionType.footer);
    });

    test('should default to unknown for invalid string', () {
      expect(SectionType.fromString('invalid'), SectionType.unknown);
    });

    test('should convert to string correctly', () {
      expect(SectionType.hero.toString(), 'hero');
      expect(SectionType.header.toString(), 'header');
      expect(SectionType.body.toString(), 'body');
    });
  });
}

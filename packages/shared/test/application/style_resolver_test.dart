@TestOn('browser')
library;

import 'package:tendrilmesh_shared/application/services/style_resolver.dart';
import 'package:tendrilmesh_shared/domain/value_objects/design_tokens.dart';
import 'package:test/test.dart';

DesignTokens _tokens() => DesignTokens(
      colors: {
        'primary': '#0f5257',
        'surface': '#ffffff',
        'border': '#e2e8f0',
        'textLight': '#f8fafc',
      },
      typography: {'fontFamily': 'Inter, sans-serif'},
      spacing: {'sm': '8px', 'md': '16px', 'lg': '32px'},
      borderRadius: {'small': '4px', 'medium': '8px'},
    );

void main() {
  late StyleResolver resolver;

  setUp(() {
    resolver = StyleResolver(designTokens: _tokens());
  });

  group('resolveToken', () {
    test('resolves a dotted color reference', () {
      expect(resolver.resolveToken('tokens.colors.primary'), '#0f5257');
    });

    test('returns non-token strings unchanged', () {
      expect(resolver.resolveToken('#123456'), '#123456');
      expect(resolver.resolveToken('center'), 'center');
    });
  });

  group('resolveStyleValue', () {
    test('resolves dotted refs by property', () {
      expect(
        resolver.resolveStyleValue('backgroundColor', 'tokens.colors.surface'),
        '#ffffff',
      );
    });

    test('maps bare spacing keys via the property', () {
      expect(resolver.resolveStyleValue('paddingY', 'lg'), '32px');
      expect(resolver.resolveStyleValue('gap', 'md'), '16px');
    });

    test('maps bare color keys via the property', () {
      expect(resolver.resolveStyleValue('backgroundColor', 'surface'),
          '#ffffff');
      expect(resolver.resolveStyleValue('textColor', 'textLight'), '#f8fafc');
    });

    test('maps bare borderRadius keys via the property', () {
      expect(resolver.resolveStyleValue('cardRounding', 'medium'), '8px');
    });

    test('passes through valid CSS that is not a token key', () {
      expect(resolver.resolveStyleValue('textAlign', 'center'), 'center');
      expect(resolver.resolveStyleValue('minHeight', '60vh'), '60vh');
      // A color-valued literal is left alone when not a known key.
      expect(resolver.resolveStyleValue('backgroundColor', '#abcdef'),
          '#abcdef');
    });

    test('passes through untracked properties', () {
      expect(resolver.resolveStyleValue('display', 'flex'), 'flex');
    });
  });

  group('resolveSectionStyles', () {
    test('resolves a mixed styles map', () {
      final resolved = resolver.resolveSectionStyles({
        'backgroundColor': 'tokens.colors.surface',
        'paddingY': 'lg',
        'textAlign': 'center',
      });
      expect(resolved['backgroundColor'], '#ffffff');
      expect(resolved['paddingY'], '32px');
      expect(resolved['textAlign'], 'center');
    });

    test('empty/null returns empty map', () {
      expect(resolver.resolveSectionStyles(null), isEmpty);
      expect(resolver.resolveSectionStyles({}), isEmpty);
    });
  });

  group('resolveContentTokens', () {
    test('replaces embedded tokens in inline HTML', () {
      const html =
          "<div style='border: 1px dashed tokens.colors.border;'>Hi</div>";
      expect(
        resolver.resolveContentTokens(html),
        "<div style='border: 1px dashed #e2e8f0;'>Hi</div>",
      );
    });

    test('leaves content without tokens untouched', () {
      const html = '<p>No tokens here</p>';
      expect(resolver.resolveContentTokens(html), html);
    });

    test('keeps unresolvable references as-is', () {
      const html = "<div>tokens.colors.doesNotExist</div>";
      expect(resolver.resolveContentTokens(html), html);
    });
  });
}

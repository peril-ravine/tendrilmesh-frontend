import 'package:tendrilmesh_shared/domain/entities/site_config.dart';
import 'package:test/test.dart';

void main() {
  group('SiteConfig', () {
    test('should create SiteConfig from JSON', () {
      final json = {
        'title': 'Test Site',
        'description': 'Test Description',
        'theme': 'default',
        'domain': 'test.com',
        'colorScheme': {
          'primary': '#0066cc',
          'secondary': '#333333',
          'background': '#ffffff',
        },
        'pages': [
          {
            'slug': 'home',
            'title': 'Home',
            'route': '/',
            'sections': [],
          },
        ],
      };

      final config = SiteConfig.fromJson(json);

      expect(config.title, 'Test Site');
      expect(config.description, 'Test Description');
      expect(config.theme, 'default');
      expect(config.domain, 'test.com');
      expect(config.pages.length, 1);
    });

    test('should find page by route', () {
      final json = {
        'title': 'Test Site',
        'theme': 'default',
        'domain': 'test.com',
        'colorScheme': {},
        'pages': [
          {
            'slug': 'home',
            'title': 'Home',
            'route': '/',
            'sections': [],
          },
          {
            'slug': 'about',
            'title': 'About',
            'route': '/about',
            'sections': [],
          },
        ],
      };

      final config = SiteConfig.fromJson(json);
      final page = config.findPageByRoute('/');

      expect(page, isNotNull);
      expect(page?.slug, 'home');
    });

    test('should return null for non-existent route', () {
      final json = {
        'title': 'Test Site',
        'theme': 'default',
        'domain': 'test.com',
        'colorScheme': {},
        'pages': [],
      };

      final config = SiteConfig.fromJson(json);
      final page = config.findPageByRoute('/nonexistent');

      expect(page, isNull);
    });
  });
}

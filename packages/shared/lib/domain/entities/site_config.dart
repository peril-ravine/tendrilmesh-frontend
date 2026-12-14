library tendrilmesh_shared.domain.entities;

import '../value_objects/color_scheme.dart';
import '../value_objects/design_tokens.dart';
import 'page.dart';
import 'page_seo.dart';

/// Site configuration entity
class SiteConfig {
  final String title;
  final String? description;
  final String theme;
  final String domain;
  final ColorScheme colorScheme;
  final DesignTokens designTokens;
  final List<Page> pages;
  final Map<String, dynamic> dashboard;
  final Map<String, dynamic> users; // ‹--- Added users field
  final Map<String, dynamic> brand;
  final Map<String, dynamic> social;
  final PageSeo? seo;

  SiteConfig({
    required this.title,
    this.description,
    required this.theme,
    required this.domain,
    required this.colorScheme,
    required this.designTokens,
    required this.pages,
    required this.dashboard,
    required this.users, // ‹--- Required in constructor
    this.brand = const {},
    this.social = const {},
    this.seo,
  });

  factory SiteConfig.fromJson(Map<String, dynamic> json) {
    final siteData =
        json.containsKey('site') ? json['site'] as Map<String, dynamic> : json;
    final pagesData = json.containsKey('pages')
        ? json['pages'] as List<dynamic>
        : (siteData['pages'] as List<dynamic>?);

    final colorSchemeData = siteData['colorScheme'];
    Map<String, dynamic> colorSchemeMap = {};
    if (colorSchemeData != null && colorSchemeData is Map) {
      colorSchemeData.forEach((key, value) {
        colorSchemeMap[key.toString()] = value;
      });
    }

    final designTokensData = siteData['designTokens'];
    Map<String, dynamic> designTokensMap = {};
    if (designTokensData != null && designTokensData is Map) {
      designTokensData.forEach((key, value) {
        designTokensMap[key.toString()] = value;
      });
    }

    return SiteConfig(
      title: siteData['title'] as String,
      description: siteData['description'] as String?,
      theme: siteData['theme'] as String? ?? 'default',
      domain: siteData['domain'] as String,
      colorScheme: ColorScheme.fromJson(colorSchemeMap),
      designTokens: DesignTokens.fromJson(designTokensMap),
      dashboard: siteData['dashboard'] as Map<String, dynamic>? ?? {},
      users: siteData['users'] as Map<String, dynamic>? ?? {}, // ‹--- Extract users mapping
      brand: _stringKeyedMap(siteData['brand']),
      social: _stringKeyedMap(siteData['social']),
      pages: pagesData
              ?.map((e) => Page.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      seo: siteData['seo'] != null
          ? PageSeo.fromJson(siteData['seo'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      if (description != null) 'description': description,
      'theme': theme,
      'domain': domain,
      'colorScheme': colorScheme.toJson(),
      'designTokens': designTokens.toJson(),
      'pages': pages.map((p) => p.toJson()).toList(),
      'dashboard': dashboard,
      'users': users, // ‹--- Ensure users persists when converting back to json
      if (brand.isNotEmpty) 'brand': brand,
      if (social.isNotEmpty) 'social': social,
      if (seo != null) 'seo': seo!.toJson(),
    };
  }

  Page? findPageByRoute(String route) {
    for (final page in pages) {
      if (page.route == route || page.slug == route) {
        return page;
      }
    }
    return null;
  }

  /// Match [path] against pages with parameterized routes like
  /// `/blog/:slug`. Returns the page and extracted params, or null.
  /// Exact matches are handled by [findPageByRoute] first.
  ({Page page, Map<String, String> params})? matchPagePattern(String path) {
    final pathSegments = _segments(path);
    for (final page in pages) {
      if (!page.route.contains(':')) continue;
      final routeSegments = _segments(page.route);
      if (routeSegments.length != pathSegments.length) continue;

      final params = <String, String>{};
      var matched = true;
      for (var i = 0; i < routeSegments.length; i++) {
        final seg = routeSegments[i];
        if (seg.startsWith(':')) {
          params[seg.substring(1)] = pathSegments[i];
        } else if (seg != pathSegments[i]) {
          matched = false;
          break;
        }
      }
      if (matched) return (page: page, params: params);
    }
    return null;
  }

  List<String> _segments(String path) => path
      .split('/')
      .where((s) => s.isNotEmpty)
      .map((s) => Uri.decodeComponent(s))
      .toList();
}

/// Coerce a decoded-JSON value into a string-keyed map — brand/social
/// entries may arrive as _Map<String,dynamic> or bare Maps.
Map<String, dynamic> _stringKeyedMap(Object? value) {
  if (value is! Map) return const {};
  return value.map((k, v) => MapEntry(k.toString(), v));
}
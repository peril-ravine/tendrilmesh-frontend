library tendrilmesh_shared.domain.entities;

import 'section.dart';
import 'page_meta.dart';
import 'page_seo.dart';

/// Page entity
class Page {
  final String slug;
  final String title;
  final String route;
  final PageMeta? meta;
  final PageSeo? seo;
  final List<Section> sections;

  /// Dynamic content binding for pattern routes (e.g. `/blog/:slug`).
  /// Shape: `{collection: 'blog', param: 'slug'}` — the frontend fetches
  /// `/content/{collection}/{paramValue}` and injects it as `content.item`.
  final Map<String, dynamic>? dynamicSource;

  /// Dashboard widget scope for cockpit pages. Shape:
  /// `{categories: ['content', ...], widgets: ['profile', ...]}` —
  /// restricts which `site.dashboard.apps` load on this page, enabling
  /// nested cockpits (a cockpit showing a subset of widgets).
  final Map<String, dynamic>? dashboardScope;

  Page({
    required this.slug,
    required this.title,
    required this.route,
    this.meta,
    this.seo,
    required this.sections,
    this.dynamicSource,
    this.dashboardScope,
  });

  factory Page.fromJson(Map<String, dynamic> json) {
    return Page(
      slug: json['slug'] as String,
      title: json['title'] as String,
      route: json['route'] as String,
      meta: json['meta'] != null
          ? PageMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
      seo: json['seo'] != null
          ? PageSeo.fromJson(json['seo'] as Map<String, dynamic>)
          : null,
      sections: (json['sections'] as List<dynamic>?)
              ?.map((e) => Section.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      dynamicSource: json['dynamic'] is Map
          ? (json['dynamic'] as Map).cast<String, dynamic>()
          : null,
      dashboardScope: json['dashboardScope'] is Map
          ? (json['dashboardScope'] as Map).cast<String, dynamic>()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'slug': slug,
      'title': title,
      'route': route,
      if (meta != null) 'meta': meta!.toJson(),
      if (seo != null) 'seo': seo!.toJson(),
      'sections': sections.map((m) => m.toJson()).toList(),
      if (dynamicSource != null) 'dynamic': dynamicSource,
      if (dashboardScope != null) 'dashboardScope': dashboardScope,
    };
  }
}

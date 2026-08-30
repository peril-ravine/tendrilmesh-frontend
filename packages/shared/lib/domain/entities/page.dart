library trellis_shared.domain.entities;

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

  Page({
    required this.slug,
    required this.title,
    required this.route,
    this.meta,
    this.seo,
    required this.sections,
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
    };
  }
}

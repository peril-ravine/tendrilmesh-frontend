library tendrilmesh_shared.domain.entities;

/// Page metadata for SEO
class PageMeta {
  final String? description;
  final String? keywords;

  PageMeta({
    this.description,
    this.keywords,
  });

  factory PageMeta.fromJson(Map<String, dynamic> json) {
    return PageMeta(
      description: json['description'] as String?,
      keywords: json['keywords'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (description != null) 'description': description,
      if (keywords != null) 'keywords': keywords,
    };
  }
}

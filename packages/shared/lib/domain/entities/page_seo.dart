library tendrilmesh_shared.domain.entities;

/// Page SEO metadata for search engine optimization
class PageSeo {
  final String? ogTitle;
  final String? ogDescription;
  final String? ogImage;
  final String? ogType;
  final String? twitterCard;
  final String? robots;
  final String? canonical;

  PageSeo({
    this.ogTitle,
    this.ogDescription,
    this.ogImage,
    this.ogType,
    this.twitterCard,
    this.robots,
    this.canonical,
  });

  factory PageSeo.fromJson(Map<String, dynamic> json) {
    return PageSeo(
      ogTitle: json['ogTitle'] as String?,
      ogDescription: json['ogDescription'] as String?,
      ogImage: json['ogImage'] as String?,
      ogType: json['ogType'] as String?,
      twitterCard: json['twitterCard'] as String?,
      robots: json['robots'] as String?,
      canonical: json['canonical'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (ogTitle != null) 'ogTitle': ogTitle,
      if (ogDescription != null) 'ogDescription': ogDescription,
      if (ogImage != null) 'ogImage': ogImage,
      if (ogType != null) 'ogType': ogType,
      if (twitterCard != null) 'twitterCard': twitterCard,
      if (robots != null) 'robots': robots,
      if (canonical != null) 'canonical': canonical,
    };
  }
}

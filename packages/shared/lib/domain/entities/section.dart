library trellis_shared.domain.entities;

/// Section entity
class Section {
  final String id;
  final SectionType type;
  final Map<String, dynamic> config;
  final dynamic content;
  final Map<String, dynamic>? styles;

  Section({
    required this.id,
    required this.type,
    required this.config,
    required this.content,
    this.styles,
  });

  factory Section.fromJson(Map<String, dynamic> json) {
    return Section(
      id: json['id'] as String,
      type: SectionType.fromString(json['type'] as String),
      config: json['config'] as Map<String, dynamic>? ?? {},
      content: json['content'],
      styles: json['styles'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString(),
      'config': config,
      'content': content,
      if (styles != null) 'styles': styles,
    };
  }
}

/// Section type enum
enum SectionType {
  hero,
  header,
  navigation,
  body,
  sidebar,
  footer,
  div3d,
  div3dControlBar,
  animatedHero,
  showcaseGalleries,
  priceTiers,
  // Media & showcase
  masonryGallery,
  memberCards,
  eventTimeline,
  mediaModal,
  // Commercial & data
  searchBar,
  productGrid,
  businessInfo,
  tabbedContent,
  // Interactive
  audioPlayer,
  tourDates,
  newsletterForm,
  videoEmbed,
  // Trust & content
  serviceMenu,
  testimonialsGrid,
  ctaBlock,
  // System
  featureMatrix,
  statsCounter,
  accordionFAQ,
  alertBanner,
  unknown;

  static SectionType fromString(String value) {
    return SectionType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SectionType.unknown,
    );
  }

  @override
  String toString() {
    return name;
  }
}

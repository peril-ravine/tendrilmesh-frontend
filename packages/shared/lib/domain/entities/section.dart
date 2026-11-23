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
      config: _asStringKeyedMap(json['config']) ?? {},
      content: json['content'] is Map
          ? (json['content'] as Map).cast<String, dynamic>()
          : <String, dynamic>{},
      styles: _asStringKeyedMap(json['styles']),
    );
  }

  /// Site definitions sometimes carry `[]` where an object was intended;
  /// treat any non-Map value as absent instead of crashing the parse.
  static Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
    if (value is Map) {
      return value.cast<String, dynamic>();
    }
    return null;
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

  /// Return a copy with selected fields replaced. Used to hand renderers a
  /// section whose styles/content have had design tokens resolved.
  Section copyWith({
    String? id,
    SectionType? type,
    Map<String, dynamic>? config,
    dynamic content,
    Map<String, dynamic>? styles,
  }) {
    return Section(
      id: id ?? this.id,
      type: type ?? this.type,
      config: config ?? this.config,
      content: content ?? this.content,
      styles: styles ?? this.styles,
    );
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
  div2d,
  div2dControlBar,
  cockpit,
  cockpitControlBar,
  opaControlBar,
  opa,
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
  blogList,
  contactForm,
  postDetail,
  comments,
  fanJoin,
  commercePanel,
  donationForm,
  waveformPlayer,
  trackList,
  timelineFeed,
  cartPanel,
  feedList,
  seriesDetail,
  seriesList,
  projectDetail,
  bioPage,
  villageScene,
  villageMap,
  villageJournal,
  villageGateway,
  villageStats,
  nodeShowcase,
  networkStats,
  socialOnboarding,
  socialFeed,
  socialBulletin,
  socialMarket,
  socialDirectory,
  socialCommunities,
  socialProfile,
  socialCommunity,
  socialChat,
  bookingPicker,
  bookingManage,
  processSteps,
  referralBoard,
  template,
  clientAppointments,
  clientIntake,
  clientProfile,
  clientNotifications,
  clientDocuments,
  // Interactive page primitives (five-site rubric)
  blockGrid,
  sparkline,
  productConfigurator,
  retroDesktop,
  countdown,
  uiKit,
  readingProgress,
  paywall,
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

library trellis_shared.presentation.section_registry;

import 'package:web/web.dart';
import '../domain/entities/section.dart';
import '../domain/value_objects/design_tokens.dart';
import '../application/services/style_resolver.dart';
import 'sections.dart';

final Map<String, Map<String, dynamic>> availableSections = {
  'hero': {'category': 'Frontend', 'renderer': renderHeroSection},
  'header': {'category': 'Frontend', 'renderer': renderHeaderSection},
  'body': {'category': 'Frontend', 'renderer': renderBodySection},
  'footer': {'category': 'Frontend', 'renderer': renderFooterSection},
  'animatedHero': {
    'category': 'Frontend',
    'renderer': renderAnimatedHeroSection
  },
  'showcaseGalleries': {
    'category': 'Frontend',
    'renderer': renderShowcaseGalleriesSection
  },
  'priceTiers': {'category': 'Frontend', 'renderer': renderPriceTiersSection},
  'div3d': {'category': 'Dashboard', 'renderer': renderDiv3DSection},
  'div3dControlBar': {
    'category': 'Dashboard',
    'renderer': renderDiv3DControlBarSection
  },
  'div2d': {'category': 'Dashboard', 'renderer': renderDiv2DSection},
  'div2dControlBar': {
    'category': 'Dashboard',
    'renderer': renderDiv2DControlBarSection
  },
  'cockpit': {'category': 'Dashboard', 'renderer': renderCockpitSection},
  'cockpitControlBar': {
    'category': 'Dashboard',
    'renderer': renderCockpitControlBarSection
  },
  'opa': {'category': 'Dashboard', 'renderer': renderOpaSection},
  'opaControlBar': {
    'category': 'Dashboard',
    'renderer': renderOpaControlBarSection
  },
  'masonryGallery': {
    'category': 'Frontend',
    'renderer': renderMasonryGallerySection
  },
  'memberCards': {'category': 'Frontend', 'renderer': renderMemberCardsSection},
  'eventTimeline': {
    'category': 'Frontend',
    'renderer': renderEventTimelineSection
  },
  'mediaModal': {'category': 'Frontend', 'renderer': renderMediaModalSection},
  'searchBar': {'category': 'Frontend', 'renderer': renderSearchBarSection},
  'productGrid': {'category': 'Frontend', 'renderer': renderProductGridSection},
  'businessInfo': {
    'category': 'Frontend',
    'renderer': renderBusinessInfoSection
  },
  'tabbedContent': {
    'category': 'Frontend',
    'renderer': renderTabbedContentSection
  },
  'audioPlayer': {'category': 'Frontend', 'renderer': renderAudioPlayerSection},
  'tourDates': {'category': 'Frontend', 'renderer': renderTourDatesSection},
  'newsletterForm': {
    'category': 'Frontend',
    'renderer': renderNewsletterFormSection
  },
  'videoEmbed': {'category': 'Frontend', 'renderer': renderVideoEmbedSection},
  'serviceMenu': {'category': 'Frontend', 'renderer': renderServiceMenuSection},
  'testimonialsGrid': {
    'category': 'Frontend',
    'renderer': renderTestimonialsGridSection
  },
  'ctaBlock': {'category': 'Frontend', 'renderer': renderCtaBlockSection},
  'featureMatrix': {
    'category': 'Frontend',
    'renderer': renderFeatureMatrixSection
  },
  'processSteps': {
    'category': 'Frontend',
    'renderer': renderProcessStepsSection
  },
  'statsCounter': {
    'category': 'Frontend',
    'renderer': renderStatsCounterSection
  },
  'accordionFAQ': {
    'category': 'Frontend',
    'renderer': renderAccordionFAQSection
  },
  'alertBanner': {'category': 'Frontend', 'renderer': renderAlertBannerSection},
  'blogList': {'category': 'Frontend', 'renderer': renderBlogListSection},
  'contactForm': {
    'category': 'Frontend',
    'renderer': renderContactFormSection
  },
  'postDetail': {
    'category': 'Frontend',
    'renderer': renderPostDetailSection
  },
  'comments': {
    'category': 'Frontend',
    'renderer': renderCommentsSection
  },
  'fanJoin': {
    'category': 'Frontend',
    'renderer': renderFanJoinSection
  },
  'commercePanel': {
    'category': 'Frontend',
    'renderer': renderCommercePanelSection
  },
  'donationForm': {
    'category': 'Frontend',
    'renderer': renderDonationFormSection
  },
  'waveformPlayer': {
    'category': 'Frontend',
    'renderer': renderWaveformPlayerSection
  },
  'trackList': {
    'category': 'Frontend',
    'renderer': renderTrackListSection
  },
  'timelineFeed': {
    'category': 'Frontend',
    'renderer': renderTimelineFeedSection
  },
  'cartPanel': {
    'category': 'Frontend',
    'renderer': renderCartPanelSection
  },
  'feedList': {
    'category': 'Frontend',
    'renderer': renderFeedListSection
  },
  'seriesDetail': {
    'category': 'Frontend',
    'renderer': renderSeriesDetailSection
  },
  'projectDetail': {
    'category': 'Frontend',
    'renderer': renderProjectDetailSection
  },
  'seriesList': {
    'category': 'Frontend',
    'renderer': renderSeriesListSection
  },
  'bioPage': {
    'category': 'Frontend',
    'renderer': renderBioPageSection
  },
  'villageScene': {
    'category': 'Frontend',
    'renderer': renderVillageSceneSection
  },
  'villageMap': {
    'category': 'Frontend',
    'renderer': renderVillageMapSection
  },
  'villageJournal': {
    'category': 'Frontend',
    'renderer': renderVillageJournalSection
  },
  'socialFeed': {
    'category': 'Frontend',
    'renderer': renderSocialFeedSection
  },
  'socialOnboarding': {
    'category': 'Frontend',
    'renderer': renderSocialOnboardingSection
  },
  'socialDirectory': {
    'category': 'Frontend',
    'renderer': renderSocialDirectorySection
  },
  'socialCommunities': {
    'category': 'Frontend',
    'renderer': renderSocialCommunitiesSection
  },
  'socialProfile': {
    'category': 'Frontend',
    'renderer': renderSocialProfileSection
  },
  'socialCommunity': {
    'category': 'Frontend',
    'renderer': renderSocialCommunitySection
  },
  'socialBulletin': {
    'category': 'Frontend',
    'renderer': renderSocialBulletinSection
  },
  'socialMarket': {
    'category': 'Frontend',
    'renderer': renderSocialMarketSection
  },
  'socialChat': {
    'category': 'Frontend',
    'renderer': renderSocialChatSection
  },
  'villageGateway': {
    'category': 'Frontend',
    'renderer': renderVillageGatewaySection
  },
  'villageStats': {
    'category': 'Frontend',
    'renderer': renderVillageStatsSection
  },
  'referralBoard': {
    'category': 'Frontend',
    'renderer': renderReferralBoardSection
  },
  'nodeShowcase': {
    'category': 'Frontend',
    'renderer': renderNodeShowcaseSection
  },
  'networkStats': {
    'category': 'Frontend',
    'renderer': renderNetworkStatsSection
  },
  'countdown': {
    'category': 'Frontend',
    'renderer': renderCountdownSection
  },
  'bookingPicker': {
    'category': 'Booking',
    'renderer': renderBookingPickerSection
  },
  'bookingManage': {
    'category': 'Booking',
    'renderer': renderBookingManageSection
  },
  'clientAppointments': {
    'category': 'Booking',
    'renderer': renderClientAppointmentsSection
  },
  'clientIntake': {
    'category': 'Booking',
    'renderer': renderClientIntakeSection
  },
  'clientProfile': {
    'category': 'Booking',
    'renderer': renderClientProfileSection
  },
  'clientNotifications': {
    'category': 'Booking',
    'renderer': renderClientNotificationsSection
  },
  'clientDocuments': {
    'category': 'Booking',
    'renderer': renderClientDocumentsSection
  },
  'template': {'category': 'Frontend', 'renderer': renderTemplateSection},
  'blockGrid': {'category': 'Frontend', 'renderer': renderBlockGridSection},
  'sparkline': {'category': 'Frontend', 'renderer': renderSparklineSection},
  'productConfigurator': {
    'category': 'Frontend',
    'renderer': renderProductConfiguratorSection
  },
  'retroDesktop': {
    'category': 'Frontend',
    'renderer': renderRetroDesktopSection
  },
  'uiKit': {'category': 'Frontend', 'renderer': renderUiKitSection},
  'readingProgress': {
    'category': 'Frontend',
    'renderer': renderReadingProgressSection
  },
  'paywall': {'category': 'Frontend', 'renderer': renderPaywallSection},
};

/// Section registry for creating UI components
class SectionRegistry {
  final Map<String, SectionRenderer> _renderers = {};
  DesignTokens? _designTokens;
  StyleResolver? _styleResolver;

  /// Set design tokens for style resolution
  void setDesignTokens(DesignTokens designTokens) {
    _designTokens = designTokens;
    _styleResolver = StyleResolver(designTokens: designTokens);
  }

  /// Register all available sections
  int registerAllSections([String cat = 'Any']) {
    var count = 0;
    availableSections.forEach((key, value) {
      if (value['category'] == cat || cat == 'Any') {
        _registerSection(key, value['renderer'] as SectionRenderer);
        count++;
      }
    });
    return count;
  }

  /// Register a section renderers
  void _registerSection(String type, SectionRenderer renderer) {
    _renderers[type] = renderer;
  }

  /// Create a section element.
  ///
  /// Design tokens are resolved centrally here so every renderer receives real
  /// CSS: `section.styles` values (dotted `tokens.*` refs and bare token keys
  /// like `paddingY: "lg"`) are resolved, and `tokens.*` references embedded in
  /// string `content` (raw HTML) are rewritten.
  Element createSection(section) {
    final renderer = _renderers[section.type.toString()];
    if (renderer == null) {
      return _createFallbackSection(section);
    }
    return renderer(_resolveSection(section), _designTokens);
  }

  /// Return a copy of [section] with design tokens resolved in its styles and
  /// (string) content. No-op when no resolver/tokens are configured.
  Section _resolveSection(Section section) {
    final resolver = _styleResolver;
    if (resolver == null) {
      return section;
    }

    final resolvedStyles = section.styles == null
        ? null
        : resolver.resolveSectionStyles(section.styles);

    final content = section.content;
    final resolvedContent =
        content is String ? resolver.resolveContentTokens(content) : content;

    return section.copyWith(
      styles: resolvedStyles,
      content: resolvedContent,
    );
  }

  /// Fallback section for unknown types
  Element _createFallbackSection(section) {
    final div = document.createElement('div');
    div.className = 'section-fallback';
    (div as HTMLElement).textContent = 'Unknown section: ${section.type}';
    return div;
  }
}

/// Type alias for section renderer function
typedef SectionRenderer = Element Function(
    Section section, DesignTokens? designTokens);

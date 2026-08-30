library trellis_shared.presentation.section_registry;

import 'package:web/web.dart';
import '../domain/entities/section.dart';
import '../domain/value_objects/design_tokens.dart';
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
  'statsCounter': {
    'category': 'Frontend',
    'renderer': renderStatsCounterSection
  },
  'accordionFAQ': {
    'category': 'Frontend',
    'renderer': renderAccordionFAQSection
  },
  'alertBanner': {'category': 'Frontend', 'renderer': renderAlertBannerSection},
};

/// Section registry for creating UI components
class SectionRegistry {
  final Map<String, SectionRenderer> _renderers = {};
  DesignTokens? _designTokens;

  /// Set design tokens for style resolution
  void setDesignTokens(DesignTokens designTokens) {
    _designTokens = designTokens;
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

  /// Create a section element
  Element createSection(section) {
    final renderer = _renderers[section.type.toString()];
    if (renderer == null) {
      return _createFallbackSection(section);
    }
    return renderer(section, _designTokens);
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

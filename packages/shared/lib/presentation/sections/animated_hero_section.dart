library trellis_shared.presentation.sections.animated_hero;

import 'dart:js_interop';
import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/logger.dart';
import '../components/canvas_engines/canvas_engine.dart';
import '../components/canvas_engines/canvas_engine_registry.dart';
import '../../widgets/widget_lifecycle.dart';

/// Shell structural renderer container hosting configurable animation systems
Element renderAnimatedHeroSection(Section section, DesignTokens? designTokens) {
  TrellisLogger.info(
      'Mounting abstract animated hero shell section: ${section.id}');

  final container = document.createElement('div');
  container.className = 'animated-hero-section';

  final config = section.config;
  final styles = section.styles;
  final containerElement = container as HTMLElement;

  containerElement.style.position = 'relative';
  containerElement.style.overflow = 'hidden';
  containerElement.style.width = '100%';

  if (styles != null) {
    if (styles['paddingY'] != null) {
      containerElement.style.paddingTop = styles['paddingY'] as String;
      containerElement.style.paddingBottom = styles['paddingY'] as String;
    }
    if (styles['align'] != null) {
      containerElement.style.textAlign = styles['align'] as String;
    }
    if (styles['minHeight'] != null) {
      containerElement.style.minHeight = styles['minHeight'] as String;
    } else {
      containerElement.style.minHeight = '550px';
    }
  } else {
    containerElement.style.minHeight = '550px';
  }

  // Generate Core Infrastructure Web Canvas Element
  final canvas = document.createElement('canvas') as HTMLCanvasElement;
  canvas.style.position = 'absolute';
  canvas.style.top = '0';
  canvas.style.left = '0';
  canvas.style.width = '100%';
  canvas.style.height = '100%';
  canvas.style.zIndex = '1';
  container.appendChild(canvas);

  // Layout Text Copy Elements Layer Overlay
  final contentOverlay = document.createElement('div') as HTMLElement;
  contentOverlay.className = 'hero-content-overlay';
  contentOverlay.style.position = 'relative';
  contentOverlay.style.zIndex = '2';
  contentOverlay.style.pointerEvents = 'none';

  final content = section.content;
  if (content is Map) {
    if (content['heading'] != null) {
      final h1 = document.createElement('h1');
      h1.textContent = content['heading'].toString();
      contentOverlay.appendChild(h1);
    }
    if (content['subheading'] != null) {
      final p = document.createElement('p');
      p.textContent = content['subheading'].toString();
      contentOverlay.appendChild(p);
    }
  }
  container.appendChild(contentOverlay);

  // Establish shared background layout parameters
  final themeConfig = config['theme'] as Map? ?? {};
  final String bgRef = themeConfig['background']?.toString() ?? '';
  String bgColor = 'var(--color-background)';
  if (bgRef.startsWith('tokens.colors.') &&
      designTokens != null) {
    bgColor = designTokens.colors[bgRef.replaceFirst('tokens.colors.', '')] ??
        'var(--color-background)';
  }
  containerElement.style.backgroundColor = bgColor;

  // Resolve engine mapping through pluggable abstraction layer registry hubs
  final String engineTargetKey =
      config['engine']?.toString() ?? 'procedural-tree';
  final CanvasEngine? runningEngine =
      CanvasEngineRegistry.createEngine(engineTargetKey);

  if (runningEngine != null) {
    void handleResize() {
      canvas.width = containerElement.offsetWidth;
      final measuredHeight = containerElement.offsetHeight;
      canvas.height = measuredHeight > 0 ? measuredHeight : 550;
    }

    // Canvas size initialization execution sequence profiles
    handleResize();
    window.setTimeout((() => handleResize()).toJS, 40.toJS);
    void onResize(Event _) => handleResize();
    window.addEventListener('resize', onResize.toJS);
    onWidgetRemoved(containerElement, () {
      window.removeEventListener('resize', onResize.toJS);
    });

    // Initialize the decoupled engine strategy routine
    runningEngine.initialize(
      canvas: canvas,
      config: config,
      designTokens: designTokens,
      backgroundColor: bgColor,
    );
  } else {
    TrellisLogger.warn(
        'Requested canvas engine "$engineTargetKey" was not discovered in components registry mappings.');
  }

  return container;
}

library tendrilmesh_shared.application.services;

import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/logger.dart';

/// Service for resolving style tokens and applying styles
class StyleResolver {
  final DesignTokens designTokens;

  StyleResolver({required this.designTokens});

  /// Resolve a token reference to its actual value
  /// Example: "tokens.colors.primary" -> "#0f5257"
  String resolveToken(String tokenRef, [String fallback = '']) {
    if (!tokenRef.startsWith('tokens.')) {
      return tokenRef;
    }

    final parts = tokenRef.split('.');
    if (parts.length < 3) {
      TendrilMeshLogger.warn('Invalid token reference: $tokenRef');
      return fallback;
    }

    final category = parts[1];
    final key = parts[2];

    String? value;
    switch (category) {
      case 'colors':
        value = designTokens.getColor(key, fallback);
        break;
      case 'typography':
        value = designTokens.getTypography(key, fallback);
        break;
      case 'spacing':
        value = designTokens.getSpacing(key, fallback);
        break;
      case 'borderRadius':
        value = designTokens.getBorderRadius(key, fallback);
        break;
      default:
        TendrilMeshLogger.warn('Unknown token category: $category in $tokenRef');
        return fallback;
    }

    if (value.isEmpty) {
      TendrilMeshLogger.warn('Token not found: $tokenRef, using fallback: $fallback');
    }

    return value.isEmpty ? fallback : value;
  }

  /// Resolve all style values in a styles map
  Map<String, String> resolveStyles(Map<String, dynamic>? styles) {
    if (styles == null || styles.isEmpty) {
      return {};
    }

    final resolved = <String, String>{};

    styles.forEach((key, value) {
      if (value is String) {
        resolved[key] = resolveToken(value);
      } else if (value != null) {
        resolved[key] = value.toString();
      }
    });

    return resolved;
  }

  /// Resolve a single section-style value to real CSS, aware of the property
  /// it belongs to. Handles three input conventions:
  ///
  ///  1. Dotted token refs (`tokens.colors.surface`) → delegated to
  ///     [resolveToken].
  ///  2. Bare token *keys* mapped by property to the right category — e.g.
  ///     `paddingY: "lg"` → the `spacing.lg` value, `backgroundColor: "surface"`
  ///     → the `colors.surface` value. Only applied when the key actually
  ///     exists in that category.
  ///  3. Anything else (already-valid CSS like `textAlign: "center"`,
  ///     `minHeight: "60vh"`, a literal hex) → returned unchanged.
  String resolveStyleValue(String property, String value) {
    // 1. Dotted token reference.
    if (value.startsWith('tokens.')) {
      return resolveToken(value, value);
    }

    // 2. Property-aware bare-key mapping.
    final category = _categoryForProperty(property);
    if (category != null) {
      final mapped = _lookup(category, value);
      if (mapped.isNotEmpty) {
        return mapped;
      }
    }

    // 3. Passthrough — already valid CSS or a value we don't map.
    return value;
  }

  /// Resolve every value in a section `styles` map via [resolveStyleValue].
  Map<String, String> resolveSectionStyles(Map<String, dynamic>? styles) {
    if (styles == null || styles.isEmpty) {
      return {};
    }

    final resolved = <String, String>{};
    styles.forEach((key, value) {
      if (value is String) {
        resolved[key] = resolveStyleValue(key, value);
      } else if (value != null) {
        resolved[key] = value.toString();
      }
    });
    return resolved;
  }

  /// Replace any embedded `tokens.<category>.<key>` references inside a raw
  /// string (e.g. inline HTML `content`) with their resolved values. Leaves the
  /// rest of the string untouched.
  String resolveContentTokens(String content) {
    if (!content.contains('tokens.')) {
      return content;
    }
    final pattern = RegExp(r'tokens\.(colors|typography|spacing|borderRadius)\.([A-Za-z0-9_-]+)');
    return content.replaceAllMapped(pattern, (match) {
      final category = match.group(1)!;
      final key = match.group(2)!;
      final resolved = _lookup(category, key);
      // Keep the original reference if it can't be resolved.
      return resolved.isEmpty ? match.group(0)! : resolved;
    });
  }

  /// Map a section-style property name to the token category its bare values
  /// should be looked up in, or null if the property is not token-backed.
  String? _categoryForProperty(String property) {
    switch (property) {
      case 'paddingY':
      case 'paddingX':
      case 'padding':
      case 'marginY':
      case 'marginX':
      case 'margin':
      case 'gap':
        return 'spacing';
      case 'borderRadius':
      case 'cardRounding':
        return 'borderRadius';
      case 'backgroundColor':
      case 'textColor':
      case 'color':
      case 'overlayColor':
        return 'colors';
      default:
        return null;
    }
  }

  /// Look up a bare key in a token category. Returns '' when absent.
  String _lookup(String category, String key) {
    switch (category) {
      case 'colors':
        return designTokens.getColor(key);
      case 'typography':
        return designTokens.getTypography(key);
      case 'spacing':
        return designTokens.getSpacing(key);
      case 'borderRadius':
        return designTokens.getBorderRadius(key);
      default:
        return '';
    }
  }

  /// Generate CSS class name from style properties
  String generateClassName(Map<String, String> styles) {
    final classes = <String>[];

    styles.forEach((key, value) {
      final className = _styleToClassName(key, value);
      if (className.isNotEmpty) {
        classes.add(className);
      }
    });

    return classes.join(' ');
  }

  /// Convert a style property to a CSS class name
  String _styleToClassName(String property, String value) {
    switch (property) {
      case 'backgroundColor':
        return 'bg-${_sanitizeValue(value)}';
      case 'textColor':
        return 'text-${_sanitizeValue(value)}';
      case 'paddingY':
        return 'padding-y-${_sanitizeValue(value)}';
      case 'paddingX':
        return 'padding-x-${_sanitizeValue(value)}';
      case 'padding':
        return 'padding-${_sanitizeValue(value)}';
      case 'marginY':
        return 'margin-y-${_sanitizeValue(value)}';
      case 'marginX':
        return 'margin-x-${_sanitizeValue(value)}';
      case 'margin':
        return 'margin-${_sanitizeValue(value)}';
      case 'borderRadius':
        return 'rounded-${_sanitizeValue(value)}';
      case 'cardRounding':
        return 'rounded-${_sanitizeValue(value)}';
      case 'textAlign':
        return 'text-${value}';
      case 'align':
        return 'text-${value}';
      case 'gap':
        return 'gap-${_sanitizeValue(value)}';
      default:
        return '';
    }
  }

  /// Sanitize a value for use in CSS class names
  String _sanitizeValue(String value) {
    // Remove special characters and convert to lowercase
    return value.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toLowerCase();
  }
}

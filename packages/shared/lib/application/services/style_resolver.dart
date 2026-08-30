library trellis_shared.application.services;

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
      TrellisLogger.warn('Invalid token reference: $tokenRef');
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
        TrellisLogger.warn('Unknown token category: $category in $tokenRef');
        return fallback;
    }

    if (value.isEmpty) {
      TrellisLogger.warn('Token not found: $tokenRef, using fallback: $fallback');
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

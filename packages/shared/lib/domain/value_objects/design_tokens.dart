library tendrilmesh_shared.domain.value_objects;

/// Design tokens value object for styling
class DesignTokens {
  final Map<String, String> colors;
  final Map<String, String> typography;
  final Map<String, String> spacing;
  final Map<String, String> borderRadius;

  DesignTokens({
    required this.colors,
    required this.typography,
    required this.spacing,
    required this.borderRadius,
  });

  factory DesignTokens.fromJson(Map<String, dynamic> json) {
    final colorsData = json['colors'] as Map<String, dynamic>?;
    final typographyData = json['typography'] as Map<String, dynamic>?;
    final spacingData = json['spacing'] as Map<String, dynamic>?;
    final borderRadiusData = json['borderRadius'] as Map<String, dynamic>?;

    Map<String, String> colorsMap = {};
    if (colorsData != null) {
      colorsData.forEach((key, value) {
        colorsMap[key.toString()] = value.toString();
      });
    }

    Map<String, String> typographyMap = {};
    if (typographyData != null) {
      typographyData.forEach((key, value) {
        typographyMap[key.toString()] = value.toString();
      });
    }

    Map<String, String> spacingMap = {};
    if (spacingData != null) {
      spacingData.forEach((key, value) {
        spacingMap[key.toString()] = value.toString();
      });
    }

    Map<String, String> borderRadiusMap = {};
    if (borderRadiusData != null) {
      borderRadiusData.forEach((key, value) {
        borderRadiusMap[key.toString()] = value.toString();
      });
    }

    return DesignTokens(
      colors: colorsMap,
      typography: typographyMap,
      spacing: spacingMap,
      borderRadius: borderRadiusMap,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'colors': colors,
      'typography': typography,
      'spacing': spacing,
      'borderRadius': borderRadius,
    };
  }

  /// Get a color token value with fallback
  String getColor(String key, [String fallback = '']) {
    return colors[key] ?? fallback;
  }

  /// Get a typography token value with fallback
  String getTypography(String key, [String fallback = '']) {
    return typography[key] ?? fallback;
  }

  /// Get a spacing token value with fallback
  String getSpacing(String key, [String fallback = '']) {
    return spacing[key] ?? fallback;
  }

  /// Get a border radius token value with fallback
  String getBorderRadius(String key, [String fallback = '']) {
    return borderRadius[key] ?? fallback;
  }
}

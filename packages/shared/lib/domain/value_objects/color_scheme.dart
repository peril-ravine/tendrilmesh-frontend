library tendrilmesh_shared.domain.value_objects;

/// Color scheme value object
class ColorScheme {
  final String primary;
  final String secondary;
  final String background;

  ColorScheme({
    required this.primary,
    required this.secondary,
    required this.background,
  });

  factory ColorScheme.fromJson(Map<String, dynamic> json) {
    return ColorScheme(
      primary: json['primary'] as String? ?? '#0066cc',
      secondary: json['secondary'] as String? ?? '#333333',
      background: json['background'] as String? ?? '#ffffff',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'primary': primary,
      'secondary': secondary,
      'background': background,
    };
  }
}

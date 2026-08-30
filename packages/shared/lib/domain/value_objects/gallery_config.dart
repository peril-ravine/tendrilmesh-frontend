library trellis_shared.domain.value_objects;

/// Gallery configuration value object
class GalleryConfig {
  final String gridType;
  final int columns;
  final String gap;
  final String aspectRatio;

  GalleryConfig({
    required this.gridType,
    required this.columns,
    required this.gap,
    required this.aspectRatio,
  });

  factory GalleryConfig.fromJson(Map<String, dynamic> json) {
    return GalleryConfig(
      gridType: json['gridType'] as String? ?? 'masonry',
      columns: json['columns'] as int? ?? 3,
      gap: json['gap'] as String? ?? '1rem',
      aspectRatio: json['aspectRatio'] as String? ?? 'auto',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gridType': gridType,
      'columns': columns,
      'gap': gap,
      'aspectRatio': aspectRatio,
    };
  }
}

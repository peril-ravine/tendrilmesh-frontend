library trellis_shared.domain.value_objects;

/// Media item value object
class MediaItem {
  final String imageUrl;
  final String aspectRatio;
  final Map<String, dynamic> metadata;

  MediaItem({
    required this.imageUrl,
    required this.aspectRatio,
    required this.metadata,
  });

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    return MediaItem(
      imageUrl: json['imageUrl'] as String? ?? '',
      aspectRatio: json['aspectRatio'] as String? ?? '16:9',
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imageUrl': imageUrl,
      'aspectRatio': aspectRatio,
      'metadata': metadata,
    };
  }
}

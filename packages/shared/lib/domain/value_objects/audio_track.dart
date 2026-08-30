library trellis_shared.domain.value_objects;

/// Audio track value object
class AudioTrack {
  final String duration;
  final String playState;
  final Map<String, dynamic> metadata;

  AudioTrack({
    required this.duration,
    required this.playState,
    required this.metadata,
  });

  factory AudioTrack.fromJson(Map<String, dynamic> json) {
    return AudioTrack(
      duration: json['duration'] as String? ?? '',
      playState: json['playState'] as String? ?? 'stopped',
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'duration': duration,
      'playState': playState,
      'metadata': metadata,
    };
  }
}

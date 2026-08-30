library trellis_shared.domain.value_objects;

/// Service treatment value object
class ServiceTreatment {
  final String duration;
  final String pricing;
  final String description;

  ServiceTreatment({
    required this.duration,
    required this.pricing,
    required this.description,
  });

  factory ServiceTreatment.fromJson(Map<String, dynamic> json) {
    return ServiceTreatment(
      duration: json['duration'] as String? ?? '',
      pricing: json['pricing'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'duration': duration,
      'pricing': pricing,
      'description': description,
    };
  }
}

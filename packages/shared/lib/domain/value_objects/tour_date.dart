library tendrilmesh_shared.domain.value_objects;

/// Tour date value object
class TourDate {
  final String venue;
  final String city;
  final String ticketUrl;

  TourDate({
    required this.venue,
    required this.city,
    required this.ticketUrl,
  });

  factory TourDate.fromJson(Map<String, dynamic> json) {
    return TourDate(
      venue: json['venue'] as String? ?? '',
      city: json['city'] as String? ?? '',
      ticketUrl: json['ticketUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'venue': venue,
      'city': city,
      'ticketUrl': ticketUrl,
    };
  }
}

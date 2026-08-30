library trellis_shared.domain.value_objects;

/// Event schedule value object
class EventSchedule {
  final String date;
  final String venue;
  final String ticketUrl;

  EventSchedule({
    required this.date,
    required this.venue,
    required this.ticketUrl,
  });

  factory EventSchedule.fromJson(Map<String, dynamic> json) {
    return EventSchedule(
      date: json['date'] as String? ?? '',
      venue: json['venue'] as String? ?? '',
      ticketUrl: json['ticketUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'venue': venue,
      'ticketUrl': ticketUrl,
    };
  }
}

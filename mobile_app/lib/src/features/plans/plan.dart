class Plan {
  const Plan({
    required this.id,
    required this.title,
    required this.venue,
    required this.startsAt,
    this.eventId,
  });

  final String id;
  final String title;
  final String venue;
  final DateTime startsAt;
  final String? eventId;

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'venue': venue,
        'startsAt': startsAt.toUtc().toIso8601String(),
        'eventId': eventId,
      };

  factory Plan.fromJson(Map<String, dynamic> json) => Plan(
        id: json['id'] as String,
        title: json['title'] as String,
        venue: json['venue'] as String,
        startsAt: DateTime.parse(json['startsAt'] as String).toLocal(),
        eventId: json['eventId'] as String?,
      );

  Plan copyWith({String? title, String? venue, DateTime? startsAt}) {
    return Plan(
      id: id,
      title: title ?? this.title,
      venue: venue ?? this.venue,
      startsAt: startsAt ?? this.startsAt,
      eventId: eventId,
    );
  }
}

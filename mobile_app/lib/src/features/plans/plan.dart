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

class Event {
  const Event({
    required this.id,
    required this.title,
    required this.category,
    required this.venue,
    required this.startsAt,
    required this.description,
  });

  final String id;
  final String title;
  final String category;
  final String venue;
  final DateTime startsAt;
  final String description;

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        venue: json['venue'] as String,
        startsAt: DateTime.parse(json['startsAt'] as String).toLocal(),
        description: json['description'] as String,
      );
}

final sampleEvents = <Event>[
  Event(
    id: 'event-1',
    title: 'Open-air film night',
    category: 'Film',
    venue: 'Town Hall Gardens',
    startsAt: DateTime(2026, 12, 12, 18),
    description: 'A relaxed evening screening under the open sky.',
  ),
  Event(
    id: 'event-2',
    title: 'Weekend makers market',
    category: 'Community',
    venue: 'Riverside Market',
    startsAt: DateTime(2026, 12, 13, 10),
    description: 'Browse local crafts, food stalls, and live music.',
  ),
  Event(
    id: 'event-3',
    title: 'Acoustic music session',
    category: 'Music',
    venue: 'The Courtyard',
    startsAt: DateTime(2026, 12, 16, 19),
    description: 'Local artists perform an intimate acoustic set.',
  ),
];

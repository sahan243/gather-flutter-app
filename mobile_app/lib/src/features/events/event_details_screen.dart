import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_theme.dart';
import '../plans/plan.dart';
import '../plans/plans_controller.dart';
import 'event.dart';

class EventDetailsScreen extends ConsumerWidget {
  const EventDetailsScreen({super.key, required this.event});

  final Event event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = AppTheme.eventAccent(event.category);
    final date =
        '${_weekday(event.startsAt.weekday)}, ${event.startsAt.day} '
        '${_month(event.startsAt.month)} ${event.startsAt.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event details'),
        backgroundColor: AppTheme.canvas,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            height: 205,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, Color.lerp(accent, Colors.white, 0.34)!],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -28,
                  top: -40,
                  child: Container(
                    width: 175,
                    height: 175,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(42),
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  top: 19,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(238),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      event.category.toUpperCase(),
                      style: TextStyle(
                        color: accent,
                        fontSize: 11,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Icon(
                    AppTheme.eventIcon(event.category),
                    size: 90,
                    color: Colors.white.withAlpha(240),
                  ),
                ),
                Positioned(
                  right: 18,
                  bottom: 17,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 28,
                    color: AppTheme.sunshine.withAlpha(245),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 21),
          Text(
            event.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            event.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              height: 1.5,
              color: const Color(0xFF6F6B80),
            ),
          ),
          const SizedBox(height: 21),
          _EventInfoCard(
            icon: Icons.calendar_month_rounded,
            color: AppTheme.plum,
            label: 'DATE & TIME',
            value: '$date · ${_time(event.startsAt)}',
          ),
          const SizedBox(height: 10),
          _EventInfoCard(
            icon: Icons.location_on_rounded,
            color: AppTheme.teal,
            label: 'WHERE IT’S HAPPENING',
            value: event.venue,
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4DF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFD48B1D)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Save it to your plans so it’s easy to find later.',
                    style: TextStyle(fontSize: 13, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: FilledButton.icon(
            onPressed: () async {
              await ref
                  .read(plansProvider.notifier)
                  .add(
                    Plan(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      title: event.title,
                      venue: event.venue,
                      startsAt: event.startsAt,
                      eventId: event.id,
                    ),
                  );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Added to My plans')),
              );
            },
            icon: const Icon(Icons.bookmark_add_rounded),
            label: const Text('Add to my plans'),
          ),
        ),
      ),
    );
  }

  static String _weekday(int day) => const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ][day - 1];

  static String _month(int month) => const [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ][month - 1];

  static String _time(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${date.hour < 12 ? 'AM' : 'PM'}';
  }
}

class _EventInfoCard extends StatelessWidget {
  const _EventInfoCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(21),
    ),
    child: Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

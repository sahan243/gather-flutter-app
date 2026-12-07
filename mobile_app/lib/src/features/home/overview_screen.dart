import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_theme.dart';
import '../events/discover_screen.dart';
import '../plans/plan.dart';
import '../plans/plans_controller.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref
        .watch(plansProvider)
        .when(
          data: (value) => [
            ...value,
          ]..sort((first, second) => first.startsAt.compareTo(second.startsAt)),
          loading: () => const [],
          error: (_, __) => const [],
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.plum, AppTheme.teal],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.celebration_rounded, color: Colors.white),
            ),
            const SizedBox(width: 11),
            Text(
              'gather',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.8,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: AppTheme.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _WelcomeHero(
          planCount: plans.length,
          onExplore: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const DiscoverScreen()),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: _QuickStat(
                icon: Icons.bookmark_added_rounded,
                color: AppTheme.plum,
                title: '${plans.length} saved',
                subtitle: 'in your plans',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickStat(
                icon: Icons.auto_awesome_rounded,
                color: AppTheme.coral,
                title: plans.isEmpty
                    ? 'Your next'
                    : _shortDate(plans.first.startsAt),
                subtitle: plans.isEmpty
                    ? 'adventure awaits'
                    : plans.first.title,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              child: Text(
                'Coming up',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const DiscoverScreen()),
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 17),
              label: const Text('Explore'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (plans.isEmpty)
          _EmptyPlansCard(
            onExplore: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const DiscoverScreen()),
            ),
          )
        else
          ...plans
              .take(3)
              .map(
                (plan) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _UpcomingPlanCard(plan: plan),
                ),
              ),
      ],
    );
  }

  static String _shortDate(DateTime date) => '${date.day}/${date.month}';
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero({required this.planCount, required this.onExplore});

  final int planCount;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(30),
    child: Container(
      padding: const EdgeInsets.fromLTRB(23, 23, 23, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF382878), Color(0xFF6452D0), Color(0xFF8878E8)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -38,
            top: -48,
            child: _GlowCircle(size: 156, color: Colors.white.withAlpha(20)),
          ),
          Positioned(
            right: 28,
            bottom: 8,
            child: _GlowCircle(
              size: 64,
              color: AppTheme.sunshine.withAlpha(65),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(34),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'YOUR NEXT GOOD DAY STARTS HERE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 17),
              Text(
                'Make room for\nsomething fun.',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  height: 1.04,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Little plans make the best stories.',
                style: TextStyle(
                  color: Colors.white.withAlpha(220),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: onExplore,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.plum,
                      minimumSize: const Size(0, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    icon: const Icon(Icons.explore_rounded, size: 19),
                    label: const Text('Explore events'),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: AppTheme.sunshine.withAlpha(230),
                    size: 27,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(
                    Icons.bookmark_rounded,
                    color: Colors.white70,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$planCount ${planCount == 1 ? 'plan' : 'plans'} on your list',
                    style: TextStyle(
                      color: Colors.white.withAlpha(220),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

class _QuickStat extends StatelessWidget {
  const _QuickStat({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withAlpha(24),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF777487), fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _EmptyPlansCard extends StatelessWidget {
  const _EmptyPlansCard({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFFE9F7F3),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
          ),
          child: const Icon(
            Icons.event_available_rounded,
            color: AppTheme.teal,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your calendar is wide open',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 4),
              Text(
                'Find a local event to get started.',
                style: TextStyle(color: Color(0xFF686777), fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onExplore,
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.teal,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
      ],
    ),
  );
}

class _UpcomingPlanCard extends StatelessWidget {
  const _UpcomingPlanCard({required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      children: [
        Container(
          width: 52,
          height: 58,
          decoration: BoxDecoration(
            color: AppTheme.lilac,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${plan.startsAt.day}',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.plum,
                ),
              ),
              Text(
                _month(plan.startsAt.month),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.plum,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                plan.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Icon(
                    Icons.place_outlined,
                    size: 15,
                    color: AppTheme.teal,
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      plan.venue,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF777487),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 15,
          color: Color(0xFFAAA6B8),
        ),
      ],
    ),
  );

  static String _month(int month) => const [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ][month - 1];
}

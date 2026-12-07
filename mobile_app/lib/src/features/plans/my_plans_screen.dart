import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_theme.dart';
import 'plan.dart';
import 'plan_form_screen.dart';
import 'plans_controller.dart';

class MyPlansScreen extends ConsumerWidget {
  const MyPlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plansState = ref.watch(plansProvider);
    final synced = ref.watch(syncStatusProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('My plans'),
        backgroundColor: AppTheme.canvas,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton.filledTonal(
              tooltip: 'Sync plans',
              onPressed: () => ref.read(plansProvider.notifier).syncNow(),
              icon: const Icon(Icons.sync_rounded),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!synced)
            Container(
              margin: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1DB),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.cloud_sync_rounded,
                    color: Color(0xFFD58A17),
                    size: 20,
                  ),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Saved on this device. We’ll sync when you’re online.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: plansState.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) =>
                  const Center(child: Text('Saved plans could not be loaded.')),
              data: (plans) {
                final orderedPlans = [...plans]
                  ..sort(
                    (first, second) =>
                        first.startsAt.compareTo(second.startsAt),
                  );
                if (orderedPlans.isEmpty) {
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                    children: const [_EmptyPlansPanel()],
                  );
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  children: [
                    _PlansSummary(count: orderedPlans.length),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Text(
                          'Your calendar',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const Spacer(),
                        Text(
                          '${orderedPlans.length} ${orderedPlans.length == 1 ? 'plan' : 'plans'}',
                          style: const TextStyle(
                            color: AppTheme.teal,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (var index = 0; index < orderedPlans.length; index++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: _PlanTile(
                          plan: orderedPlans[index],
                          accent: _accents[index % _accents.length],
                          onEdit: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  PlanFormScreen(existing: orderedPlans[index]),
                            ),
                          ),
                          onDelete: () => ref
                              .read(plansProvider.notifier)
                              .remove(orderedPlans[index].id),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const PlanFormScreen())),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add plan'),
      ),
    );
  }

  static const _accents = [AppTheme.plum, AppTheme.teal, AppTheme.coral];
}

class _PlansSummary extends StatelessWidget {
  const _PlansSummary({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(19),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppTheme.teal, Color(0xFF66CDBB)],
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
      ),
      borderRadius: BorderRadius.circular(25),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Good things ahead',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$count ${count == 1 ? 'plan' : 'plans'} saved for later',
                style: TextStyle(color: Colors.white.withAlpha(220)),
              ),
            ],
          ),
        ),
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(45),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.event_available_rounded,
            color: Colors.white,
            size: 29,
          ),
        ),
      ],
    ),
  );
}

class _EmptyPlansPanel extends StatelessWidget {
  const _EmptyPlansPanel();

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 42),
    padding: const EdgeInsets.fromLTRB(24, 29, 24, 25),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
    ),
    child: Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFECE8FF), Color(0xFFFFE5E0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(29),
          ),
          child: const Icon(
            Icons.event_note_rounded,
            color: AppTheme.plum,
            size: 42,
          ),
        ),
        const SizedBox(height: 17),
        Text(
          'Your plans live here',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 7),
        const Text(
          'Save an event or add your own little adventure. We’ll keep it close by.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF777487), height: 1.45),
        ),
        const SizedBox(height: 17),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _MiniTag(icon: Icons.phone_iphone_rounded, label: 'Saved offline'),
            const SizedBox(width: 8),
            _MiniTag(icon: Icons.cloud_sync_rounded, label: 'Syncs later'),
          ],
        ),
      ],
    ),
  );
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    decoration: BoxDecoration(
      color: AppTheme.canvas,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      children: [
        Icon(icon, size: 13, color: AppTheme.teal),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.plan,
    required this.accent,
    required this.onEdit,
    required this.onDelete,
  });

  final Plan plan;
  final Color accent;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
          width: 54,
          height: 59,
          decoration: BoxDecoration(
            color: accent.withAlpha(25),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${plan.startsAt.day}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: accent,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _month(plan.startsAt.month),
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  color: accent,
                  letterSpacing: 0.8,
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
                  Icon(Icons.place_outlined, size: 14, color: accent),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      plan.venue,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF777487),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '${plan.startsAt.day}/${plan.startsAt.month}/${plan.startsAt.year}',
                style: TextStyle(
                  color: accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        PopupMenuButton<String>(
          tooltip: 'Plan options',
          onSelected: (action) => action == 'edit' ? onEdit() : onDelete(),
          icon: const Icon(Icons.more_horiz_rounded),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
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

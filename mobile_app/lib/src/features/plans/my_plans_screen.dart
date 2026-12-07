import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'plan.dart';
import 'plan_form_screen.dart';
import 'plans_controller.dart';

class MyPlansScreen extends ConsumerWidget {
  const MyPlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(plansProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('My plans')),
      body: plans.isEmpty
          ? const Center(child: Padding(
              padding: EdgeInsets.all(28),
              child: Text('No saved plans yet. Discover an event or add a plan of your own.', textAlign: TextAlign.center),
            ))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              itemCount: plans.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final plan = plans[index];
                return _PlanTile(
                  plan: plan,
                  onEdit: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => PlanFormScreen(existing: plan),
                  )),
                  onDelete: () => ref.read(plansProvider.notifier).remove(plan.id),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const PlanFormScreen(),
        )),
        icon: const Icon(Icons.add),
        label: const Text('Add plan'),
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.plan, required this.onEdit, required this.onDelete});

  final Plan plan;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          leading: const CircleAvatar(child: Icon(Icons.event_note_outlined)),
          title: Text(plan.title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${plan.venue}\n${plan.startsAt.day}/${plan.startsAt.month}/${plan.startsAt.year}'),
          isThreeLine: true,
          trailing: PopupMenuButton<String>(
            onSelected: (action) => action == 'edit' ? onEdit() : onDelete(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ),
      );
}

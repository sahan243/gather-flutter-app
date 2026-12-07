import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'plan.dart';
import 'plans_controller.dart';

class PlanFormScreen extends ConsumerStatefulWidget {
  const PlanFormScreen({super.key, this.existing});

  final Plan? existing;

  @override
  ConsumerState<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends ConsumerState<PlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _venue;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _title = TextEditingController(text: existing?.title ?? '');
    _venue = TextEditingController(text: existing?.venue ?? '');
    _date = existing?.startsAt ?? DateTime.now().add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _title.dispose();
    _venue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    final savedPlans =
        ref.watch(plansProvider).whenOrNull(data: (plans) => plans) ??
        const <Plan>[];
    final sameDayPlans = plansOnSameDay(
      candidate: Plan(
        id: widget.existing?.id ?? '',
        title: _title.text,
        venue: _venue.text,
        startsAt: _date,
        eventId: widget.existing?.eventId,
      ),
      plans: savedPlans,
    );

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit plan' : 'Add a plan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Keep the details together.',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Plan name'),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a plan name'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _venue,
              decoration: const InputDecoration(labelText: 'Place'),
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a place'
                  : null,
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Date'),
                subtitle: Text('${_date.day}/${_date.month}/${_date.year}'),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: _chooseDate,
              ),
            ),
            if (sameDayPlans.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.event_busy_outlined),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'You already have plans on this date',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final plan in sameDayPlans)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('• ${plan.title} at ${plan.venue}'),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: Text(isEditing ? 'Save changes' : 'Save plan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final existing = widget.existing;
    final plan = Plan(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      venue: _venue.text.trim(),
      startsAt: _date,
      eventId: existing?.eventId,
    );
    final controller = ref.read(plansProvider.notifier);
    if (existing == null) {
      await controller.add(plan);
    } else {
      await controller.updatePlan(plan);
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

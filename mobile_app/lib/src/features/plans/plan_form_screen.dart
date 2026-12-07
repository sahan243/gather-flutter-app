import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_theme.dart';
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
      appBar: AppBar(
        title: Text(isEditing ? 'Edit plan' : 'New plan'),
        backgroundColor: AppTheme.canvas,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.coral, Color(0xFFFFA66B)],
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
                        Text(
                          isEditing ? 'Tweak the details' : 'Make it a date',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'A little plan can make your week.',
                          style: TextStyle(color: Colors.white.withAlpha(235)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.edit_calendar_rounded,
                    color: Colors.white,
                    size: 39,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _FieldLabel(
              icon: Icons.title_rounded,
              text: 'WHAT’S THE PLAN?',
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                hintText: 'e.g. Catch a film with friends',
                prefixIcon: Icon(Icons.auto_awesome_rounded),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a plan name'
                  : null,
            ),
            const SizedBox(height: 17),
            const _FieldLabel(icon: Icons.place_rounded, text: 'WHERE TO?'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _venue,
              decoration: const InputDecoration(
                hintText: 'Add a venue or meeting spot',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a place'
                  : null,
            ),
            const SizedBox(height: 17),
            const _FieldLabel(
              icon: Icons.calendar_month_rounded,
              text: 'PICK A DATE',
            ),
            const SizedBox(height: 8),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: _chooseDate,
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppTheme.lilac,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.calendar_month_rounded,
                          color: AppTheme.plum,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Date',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF777487),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${_date.day}/${_date.month}/${_date.year}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.edit_calendar_outlined,
                        color: AppTheme.plum,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (sameDayPlans.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1DB),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.event_busy_outlined,
                          color: Color(0xFFD58A17),
                        ),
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
            FilledButton.icon(
              onPressed: _save,
              icon: Icon(
                isEditing ? Icons.check_rounded : Icons.bookmark_add_rounded,
              ),
              label: Text(isEditing ? 'Save changes' : 'Save my plan'),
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 15, color: AppTheme.teal),
      const SizedBox(width: 6),
      Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          letterSpacing: 1.1,
          color: Color(0xFF777487),
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}

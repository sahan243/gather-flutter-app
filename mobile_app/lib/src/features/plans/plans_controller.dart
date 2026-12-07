import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'plan.dart';

final plansProvider = NotifierProvider<PlansController, List<Plan>>(
  PlansController.new,
);

class PlansController extends Notifier<List<Plan>> {
  @override
  List<Plan> build() => const [];

  void add(Plan plan) => state = [...state, plan];

  void update(Plan updated) {
    state = [for (final plan in state) if (plan.id == updated.id) updated else plan];
  }

  void remove(String id) {
    state = state.where((plan) => plan.id != id).toList();
  }
}

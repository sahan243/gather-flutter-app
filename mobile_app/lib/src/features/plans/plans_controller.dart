import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_plan_store.dart';
import 'plan.dart';
import 'plan_api.dart';
import 'plan_repository.dart';

final planRepositoryProvider = Provider<PlanRepository>((ref) {
  final repository = PlanRepository(local: LocalPlanStore(), api: PlanApi());
  ref.onDispose(repository.dispose);
  return repository;
});

final syncStatusProvider = NotifierProvider<SyncStatusController, bool>(
  SyncStatusController.new,
);

class SyncStatusController extends Notifier<bool> {
  @override
  bool build() => true;

  void setPending(bool value) => state = !value;
}

final plansProvider = AsyncNotifierProvider<PlansController, List<Plan>>(
  PlansController.new,
);

class PlansController extends AsyncNotifier<List<Plan>> {
  @override
  Future<List<Plan>> build() async {
    final repository = ref.watch(planRepositoryProvider);
    final localPlans = await repository.getPlans();
    ref.read(syncStatusProvider.notifier).setPending(true);
    unawaited(_syncAndReload(repository));
    return localPlans;
  }

  Future<void> add(Plan plan) async {
    final repository = ref.read(planRepositoryProvider);
    await repository.savePlan(plan);
    state = AsyncData(await repository.getPlans());
    ref.read(syncStatusProvider.notifier).setPending(true);
    unawaited(_syncAndReload(repository));
  }

  Future<void> updatePlan(Plan plan) => add(plan);

  Future<void> remove(String id) async {
    final repository = ref.read(planRepositoryProvider);
    await repository.deletePlan(id);
    state = AsyncData(await repository.getPlans());
    ref.read(syncStatusProvider.notifier).setPending(true);
    unawaited(_syncAndReload(repository));
  }

  Future<void> syncNow() async {
    final repository = ref.read(planRepositoryProvider);
    ref.read(syncStatusProvider.notifier).setPending(true);
    final success = await repository.syncPending();
    ref.read(syncStatusProvider.notifier).setPending(!success);
    state = AsyncData(await repository.getPlans());
  }

  Future<void> _syncAndReload(PlanRepository repository) async {
    final success = await repository.syncPending();
    ref.read(syncStatusProvider.notifier).setPending(!success);
    state = AsyncData(await repository.getPlans());
  }
}

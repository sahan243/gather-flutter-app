import 'dart:async';

import 'local_plan_store.dart';
import 'plan.dart';
import 'plan_api.dart';

class PlanRepository {
  PlanRepository({required LocalPlanStore local, required PlanApi api})
      : _local = local,
        _api = api;

  final LocalPlanStore _local;
  final PlanApi _api;
  Future<void> _syncTail = Future<void>.value();

  Future<List<Plan>> getPlans() => _local.getPlans();

  Future<void> savePlan(Plan plan) => _local.savePlan(plan);

  Future<void> deletePlan(String id) => _local.deletePlan(id);

  Future<bool> syncPending() {
    final completer = Completer<bool>();
    _syncTail = _syncTail.then((_) async {
      try {
        for (final mutation in await _local.pendingMutations()) {
          await _api.apply(mutation);
          await _local.markSynced(mutation);
        }
        await _local.mergeRemotePlans(await _api.getPlans());
        completer.complete(true);
      } on Exception {
        completer.complete(false);
      }
    });
    return completer.future;
  }

  void dispose() {
    _api.close();
    unawaited(_local.close());
  }
}

import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'plan.dart';

class SyncMutation {
  const SyncMutation({
    required this.id,
    required this.planId,
    required this.method,
    this.body,
  });

  final int id;
  final String planId;
  final String method;
  final String? body;
}

class LocalPlanStore {
  Database? _database;

  Future<Database> get _db async {
    final current = _database;
    if (current != null) return current;
    final path = p.join(await getDatabasesPath(), 'gather.db');
    return _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE plans (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            venue TEXT NOT NULL,
            starts_at TEXT NOT NULL,
            event_id TEXT,
            sync_state TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE sync_queue (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            plan_id TEXT NOT NULL UNIQUE,
            method TEXT NOT NULL,
            body TEXT
          )
        ''');
      },
    );
  }

  Future<List<Plan>> getPlans() async {
    final rows = await (await _db).query(
      'plans',
      where: 'sync_state != ?',
      whereArgs: ['pending_delete'],
      orderBy: 'starts_at ASC',
    );
    return rows.map(_planFromRow).toList();
  }

  Future<void> savePlan(Plan plan) async {
    final db = await _db;
    await db.transaction((txn) async {
      final current = await txn.query(
        'plans',
        columns: ['sync_state'],
        where: 'id = ?',
        whereArgs: [plan.id],
        limit: 1,
      );
      final newOnServer =
          current.isEmpty || current.first['sync_state'] == 'pending_create';
      final method = newOnServer ? 'POST' : 'PUT';

      await txn.insert('plans', {
        'id': plan.id,
        'title': plan.title,
        'venue': plan.venue,
        'starts_at': plan.startsAt.toUtc().toIso8601String(),
        'event_id': plan.eventId,
        'sync_state': newOnServer ? 'pending_create' : 'pending_update',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.delete(
        'sync_queue',
        where: 'plan_id = ?',
        whereArgs: [plan.id],
      );
      await txn.insert('sync_queue', {
        'plan_id': plan.id,
        'method': method,
        'body': jsonEncode(plan.toJson()),
      });
    });
  }

  Future<void> deletePlan(String id) async {
    final db = await _db;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'plans',
        columns: ['sync_state'],
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) return;

      if (rows.first['sync_state'] == 'pending_create') {
        await txn.delete('sync_queue', where: 'plan_id = ?', whereArgs: [id]);
        await txn.delete('plans', where: 'id = ?', whereArgs: [id]);
        return;
      }

      await txn.update(
        'plans',
        {'sync_state': 'pending_delete'},
        where: 'id = ?',
        whereArgs: [id],
      );
      await txn.delete('sync_queue', where: 'plan_id = ?', whereArgs: [id]);
      await txn.insert('sync_queue', {'plan_id': id, 'method': 'DELETE'});
    });
  }

  Future<List<SyncMutation>> pendingMutations() async {
    final rows = await (await _db).query('sync_queue', orderBy: 'id ASC');
    return rows
        .map(
          (row) => SyncMutation(
            id: row['id'] as int,
            planId: row['plan_id'] as String,
            method: row['method'] as String,
            body: row['body'] as String?,
          ),
        )
        .toList();
  }

  Future<void> markSynced(SyncMutation mutation) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete('sync_queue', where: 'id = ?', whereArgs: [mutation.id]);
      if (mutation.method == 'DELETE') {
        await txn.delete(
          'plans',
          where: 'id = ?',
          whereArgs: [mutation.planId],
        );
      } else {
        await txn.update(
          'plans',
          {'sync_state': 'synced'},
          where: 'id = ?',
          whereArgs: [mutation.planId],
        );
      }
    });
  }

  Future<void> mergeRemotePlans(List<Plan> remotePlans) async {
    final db = await _db;
    await db.transaction((txn) async {
      for (final plan in remotePlans) {
        final local = await txn.query(
          'plans',
          columns: ['sync_state'],
          where: 'id = ?',
          whereArgs: [plan.id],
          limit: 1,
        );
        if (local.isNotEmpty && local.first['sync_state'] != 'synced') continue;
        await txn.insert('plans', {
          'id': plan.id,
          'title': plan.title,
          'venue': plan.venue,
          'starts_at': plan.startsAt.toUtc().toIso8601String(),
          'event_id': plan.eventId,
          'sync_state': 'synced',
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Plan _planFromRow(Map<String, Object?> row) => Plan(
    id: row['id'] as String,
    title: row['title'] as String,
    venue: row['venue'] as String,
    startsAt: DateTime.parse(row['starts_at'] as String).toLocal(),
    eventId: row['event_id'] as String?,
  );
}

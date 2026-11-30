import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:optilife_app/core/models/user_plan.dart';
import 'package:optilife_app/core/models/workout_plan.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class PlanHistoryRepository {
  Database? _database;

  Future<Database> get _db async {
    if (_database != null) return _database!;
    final path = p.join(await getDatabasesPath(), 'plan_history.db');
    _database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE daily_plans (
          day TEXT PRIMARY KEY,
          plan_json TEXT NOT NULL
        )''');
        await _createSavedWorkouts(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createSavedWorkouts(db);
      },
    );
    return _database!;
  }

  String _day(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> _createSavedWorkouts(DatabaseExecutor db) => db.execute('''
    CREATE TABLE IF NOT EXISTS saved_workouts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      day TEXT NOT NULL,
      plan_json TEXT NOT NULL
    )
  ''');

  Future<void> replaceWorkoutOptions(List<WorkoutPlan> plans) async {
    final db = await _db;
    await db.transaction((transaction) async {
      await transaction.delete('saved_workouts');
      for (final plan in plans) {
        await transaction.insert('saved_workouts', {
          'day': _day(DateTime.now()),
          'plan_json': jsonEncode(plan.toJson()),
        });
      }
    });
  }

  Future<List<WorkoutPlan>> savedWorkouts() async {
    final rows = await (await _db).query('saved_workouts', orderBy: 'id DESC');
    return rows
        .map(
          (row) => WorkoutPlan.fromJson(
            Map<String, dynamic>.from(jsonDecode(row['plan_json'] as String)),
          ),
        )
        .toList();
  }

  Future<List<Map<String, dynamic>>> workoutsBeforeToday() async {
    final rows = await (await _db).query(
      'saved_workouts',
      columns: ['plan_json'],
      where: 'day < ?',
      whereArgs: [_day(DateTime.now())],
      orderBy: 'day DESC, id DESC',
      limit: 12,
    );
    return rows.map((row) {
      final plan = WorkoutPlan.fromJson(
        Map<String, dynamic>.from(jsonDecode(row['plan_json'] as String)),
      );
      return {
        'type': plan.type,
        'exercises': plan.exercises.map((exercise) => exercise.name).toList(),
      };
    }).toList();
  }

  Future<void> saveToday(UserPlan plan) async {
    try {
      await (await _db).insert('daily_plans', {
        'day': _day(DateTime.now()),
        'plan_json': jsonEncode(plan.toJson()),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (error, stackTrace) {
      debugPrint('PlanHistoryRepository.saveToday failed: $error\n$stackTrace');
    }
  }

  Future<UserPlan?> getByDate(DateTime date) async {
    try {
      final rows = await (await _db).query(
        'daily_plans',
        where: 'day = ?',
        whereArgs: [_day(date)],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return UserPlan.fromJson(
        Map<String, dynamic>.from(
          jsonDecode(rows.first['plan_json'] as String),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('PlanHistoryRepository.getByDate failed: $error\n$stackTrace');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> _recentRows(int n) async {
    if (n <= 0) return [];
    try {
      return await (await _db).query(
        'daily_plans',
        where: 'day < ?',
        whereArgs: [_day(DateTime.now())],
        orderBy: 'day DESC',
        limit: n,
      );
    } catch (error, stackTrace) {
      debugPrint(
        'PlanHistoryRepository.recentDays query failed: $error\n$stackTrace',
      );
      return [];
    }
  }

  Future<List<UserPlan>> recentDays(int n) async {
    final rows = await _recentRows(n);
    final plans = <UserPlan>[];
    for (final row in rows) {
      try {
        plans.add(
          UserPlan.fromJson(
            Map<String, dynamic>.from(jsonDecode(row['plan_json'] as String)),
          ),
        );
      } catch (error, stackTrace) {
        debugPrint(
          'PlanHistoryRepository could not decode a saved plan: $error\n$stackTrace',
        );
      }
    }
    return plans;
  }

  Future<List<Map<String, dynamic>>> getRecentWorkouts(int n) async =>
      (await recentDays(n))
          .map(
            (plan) => {
              'type': plan.workoutPlan.type,
              'exercises': plan.workoutPlan.exercises
                  .map((e) => e.name)
                  .toList(),
            },
          )
          .toList();

  Future<List<List<String>>> getRecentMeals(int n) async =>
      (await recentDays(n))
          .map(
            (plan) => [
              plan.mealPlan.breakfast.name,
              plan.mealPlan.lunch.name,
              plan.mealPlan.snack.name,
              plan.mealPlan.dinner.name,
            ],
          )
          .toList();
}

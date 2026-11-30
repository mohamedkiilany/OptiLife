import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WeightPoint {
  final DateTime date;
  final double kg;

  WeightPoint(this.date, this.kg);
}

class ProgressRepository {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  String? get uid {
    return auth.currentUser?.uid;
  }

  DocumentReference? get userDoc {
    if (uid == null) {
      return null;
    }

    return firestore.collection('users').doc(uid);
  }

  String dateKey(DateTime date) {
    String year = date.year.toString();
    String month = date.month.toString().padLeft(2, '0');
    String day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  Future<void> markToday(String field) async {
    if (userDoc == null) return;

    String today = dateKey(DateTime.now());

    await userDoc!.collection('dailyLogs').doc(today).set({
      field: 1,
    }, SetOptions(merge: true));
  }

  Stream<Map<String, dynamic>> todayLog() {
    if (userDoc == null) return const Stream.empty();
    return userDoc!
        .collection('dailyLogs')
        .doc(dateKey(DateTime.now()))
        .snapshots()
        .map((snapshot) => snapshot.data() ?? <String, dynamic>{});
  }

  Future<void> markMealEaten({
    required String mealId,
    required int calories,
  }) async {
    final doc = userDoc?.collection('dailyLogs').doc(dateKey(DateTime.now()));
    if (doc == null) return;
    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(doc);
      final data = snapshot.data() ?? <String, dynamic>{};
      final eaten = Map<String, dynamic>.from(
        (data['eatenMeals'] as Map?) ?? const <String, dynamic>{},
      );
      if (eaten[mealId] == true || eaten[mealId] is num) return;
      final updatedCalories =
          ((data['caloriesConsumed'] as num?)?.toInt() ?? 0) + calories;
      if (snapshot.exists) {
        transaction.update(doc, {
          'meals': 1,
          'eatenMeals.$mealId': calories,
          'caloriesConsumed': updatedCalories,
        });
      } else {
        transaction.set(doc, {
          'meals': 1,
          'eatenMeals': {mealId: calories},
          'caloriesConsumed': updatedCalories,
        });
      }
    });
  }

  Future<void> unmarkMealEaten({
    required String mealId,
    required int calories,
  }) async {
    final doc = userDoc?.collection('dailyLogs').doc(dateKey(DateTime.now()));
    if (doc == null) return;
    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(doc);
      final data = snapshot.data();
      if (data == null) return;
      final eaten = Map<String, dynamic>.from(
        (data['eatenMeals'] as Map?) ?? const <String, dynamic>{},
      );
      if (!eaten.containsKey(mealId)) return;
      final caloriesToRemove = eaten[mealId] is num
          ? (eaten[mealId] as num).toInt()
          : calories;
      eaten.remove(mealId);
      final currentCalories = (data['caloriesConsumed'] as num?)?.toInt() ?? 0;
      transaction.update(doc, {
        'eatenMeals.$mealId': FieldValue.delete(),
        'caloriesConsumed': (currentCalories - caloriesToRemove).clamp(
          0,
          currentCalories,
        ),
        if (eaten.isEmpty) 'meals': FieldValue.delete(),
      });
    });
  }

  Future<void> logWeight(double kg) async {
    if (userDoc == null) return;
    String today = dateKey(DateTime.now());
    await userDoc!.collection('weightLogs').doc(today).set({'weight': kg});
    await userDoc!.set({'weightKg': kg.round()}, SetOptions(merge: true));
  }

  Future<void> saveBestStreak(int value) async {
    if (userDoc == null) return;

    await userDoc!.set({'bestStreak': value}, SetOptions(merge: true));
  }

  Stream<Map<String, Map<String, dynamic>>> recentLogs() {
    if (userDoc == null) {
      return const Stream.empty();
    }

    DateTime oldDate = DateTime.now().subtract(const Duration(days: 62));

    String fromDate = dateKey(oldDate);

    return userDoc!
        .collection('dailyLogs')
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: fromDate)
        .snapshots()
        .map((snapshot) {
          Map<String, Map<String, dynamic>> logs = {};

          for (var doc in snapshot.docs) {
            logs[doc.id] = doc.data();
          }

          return logs;
        });
  }

  Stream<List<WeightPoint>> lastWeights() {
    if (userDoc == null) {
      return const Stream.empty();
    }

    String fromDate = dateKey(
      DateTime.now().subtract(const Duration(days: 365)),
    );

    return userDoc!
        .collection('weightLogs')
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: fromDate)
        .snapshots()
        .map((snapshot) {
          List<WeightPoint> weights = [];
          for (var doc in snapshot.docs) {
            DateTime date = DateTime.parse(doc.id);
            double weight = (doc.data()['weight'] as num).toDouble();
            weights.add(WeightPoint(date, weight));
          }
          // old -> new
          weights.sort((a, b) => a.date.compareTo(b.date));
          if (weights.length > 5) {
            weights = weights.sublist(weights.length - 5);
          }
          return weights;
        });
  }

  Stream<int> currentStreak() {
    return recentLogs().map((logs) {
      bool worked(DateTime date) {
        return ((logs[dateKey(date)]?['workout'] ?? 0) as num).toInt() == 1;
      }

      DateTime day = DateTime.now();
      if (!worked(day)) {
        day = day.subtract(const Duration(days: 1));
      }
      int count = 0;
      while (worked(day)) {
        count++;
        day = day.subtract(const Duration(days: 1));
      }
      return count;
    });
  }

  Stream<int> bestStreak() {
    return recentLogs().map((logs) {
      int best = 0;
      int run = 0;

      for (int i = 61; i >= 0; i--) {
        DateTime d = DateTime.now().subtract(Duration(days: i));
        bool worked = ((logs[dateKey(d)]?['workout'] ?? 0) as num).toInt() == 1;

        if (worked) {
          run++;
          if (run > best) best = run;
        } else {
          run = 0;
        }
      }
      return best;
    });
  }
}

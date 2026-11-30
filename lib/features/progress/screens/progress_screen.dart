import 'package:flutter/material.dart';
import 'package:optilife_app/features/progress/data/progress_repository.dart';
import 'package:optilife_app/features/progress/widgets/active_streak_card.dart';
import 'package:optilife_app/features/progress/widgets/activity_heatmap.dart';
import 'package:optilife_app/features/progress/widgets/weight_chart.dart';
import 'package:optilife_app/features/progress/widgets/workout_consistency_card.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final DateTime now = DateTime.now();

  final repository = ProgressRepository();

  int flag(Map<String, dynamic>? log, String key) {
    if (log == null) return 0;
    if (log[key] == null) return 0;
    return (log[key] as num).toInt();
  }

  String get prefix {
    String year = now.year.toString();
    String month = now.month.toString().padLeft(2, '0');
    return '$year-$month-';
  }

  Map<int, int> levels(Map<String, Map<String, dynamic>> logs) {
    Map<int, int> result = {};
    logs.forEach((date, log) {
      if (!date.startsWith(prefix)) return;
      int day = int.parse(date.substring(8));
      int opened = flag(log, 'opened');
      int workout = flag(log, 'workout');
      int meals = flag(log, 'meals');

      result[day] = opened + workout + meals;
    });

    return result;
  }

  int activeDays(Map<String, Map<String, dynamic>> logs) {
    int count = 0;
    logs.forEach((date, log) {
      if (date.startsWith(prefix) && flag(log, 'workout') == 1) {
        count++;
      }
    });
    return count;
  }

  int streak(Map<String, Map<String, dynamic>> logs) {
    DateTime day = DateTime.now();
    if (flag(logs[repository.dateKey(day)], 'workout') != 1) {
      day = day.subtract(const Duration(days: 1));
    }
    int count = 0;
    while (flag(logs[repository.dateKey(day)], 'workout') == 1) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }

    return count;
  }

  int bestStreak(Map<String, Map<String, dynamic>> logs) {
    int best = 0;
    int run = 0;

    for (int i = 61; i >= 0; i--) {
      DateTime day = DateTime.now().subtract(Duration(days: i));

      if (flag(logs[repository.dateKey(day)], 'workout') == 1) {
        run++;

        if (run > best) {
          best = run;
        }
      } else {
        run = 0;
      }
    }

    return best;
  }

  Future<void> askWeight() async {
    TextEditingController weightController = TextEditingController();

    double? weight = await showDialog<double>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Log weight'),

          content: TextField(
            controller: weightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(suffixText: 'kg'),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                double? enteredWeight = double.tryParse(
                  weightController.text.trim(),
                );

                Navigator.pop(context, enteredWeight);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (weight != null) {
      await repository.logWeight(weight);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEDEBF2),
      appBar: AppBar(title: Text('Progress'), centerTitle: true),
      body: StreamBuilder<Map<String, Map<String, dynamic>>>(
        stream: repository.recentLogs(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final logs = snap.data!;
          final streakCount = streak(logs);
          return SingleChildScrollView(
            child: Column(
              children: [
                ListTile(
                  title: const Text(
                    'Progress & Metrics',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Tracking consistency over perfection',
                    style: TextStyle(color: Colors.grey),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: askWeight,
                  ),
                ),

                // StreamBuilder<List<WeightPoint>>(
                //   stream: repository.lastWeights(),
                //   builder: (context, snapshot) {
                //     List<WeightPoint> weights = snapshot.data ?? [];
                //     if (weights.length != 5) {
                //       return const Padding(
                //         padding: EdgeInsets.all(24),
                //         child: Text('Log your weight 5 times to see the chart'),
                //       );
                //     }
                //     return WeightChart(
                //       weights: weights.map((weight) => weight.kg).toList(),
                //     );
                //   },
                // ),
                StreamBuilder<List<WeightPoint>>(
                  stream: repository.lastWeights(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text('Error: ${snapshot.error}');
                    }

                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    List<WeightPoint> weights = snapshot.data!;

                    if (weights.length != 5) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Log your weight 5 times to see the chart'),
                      );
                    }

                    return WeightChart(
                      weights: weights.map((weight) => weight.kg).toList(),
                    );
                  },
                ),
                IntrinsicHeight(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: WorkoutConsistencyCard(
                          totalDays: now.day,
                          activeDays: activeDays(logs),
                        ),
                      ),
                      Expanded(
                        child: ActiveStreakCard(
                          streakCount: streakCount,
                          isBest:
                              streakCount > 0 &&
                              streakCount >= bestStreak(logs),
                        ),
                      ),
                    ],
                  ),
                ),
                ActivityHeatmap(
                  year: now.year,
                  month: now.month,
                  activityLevels: levels(logs),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

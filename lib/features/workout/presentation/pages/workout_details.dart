import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:optilife_app/core/models/workout.dart';
import 'package:optilife_app/core/models/workout_plan.dart';
import 'package:optilife_app/core/router/app_router.dart';
import 'package:optilife_app/core/services/plan/user_plan_cubit.dart';
import 'package:optilife_app/core/services/plan/user_plan_state.dart';
import 'package:optilife_app/core/theme/app_colors.dart';

class WorkoutDetailsPage extends StatelessWidget {
  const WorkoutDetailsPage({
    super.key,
    this.weightKg = 70,
    this.image = 'assets/images/workout_at_home.jpg',
    this.plan,
  });

  final double weightKg;
  final String image;
  final WorkoutPlan? plan;

  static const Color navy = Color(0xFF17243D);
  static const Color green = Color(0xFF16A34A);
  static const Color teal = Color(0xFF006A63);
  static const Color lightBlue = Color(0xFFE9EAFF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F6FF),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go(AppRouter.home);
            }
          },
          icon: const Icon(Icons.arrow_back, color: navy),
        ),
        title: const Text(
          'Workout Details',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
      ),
      body: BlocBuilder<UserPlanCubit, UserPlanState>(
        builder: (context, state) {
          if (plan == null && state.status == UserPlanStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          final workoutPlan = plan ?? state.plan?.workoutPlan;
          if (workoutPlan == null) {
            return const Center(child: Text('No workout plan available yet.'));
          }

          final int duration = workoutPlan.duration;
          final List<Workout> exercises = workoutPlan.exercises;
          final int estimatedCalories = exercises
              .fold<double>(
                0,
                (sum, e) =>
                    sum + (e.met * 3.5 * weightKg / 200) * e.durationMinutes,
              )
              .round();

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          Image.asset(
                            image,
                            width: double.infinity,
                            height: 260,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 12,
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _heroChip(
                                  Icons.timer_outlined,
                                  '$duration min',
                                ),
                                _heroChip(
                                  Icons.local_fire_department_outlined,
                                  '$estimatedCalories kcal',
                                ),
                                _heroChip(
                                  Icons.fitness_center_outlined,
                                  '${exercises.length} moves',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Text(
                              workoutPlan.type,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: navy,
                              ),
                            ),
                            if (workoutPlan.circuitInstructions.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: lightBlue,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Circuit Instructions',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: green,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    for (final instruction
                                        in workoutPlan.circuitInstructions)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 4,
                                        ),
                                        child: Text(
                                          instruction,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: navy,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                const Text(
                                  'Exercise Flow',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: navy,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: lightBlue,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${exercises.length} Moves',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            for (int i = 0; i < exercises.length; i++)
                              _exerciseCard(i, exercises[i]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.timelapse, size: 18, color: green),
                            const SizedBox(width: 6),
                            Text(
                              'Total Time: $duration min',
                              style: const TextStyle(fontSize: 14, color: navy),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.local_fire_department_outlined,
                              size: 18,
                              color: teal,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '~$estimatedCalories kcal',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: teal,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.go(AppRouter.timer,extra: exercises),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Start Workout',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, size: 22),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _heroChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xDDFFFFFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: navy),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _exerciseCard(int index, Workout exercise) {
    final String durationText = exercise.durationMinutes % 1 == 0
        ? '${exercise.durationMinutes.toInt()} min'
        : '${exercise.durationMinutes} min';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: lightBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        exercise.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),
                    ),
                    Text(
                      durationText,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  exercise.instructions,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Intensity: ${exercise.met} MET',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: teal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

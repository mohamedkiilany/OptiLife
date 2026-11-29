import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:optilife_app/core/services/plan/user_plan_cubit.dart';
import 'package:optilife_app/core/services/plan/user_plan_state.dart';
import 'package:optilife_app/core/theme/app_colors.dart';
import 'package:optilife_app/features/home/presentation/widgets/info_chips.dart';
import 'package:optilife_app/features/workout/presentation/pages/workout_details.dart';

class PlanBanner extends StatelessWidget {
  const PlanBanner({super.key, this.weightKg = 70});

  final double weightKg;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserPlanCubit, UserPlanState>(
      builder: (context, state) {
        final workoutPlan = state.plan?.workoutPlan;

        final int duration = workoutPlan?.duration ?? 0;
        final int exercisesCount = workoutPlan?.exercises.length ?? 0;
        final String title = workoutPlan?.type ??
            (state.status == UserPlanStatus.loading
                ? 'Preparing your workout...'
                : 'No workout plan yet');

        final int estimatedCalories = workoutPlan == null
            ? 0
            : workoutPlan.exercises
                .fold<double>(
                  0,
                  (sum, e) =>
                      sum + (e.met * 3.5 * weightKg / 200) * e.durationMinutes,
                )
                .round();

        return GestureDetector(
          onTap: workoutPlan == null
              ? null
              : () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => WorkoutDetailsPage(weightKg: weightKg),
              ),
            );
          },
          child: SizedBox(
            width: double.infinity,
            height: 160,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/workout.png',
                    fit: BoxFit.cover,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black54,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 36,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InfoChip(
                            text: '⏱ $duration min',
                            textColor: Colors.black,
                            backgroundColor: AppColors.bgLight,
                          ),
                          const SizedBox(width: 8),
                          InfoChip(
                            text: '🔥 $estimatedCalories kcal',
                            textColor: const Color(0xFF855300),
                            backgroundColor: AppColors.bgLight,
                          ),
                          const SizedBox(width: 8),
                          InfoChip(
                            text: '$exercisesCount exercises',
                            textColor: AppColors.darkGreen,
                            backgroundColor: AppColors.bgLight,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 8,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

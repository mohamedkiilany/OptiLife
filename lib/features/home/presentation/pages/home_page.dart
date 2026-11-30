import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:optilife_app/core/services/plan/user_plan_cubit.dart';
import 'package:optilife_app/features/wizard/cubit/selection_cubit.dart';
import 'package:flutter/material.dart';
import 'package:optilife_app/core/theme/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:optilife_app/features/home/presentation/widgets/calorie_progress_card.dart';
import 'package:optilife_app/features/home/presentation/widgets/custom_button.dart';
import 'package:optilife_app/features/home/presentation/widgets/home_app_bar.dart';
import 'package:optilife_app/features/home/presentation/widgets/hydration_card.dart';
import 'package:optilife_app/features/home/presentation/widgets/info_chips.dart';
import 'package:optilife_app/features/home/presentation/widgets/plan_banner.dart';
import 'package:optilife_app/features/home/presentation/widgets/quick_solvers_section.dart';
import 'package:optilife_app/features/home/presentation/widgets/recovery_tip_card.dart';
import 'package:optilife_app/features/home/presentation/widgets/todays_constraints_card.dart';
import 'package:optilife_app/features/home/presentation/widgets/todays_meals_section.dart';
import 'package:optilife_app/features/progress/data/progress_repository.dart';
import 'package:optilife_app/features/profile/data/profile_repository.dart';
import 'package:optilife_app/features/workout/presentation/pages/workout_details.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key,this.weightKg=70});
    final double weightKg;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  @override
  void initState() {
    super.initState();
    _loadProfileAndPlan();
  }

  Future<void> _loadProfileAndPlan() async {
    final s = context.read<SelectionCubit>().state;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      try {
        final profile = await context.read<ProfileRepository>().fetch(uid);
        if (!mounted) return;
        if (profile != null) context.read<SelectionCubit>().loadFromProfile(profile);
      } catch (_) {
        // Keep the current selection values and continue with the local state.
      }
    }
    if (!mounted) return;
    final selection = context.read<SelectionCubit>().state;
    context.read<UserPlanCubit>().ensureTodayPlan(
      profile: selection.toProfile(
        name: selection.name ?? s.name ?? '',
        email: selection.email ?? s.email ?? '',
      ),
    );
  }

  String get _formattedDate =>
      DateFormat('EEEE, MMM d').format(DateTime.now()).toUpperCase();
  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HomeAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InfoChip(
                    icon: Icons.calendar_today,
                    iconColor: AppColors.darkGreen,
                    text: _formattedDate,
                    textColor: AppColors.darkGreen,
                  ),
                  StreamBuilder<int>(
                    stream: ProgressRepository().currentStreak(),
                    builder: (context, snap) {
                      final streak = snap.data ?? 0;
                      return InfoChip(
                        icon: Icons.local_fire_department,
                        iconColor: const Color(0xFFEF9900),
                        text: streak == 0
                            ? 'Start a streak'
                            : '$streak-Day Streak',
                        textColor: const Color(0xFF855300),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              StreamBuilder<User?>(
                stream: FirebaseAuth.instance.userChanges(),
                builder: (context, snap) {
                  final full = snap.data?.displayName?.trim() ?? '';
                  final first = full.isEmpty ? '' : full.split(' ').first;
                  return Text(
                    // 'Good morning,\nMohamed',
                    first.isEmpty ? '$_greeting,' : '$_greeting,\n$first',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 30,
                      height: 1.15,
                    ),
                  );
                },
              ),

              const SizedBox(height: 8),
              const Text(
                'Ready for sustainable wellness made for your real routine?',
                style: TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w400,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              const TodaysConstraintsCard(),
              const SizedBox(height: 24),
              const Row(
                children: [
                  Icon(Icons.fitness_center, color: AppColors.darkGreen),
                  SizedBox(width: 8),
                  Text(
                    "Today's Plan",
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                  ),
                  Spacer(),
                  InfoChip(
                    text: 'SMART MATCH',
                    textColor: Color(0xFF006E2F),
                    backgroundColor: AppColors.unSelectedCard,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                color: AppColors.white,
                child: Column(
                  children: [
                    PlanBanner(weightKg: widget.weightKg),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        InfoChip(
                          icon: Icons.apartment,
                          iconColor: AppColors.darkGreen,
                          text: 'No jumping (apartment \nfriendly)',
                          textColor: AppColors.darkGreen,
                          backgroundColor: AppColors.white,
                        ),
                        InfoChip(
                          text: 'Zero Equipment',
                          textColor: AppColors.muted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: CustomButton(
                        text: 'Start Workout',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  WorkoutDetailsPage(weightKg: widget.weightKg),
                            ),
                          );
                        },
                        icon: Icons.arrow_forward,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightBlueBox,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Text(
                          "Daily Rhythm ",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 20,
                          ),
                        ),
                        Spacer(),
                        Row(
                          children: [
                            Text(
                              'Real-time sync',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const SizedBox(height: 8),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 5,
                            child: StreamBuilder<Map<String, dynamic>>(
                              stream: ProgressRepository().todayLog(),
                              builder: (context, snapshot) =>
                                  CalorieProgressCard(
                                    currentCalories:
                                        (snapshot.data?['caloriesConsumed']
                                                as num?)
                                            ?.toInt() ??
                                        0,
                                    goalCalories:
                                        context
                                            .watch<UserPlanCubit>()
                                            .state
                                            .plan
                                            ?.mealPlan
                                            .targetCalories ??
                                        1800,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 6,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                HydrationCard(
                                  currentLiters: 2.1,
                                  goalLiters: 2.5,
                                ),
                                SizedBox(height: 10),
                                RecoveryTipCard(
                                  message: 'On track for the optimal recovery window tonight!',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // const SizedBox(height: 24),
              const TodaysMealsSection(),
              const SizedBox(height: 24),
              const QuickSolversSection(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:optilife_app/core/models/workout_plan.dart';
import 'package:optilife_app/core/services/plan/plan_history_repository.dart';
import 'package:optilife_app/core/services/plan/workout_options_cubit.dart';
import 'package:optilife_app/core/services/plan/workout_options_state.dart';
import 'package:optilife_app/features/wizard/cubit/selection_cubit.dart';
import 'package:optilife_app/core/theme/app_colors.dart';
import 'package:optilife_app/features/workout/presentation/pages/workout_details.dart';
import 'package:optilife_app/features/wizard/widgets/activity_match_controls.dart';
import 'package:optilife_app/features/wizard/widgets/consistency_tip.dart';
import 'package:optilife_app/features/wizard/widgets/workout_match_card.dart';

class WhatCanDo extends StatefulWidget {
  const WhatCanDo({super.key});

  @override
  State<WhatCanDo> createState() => _WhatCanDoState();
}

class _WhatCanDoState extends State<WhatCanDo> {
  String selectedTime = '20';
  String selectedEnergy = 'normal';
  List<WorkoutPlan> _savedPlans = [];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSavedPlans());
  }

  Future<void> _loadSavedPlans() async {
    final plans = await context.read<PlanHistoryRepository>().savedWorkouts();
    if (mounted) setState(() => _savedPlans = plans);
  }

  void _generate() {
    if (!mounted) return;
    final selection = context.read<SelectionCubit>().state;
    final minutes = int.tryParse(selectedTime.replaceAll('+', '')) ?? 30;
    context.read<WorkoutOptionsCubit>().generateWorkouts(
      profile: selection.toProfile(
        name: selection.name ?? '',
        email: selection.email ?? '',
      ),
      minutes: minutes,
    );
  }

  bool _dialogOpen = false;

  void _onState(BuildContext context, WorkoutOptionsState state) {
    final loading = state.status == WorkoutOptionsStatus.loading;
    if (loading && !_dialogOpen) {
      _dialogOpen = true;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Expanded(child: Text('Building your workouts...')),
            ],
          ),
        ),
      );
    } else if (!loading && _dialogOpen) {
      _dialogOpen = false;
      Navigator.of(context).pop();
    }
    if (state.status == WorkoutOptionsStatus.success) _loadSavedPlans();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Activity Detail',
          style: TextStyle(
            color: AppColors.darkText,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        // actions: const [
        //   Padding(
        //     padding: EdgeInsets.only(right: 16),
        //     child: CircleAvatar(
        //       radius: 16,
        //       backgroundImage: AssetImage('assets/images/Profile.png'),
        //     ),
        //   ),
        // ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MatcherIntro(),
              const SizedBox(height: 14),
              ActivityMatchControls(
                selectedTime: selectedTime,
                selectedEnergy: selectedEnergy,
                onTimeChanged: (value) {
                  setState(() => selectedTime = value);
                },
                onEnergyChanged: (value) =>
                    setState(() => selectedEnergy = value),
                onSurpriseMe: _surpriseMe,
              ),
      const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: _generate,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Generate Workouts',style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),),
                ),
              ),
              _MatchesHeading(
                count: context.watch<WorkoutOptionsCubit>().state.status ==
                        WorkoutOptionsStatus.success
                    ? context.read<WorkoutOptionsCubit>().state.plans.length
                    : _savedPlans.length,
              ),
              const SizedBox(height: 13),
              BlocListener<WorkoutOptionsCubit, WorkoutOptionsState>(
                listener: _onState,
                child: BlocBuilder<WorkoutOptionsCubit, WorkoutOptionsState>(
                  builder: (context, state) {
                    if (state.status == WorkoutOptionsStatus.loading) {
                      return const SizedBox(height: 200);
                    }
                    if (state.status == WorkoutOptionsStatus.failure) {
                      final selection = context.read<SelectionCubit>().state;
                      final location = selection.environments.isNotEmpty
                          ? selection.environments.first
                          : 'Home';
                      final equipment = selection.equipment ?? 'No equipment';
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(state.errorMessage ?? 'Something went wrong'),
                          TextButton(
                            onPressed: _generate,
                            child: const Text('Retry'),
                          ),
                          if (_savedPlans.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            const Text(
                              'Your Saved Workouts',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF182238),
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (var i = 0; i < _savedPlans.length; i++) ...[
                              WorkoutMatchCard.fromPlan(
                                _savedPlans[i],
                                location: location,
                                equipment: equipment,
                                weightKg: selection.weightKg?.toDouble(),
                                buttonColor: AppColors.darkGreen,
                                topMatch: i == 0,
                                onPreview: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => WorkoutDetailsPage(
                                      plan: _savedPlans[i],
                                      weightKg:
                                          selection.weightKg?.toDouble() ?? 70,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 13),
                            ],
                          ],
                        ],
                      );
                    }
                    final selection = context.read<SelectionCubit>().state;
                    final location = selection.environments.isNotEmpty
                        ? selection.environments.first
                        : 'Home';
                    final equipment = selection.equipment ?? 'No equipment';
                    final plans = state.status == WorkoutOptionsStatus.success
                        ? state.plans
                        : _savedPlans;
                    return Column(
                      children: [
                        for (var i = 0; i < plans.length; i++) ...[
                          WorkoutMatchCard.fromPlan(
                            plans[i],
                            location: location,
                            equipment: equipment,
                            weightKg: selection.weightKg?.toDouble(),
                            buttonColor: AppColors.darkGreen,
                            topMatch: i == 0,
                            onPreview: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => WorkoutDetailsPage(
                                  plan: plans[i],
                                  weightKg:
                                      selection.weightKg?.toDouble() ?? 70,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 13),
                        ],
                      ],
                    );
                  },
                ),
              ),
              const ConsistencyTip(),
            ],
          ),
        ),
      ),
    );
  }

  void _surpriseMe() {
    final random = Random();
    setState(() {
      selectedTime = ['10', '20', '30', '45+'][random.nextInt(4)];
      selectedEnergy = ['low', 'normal', 'high'][random.nextInt(3)];
    });
  }
}

class _MatcherIntro extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(Icons.bolt, color: Color(0xFF007333), size: 18),
          SizedBox(width: 3),
          Text(
            'INSTANT SMART MATCHER',
            style: TextStyle(
              color: Color(0xFF007333),
              fontSize: 13,
              letterSpacing: .4,
            ),
          ),
        ],
      ),
      SizedBox(height: 5),
      Text(
        'What can I do today?',
        style: TextStyle(
          fontSize: 23,
          height: 1.15,
          fontWeight: FontWeight.w800,
          color: Color(0xFF182238),
        ),
      ),
      SizedBox(height: 5),
      Text(
        'Tell us your time & energy. We adapt the workout instantly.',
        style: TextStyle(color: Color(0xFF4D594F), height: 1.35),
      ),
    ],
  );
}

class _MatchesHeading extends StatelessWidget {
  const _MatchesHeading({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        'Your Saved Workouts',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: Color(0xFF182238),
        ),
      ),
      SizedBox(width: 9),
      _MatchCount(count: count),
      Spacer(),
      Text(
        'Zero equipment needed',
        style: TextStyle(fontSize: 11, color: Color(0xFF687568)),
      ),
    ],
  );
}

class _MatchCount extends StatelessWidget {
  const _MatchCount({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: const BoxDecoration(
      color: Color(0xFFD8F4E6),
      shape: BoxShape.circle,
    ),
    child: Text(
      '$count',
      style: const TextStyle(
        color: AppColors.darkGreen,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

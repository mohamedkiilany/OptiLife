import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:optilife_app/core/models/workout.dart';
import 'package:optilife_app/core/models/workout_plan.dart';
import 'package:optilife_app/core/router/app_router.dart';
import 'package:optilife_app/core/theme/app_colors.dart';
import 'package:optilife_app/features/progress/data/progress_repository.dart';
import 'package:optilife_app/features/wizard/widgets/whatcanidowidgets.dart';
import 'package:optilife_app/features/workout/presentation/pages/workout_details.dart';

class ActiveWorkoutSession extends StatefulWidget {
  const ActiveWorkoutSession({
    super.key,
    required this.exercises,
    this.initialIndex = 0,
    this.plan,
  });

  final List<Workout> exercises;
  final int initialIndex;
  final WorkoutPlan? plan;

  @override
  State<ActiveWorkoutSession> createState() => _ActiveWorkoutSessionState();
}

class _ActiveWorkoutSessionState extends State<ActiveWorkoutSession> {
  late List<Workout> exercises;
  late int currentIndex;
  int remainingSeconds = 0;
  bool isRunning = false;
  bool isFinished = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    exercises = widget.exercises;
    currentIndex = widget.initialIndex;
    if (exercises.isNotEmpty) {
      remainingSeconds = _durationInSeconds(exercises[currentIndex]);
    }
  }

  int _durationInSeconds(Workout exercise) =>
      (exercise.durationMinutes * 60).round();

  String _formatTime(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void startTimer() {
    if (exercises.isEmpty || isFinished) return;
    if (timer != null && timer!.isActive) return;

    setState(() => isRunning = true);

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingSeconds > 1) {
        setState(() => remainingSeconds--);
      } else {
        t.cancel();
        ProgressRepository().markToday('workout');
        if (currentIndex < exercises.length - 1) {
          setState(() {
            currentIndex++;
            remainingSeconds = _durationInSeconds(exercises[currentIndex]);
            isRunning = false;
          });
        } else {
          t.cancel();
          setState(() {
            remainingSeconds = 0;
            isRunning = false;
            isFinished = true;
          });
          _showWorkoutCompletedDialog();
        }
      }
    });
  }

  void pauseTimer() {
    timer?.cancel();
    setState(() => isRunning = false);
  }

  void togglePlayPause() {
    if (isRunning) {
      pauseTimer();
    } else {
      startTimer();
    }
  }

  void resetTimer() {
    if (exercises.isEmpty) return;
    timer?.cancel();
    setState(() {
      isRunning = false;
      isFinished = false;
      remainingSeconds = _durationInSeconds(exercises[currentIndex]);
    });
  }

  void nextExercise() {
    if (currentIndex < exercises.length - 1) {
      timer?.cancel();
      setState(() {
        currentIndex++;
        isFinished = false;
        isRunning = false;
        remainingSeconds = _durationInSeconds(exercises[currentIndex]);
      });
    } else {
      timer?.cancel();
      if (mounted) {
        context.go(AppRouter.home);
      }
    }
  }

  void previousExercise() {
    if (currentIndex > 0) {
      timer?.cancel();
      setState(() {
        currentIndex--;
        isFinished = false;
        isRunning = false;
        remainingSeconds = _durationInSeconds(exercises[currentIndex]);
      });
    }
  }

  void add15Seconds() {
    if (exercises.isEmpty || isFinished) return;
    setState(() => remainingSeconds += 15);
  }

  void min15Seconds() {
    if (exercises.isEmpty || isFinished) return;
    setState(() => remainingSeconds -= 15);
  }

  void _showWorkoutCompletedDialog() {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Workout Completed!'),
        content: const Text(
          "Great job finishing all exercises in today's plan.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go(AppRouter.home);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (exercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Active Workout',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          leading: IconButton(
            onPressed: () => context.go(AppRouter.main),
            icon: Icon(Icons.arrow_back),
          ),
        ),
        body: const Center(
          child: Text(
            'No exercises found in your plan.',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
        ),
      );
    }

    final currentExercise = exercises[currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Workout details',
          onPressed: () {
            timer?.cancel();
            setState(() => isRunning = false);
            if (widget.plan != null) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => WorkoutDetailsPage(plan: widget.plan),
                ),
              );
            } else {
              context.go(AppRouter.workout);
            }
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text('Exercise ${currentIndex + 1} / ${exercises.length}'),
        centerTitle: true,
        actions: [
          // IconButton(
          //   onPressed: () {},
          //   icon: const Icon(Icons.volume_up_rounded),
          // ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 250,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            image: const DecorationImage(
                              fit: BoxFit.cover,
                              image: NetworkImage(
                                'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTLY6Nhvk3YYZJtn7Fg98QgYTXd5ZHPhBHGLF-jH9KzxQ&s=10',
                              ),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              CanIdoText(
                                colort: Color(0xFFEAEDFF),
                                iconcolor: AppColors.primaryTeal,
                                ic: Icons.circle,
                                text:
                                    'MOVE ${currentIndex + 1} OF ${exercises.length}',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          currentExercise.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          currentExercise.instructions,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.muted,
                            fontWeight: FontWeight.bold,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Timer Card
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'MET: ${currentExercise.met}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'TARGET: ${currentExercise.durationMinutes.toStringAsFixed(0)} MIN',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _formatTime(remainingSeconds),
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: isRunning ? pauseTimer : startTimer,
                            child: Text(isRunning ? 'Pause' : 'Start'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: resetTimer,
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: add15Seconds,
                              child: CanIdoText(
                                colort: const Color(0xFFEAEDFF),
                                iconcolor: AppColors.darkGreen,
                                ic: Icons.timer_outlined,
                                text: '+15s Rest ',
                                textcolor: AppColors.darkGreen,
                              ),
                            ),
                            InkWell(
                              onTap: min15Seconds,
                              child: CanIdoText(
                                colort: const Color(0xFFEAEDFF),
                                iconcolor: AppColors.darkGreen,
                                ic: Icons.timer_outlined,
                                text: '-15 sec ',
                                textcolor: AppColors.darkGreen,
                              ),
                            ),
                            // InkWell(
                            //   onTap: nextExercise,
                            //   child: CanIdoText(
                            //     colort: const Color(0xFFEAEDFF),
                            //     iconcolor: AppColors.darkGreen,
                            //     ic: Icons.skip_next_rounded,
                            //     text: 'Next Exercise',
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    InkWell(
                      onTap: currentIndex > 0 ? previousExercise : null,
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor: currentIndex > 0
                            ? null
                            : Colors.grey.shade300,
                        child: Icon(
                          Icons.skip_previous_rounded,
                          color: currentIndex > 0 ? Colors.black : Colors.grey,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: togglePlayPause,
                      child: CircleAvatar(
                        backgroundColor: const Color.fromARGB(255, 32, 198, 38),
                        radius: 40,
                        child: Icon(
                          isRunning ? Icons.pause : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: currentIndex < exercises.length - 1
                          ? nextExercise
                          : null,
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor: currentIndex < exercises.length - 1
                            ? null
                            : Colors.grey.shade300,
                        child: Icon(
                          Icons.skip_next_rounded,
                          color: currentIndex < exercises.length - 1
                              ? Colors.black
                              : Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.switch_account_rounded),
                    const SizedBox(width: 6),
                    const Text('Difficulty or Knee Discomfort?'),
                    TextButton(
                      onPressed: nextExercise,
                      child: const Text('Skip Exercise'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

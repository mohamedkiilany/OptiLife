import 'package:optilife_app/core/models/workout_plan.dart';

enum WorkoutOptionsStatus { initial, loading, success, failure }

class WorkoutOptionsState {
  final WorkoutOptionsStatus status;
  final List<WorkoutPlan> plans;
  final String? errorMessage;

  const WorkoutOptionsState({
    this.status = WorkoutOptionsStatus.initial,
    this.plans = const [],
    this.errorMessage,
  });

  WorkoutOptionsState copyWith({
    WorkoutOptionsStatus? status,
    List<WorkoutPlan>? plans,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WorkoutOptionsState(
      status: status ?? this.status,
      plans: plans ?? this.plans,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:optilife_app/core/services/optilife_api_service.dart';
import 'package:optilife_app/core/services/plan/plan_history_repository.dart';
import 'package:optilife_app/features/profile/model/user_profile.dart';
import 'workout_options_state.dart';

class WorkoutOptionsCubit extends Cubit<WorkoutOptionsState> {
  final OptiLifeApiService _apiService;
  final PlanHistoryRepository _historyRepository;
  CancelToken? _cancelToken;

  WorkoutOptionsCubit(this._apiService, this._historyRepository)
      : super(const WorkoutOptionsState());

  Future<void> generateWorkouts({
    required UserProfile profile,
    List<dynamic> recentWorkouts = const [],
    int? minutes,
  }) async {
    _cancelToken?.cancel('Cancelled due to new request');
    _cancelToken = CancelToken();

    emit(state.copyWith(status: WorkoutOptionsStatus.loading, clearError: true));

    try {
      final recent = recentWorkouts.isEmpty
          ? [
              ...await _historyRepository.getRecentWorkouts(1),
              ...await _historyRepository.workoutsBeforeToday(),
            ]
          : recentWorkouts;
      final plans = await _apiService.generateWorkouts(
        goal: profile.goal ?? 'Maintain Weight',
        level: profile.fitnessLevel ?? 'Beginner',
        time: (minutes ?? profile.availableMinutes ?? 30).toString(),
        environment: profile.environments.isNotEmpty
            ? profile.environments.first
            : 'Home',
        equipment: profile.equipment ?? 'None',
        recentWorkouts: recent,
        cancelToken: _cancelToken,
      );

      if (!isClosed) {
        await _historyRepository.replaceWorkoutOptions(plans);
        emit(
          state.copyWith(
            status: WorkoutOptionsStatus.success,
            plans: plans,
          ),
        );
      }
    } catch (e) {
      if (_cancelToken?.isCancelled ?? false) return;
      if (!isClosed) {
        emit(
          state.copyWith(
            status: WorkoutOptionsStatus.failure,
            errorMessage: e.toString().replaceFirst('Exception: ', ''),
          ),
        );
      }
    }
  }

  void cancelGeneration() {
    _cancelToken?.cancel('Cancelled by user');
    if (state.status == WorkoutOptionsStatus.loading) {
      emit(
        state.copyWith(
          status: state.plans.isNotEmpty
              ? WorkoutOptionsStatus.success
              : WorkoutOptionsStatus.initial,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('Cubit closed');
    return super.close();
  }
}

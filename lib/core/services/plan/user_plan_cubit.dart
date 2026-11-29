import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:optilife_app/core/constants/test_data.dart';
import 'package:optilife_app/core/models/user_plan.dart';
import 'package:optilife_app/core/services/optilife_api_service.dart';
import 'package:optilife_app/features/profile/model/user_profile.dart';
import 'user_plan_state.dart';

class UserPlanCubit extends Cubit<UserPlanState> {
  final OptiLifeApiService _apiService;
  CancelToken? _cancelToken;

  UserPlanCubit(this._apiService, {UserPlan? initialPlan})
      : super(
          UserPlanState(
            status: initialPlan != null
                ? UserPlanStatus.success
                : UserPlanStatus.initial,
            plan: initialPlan,
          ),
        );

  void loadMockPlan() {
    emit(
      state.copyWith(
        status: UserPlanStatus.success,
        plan: TestData.mockUserPlan,
        clearError: true,
      ),
    );
  }

  DateTime? _planDay;

  bool get hasTodayPlan {
    final d = _planDay;
    final now = DateTime.now();
    return state.plan != null &&
        d != null &&
        d.year == now.year &&
        d.month == now.month &&
        d.day == now.day;
  }

  Future<void> ensureTodayPlan({required UserProfile profile}) async {
    if (state.status == UserPlanStatus.loading || hasTodayPlan) return;
    await generatePlan(profile: profile);
    if (state.status == UserPlanStatus.success) _planDay = DateTime.now();
  }

  Future<void> generatePlan({
    required UserProfile profile,
    String activity = 'Lightly active',
    List<dynamic> recentWorkouts = const [],
    List<List<String>> recentMeals = const [],
  }) async {
    _cancelToken?.cancel('Cancelled due to new request');
    _cancelToken = CancelToken();

    emit(state.copyWith(status: UserPlanStatus.loading, clearError: true));

    try {
      final plan = await _apiService.generatePlan(
        goal: profile.goal ?? 'Maintain Weight',
        level: profile.fitnessLevel ?? 'Beginner',
        sex: profile.sex ?? 'Male',
        age: profile.age ?? 25,
        heightCm: profile.heightCm ?? 175,
        weightKg: profile.weightKg ?? 75,
        activity: activity,
        time: (profile.availableMinutes ?? 45).toString(),
        environment: profile.environments.isNotEmpty
            ? profile.environments.first
            : 'Home',
        equipment: profile.equipment ?? 'None',
        budget: profile.budget ?? 'Medium',
        diet: profile.dietPreferences.isNotEmpty
            ? profile.dietPreferences.first
            : 'None',
        dislikes: profile.dislikes,
        pantry: profile.ingredients,
        recentWorkouts: recentWorkouts,
        recentMeals: recentMeals,
        cancelToken: _cancelToken,
      );

      if (!isClosed) {
        emit(
          state.copyWith(
            status: UserPlanStatus.success,
            plan: plan,
          ),
        );
      }
    } catch (e) {
      if (_cancelToken?.isCancelled ?? false) return;
      if (!isClosed) {
        emit(
          state.copyWith(
            status: UserPlanStatus.failure,
            errorMessage: e.toString().replaceFirst('Exception: ', ''),
          ),
        );
      }
    }
  }

  void cancelGeneration() {
    _cancelToken?.cancel('Cancelled by user');
    if (state.status == UserPlanStatus.loading) {
      emit(
        state.copyWith(
          status: state.plan != null
              ? UserPlanStatus.success
              : UserPlanStatus.initial,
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

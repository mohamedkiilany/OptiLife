import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:optilife_app/core/constants/api_constants.dart';
import 'package:optilife_app/core/models/user_plan.dart';
import 'package:optilife_app/core/models/workout_plan.dart';

class OptiLifeApiService {
  final Dio _dio;

  OptiLifeApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 180),
          headers: {'Content-Type': 'application/json'},
        ),
      );

  Future<dynamic> call(
    String endpoint,
    String prompt, {
    CancelToken? cancelToken,
  }) async {
    try {
      final postRes = await _dio.post(
        ApiConstants.callEndpoint(endpoint),
        data: {
          'data': [prompt],
        },
        cancelToken: cancelToken,
      );

      final eventId = postRes.data['event_id'];
      final getRes = await _dio.get<String>(
        ApiConstants.eventEndpoint(endpoint, eventId),
        options: Options(responseType: ResponseType.plain),
        cancelToken: cancelToken,
      );

      final body = getRes.data ?? '';
      final dataLine = body
          .split('\n')
          .lastWhere((l) => l.startsWith('data: '), orElse: () => '');

      if (dataLine.isEmpty) {
        throw Exception("There's no response from server");
      }

      final List<dynamic> outputs = jsonDecode(dataLine.substring(6));
      if (outputs.isEmpty) {
        throw Exception('Empty response from server');
      }

      return outputs[0];
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) rethrow;
      throw Exception('Connection error: ${e.message}');
    }
  }

  Map<String, dynamic> parseJson(dynamic data) {
    if (data is! Map) {
      throw Exception('Unexpected response format');
    }
    final map = Map<String, dynamic>.from(data);

    if (map['status'] == 'unsupported' || map['status'] == 'error') {
      throw Exception(map['message'] ?? 'Unsupported request');
    }
    if (map['status'] == 'raw_error') {
      throw Exception('Failed to generate a valid response, please try again.');
    }
    return map;
  }

  Future<UserPlan> fetchPlan(String prompt, {CancelToken? cancelToken}) async {
    final data = await call(
      ApiConstants.generatePlan,
      prompt,
      cancelToken: cancelToken,
    );
    final map = parseJson(data);
    return UserPlan.fromJson(map);
  }

  Future<UserPlan> generatePlan({
    required String goal,
    required String level,
    required String sex,
    required int age,
    required num heightCm,
    required num weightKg,
    required String activity,
    required String time,
    required String environment,
    required String equipment,
    required String budget,
    String diet = 'None',
    List<String> dislikes = const [],
    List<String> pantry = const [],
    List<dynamic> recentWorkouts = const [],
    String region = 'Egypt/Middle East',
    List<List<String>> recentMeals = const [],
    CancelToken? cancelToken,
  }) async {
    final dislikesStr = dislikes.isEmpty ? '' : dislikes.join(', ');
    final pantryStr = pantry.isEmpty ? 'None' : pantry.join(', ');
    final recentWorkoutsJson = jsonEncode(recentWorkouts);
    final recentMealsJson = jsonEncode(recentMeals);

    final prompt =
        'Goal: $goal. '
        'Level: $level. '
        'Sex: $sex. '
        'Age: $age. '
        'Height: $heightCm cm. '
        'Weight: $weightKg kg. '
        'Activity: $activity. '
        'Time: $time mins. '
        'Environment: $environment. '
        'Equipment: $equipment. '
        'Budget: $budget. '
        'Diet: $diet. '
        'Dislikes: $dislikesStr. '
        'Pantry: $pantryStr. '
        'Recent workouts (newest day first): $recentWorkoutsJson. '
        'Region: $region. '
        'Recent meals (newest day first): $recentMealsJson.';

    return fetchPlan(prompt, cancelToken: cancelToken);
  }

  Future<List<WorkoutPlan>> fetchWorkouts(
    String prompt, {
    CancelToken? cancelToken,
  }) async {
    final data = await call(
      ApiConstants.workout,
      prompt,
      cancelToken: cancelToken,
    );
    final map = parseJson(data);
    final list = map['workout_plans'] as List<dynamic>? ?? [];
    return list
        .map((e) => WorkoutPlan.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<WorkoutPlan>> generateWorkouts({
    required String goal,
    required String level,
    required String time,
    required String environment,
    required String equipment,
    List<dynamic> recentWorkouts = const [],
    CancelToken? cancelToken,
  }) async {
    final recentWorkoutsJson = jsonEncode(recentWorkouts);

    final prompt =
        'Goal: $goal. '
        'Level: $level. '
        'Time: $time mins. '
        'Environment: $environment. '
        'Equipment: $equipment. '
        'Recent workouts (newest day first): $recentWorkoutsJson. '
        'Create workouts that differ from these recent workouts, especially '
        'the most recent day, by changing the workout type and exercise selection.';

    return fetchWorkouts(prompt, cancelToken: cancelToken);
  }

  Future<String> sendChatMessage(
    String message, {
    CancelToken? cancelToken,
  }) async {
    final data = await call(
      ApiConstants.chat,
      message.trim(),
      cancelToken: cancelToken,
    );
    return data.toString().trim();
  }
}

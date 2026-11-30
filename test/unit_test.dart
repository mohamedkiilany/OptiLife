
import 'package:flutter_test/flutter_test.dart';
import 'package:optilife_app/core/constants/enums.dart';
import 'package:optilife_app/core/models/fridge_scan_result.dart';
import 'package:optilife_app/core/models/meal.dart';
import 'package:optilife_app/core/models/user_plan.dart';
import 'package:optilife_app/core/models/workout.dart';
import 'package:optilife_app/core/models/workout_plan.dart';
import 'package:optilife_app/features/final_wizard/cubit/selection_cubit.dart' hide SelectionCubit;
import 'package:optilife_app/features/final_wizard/model/data.dart';
import 'package:optilife_app/features/profile/model/user_profile.dart';
import 'package:optilife_app/features/wizard/cubit/selection_cubit.dart';

void main(){
 

 group('selection cubit', (){ group('filter screen',(){ test('get email',(){
      final result = filterIngredients(category: null, query: '');
expect(result, isEmpty);
  });}

  
);

    test('returns all ingredients for "all" category with empty query', () {
      final result = filterIngredients(
        category: IngredientCategory.all,
        query: '',
      );

      expect(result.length, ingredients.length);
    });
    test('returns only items of the selected category', () {
      final result = filterIngredients(
        category: IngredientCategory.proteins,
        query: '',
      );

      expect(result, isNotEmpty);
      expect(
        result.every((i) => i.category == IngredientCategory.proteins),
        true,
      );
    });
    test('search is not case sensitive', () {
      final result = filterIngredients(
        category: IngredientCategory.all,
        query: 'eGgS',
      );

      expect(result.length, 1);
      expect(result.first.name, 'Eggs');
    });test('category and query work together', () {
      // "Rice" is in carbs, so searching it in vegetables finds nothing.
      final inCarbs = filterIngredients(
        category: IngredientCategory.carbs,
        query: 'rice',
      );
      final inVegetables = filterIngredients(
        category: IngredientCategory.vegetables,
        query: 'rice',
      );

      expect(inCarbs.map((i) => i.name), ['Rice']);
      expect(inVegetables, isEmpty);
    });

    test('returns empty list when nothing matches', () {
      final result = filterIngredients(
        category: IngredientCategory.all,
        query: 'zzzz',
      );

      expect(result, isEmpty);
    });
 });
    late SelectionCubit cubit;
      setUp(() {
    cubit = SelectionCubit();
  });

  tearDown(() {
    cubit.close();
  });
 group('selection wizard', (){
  test('select equ', (){
    cubit.selectEquipment('dumbell');
    expect(cubit.state.equipment, 'dumbell');
  });
   test('select equ twice', (){
    cubit.selectEquipment('dumbell');
        cubit.selectEquipment('dumbell');

    expect(cubit.state.equipment, null);
  });
   test('select enviroment', (){
    cubit.selectEnvironments('home');
    expect(cubit.state.environments, {'home'});
  });
   test('select enviroment twice', (){
    cubit.selectEnvironments('gym');
        cubit.selectEnvironments('gym');

    expect(cubit.state.environments, isEmpty);
  });
   test('set min', (){
    cubit.setAvailableMinutes(50);
    expect(cubit.state.availableMinutes, 50);
  });
   test('skip min ', (){
    cubit.skipAvailableMinutes();

    expect(cubit.state.availableMinutes, null);
  });
   test('set goal', (){
    cubit.setGoal('abs');
    expect(cubit.state.goal, 'abs');
  });
   test('set body metrics ', (){
    cubit.setBodyMetrics( sex: 'male',
    age: 18,
    heightCm: 180,
    weightKg: 70,);

    expect(cubit.state.sex, 'male');
  expect(cubit.state.age, 18);
  expect(cubit.state.heightCm, 180);
  expect(cubit.state.weightKg, 70);
  });
   test('load profile', (){
     final profile = UserProfile(name: '', email: ''
    // Add the required profile fields here
  );

  cubit.loadFromProfile(profile);

  expect(cubit.state.name, profile.name);
  expect(cubit.state.email, profile.email);
  });
   test('reset', (){
   cubit.reset();
   expect(cubit.state.environments, isEmpty);
  expect(cubit.state.age, 28);
  expect(cubit.state.heightCm, 178);
  expect(cubit.state.weightKg, 76);
  });
 });
 group('meal', (){
  test('meal from jason', (){
final res=Meal.fromJson({
    'meal_type': 'breakfast',
  'name': 'Chicken Salad',
  'calories': 350,
  'protein_g': 30.0,
  'carbs_g': 25.0,
  'fat_g': 12.0,
  'ingredients': [
    'Chicken',
    'Lettuce',
    'Tomatoes',
    'Olive Oil',
  ],
  'steps': [
    'Cook the chicken',
    'Chop the vegetables',
    'Mix everything together',
  ],
  'prep_minutes': 20,
});
  expect(res.name, 'Chicken Salad');
  expect(res.calories, 350);
  expect(res.protein, 30.0);
  expect(res.carbs, 25.0);
  expect(res.fat, 12.0);
  expect(res.ingredients, [
    'Chicken',
    'Lettuce',
    'Tomatoes',
    'Olive Oil',
  ]);
  expect(res.steps, [
    'Cook the chicken',
    'Chop the vegetables',
    'Mix everything together',
  ]);
  expect(res.prepMinutes, 20);
  expect(res.type, MealType.breakfast);
  }
   
  );
 });
 group('frigde scan', (){
test('return fridge jason no input', (){
  final res=FridgeRecipe.fromJson( { 'name': 'Chicken Salad',
  });
expect(res.name, 'Chicken Salad');
expect(res.calories, 0);
expect(res.protein, 0.0);
expect(res.carbs, 0.0);
expect(res.fat, 0.0);
expect(res.prepMinutes, 0);
expect(res.estimatedCost, 0.0);

expect(res.missingIngredients, isEmpty);

expect(
  res.preparation,
 '',
);});
test('return fridge jason', (){
  final res=FridgeRecipe.fromJson( { 'name': 'Chicken Salad',
  'calories': 350,
  'protein_g': 30.0,
  'carbs_g': 25.0,
  'fat_g': 12.0,
  'prep_minutes': 20,
  'estimated_cost': 75.0,
  'missing_ingredients': [
    'Olive Oil',
    'Lemon',
  ],
  'preparation': 'Cook the chicken, chop the vegetables, and mix everything together.',});
expect(res.name, 'Chicken Salad');
expect(res.calories, 350);
expect(res.protein, 30.0);
expect(res.carbs, 25.0);
expect(res.fat, 12.0);
expect(res.prepMinutes, 20);
expect(res.estimatedCost, 75.0);

expect(res.missingIngredients, [
  'Olive Oil',
  'Lemon',
]);

expect(
  res.preparation,
  'Cook the chicken, chop the vegetables, and mix everything together.',
);});
test('FridgeScanResult  json', () {
  final res = FridgeScanResult.fromJson({
    'ingredients': [
      'Chicken',
      'Tomatoes',
      'Lettuce',
    ],
    'recipes': [
      {
        'name': 'Chicken Salad',
        'calories': 350,
        'protein_g': 30.0,
        'carbs_g': 25.0,
        'fat_g': 12.0,
        'prep_minutes': 20,
        'estimated_cost': 75.0,
        'missing_ingredients': ['Olive Oil'],
        'preparation': 'Cook chicken and mix with vegetables.',
      },
      {
        'name': 'Tomato Soup',
        'calories': 180,
        'protein_g': 8.0,
        'carbs_g': 22.0,
        'fat_g': 5.0,
        'prep_minutes': 15,
        'estimated_cost': 40.0,
        'missing_ingredients': [],
        'preparation': 'Boil tomatoes and blend until smooth.',
      },
    ],
  });

  // Ingredients
  expect(res.ingredients, [
    'Chicken',
    'Tomatoes',
    'Lettuce',
  ]);

  // Recipes
  expect(res.recipes.length, 2);

  // First recipe
  expect(res.recipes[0].name, 'Chicken Salad');
  expect(res.recipes[0].calories, 350);
  expect(res.recipes[0].protein, 30.0);
  expect(res.recipes[0].carbs, 25.0);
  expect(res.recipes[0].fat, 12.0);
  expect(res.recipes[0].prepMinutes, 20);
  expect(res.recipes[0].estimatedCost, 75.0);
  expect(res.recipes[0].missingIngredients, ['Olive Oil']);
  expect(
    res.recipes[0].preparation,
    'Cook chicken and mix with vegetables.',
  );

  // Second recipe
  expect(res.recipes[1].name, 'Tomato Soup');
  expect(res.recipes[1].calories, 180);
  expect(res.recipes[1].protein, 8.0);
  expect(res.recipes[1].carbs, 22.0);
  expect(res.recipes[1].fat, 5.0);
  expect(res.recipes[1].prepMinutes, 15);
  expect(res.recipes[1].estimatedCost, 40.0);
  expect(res.recipes[1].missingIngredients, isEmpty);
  expect(
    res.recipes[1].preparation,
    'Boil tomatoes and blend until smooth.',
  );
});

// Empty JSON test
test('FridgeScanResult  empty JSON', () {
  final res = FridgeScanResult.fromJson({});

  expect(res.ingredients, isEmpty);
  expect(res.recipes, isEmpty);
});
 });


  group('WorkoutPlan Tests', () {
  test('WorkoutPlan from JSON', () {
    final res = WorkoutPlan.fromJson({
      'type': 'Strength',
      'duration_minutes': 30,
      'circuit_instructions': [
        'Repeat 3 times',
        'Rest for 30 seconds',
      ],
      'exercises': [
        {
          'name': 'Push-ups',
          'met': 8.0,
          'duration_minutes': 10.0,
          'instructions': 'Keep your back straight',
        },
        {
          'name': 'Squats',
          'met': 5.0,
          'duration_minutes': 20.0,
          'instructions': 'Keep your knees aligned',
        },
      ],
    });

    expect(res.type, 'Strength');
    expect(res.duration, 30);
    expect(res.circuitInstructions.length, 2);
    expect(res.exercises.length, 2);
    expect(res.exercises[0].name, 'Push-ups');
    expect(res.exercises[1].name, 'Squats');
  });
});group('Workout Tests', () {
  test('Workout from JSON', () {
    final res = Workout.fromJson({
      'name': 'Push-ups',
      'met': 8.0,
      'duration_minutes': 10.0,
      'instructions': 'Keep your back straight',
    });

    expect(res.name, 'Push-ups');
    expect(res.met, 8.0);
    expect(res.durationMinutes, 10.0);
    expect(res.instructions, 'Keep your back straight');
  });
});
group('user profile', (){
test('set user profile', (){
final res=UserProfile(name: 'yassin', email: 'yassin2@gamil.com',);
expect(res.name, 'yassin');
expect(res.email, 'yassin2@gamil.com');
expect(res.equipment,null );
expect(res.age, null);


});
});
} 
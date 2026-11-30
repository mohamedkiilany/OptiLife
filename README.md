# OptiLife

OptiLife is a Flutter wellness app that builds personalized workout and meal plans around a user's goals, schedule, equipment, food preferences, and available ingredients. It includes workout timers, meal logging, hydration and calorie progress, profile settings, and a fridge scanner that suggests recipes from a photo.

## Requirements

- Flutter SDK with Dart **3.13.3 or later** (see the SDK constraint in `pubspec.yaml`).
- Android Studio, Xcode, or another Flutter-supported toolchain for the platform you want to run.
- A configured Firebase project for authentication, Firestore, App Check, and Firebase AI features.
- Access to the OptiLife plan-generation backend for AI workout and meal plan generation.

## Run locally

```sh
git clone <repository-url>
cd optilife_app
flutter pub get
flutter run
```

To select a device explicitly:

```sh
flutter devices
flutter run -d <device-id>
```

The app initializes Firebase in `lib/main.dart`. Firebase platform options are in `lib/firebase_options.dart`; Android also uses `android/app/google-services.json`. If you are connecting a different Firebase project, configure it with FlutterFire and replace the platform configuration files. Enable the Firebase products and authentication providers used by the app in that project. App Check is initialized in `main.dart`; adjust its debug providers for local development and use the appropriate provider for release builds.

The workout and meal plan API base URL is defined in `lib/core/constants/api_constants.dart`. Point it to a reachable backend before using plan generation. The fridge scanner uses Firebase AI through `GeminiScanService`.

## Main app areas

- **Home:** today's workout plan, constraints, meals, and daily rhythm.
- **What Can I Do?:** generate workout options and preview saved workouts.
- **Workout timer:** run a plan exercise by exercise; each exercise timer starts when the user presses Start.
- **Meals:** view meal details, mark meals eaten or cancel that action, and track consumed calories.
- **Fridge scanner:** identify ingredients and suggest recipes from an image.
- **Progress and profile:** review activity and update personal goals and constraints.

## Data storage

- Firebase Authentication handles accounts and sign-in.
- Cloud Firestore stores user profile data and dated activity logs, including meals eaten and calories consumed.
- SQLite (`sqflite`) stores daily plan history and the locally saved workout options.

## Project layout

```text
lib/
  core/          Models, routing, shared services, and app configuration
  features/      Auth, onboarding, profile, home, workout, wizard, and progress UI
  app.dart       Dependency providers and MaterialApp configuration
  main.dart      Firebase initialization and app entry point
assets/images/   App image assets
```

State management uses Cubit/Bloc. Navigation uses `go_router`.

## Useful commands

```sh
flutter analyze
flutter test
flutter build apk       # Android APK
flutter build appbundle # Android Play Store bundle
```

For platform-specific setup and deployment steps, see the [Flutter documentation](https://docs.flutter.dev/) and [Firebase for Flutter documentation](https://firebase.google.com/docs/flutter/setup).

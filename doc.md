# OptiLife — Project Documentation

> A Flutter wellness application that builds a **personalized daily plan** (workouts + meals)
> around your real routine, constraints, and budget — and adapts it instantly when your day changes.

---

## 1. Presentation (About the App)

### What is OptiLife?
OptiLife is a mobile-first wellness companion for people who want to **eat better and train
consistently without overhauling their life**. Instead of generic plans, it learns your goal,
body stats, available time, training environment, equipment, budget, dietary preferences, and the
food you actually have at home — then generates a realistic day plan for you.

### The problem it solves
- Most fitness apps assume a gym, lots of time, and expensive ingredients.
- People give up because plans don't fit their **real** constraints (small apartment, 20 minutes,
  low budget, no equipment, specific diet).
- OptiLife adapts to *your* day: "I only have 10 minutes" → it reshapes the workout instantly.

### Key highlights (slide outline)
1. **Personalized onboarding wizard** — goal, time, environment, equipment, budget, diet,
   food availability, and a fitness baseline (age/height/weight/sex).
2. **AI plan generation** — a daily plan with a workout circuit and four meals
   (breakfast, lunch, snack, dinner) with calories and macros.
3. **Smart Workout Matcher** — "What can I do today?" generates new workouts for the time and
   energy you have right now, avoiding repeats of recent sessions.
4. **AI Coach chat** — a conversational assistant to adapt meals and workouts to your day.
5. **Fridge Scanner** — snap a photo of your fridge/pantry and get cheap, realistic recipes
   (in EGP) using mostly what you already have.
6. **Guided workout session** — a timer-driven step-by-step workout player.
7. **Progress & metrics** — weight chart, workout consistency, active streaks, and an activity
   heatmap backed by real daily logs.
8. **Reminders** — local notifications for workouts, meals, hydration, and streaks.

### Target users
Busy professionals, students, and families in Egypt / the Middle East who want sustainable
wellness on a budget, at home or in a gym.

### Differentiators
- Constraint-first personalization (apartment-friendly, zero-equipment, budget-aware).
- Region-aware (prices in EGP, local food context).
- Adapts in real time via chat and the Smart Matcher.
- Offline-first history (plans stored locally with SQLite).

---

## 2. Technologies Used

### Core framework & language
| Technology | Version | Purpose |
|---|---|---|
| **Flutter** | 3.47.4 (stable) | Cross-platform UI toolkit |
| **Dart** | 3.13.3 | Programming language (SDK `^3.13.3`) |
| **Material 3** | (bundled) | Design system / theming |

### State management & navigation
| Package | Version | Purpose |
|---|---|---|
| `bloc` | ^9.2.1 | Core state-management primitives (Cubits) |
| `flutter_bloc` | ^9.1.1 | Flutter bindings for Bloc/Cubit |
| `go_router` | ^18.1.0 | Declarative routing & auth redirects |

### Firebase (backend / auth / AI)
| Package | Version | Purpose |
|---|---|---|
| `firebase_core` | ^5.2.0 | Firebase initialization |
| `firebase_auth` | ^7.1.0 | Email/password + Google sign-in |
| `google_sign_in` | ^7.2.0 | Google OAuth sign-in |
| `cloud_firestore` | ^7.2.0 | User profiles, daily logs, weight logs |
| `firebase_app_check` | ^0.5.2 | App integrity / abuse protection |
| `firebase_ai` | ^5.2.0 | Gemini generative model (fridge scanning) |

### Networking & external AI backend
| Package | Version | Purpose |
|---|---|---|
| `dio` | ^5.11.1 | HTTP client for the Gradio AI backend (plan/workout/chat) |

### Local persistence
| Package | Version | Purpose |
|---|---|---|
| `sqflite` | ^2.4.2 | Local SQLite database (plan history, saved workouts) |
| `path` | ^1.9.1 | Cross-platform path building for the DB file |
| `shared_preferences` | ^2.5.6 | Persist reminder on/off settings |

### Notifications
| Package | Version | Purpose |
|---|---|---|
| `flutter_local_notifications` | ^19.5.0 | Scheduled local notifications |
| `flutter_timezone` | ^5.1.1 | Resolve device timezone |
| `timezone` | ^0.10.1 | Timezone data for zoned scheduling |

### UI / media / utilities
| Package | Version | Purpose |
|---|---|---|
| `image_picker` | ^1.2.4 | Capture/pick fridge photos |
| `fl_chart` | ^1.3.1 | Weight progress chart |
| `intl` | ^0.20.3 | Date/number formatting |
| `cupertino_icons` | ^1.0.8 | iOS-style icons |

### Tooling & quality
| Tool | Version | Purpose |
|---|---|---|
| `flutter_lints` | ^6.0.0 | Recommended lint rules (`analysis_options.yaml`) |
| `flutter_test` | (SDK) | Widget/unit testing |
| **Firebase project** | `optilife-36e6f` | Cloud backend (see `firebase.json`) |

### AI / ML services (external)
- **Gemini** (via `firebase_ai`, model `gemini-4-hydrogen`) — vision model for fridge scanning,
  returns structured JSON recipes.
- **Gradio AI backend** (hosted, `trycloudflare.com` tunnel) — text endpoints
  `generate_plan`, `workout`, `chat` used for plan/workout/chat generation.

---

## 3. Features (Functional Map)

### 3.1 Onboarding & Auth
- Splash screen → onboarding carousel.
- Email/password sign-in and sign-up.
- Google sign-in (web popup + native `google_sign_in`).
- Password reset email.
- Friendly, mapped error messages for common Firebase auth errors.
- Auth-aware routing: unauthenticated users are redirected to sign-in; onboarding completion
  decides between the goal wizard and home.

### 3.2 Personalization Wizard (multi-step)
1. **Goal** selection (lose weight / gain muscle / maintain / improve fitness).
2. **Available time** selection (10/20/30/45+ minutes).
3. **Training environment** (home / gym / outdoors).
4. **Equipment** (none / dumbbells / bands / gym).
5. **Budget** (low / medium / high).
6. **Dietary preferences** and **disliked foods**.
7. **Food availability / pantry** ingredients.
8. **Fitness baseline** (sex, age, height, weight).
9. **AI generation screen** with animated progress checklist → builds the daily plan.

All wizard selections are held in a `SelectionCubit` and persisted to Firestore per step.

### 3.3 Home Dashboard
- Time-aware greeting and current date.
- Daily streak chip (from real workout logs).
- "Today's Constraints" card.
- Today's plan banner with **Start Workout**.
- Daily Rhythm: calorie progress ring, hydration card, recovery tip.
- Today's meals section (mark meals eaten → updates calorie totals).
- Quick solvers section (shortcuts, e.g. fridge scanner).

### 3.4 Smart Workout Matcher ("What can I do today?")
- Pick **time** and **energy** (or "Surprise me").
- Generates fresh workouts via the AI backend, avoiding recent workouts.
- Shows saved workouts from local SQLite when offline.
- Preview any workout → guided session.

### 3.5 AI Coach (Chat)
- Conversational assistant with suggestion chips
  ("I only have 10 minutes", "Show cheaper dinner", "Swap lunch lighter").
- Streaming-style typing indicator, cancelable requests, clear chat.

### 3.6 Fridge Scanner
- Pick/capture a photo → Gemini vision model.
- Returns detected ingredients + 3 recipes (calories, macros, prep time, cost in EGP,
  missing ingredients, steps), personalized with the user's profile.

### 3.7 Guided Workout Session
- Timer per exercise, play/pause, skip, progress across the circuit.
- Marks the day's workout complete in Firestore when finished.

### 3.8 Progress & Metrics
- Weight logging + weight line chart (needs 5 entries).
- Workout consistency card, active streak + best streak.
- Activity heatmap (opened / workout / meals per day).
- All backed by Firestore `dailyLogs` and `weightLogs`.

### 3.9 Profile & Settings
- View/edit profile fields (name, goal, body metrics, diet, dislikes, pantry…).
- Settings: reminders toggles (morning workout, meal prep, hydration, streak warning),
  account actions, sign out.

### 3.10 Reminders (local notifications)
- Daily zoned notifications scheduled via `flutter_local_notifications` + `timezone`.
- Hydration reminders at 10:00 / 14:00 / 18:00.
- Preferences persisted with `shared_preferences`.

---

## 4. Architecture

### Pattern
Feature-first, layered architecture using **Cubits** (BLoC) for state and
**repositories** for data access, wired together with `MultiRepositoryProvider` /
`MultiBlocProvider` in `app.dart`.

```
UI (Widgets/Screens)
      │  watch/read
Cubits (SelectionCubit, AuthCubit, UserPlanCubit, WorkoutOptionsCubit, ChatCubit)
      │  call
Repositories / Services (AuthRepository, ProfileRepository, OptiLifeApiService,
      │                   GeminiScanService, PlanHistoryRepository, ProgressRepository)
      │
Firebase (Auth, Firestore, App Check, AI) · Gradio backend · SQLite · SharedPreferences
```

### Providers (from `lib/app.dart`)
- **RepositoryProviders**: `AuthRepository`, `ProfileRepository`, `OptiLifeApiService`,
  `PlanHistoryRepository`.
- **BlocProviders**: `SelectionCubit`, `AuthCubit`, `UserPlanCubit`, `WorkoutOptionsCubit`.

### Routing
`go_router` with a global `redirect` that:
- Sends unauthenticated users to `/signin` (except public routes).
- On `/onboarding`, checks `onboardingCompleted` in Firestore → `/home` or `/goal`.
- Refreshes on Firebase `authStateChanges`.

---

## 5. Project Structure

```text
lib/
├── app.dart                     # Root: providers + MaterialApp.router
├── main.dart                    # Entry: Firebase init + App Check
├── firebase_options.dart        # Generated Firebase config
├── core/
│   ├── constants/               # api_constants, enums, test_data
│   ├── error/                   # exceptions, failures
│   ├── models/                  # UserPlan, WorkoutPlan, Workout, Meal, MealPlan,
│   │                            # FridgeScanResult, ChatMessage
│   ├── notifications/           # ReminderNotifications (local notifications)
│   ├── router/                  # AppRouter + GoRouterRefreshStream
│   ├── services/
│   │   ├── optilife_api_service.dart   # Gradio backend client (Dio)
│   │   ├── gemini_scan_service.dart    # Gemini fridge scan
│   │   └── plan/                # user_plan_cubit, workout_options_cubit,
│   │                            # chat_cubit, plan_history_repository (SQLite)
│   └── theme/                   # AppTheme, AppColors
└── features/
    ├── auth/                    # sign-in, sign-up, AuthCubit, AuthRepository
    ├── onboarding/              # splash + onboarding
    ├── progress/                # goals/time selection + progress screen & charts
    ├── wizard/                  # multi-step wizard, matcher, active session, AI gen
    ├── final_wizard/            # fitness baseline, food availability
    ├── home/                    # dashboard, assistant, fridge scanner, widgets
    ├── workout/                 # workout details page
    └── profile/                 # profile, settings, repositories, models
assets/images/                   # logos, exercise/food images, icons
test/widget_test.dart            # Flutter widget test
```

---

## 6. Application Flow

```
Splash → Onboarding → (Auth: Sign in / Sign up)
        │
        ▼ (authenticated)
   Onboarding completed?
   ├─ No  → Goal → Time → Training → Equipment → Budget → Diet →
   │         Food → Fitness baseline → AI Generate → Home
   └─ Yes → Home
                 │
   ┌─────────────┼──────────────┬───────────────┬──────────────┐
 Home          Plan(Matcher)   Assistant       Progress        Profile
```

Bottom navigation tabs: **Home · Plan · Assistant · Progress · Profile**.

---

## 7. Data Model Summary

| Model | Key fields |
|---|---|
| `UserProfile` | name, email, goal, availableMinutes, environments, equipment, budget, dietPreferences, dislikes, fitnessLevel, sex, age, heightCm, weightKg, ingredients, onboardingCompleted |
| `UserPlan` | workoutPlan + mealPlan |
| `WorkoutPlan` | type, duration, circuitInstructions, exercises[] |
| `Workout` | name, met, durationMinutes, instructions |
| `MealPlan` | budgetLevel, targetCalories, totalPlanCalories, breakfast/lunch/snack/dinner |
| `Meal` | type, name, calories, ingredients, steps, prepMinutes, protein/carbs/fat |
| `FridgeScanResult` | ingredients[], recipes[] (`FridgeRecipe` with cost/macros) |
| `ChatMessage` | text, isUser |

Local SQLite (`plan_history.db`): `daily_plans` (per-day plan JSON) and
`saved_workouts` (workout options).

---

## 8. Getting Started

### Requirements
- Flutter SDK 3.47.4+ / Dart 3.13.3+
- A configured Firebase project (`optilife-36e6f`) — `google-services.json` present
- A development device/emulator (Android, iOS, web, or desktop)

### Install & run
```powershell
flutter pub get
flutter run
```

### Run on a specific platform
```powershell
flutter run -d windows
flutter run -d chrome
flutter run -d android
```

### Common commands
```powershell
dart format .          # format
flutter analyze        # static analysis
flutter test           # run tests
flutter pub outdated   # check dependency updates
```

---

## 9. Testing

### Static analysis — PASSED
```
flutter analyze
Analyzing optilife_app...
No issues found! (ran in 101.8s)
```
The codebase is clean with **zero analyzer issues** against `flutter_lints`.

### Test suite — FAILED (stale template test)
```
flutter test
00:00 +0 -1: Counter increments smoke test [E]
Some tests failed.
```

**Root cause (not an app defect):**
`test/widget_test.dart` is the **unmodified default Flutter counter template**. It:
1. Builds the real `App`, which initializes `FirebaseAuth.instance` inside the router —
   but the test harness never calls `Firebase.initializeApp()`, so it throws
   `[core/no-app] No Firebase App '[DEFAULT]' has been created`.
2. Then expects the template texts `"Lifestyle Discovery"` and a counter (`0`/`1`) and a
   `+` FAB that **do not exist** in OptiLife, so the `find` assertions fail.

**What this means:** the failure reflects an out-of-date placeholder test and a missing test
Firebase setup — **not** a defect in application code (confirmed by the clean `flutter analyze`).

**Recommended fix (to make the suite green):**
- Initialize Firebase in the test (mock or `setupFirebaseAuthMocks` / `fake Firebase`), or
  inject a fake `AuthRepository`/router for widget tests.
- Replace the counter assertions with OptiLife-specific expectations (e.g., splash → onboarding).

### Manual QA checklist
- [ ] Sign up / sign in / Google sign-in / password reset
- [ ] Complete the wizard and reach the AI generation → home
- [ ] Start a workout session and finish it (streak increments)
- [ ] Mark meals eaten (calorie total updates)
- [ ] Generate workouts via Smart Matcher (time/energy)
- [ ] Chat with the AI Coach
- [ ] Scan a fridge photo and receive recipes
- [ ] Log weight 5× → weight chart appears
- [ ] Toggle reminders in Settings (notifications fire)

---

## 10. External Dependencies / Configuration Notes
- **Gradio backend base URL** is set in `lib/core/constants/api_constants.dart`
  (currently a `trycloudflare.com` tunnel — update when the backend is redeployed).
- **Gemini model** name is set in `lib/core/services/gemini_scan_service.dart`
  (`gemini-4-hydrogen`).
- **Firebase** config in `lib/firebase_options.dart` and `android/app/google-services.json`.
- **Google OAuth** web client id is embedded in `auth_repository.dart`.

---

## 11. Future Plans (Roadmap)

### 11.1 Subscription & Plan Upgrades for Users
- Introduce **tiered plans** (e.g., Free / Plus / Pro) with a clear upgrade flow.
- **Free**: core daily plan, basic matcher, limited AI generations per day.
- **Plus / Pro (paid)**: unlimited AI generations, advanced progress analytics,
  deeper personalization, priority generation speed, and exclusive recipes/workouts.
- Add billing integration (e.g., Google Play Billing / Stripe) and entitlement checks
  that gate premium features.
- Show an **Upgrade** entry point in Profile/Settings and contextual prompts when a
  free limit is reached.

### 11.2 Enhanced In-App Hydration
- Make hydration **fully interactive**: log water intake (glasses/bottles) with a
  tappable tracker instead of static values.
- Compute a **personalized daily water goal** from body stats and activity level.
- Add **streak/achievement** feedback and visual fill animation on the hydration card.
- Persist hydration logs per day (Firestore `dailyLogs`) and show weekly history.
- Smarter **hydration reminders** that adapt to the user's schedule and logged intake.

### 11.3 "What Can I Do Today?" in Quick Solvers
- Surface the **Smart Workout Matcher** ("What can I do today?") directly inside the
  Home **Quick Solvers** section for one-tap access.
- Allow quick time/energy selection inline, then jump straight into a generated workout
  or the full matcher screen.
- Keep it in sync with the Plan tab so saved/generated workouts stay consistent.

### 11.4 Train the Model with Extra Data to Enhance Results
- **Collect more training data**: expand the dataset with additional meals, workouts,
  regional (Egyptian/Middle Eastern) recipes, and varied body/constraint profiles.
- **Retrain / fine-tune** the plan, workout, and chat models on this richer dataset to
  improve relevance, variety, and constraint adherence.
- Add **feedback loops** (e.g., mark meals/workouts as helpful, skipped, or repeated) to
  continuously improve recommendations.
- Improve **personalization quality** (calorie/macro accuracy, budget fit, prep-time fit)
  and reduce repetitive suggestions.
- Track quality metrics (adherence, variety, user ratings) before/after retraining.

---

*Generated for the OptiLife Flutter project — documentation & presentation reference.*
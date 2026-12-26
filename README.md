# FitTrack Pro

**A Flutter fitness-tracking app for planning workouts, tracking training sessions, exploring exercises, and monitoring activity and body metrics.**

FitTrack Pro is a mobile application built with Flutter and Dart. It brings workout planning, guided session tracking, an exercise library, daily activity goals, workout history, and body metrics into one app. An accompanying FastAPI backend provides account authentication and optional cloud-backed workout history.

<p align="center">
  <img src="screenshots/home-daily-activity-rings.jpeg" alt="FitTrack Pro Home dashboard showing daily activity rings for calories, workout time, and workout completion" width="250">
</p>

<p align="center">
  <em>Home dashboard — daily activity rings and goal progress.</em>
</p>

---

## Features

### Home dashboard and daily activity

- Daily activity rings for calories burned, workout duration, and completed-workout progress.
- Daily progress summary and latest workout information.
- Daily calorie and workout-time targets, plus a weekly workout-day goal.
- Activity is calculated from saved workout records. Early-ended sessions contribute their recorded activity but do not count as completed workouts.

<p align="center">
  <img src="screenshots/home-todays-progress.jpeg" alt="Home screen showing today's progress and activity totals" width="245">
  <img src="screenshots/home-latest-workout.jpeg" alt="Home screen showing the latest legs workout and workout statistics" width="245">
</p>

### Workout planning and tracking

- Generate a workout plan using training preferences.
- Browse existing workout templates and training splits.
- View a weekly schedule with training days and recovery days.
- Start workouts from the planned schedule.
- Track exercises, sets, repetitions, weights, and workout progress.
- Record workout duration, calories, and training volume where available.
- Distinguish completed workouts from sessions ended early.
- View a workout completion summary.

<p align="center">
  <img src="screenshots/workout-dashboard-options.jpeg" alt="Workout screen with workout planning and training options" width="245">
  <img src="screenshots/workout-category-selection.jpeg" alt="Workout category selection for chest, back, legs, shoulders, arms, and cardio" width="245">
  <img src="screenshots/workout-template-selection.jpeg" alt="Choose an existing workout template" width="245">
  <img src="screenshots/weekly-workout-plan.jpeg" alt="Weekly workout plan with training and recovery days" width="245">
</p>

<p align="center">
  <img src="screenshots/workout-plan-overview.jpeg" alt="Workout plan overview with training preferences and weekly schedule" width="245">
  <img src="screenshots/legs-workout-session-set-tracking.jpeg" alt="Legs workout session showing set tracking and exercise completion" width="245">
  <img src="screenshots/legs-workout-session-exercise-progress.jpeg" alt="Legs workout session showing exercise progress, sets, and repetitions" width="245">
</p>

<p align="center">
  <img src="screenshots/workout-completion-summary.jpeg" alt="Workout completed summary with exercises, sets, duration, and volume" width="245">
</p>

### Exercise Hub and library

- Browse and search the exercise library.
- Filter exercises by muscle group.
- View exercise instructions and bundled demonstration media.
- Suggest an exercise for possible inclusion.
- The 3D Exercise Studio is presented as a coming-soon preview, not as a completed interactive 3D exercise library.

<p align="center">
  <img src="screenshots/exercise-hub.jpeg" alt="Exercise Hub with Exercise Library, 3D Exercise Studio preview, and Suggest an Exercise" width="245">
  <img src="screenshots/exercise-library.jpeg" alt="Exercise Library with search, muscle group filters, and exercise entries" width="245">
</p>

### Workout history

- Day, Week, and Month views with date navigation.
- Session-level details and completion status.
- Weekly activity summaries and charts.
- Monthly activity calendar and consistency overview.
- Existing workout records can be deleted from history.

<p align="center">
  <img src="screenshots/workout-history-day-view.jpeg" alt="Workout History day view showing daily workout totals and sessions" width="245">
</p>

### Body Metrics

- BMI calculator with metric and imperial unit options.
- Weight-entry history and progress overview.
- Optional body measurements.
- Waist-to-height ratio display.

<p align="center">
  <img src="screenshots/body-metrics-overview.jpeg" alt="Body Metrics overview with latest measurements and BMI calculator" width="245">
  <img src="screenshots/body-metrics-bmi-calculator.jpeg" alt="BMI calculator with metric and imperial units" width="245">
  <img src="screenshots/body-metrics-progress.jpeg" alt="Body Metrics progress and weight history" width="245">
</p>

### Profile and preferences

- Edit personal profile details.
- Configure daily calorie, daily workout-time, and weekly workout-day goals.
- Choose light, dark, or system appearance.

<p align="center">
  <img src="screenshots/profile-personal-information.jpeg" alt="Profile screen with personal information" width="245">
  <img src="screenshots/profile-fitness-goals-and-settings.jpeg" alt="Profile screen with fitness goals and appearance settings" width="245">
</p>

---

## Technology stack

| Area | Technologies |
|---|---|
| Mobile application | Flutter, Dart |
| State management | Provider |
| Local preferences and data | `shared_preferences` |
| Secure credential storage | `flutter_secure_storage` |
| HTTP communication | `http` |
| External links | `url_launcher` |
| Video playback | `video_player` |
| 3D model preview | `model_viewer_plus` |
| Backend API | Python, FastAPI |
| Authentication | JWT bearer tokens, `pwdlib` password hashing |
| Database | SQLite |
| Queue / background processing | Redis, Python worker |
| Containers | Docker, Docker Compose |
| HTTPS and reverse proxy | Caddy |
| Cloud hosting | Google Cloud Compute Engine |
| DNS | DuckDNS |

See [`pubspec.yaml`](pubspec.yaml) for the authoritative Flutter package versions and [`backend/requirements.txt`](backend/requirements.txt) for the Python backend dependencies.

## Architecture overview

The Flutter app stores supported app preferences and device-side data locally. It can also connect to the FitTrack Cloud API for account-based workout history.

The backend deployment uses two FastAPI containers behind Caddy. Both API instances use the persistent SQLite data volume. Redis provides a queue consumed by a separate background worker.

```text
Flutter application
  | \
  |  \ Local app data and preferences
  |    (device storage)
  |
  | HTTPS + JWT bearer token
  v
DuckDNS domain
  |
Caddy reverse proxy
  |
  +-------------------+
  |                   |
FastAPI API 1      FastAPI API 2
  |                   |
  +---------+---------+
            |
     SQLite persistent volume

Redis queue  --->  Python background worker
```

The deployed API base URL currently configured in the app is:

`https://fittrackcloud.duckdns.org`

## Getting started

### Prerequisites

- Flutter SDK compatible with the Dart SDK constraint in `pubspec.yaml` (`^3.12.2`).
- Android Studio / Android SDK or Xcode for the target device.
- Git.

### Run the Flutter application

```bash
git clone https://github.com/ayushbhardwaj-prog/FitTrack-Pro.git
cd FitTrack-Pro
flutter pub get
flutter run
```

Open the repository root (the folder containing `pubspec.yaml`) in your IDE.

### Flutter dependencies

The app's declared runtime packages include:

- `provider`
- `shared_preferences`
- `http`
- `url_launcher`
- `flutter_secure_storage`
- `video_player`
- `model_viewer_plus`
- `cupertino_icons`

Refer to [`pubspec.yaml`](pubspec.yaml) for package versions.

## Cloud backend

The backend source and deployment files are in [`backend/`](backend/).

For backend-specific setup, environment configuration, Docker Compose instructions, API endpoints, and deployment notes, see [`backend/README.md`](backend/README.md).

### API overview

The implemented API includes:

| Method | Endpoint | Purpose | Authentication |
|---|---|---|---|
| `GET` | `/` | API welcome response and docs path | No |
| `GET` | `/health` | Health check | No |
| `POST` | `/auth/register` | Create an account | No |
| `POST` | `/auth/login` | Sign in and receive a JWT | No |
| `GET` | `/auth/me` | Return the authenticated account | Yes |
| `POST` | `/workouts` | Save a workout for the authenticated account | Yes |
| `GET` | `/workouts` | List the authenticated account's workouts | Yes |
| `DELETE` | `/workouts/{workout_id}` | Delete one of the authenticated account's workouts | Yes |

Interactive API documentation is available at `/docs` when the backend is running.

## Data and security notes

- The app uses local storage for supported device-side data and preferences.
- Cloud account tokens are stored using Flutter Secure Storage.
- The backend stores password hashes rather than plaintext passwords.
- Protected API requests use JWT bearer authentication.
- Backend secrets are supplied through environment configuration; do not commit `.env` files or real credentials.
- SQLite data is stored in a Docker named volume in the provided Compose deployment.

## Third-party exercise media

Exercise demonstration media used by the app is attributed to the **Open Exercises Dataset by Laurent Wu**, licensed under **Creative Commons Attribution 4.0 International (CC BY 4.0)**.

Attribution, source links, licensing, and the mapping/modifications made for FitTrack Pro are documented in [`THIRD_PARTY_ASSETS.md`](THIRD_PARTY_ASSETS.md).

## Project structure

```text
FitTrack-Pro/
├── assets/
│   └── 3d/
├── backend/
│   ├── main.py
│   ├── worker.py
│   ├── requirements.txt
│   ├── Dockerfile
│   ├── compose.yaml
│   └── Caddyfile
├── lib/
│   ├── data/
│   ├── models/
│   ├── providers/
│   ├── screens/
│   ├── services/
│   ├── theme/
│   └── widgets/
├── screenshots/
├── pubspec.yaml
├── THIRD_PARTY_ASSETS.md
└── README.md
```

## Roadmap

Potential future improvements include:

- Complete the interactive 3D Exercise Studio.
- Expand analytics and progress visualizations.
- Add more robust automated backup and recovery workflows.
- Improve backend observability and deployment automation.
- Evaluate a managed database and messaging service as usage grows.

## License

The FitTrack Pro application source code's license should be specified by the repository owner. Third-party exercise media remains subject to its own CC BY 4.0 license; see [`THIRD_PARTY_ASSETS.md`](THIRD_PARTY_ASSETS.md).

# FitTrack Pro

**A Flutter fitness-tracking app with workout planning, exercise guidance, body metrics, activity goals, and an optional cloud-backed workout history.**

FitTrack Pro is a mobile application built with Flutter and Dart. It helps users plan training, record workout sessions, explore exercise demonstrations, monitor daily activity, and review their progress over time. An accompanying FastAPI service provides account authentication and cloud workout-history storage.

<p align="center">
  <img src="screenshots/home-daily-activity-rings.jpg" alt="FitTrack Pro home dashboard with daily activity rings" width="260">
  <img src="screenshots/workout-history.jpg" alt="FitTrack Pro workout history" width="260">
  <img src="screenshots/exercise-hub.jpg" alt="FitTrack Pro Exercise Hub" width="260">
</p>

## Features

### Dashboard and activity goals
- Daily activity rings for calories burned, workout time, and workout completion.
- Daily activity summary and latest workout information.
- Configurable daily calorie and workout-time targets, plus a weekly workout-day goal.
- Activity is calculated from saved workout records; partially completed sessions contribute their recorded activity without being treated as completed workouts.

### Workout tracking
- Start, track, and finish workout sessions.
- Record exercises, sets, repetitions, and weights.
- Track session duration, calories, and training volume where available.
- Handle completed and early-ended sessions separately.
- Review a workout completion summary.

### Workout planning
- Generate a workout plan using training preferences.
- Browse existing workout templates and training splits.
- Review a weekly schedule, training days, and recovery days.
- Start workouts from the planned schedule.

### Exercise Hub
- Browse and search the exercise library.
- Filter exercises by muscle group.
- View exercise instructions and bundled demonstration media.
- Suggest an exercise for possible inclusion.
- The 3D Exercise Studio is presented as a preview / coming-soon area; it is not represented as a complete interactive 3D exercise library.

### Workout history
- Day, Week, and Month views with date navigation.
- Session-level details and completion status.
- Weekly activity summaries and charts.
- Monthly activity calendar and consistency overview.
- Existing workout records can be deleted from history.

### Body Metrics
- BMI calculator with metric and imperial unit options.
- Weight-entry history and progress overview.
- Optional body measurements.
- Waist-to-height ratio display.

### Profile and preferences
- Edit personal profile details.
- Configure daily and weekly fitness goals.
- Choose light, dark, or system appearance.

## Screenshots

### Home and activity tracking
<p>
  <img src="screenshots/home-daily-activity-rings.jpg" alt="Home dashboard activity rings" width="250">
  <img src="screenshots/home-dashboard-stats.jpg" alt="Home dashboard workout statistics" width="250">
</p>

### Workout planning and sessions
<p>
  <img src="screenshots/workout-options.jpg" alt="Workout options" width="250">
  <img src="screenshots/workout-plan.jpg" alt="Weekly workout plan" width="250">
  <img src="screenshots/workout-completion.jpg" alt="Workout completion summary" width="250">
</p>

### Exercise Hub and library
<p>
  <img src="screenshots/exercise-hub.jpg" alt="Exercise Hub" width="250">
  <img src="screenshots/exercise-library.jpg" alt="Exercise Library" width="250">
</p>

### History, body metrics, and profile
<p>
  <img src="screenshots/workout-history.jpg" alt="Workout history" width="250">
  <img src="screenshots/body-metrics.jpg" alt="Body Metrics" width="250">
  <img src="screenshots/body-metrics-progress.jpg" alt="Body metrics progress" width="250">
  <img src="screenshots/profile.jpg" alt="Profile and fitness goals" width="250">
</p>

## Technology stack

| Area | Technologies |
|---|---|
| Mobile application | Flutter, Dart |
| State management | Provider |
| Local preferences and data | shared_preferences |
| Secure credential storage | flutter_secure_storage |
| HTTP communication | http |
| External links | url_launcher |
| Video playback | video_player |
| 3D model preview | model_viewer_plus |
| Backend API | Python, FastAPI, Pydantic |
| Authentication | JWT bearer tokens, pwdlib password hashing |
| Database | SQLite |
| Queue / background processing | Redis, Python worker |
| Containers | Docker, Docker Compose |
| HTTPS and reverse proxy | Caddy |
| Cloud hosting | Google Cloud Compute Engine |
| DNS | DuckDNS |

## Architecture overview

The Flutter app stores app preferences and workout-related data locally, and can connect to the FitTrack Cloud API for account-based workout history.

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

If you are opening the project in an IDE, open the repository root (the folder containing `pubspec.yaml`).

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

See [`pubspec.yaml`](pubspec.yaml) for the authoritative package versions.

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

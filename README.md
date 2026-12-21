# FitTrack

**A gym progress tracker app built with Flutter and Firebase.**

FitTrack helps you log workouts, track personal records and water intake, and keep an eye on your progress, all in one place.

## Screenshots

<!-- Add your screenshots to a folder named screenshots/ in this repo, then update the file names below -->
<p>
  <img src="screenshots/dashboard.png" width="230" alt="Dashboard">
  <img src="screenshots/workouts.png" width="230" alt="Workouts">
  <img src="screenshots/records.png" width="230" alt="Personal records">
</p>

## Features

- **Account:** sign up, log in and manage your profile with Firebase Authentication
- **Dashboard:** a quick overview of your training
- **Workouts:** add and edit workout sessions
- **Personal records:** track your best lifts over time
- **Water tracker:** log how much water you drink each day
- **Rest timer:** time your rest between sets
- **BMI calculator:** check your body mass index
- **Calorie calculator:** estimate your daily calorie needs
- **Private data:** Firestore security rules let each user read and write only their own data

## Tech stack

| Layer | Technology |
| --- | --- |
| App | Flutter, Dart |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| Platforms | Android, iOS, Web |

## Project structure

```
lib/
├── main.dart              # App entry point
├── auth/                  # Firebase configuration
├── screens/               # Splash screen
├── pages/                 # Login, sign up, home and profile
└── operations/            # Dashboard, workouts, records, water, timer, calculators
test/                      # Widget tests
firestore.rules            # Database security rules
```

## Getting started

### Requirements

- Flutter SDK (Dart 3.2 or later)
- A Firebase project with Authentication (email/password) and Cloud Firestore turned on

### Run the app

```bash
git clone https://github.com/sajjad0777/fittrack.git
cd fittrack
flutter pub get
flutter run
```

To use your own Firebase project, run `flutterfire configure` and it will regenerate `lib/auth/firebase_options.dart`. Then deploy the security rules:

```bash
firebase deploy --only firestore:rules
```

### Run the tests

```bash
flutter test
```

## Author

**Saifur Rahman Sajjad**, app and web developer from Sylhet, Bangladesh

- GitHub: [@sajjad0777](https://github.com/sajjad0777)
- Email: [sajjadrahman3344@gmail.com](mailto:sajjadrahman3344@gmail.com)

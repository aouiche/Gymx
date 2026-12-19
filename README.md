# Fitness Tracker (Flutter)

Android app version of the 6-month Fitness & Nutrition Progress Tracker workbook.
Screens: Daily log, Dashboard (12 stat cards + trend charts), Weekly review, Workout/Meal plans, Settings.
Data is stored on the device (shared_preferences). No account, no internet needed.

## Build the APK

```bash
cd fitness_tracker
flutter create --org com.example --project-name fitness_tracker --platforms=android .
python3 tool/patch_android.py      # Health Connect settings for the watch import
flutter pub get
dart run flutter_launcher_icons     # app icon (assets/icon/)
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`
(smaller per-phone files: `flutter build apk --release --split-per-abi`).

The release build is signed with the debug key by default, which is fine for installing on your own phone.
For Play Store or a permanent signing key, follow https://docs.flutter.dev/deployment/android#sign-the-app

`flutter create .` only adds the missing android/ folder; it keeps lib/, pubspec.yaml and test/.
To rename the app on the home screen, edit `android:label` in `android/app/src/main/AndroidManifest.xml`.

## Importing watch data (Mibro and others)

Log tab (watch icon) or Settings > Import from watch.
The app reads Android **Health Connect**; it does not talk to the watch over Bluetooth.
Imports steps, sleep, weight, water, active calories and walking / running / strength workouts.
Food, waist, mood and notes stay manual. By default only empty fields are filled.

Requirement: the watch's own app (Mibro Fit) must write into Health Connect.
Mibro Fit documents sync with Google Fit and Strava; Health Connect support for the Mibro GT
is not confirmed. On the phone, open Health Connect > Data and access > Steps and check the
watch app is listed. If it only shares with Google Fit, a bridge app such as Health Sync can copy it over.
The `health` plugin's newest versions need a recent Flutter SDK; pub picks a version your SDK supports.

# Fitness Tracker (Flutter)

Android app version of the 6-month Fitness & Nutrition Progress Tracker workbook.
Screens: Daily log, Dashboard (12 stat cards + trend charts), Weekly review, Workout/Meal plans, Settings.
Data is stored on the device (shared_preferences). No account, no internet needed.

## Build the APK

```bash
cd fitness_tracker
flutter create --org com.example --project-name fitness_tracker --platforms=android .
flutter pub get
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`
(smaller per-phone files: `flutter build apk --release --split-per-abi`).

The release build is signed with the debug key by default, which is fine for installing on your own phone.
For Play Store or a permanent signing key, follow https://docs.flutter.dev/deployment/android#sign-the-app

`flutter create .` only adds the missing android/ folder; it keeps lib/, pubspec.yaml and test/.
To rename the app on the home screen, edit `android:label` in `android/app/src/main/AndroidManifest.xml`.

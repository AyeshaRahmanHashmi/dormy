# Dormy

A Flutter companion for students arriving in a new city: animated splash, Firebase
account (with university), a mascot dashboard of tools, dependency-aware arrival
checklist, syllabus decoding, calendar, events, hostels, culture cards, Urdu phrases
with TTS, wellbeing check-ins and support lines. Palette: **white, black, lavender**.

## Flow
`Splash` -> (no profile) `Login / Sign up (+ city & university)` -> `Dashboard`
Dashboard tools: Checklist, Syllabus, Calendar, Events, Hostels, Universities, Map,
Culture, Phrases, Wellbeing, Help, Report a problem, Account, Settings, About.
Every route uses a fade/slide transition; tiles, lists and the mascot animate in.

## 1. First-time setup
```bash
flutter create . --project-name dormy --org com.dormy --platforms=android,ios
flutter pub get
```
(`flutter create .` fills in `android/` and `ios/` and leaves `lib/` and `pubspec.yaml` alone.
Delete the generated `test/widget_test.dart`.)

## 2. Firebase
1. Create a project at https://console.firebase.google.com
2. Enable **Authentication -> Email/Password** and create a **Firestore** database.
3. Install the CLI tools and link the app:
```bash
dart pub global activate flutterfire_cli
flutterfire configure        # overwrites lib/firebase_options.dart and wires Android/iOS
```
4. Android: set `minSdkVersion 23` (or higher) in `android/app/build.gradle`.
5. Firestore data used: `users/{uid}` (profile backup) and `reports/{id}` (bug reports).
   Starter security rules:
```
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {
    match /users/{uid} { allow read, write: if request.auth != null && request.auth.uid == uid; }
    match /reports/{id} { allow create: if request.auth != null; }
  }
}
```
Until `flutterfire configure` has been run, the app shows a notice on the login screen and
you can still explore with **Continue as guest**.

## 3. Platform setup for maps, PDF and notifications
Run `flutter create .` first (step 1), then:

**Android - `android/app/src/main/AndroidManifest.xml`** (inside `<manifest>`, above `<application>`):
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.VIBRATE"/>
```
and inside `<application>` (so reminders survive a phone restart):
```xml
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
  <intent-filter>
    <action android:name="android.intent.action.BOOT_COMPLETED"/>
    <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
    <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
    <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
  </intent-filter>
</receiver>
```
(`INTERNET` is only added to debug builds by default; release builds need it for map tiles, Firebase and Gemini.)

**Android - `android/app/build.gradle`** (or `.kts`): flutter_local_notifications needs desugaring.
```gradle
android {
    compileOptions { coreLibraryDesugaringEnabled true }   // Kotlin DSL: isCoreLibraryDesugaringEnabled = true
}
dependencies {
    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'   // Kotlin DSL: coreLibraryDesugaring("...")
}
```
Also keep `minSdk` at 23 or higher (Firebase).

**iOS - `ios/Runner/AppDelegate.swift`**, inside `didFinishLaunchingWithOptions` before `return`:
```swift
if #available(iOS 10.0, *) {
  UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
}
```

## 4. Drop in your assets
| Path | What to put there |
|---|---|
| `assets/rive/mascot.riv` | Mascot animation (played on splash, dashboard, auth, about) |
| `assets/images/mascot/mascot.png` | **PNG fallback** used if the .riv is missing/fails. Rename your PNG or edit `Constants.mascotPng` |
| `assets/images/blobman/logo.png` | Logo (text wordmark "dormy" shown if missing). Edit `Constants.logo` if named differently |
| `assets/images/universities/` | University photos referenced from `universities.json` |
| `assets/fonts/NotoNastaliqUrdu.ttf` | **Required** - declared in pubspec, build fails without it |
| `assets/data/*.json` | Your 8 JSON files (seed samples included) |

Then:
```bash
flutter gen-l10n
flutter run
```

## 5. Keys (`.env`)
```
SUPABASE_URL=          # optional, legacy backup (can stay blank)
SUPABASE_ANON_KEY=
GEMINI_API_KEY=        # syllabus decoding + wellbeing replies
```
`.env` is bundled as an asset: do not ship real secret keys in a public build.

## 6. Architecture
- `core/` config, theme, router (go_router + guards), DI (Riverpod), services, dependency graph
- `features/<name>/{data,domain,presentation}` feature-first modules
  (splash, auth, home, checklist, syllabus, calendar, events, hostels, universities, map, culture,
  language, wellbeing, help, contact, account, settings, about, mascot, onboarding)
- `shared/` models and reusable widgets (mascot bubble, brand logo, progress ring, locked tile, transitions)
- Local-first: profile, progress and deadlines in Hive; Firebase profile backup is best-effort
- Route guard: no profile + signed out -> `/auth`; signed in without profile -> `/onboarding`

## 7. Tests
```bash
flutter test
```

## Feature notes
- **Map:** OpenStreetMap tiles via `flutter_map` (no API key). Shows universities, campuses and hostels
  that have `lat`/`lng` in the JSON, with filters, a detail card and "Directions" (opens Google Maps).
  The public OSM tile server is fine for development and small apps; use a tile provider for heavy traffic.
- **Syllabus upload:** pick a PDF or .txt (up to 15 MB); text is extracted on-device. Scanned/image-only PDFs
  have no text layer and are rejected with a message (OCR not included). Deadlines found by Gemini can be
  saved to the Calendar together with reminders.
- **Notifications & reminders:** local notifications (no server). Settings: master switch (asks OS permission),
  how long before deadlines/events (on the day, 1, 2, 3 days, 1 week), deadline reminder time, optional daily
  checklist nudge with its own time, and a test button. Reminders come from event bells, saved syllabus
  deadlines and custom ones (Reminders screen, swipe to delete). Alerts use inexact scheduling, so they can
  arrive a few minutes late on Android but need no exact-alarm permission.

## Not yet implemented
- OCR for scanned syllabus PDFs
- Live "my location" dot on the map
- Long body text on the newer screens (help answers, settings, about) is English only; menu labels,
  dashboard and login titles are localized (en/ur)

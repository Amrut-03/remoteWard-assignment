# Fieldnote

A small Flutter app for collecting structured bug reports on a device: who reported it, what broke, on which device, with photos or screen recordings attached. Everything stays on the phone in an encrypted database. The device owner can export it all to a CSV in Downloads after a fingerprint or screen-lock check.

Built as a take-home assignment. The write-up on design choices, challenges and what I'd do next is in [DESIGN.md](DESIGN.md), with a shorter version as a PDF in [docs/Fieldnote_Design_Notes.pdf](docs/Fieldnote_Design_Notes.pdf).

## Demo

<p align="center">
  <img src="docs/demo.gif" width="280" alt="Fieldnote demo: filling in a report, attaching a photo, submitting, then exporting the CSV from the owner console">
</p>

A full report from start to finish, then a CSV export from the owner console. The GIF is sped up; the full-quality recording is [fieldnote-demo.mp4](https://github.com/Amrut-03/remoteWard-assignment/releases/download/v1.0.0/fieldnote-demo.mp4) (70 s, on the release page). The screen-lock prompt before the export doesn't appear in the video because Android blocks screen capture on it, and the owner's name and email are blurred.

| Sign in | Reporter details | Bug description | Media |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/1-login.jpg" width="200" alt="Google sign-in screen"> | <img src="docs/screenshots/2-details.jpg" width="200" alt="Reporter details step"> | <img src="docs/screenshots/3-issue.jpg" width="200" alt="Bug description step"> | <img src="docs/screenshots/4-media.jpg" width="200" alt="Media step with one attached photo"> |
| **Thank you** | **Owner console** | **Export ready** | |
| <img src="docs/screenshots/5-thanks.jpg" width="200" alt="Thank-you screen with reference number and countdown"> | <img src="docs/screenshots/6-console.jpg" width="200" alt="Owner console with stats and recent reports"> | <img src="docs/screenshots/7-export.jpg" width="200" alt="Export ready sheet showing the CSV path in Downloads"> | |

## What it does

| Step | Screen | Notes |
| --- | --- | --- |
| 0 | Google sign-in | Firebase Auth. The first account to sign in becomes the **device owner**, and any other account is refused. |
| 1 | Reporter details | Name, email and phone, validated inline once you try to continue. |
| 2 | Bug description | Title, category, severity and a free-text description. |
| 3 | Media | Up to 6 photos or videos from the camera or gallery (50 MB each, videos up to 60 s), with a preview before submitting. |
| 4 | Thank you | Shows the reference number (e.g. `FN-7Q2K9C`) and a countdown, then returns to step 1 with a clean form. |
| — | Owner console | Stats, recent reports, and **Export to CSV** behind biometric or device-credential auth. |

CSV columns, exactly as the brief asks: `Device Owner | User Details | Bug/Issue | User Device | Description and Media Links`.

Files land in public Downloads through MediaStore, so no storage permission is requested:

```
Download/Fieldnote/
├── Media/FN-7Q2K9C/FN-7Q2K9C_01.jpg
└── Exports/fieldnote_feedback_20261207_155722.csv
```

## Highlights

- **Encrypted local database.** SQLCipher (`sqflite_sqlcipher`) with a random 256-bit key generated on first launch and held in the Android Keystore / iOS Keychain through `flutter_secure_storage`. The key never leaves the device and isn't in the code. Backups are disabled, so the encrypted file is never restored without its key.
- **Device-owner binding.** The owner's uid is pinned in secure storage. Signing in with a different Google account is rejected with a clear message instead of quietly mixing data.
- **Scoped storage done natively.** A small Kotlin `MethodChannel` writes to `MediaStore.Downloads` with `IS_PENDING`, so a half-written file is never visible and failed writes are rolled back.
- **BLoC everywhere.** `AuthBloc`, `FeedbackFlowBloc` and `ConsoleBloc`. Navigation, toasts and validation are all derived from state, and double taps are dropped with `bloc_concurrency`.
- **Clean Architecture, feature-first.** `domain` has no Flutter or plugin imports. Repositories return a sealed `Result<T>` instead of throwing, and dependencies are wired with `get_it`.
- **Safe CSV.** RFC 4180 quoting, CRLF line endings, a UTF-8 BOM so Excel reads non-ASCII names correctly, and guards against formula injection (`=`, `+`, `-`, `@`).
- **Motion and polish.** An animated aurora background, glass cards, a hand-drawn success burst (disc pop → check stroke → confetti), a countdown ring, shared-axis page transitions, a Hero step indicator, haptics, and dark and light themes. The looping animations and the success burst respect the system "remove animations" setting.
- **Tests.** Unit and bloc tests for the flow, auth, console, validators and CSV builder, plus database tests that run the real schema and SQL against SQLite via ffi.

## Architecture

```
lib/
├── core/                 shared infrastructure
│   ├── database/         SQLCipher open/migrate, key store, DatabaseService
│   ├── storage/          ScopedStorage (MediaStore channel / iOS Documents)
│   ├── security/         BiometricGate (local_auth)
│   ├── router/           go_router with auth redirects and custom transitions
│   ├── theme/            palette ThemeExtension, typography, motion tokens
│   ├── widgets/          design-system widgets (GlassCard, Pressable, GradientButton…)
│   └── di/               get_it setup
└── features/
    ├── auth/             Google sign-in, device binding, AuthBloc
    ├── feedback/         the 4-step flow, media picking, FeedbackFlowBloc
    └── export/           CSV builder, export repository, owner console
```

Each feature is split into `domain` (entities and repository contracts), `data` (implementations) and `presentation` (bloc, pages and widgets). The UI only talks to blocs, and blocs only talk to repository interfaces.

## Try it

A signed APK is attached to the [latest release](https://github.com/Amrut-03/remoteWard-assignment/releases/latest). `fieldnote-1.0.0-arm64-v8a.apk` works on almost any phone from the last several years; the universal APK covers everything else. It needs Android 10 or newer.

The first Google account you sign in with becomes the device owner. Export needs a screen lock (PIN, pattern or fingerprint) on the phone.

## Running it

Requirements: Flutter 3.47+ (Dart 3.13+), and Android 10 (API 29) or newer.

### 1. Firebase

Firebase config files are not committed, so you need your own Firebase project:

1. Create a Firebase project and add an Android app with the package name `com.amrutkhochikar.fieldnote`.
2. Add your debug SHA-1 (`cd android && ./gradlew signingReport`) to the Android app in Firebase.
3. Turn on **Authentication → Sign-in method → Google**.
4. Download `google-services.json` into `android/app/`.

On Android, `google_sign_in` reads the web client id from `google-services.json`. To override it, or to build without the Gradle plugin, pass it in yourself:

```bash
flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
```

### 2. Run

```bash
flutter pub get
flutter run
```

Optional: `--dart-define=THANK_YOU_SECONDS=10` changes the thank-you redirect delay (the default is 6).

### 3. Release build

Release builds are signed with the upload key described in `android/key.properties` (not committed):

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=/absolute/path/to/upload.jks
```

Add that key's SHA-1 to the Firebase Android app as well, or Google sign-in will fail in release. Without `key.properties`, release builds fall back to the debug key so the project still builds anywhere.

```bash
flutter build apk --release --split-per-abi
```

### 4. Test

```bash
flutter analyze lib test
flutter test
```

The database tests use `sqflite_common_ffi`, which needs the system SQLite library (already present on macOS; on Linux, install `libsqlite3-dev`).

## Platform notes

- **Android is the primary target.** minSdk is 29 so that MediaStore `RELATIVE_PATH` and `IS_PENDING` are available, which means no storage permissions are needed at all. That covers every Android version still getting security updates.
- **iOS builds and runs**, but has no public Downloads folder. Files go to the app's Documents folder, which is visible in the Files app under *On My iPhone → Fieldnote* (`UIFileSharingEnabled` is on). For Google sign-in on iOS, add `GoogleService-Info.plist` and the `REVERSED_CLIENT_ID` URL scheme to `Info.plist`.
- Export needs a screen lock (PIN, pattern, password or biometrics). If the device has none, the app says so instead of skipping the check.

## Tech

`flutter_bloc` · `bloc_concurrency` · `get_it` · `go_router` · `firebase_auth` · `google_sign_in` · `sqflite_sqlcipher` · `flutter_secure_storage` · `local_auth` · `image_picker` · `video_player` · `device_info_plus` · `flutter_animate` · `google_fonts` · `bloc_test` · `mocktail`

# Fieldnote: design notes

A short write-up of how I approached the assignment, the decisions behind it, what was harder than expected, and what I'd do with more time.

## 1. Product and UI

The brief asked for a clean, professional UI in the spirit of what's on Mobbin. I treated the app as something a QA lead or field engineer would hand to a user for two minutes, so the goals were: **one obvious action per screen, no dead ends, and a feeling of progress.**

- **Dark-first with a single brand gradient** (iris → orchid → blush) over an almost-black background, with a matching light theme. Colours live in a `ThemeExtension` (`FieldnotePalette`) instead of being scattered through `ColorScheme` overrides, so every widget reads `context.palette` and both themes stay consistent.
- **Depth without noise:** a slow animated "aurora" (a few radial gradients drawn with a `CustomPainter`) sits behind frosted glass cards. It's cheap: no shaders, no images, and it is static when the system "remove animations" setting is on.
- **Motion with a purpose:**
  - Staggered entrances guide the eye down each form.
  - A Hero step indicator carries progress between screens.
  - Shared-axis transitions run forward through the flow, and a zoom transition plays on the success screen.
  - Buttons squish on press with haptics, and the submit button morphs into a loader.
  - The thank-you screen plays a hand-drawn success burst (disc pop → checkmark drawn stroke by stroke → confetti), followed by a countdown ring that shows *why* the screen is about to change.
- **No illustration assets.** The login illustration, brand mark, Google "G" and success animation are all painted in code. That keeps the APK small, makes them crisp at any density, and lets them follow the theme. The launcher icon is a vector adaptive icon generated from the same geometry.
- **Validation that doesn't nag.** Errors only appear after the first attempt to continue, then update live as you type. Category and severity use tappable chips instead of dropdowns, because there are only a handful of options.
- **The owner console** is reached from the avatar. It shows totals, today's count and how many reports have media, plus recent reports and the export card. It's the one place that needs the owner's fingerprint.

## 2. Architecture

**Feature-first Clean Architecture** (`auth`, `feedback`, `export`, plus `core`).

- `domain` holds plain Dart entities, repository contracts and validators, with no Flutter or plugin imports.
- `data` implements the contracts (Firebase, SQLCipher, MediaStore).
- `presentation` holds the blocs and widgets.
- Repositories return a sealed `Result<T>` (`Ok` / `Err(Failure)`) instead of throwing, so every bloc handler has to deal with the failure path. The compiler enforces it through exhaustive `switch`.

**State management: `flutter_bloc`**, with three blocs:

| Bloc | Scope | Owns |
| --- | --- | --- |
| `AuthBloc` | app | session, device-owner binding, sign-in errors |
| `FeedbackFlowBloc` | app | the whole draft across the four screens, validation, media, submit |
| `ConsoleBloc` | page | stats, recent list, the biometric gate and export |

The flow bloc is deliberately **app-scoped and shared across the four screens**. Going back never loses input, and the thank-you screen can reset everything in one event. **Navigation is state, not side effects:** the bloc emits `navigation: FlowStep.issue` with an incrementing `navigationId`, and one `BlocListener` in `app.dart` turns that into a `go_router` call. The UI never decides where to go next, which makes the flow fully testable with `bloc_test`. Submit and media-pick handlers use `droppable()` so a double tap can't create two reports.

**Routing:** `go_router` with a `refreshListenable` driven by the auth stream. Redirects keep signed-out users on the login screen and signed-in users out of it, so no screen has to check auth itself.

**DI:** `get_it`. Services and repositories are lazy singletons behind interfaces, and blocs are factories. Tests swap in mocks without touching widgets.

## 3. Data, storage and security

**Database.** I used `sqflite_sqlcipher`, a drop-in `sqflite` API backed by SQLCipher, instead of plain `sqflite`:

- On first launch I generate a 256-bit key with `Random.secure()` and store it with `flutter_secure_storage`, which is backed by the Android Keystore and the iOS Keychain (`first_unlock_this_device`, so it never syncs off the device).
- The database file on disk is AES-256 encrypted. Pulling it off a rooted phone or out of a backup gives you nothing.
- `android:allowBackup="false"` plus data-extraction rules make sure the encrypted DB is never restored onto a device where its key doesn't exist.
- **If the key is ever missing** but the file exists (for example, the Keystore was wiped), the app can't decrypt it. Rather than crash-looping, it deletes the file, creates a fresh database and rotates the key. For a local feedback inbox, losing old data beats a bricked app. With sync (see §5) this would become a re-download.
- **Schema:** `owners → feedback → feedback_media`, with foreign keys on and `ON DELETE CASCADE` for media. Migrations are an append-only list indexed by version, so upgrades are mechanical.
- A report and its media rows are written in **one transaction**. A failed media insert rolls back the report, and the files already copied to Downloads are deleted again.
- All SQL lives in `DatabaseService`. Repositories never see a `Database`, so the storage engine could change without touching features.

**Device owner.** The first Google account to sign in is pinned (uid + email) in secure storage. A different account is signed straight back out, with a masked hint of the owner's email. This is the "only the authenticated device owner can use the app" requirement enforced on the device, not just in the UI.

**Media and CSV in Downloads.** Android 10+ scoped storage doesn't let an app write to public `Download/` with `File`. I wrote a small Kotlin platform channel around `MediaStore.Downloads`:

- Inserts use `RELATIVE_PATH = Download/Fieldnote/<subdir>` and `IS_PENDING = 1`. The app streams the bytes on a background executor, then clears `IS_PENDING`. Other apps never see a half-written file, and a failed copy deletes the row.
- Because of MediaStore, the app requests **no storage permissions at all**. That's why minSdk is 29.
- Each report's files are named after its reference (`FN-7Q2K9C_01.jpg`) and grouped in a folder, so the CSV's media links are easy to follow by hand.

**Export.** `local_auth` with `biometricOnly: false`, so fingerprint, face, PIN, pattern or password all work, which matches the brief's "fingerprint or password". If the device has no screen lock at all, export is **refused with an explanation** rather than silently allowed. The CSV is RFC 4180 compliant:
- CRLF line endings and a UTF-8 BOM, so Excel shows names like "Priyā" correctly.
- Cells starting with `= + - @` are prefixed with `'`, which blocks CSV/formula injection from user-typed text.

## 4. Challenges

- **Scoped storage vs. "save to Downloads".** None of the popular plugins did exactly what I needed: write an arbitrary file into a *sub-folder* of public Downloads, atomically, and return its `content://` URI. Writing the channel myself was more work but gave full control. One detail was that MediaStore silently renames on collision (`file (1).csv`), so after inserting I query the row back for its final display name.
- **Testing an encrypted database.** SQLCipher is a native library and can't run in `flutter test`. I made the opener injectable (`DatabaseOpener`) and run the *same* schema, migrations and queries through `sqflite_common_ffi` in tests. Encryption itself was verified on a device.
- **A foreign-key failure found only on a real device.** If the app's data was cleared while the Firebase session survived, the first submit failed: the `owners` row didn't exist yet. The fix was to upsert the owner inside the same transaction as the report (`INSERT OR IGNORE`). It has a regression test.
- **Flutter / package churn.** The current Flutter release moved Material into its own package, and the latest `google_fonts` didn't line up with it yet, so I pinned the last compatible major. `google_sign_in` 7 also changed its API (`initialize` once, then `authenticate()`, with `idToken` from `authentication`). I wrapped it behind `AuthRepository` so the rest of the app doesn't care.
- **Auto-redirect vs. user intent.** The thank-you screen redirects after a countdown, but the user can also tap "Next report now" or press back, and the timer must not fire twice or after the screen is gone. Driving navigation from bloc state with a `navigationId` made all three paths go through the same single listener.
- **`local_auth` on Android** needs a `FragmentActivity`, and its error codes differ by OS version. They're all mapped to a small `GateOutcome` enum, so the UI shows one clear message per case (cancelled, locked out, no screen lock, other errors).

## 5. What I'd improve next

1. **Encrypt media at rest too.** Media in Downloads is in plain form because the brief wants it visible there. With more control over requirements, I'd keep originals encrypted in app storage and only "export" a decrypted copy with the CSV.
2. **Video thumbnails and a lightweight image compressor**, so 50 MB photos don't get stored as-is.
3. **Owner hand-over:** a "release this device" action behind biometrics that clears the binding and, optionally, the data.
4. **Sync:** Firestore + Cloud Storage with an outbox table in the same encrypted DB, so reports are captured offline and uploaded when there's a connection. App Check would protect the backend.
5. **Draft persistence** across process death (hydrate the flow bloc from the DB), plus pagination and search in the console.
6. **More tests:** golden tests for the design-system widgets, and an `integration_test` run of the full flow on CI with a fake auth repository.
7. **Localization** (`intl` is already in place for dates) and a pass with TalkBack and large text sizes.
8. **iOS parity:** share-sheet export and Google sign-in URL-scheme setup baked in.

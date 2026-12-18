# Zhafir

Zhafir is an Indonesian learning adventure for children aged 6–12. The Flutter app targets Android and iOS phones and tablets.

The default build connects [Selamat datang](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-85345), parent sign-in, consent, profiles and progress restoration to the separate `zhafir-api` Worker. The Worker also supplies grade maps, lessons, practice and quizzes. The app syncs completed quizzes and keeps unfinished work on this device. Use synthetic families and answers while testing.

## Choose a build

| Flavor | Command | App name | Android and iOS identifier |
| --- | --- | --- | --- |
| Local (default) | `flutter run` | Zhafir | `com.nhaidaar.zhafir` |
| Staging | `flutter run --flavor staging` | Zhafir (Staging) | `com.nhaidaar.zhafir.staging` |

Both builds can share a device. Each has its own sessions and saves. The Xcode schemes are `local` and `staging`. The original `Runner` scheme also uses local settings.

Staging connects to [the hosted API](https://api.zhafir-staging.naufal.work/health) over HTTPS. It ignores local `ZHAFIR_API_URL` overrides. Enter a parent email you control and tap **Kirim kode**. Enter the six-digit code from your inbox within five minutes. Use fictional child profiles. After saving a child, restart the app and check that the profile picker opens.

Keep Worker secrets and Resend keys in the API workspace. Flutter only needs the public API address.

## Run with the local Worker

In the separate `zhafir-api` checkout, use Node 24 and run the following commands. Keep the generated `.dev.vars` and local D1 database private.

```sh
bun install --frozen-lockfile
bun run db:setup
bun run dev
```

In this Flutter checkout, [run the app](#run) with `flutter run`. Debug builds use `http://127.0.0.1:8787` on the iOS simulator and `http://10.0.2.2:8787` on the Android emulator. To choose another origin, pass `--dart-define=ZHAFIR_API_URL=https://your-api.example`. Use an origin without a path or credentials. Profile and release builds require an explicit HTTPS origin for connected mode.

1. Choose **Mulai bersama** or **Sudah punya akun**. Enter a test email like `ibu@example.test` and tap **Kirim kode**. Read the six digits beside `sign-in` in the local Worker terminal. The development Worker simulates email delivery. Codes expire after five minutes.
2. A new family sees **Izin untuk belajar**. Review consent, enter the nickname and choose the avatar, grade and companion together. The parent sets a six-digit PIN when saving the first profile. A returning family sees its own child picker. **Tambah profil** starts a separate consent flow.
3. Use the [parent keypad](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=509-138400) for settings and profile changes. The sixth digit submits the PIN. During setup, enter it twice. If more than five minutes have passed since sign-in, enter the fresh email code to save the PIN. Closing the dialog discards the draft.
4. **Lupa PIN?**, withdrawing consent and deleting the account each require a fresh `email-verification` code from the Worker terminal. For PIN recovery, the Worker checks the code when saving the new PIN. If it rejects the code, enter the latest code without repeating the PIN. Siblings can switch without entering a PIN.

## Try the separate preview

Run `flutter run --dart-define=ZHAFIR_PREVIEW=true` to use the standalone sample family. This mode simulates authentication and consent, makes no API calls and keeps its own save. Stop the app and relaunch to change modes.

1. Choose **Mulai bersama** → **Lanjutkan masuk** to review consent. After **Saya setuju**, enter a nickname of up to 12 letters and spaces, pick an avatar and choose a grade.
2. Alternatively, choose **Sudah punya akun** → **Lanjutkan masuk** to pick Dara, Bima or another saved child. Use the settings button to rename a child or **Tambah profil** to add one.
3. Review the profile, hand the device to the child and choose Rubi, Bilu or Luna. **Simpan teman** saves the selection for that child. **Selesai** opens subject selection.
4. Choose a subject or open [**Perjalananku**](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-89089) to revisit the child's latest selection. The [local catalog](assets/data/subjects.json) uses route IDs and first-level titles from the [curriculum sample](docs/samples/kurikulum-sd.json). Grades 3–6 also offer **Alam** and **Sejarah** under **IPAS**.
5. Tap **Lanjutkan** to open the adventure map. Choose **Mulai level 1** or select the first level in **Daftar level**. Small screens and enlarged text can open the list directly.
6. Tap **Mulai belajar** to prepare the level automatically. Read **Materi**, then choose **Lihat contoh** → **Coba latihan**. Pause and choose **Simpan dan keluar** to resume later, even after restarting.
7. For a counting exercise, choose Dara → **Matematika** → **Kebun jeruk**. Tap each basket, then **Pilih jawaban**. After a mistake, choose **Coba lagi** or **Baca materi**. Solve both the three-basket and four-basket questions, then choose **Lanjut ke kuis** → **Mulai kuis**.
8. Answer three questions from the **Kebun jeruk** bank. Use **Lihat petunjuk** for a clue. **Lihat pembahasan** shows the original answers and explanations. **Coba lagi** revisits only missed questions.
9. Choose **Kembali ke peta** to see **Berbagi rata** unlock, or **Main lagi** to improve the score. For a 90-second quiz, choose Dara → **Bahasa Indonesia** → **Sepeda Raka**. Submit two correct answers and let time expire. Finish the last question without a timer to earn 23 of 35 XP. A perfect replay adds 12.

## Restart and local storage

Connected mode stores the bearer token, parent ID and expiry in `flutter_secure_storage` under the API origin. Drift stores a versioned family snapshot and the last server scores in `families.sqlite`, keyed by origin and parent ID. The preview alone reads and replaces `family.json`. Neither save contains PINs, email codes or tokens. The app does not encrypt the learning data in either save.

A valid cached session reopens the child picker offline. Parent changes require the Worker. Expiry or revocation requires a new sign-in. Signing back into the same account recovers local answers and pending work. An online launch refreshes profiles and all completed levels, including zero-XP finishes. For each child, grade, path and level, the app keeps the highest star and XP totals across local and server results. The server provides no raw answer history.

A failed write keeps the last complete save and offers **Coba lagi**. An unreadable or incompatible save blocks startup to avoid overwriting it. A sudden force-stop can lose changes still being written.

Try closing during practice or a timed quiz. Pick the same child and reopen the level. The quiz keeps its question order, draft, submitted answers and remaining time. Tap **Lanjutkan kuis** to resume the clock. Family preferences, downloads and detailed answer reviews stay on this device.

## Check a child's progress

Tap the XP medal on **Perjalananku** to open [**Kemajuanku**](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=393-703407). The medal works at 0 XP. The [tablet layout](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=397-705940) puts the summary beside the maps in landscape.

- **Pelajaran** shows completed levels and XP on each map for the child's current grade. Tap a subject or IPAS topic to open that map. Completing a timed quiz with 0 XP still advances the map.
- **Lencanaku** shows six badges. Children earn them for finishing their first level, earning three stars in one quiz, completing a map and reaching 50, 100 and 150 XP. Each badge unlocks once and adds no extra XP.
- **Riwayat kuis** combines local attempts with confirmed results from the same child’s account. Each entry shows the score, stars and XP gain. A replay has its own entry even if it adds 0 XP. Tap a local result to review questions, late answers, corrections and explanations. Results from another device show only a summary.
- **Buku stiker** gives one free sticker for each earned badge, including earlier badges. Locked spaces explain how to earn each sticker.
- **Hari berturut-turut** counts one day for any completed quiz, including replays and zero-XP finishes. The day changes at midnight WIB. A missed day resets the current count, and the best stays on the profile.
- **Toko aksesori** lets the child confirm spending 10 coins for a bow, 20 for a hat or 30 for a crown. Preview the item on the companion before buying. Tap **Pakai** to wear one item or **Lepas** to take it off. The chosen outfit appears on **Perjalananku**.

The first confirmed completion of each grade, path and level earns the downloaded coin amount, initially 10. Earlier confirmed levels get 10 each. Replays can improve XP. A purchase uses confirmed coins online and is safe to retry. The child keeps the balance and items across grades and devices. Open **Kemajuanku** online to refresh. The last saved items can be worn offline, and each device remembers what the child wears. The standalone preview simulates the shop in its separate save.

A pending quiz keeps the day it was played, even across offline restarts. Undated history, dates ahead of the Worker’s WIB day and results kept only for review do not earn streak days. Accurate offline dates rely on the device clock.

Opening history fetches account results online. Local attempts without a matching receipt appear first, followed by the most recently received results. A quiz finished offline can arrive later. If the request fails, local reviews remain available. Tap **Coba lagi** to refresh. The standalone preview shows local results only.

Each new confirmed result keeps its attempt ID. Older confirmed saves lack this ID, so the list pairs one local review with one receipt for the same child, grade, path, level, revision, score and stars. Identical older replays cannot be distinguished exactly. Matching affects only the list. It never changes XP, uploads or saved answers.

Each profile keeps its own totals and history across grade changes. The [empty screens and review example](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=396-704674) show the first visit and a completed map.

## Manage the family

On **Perjalananku**, tap the child's name or avatar to switch between existing profiles. Tap the family icon → **Konfirmasi akses** to enter [**Ruang orang tua**](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-106536). The handoff repeats on each visit. Connected mode verifies the parent PIN with the Worker. The standalone preview accepts a tap.

- **Kemajuan belajar** shows lifetime XP, completed levels in the current grade and the last level opened in that grade.
- **Ubah nama** changes the selected child's nickname. **Ubah kelas** keeps the subject and topic when available. Return to an earlier grade to resume its progress. **Pilih profil lain** opens the family picker with profile management.
- [**Pengaturan keluarga**](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-106537) controls **Efek suara**, **Getaran** and **Kurangi gerakan** independently for all profiles on this device. Vibration defaults to on, including for older saves. The app also respects the device's reduced motion setting.

When a quiz result is recorded, the app requests one system click and one light pulse if enabled and supported. This works offline and on replays that earn 0 XP. Opening the result or syncing later does not repeat the cues.

| Confirmed action | Effect on this device |
| --- | --- |
| **Keluar dari akun** | Waits for any pending progress to sync, then clears all downloaded levels on confirmation. Choose **Sudah punya akun** to return to the same profiles, answers and progress. Download a level again to resume a paused quiz. |
| **Izin data anak** → **Tarik izin dan hapus profil** | Removes that child's profile, downloads, unfinished work, quiz history and rewards across all grades. Siblings keep their data. |
| **Hapus akun** | Removes all profiles and their data and resets family preferences. The Worker revokes every session. A new sign-in with that email starts a new family. |

Both removal flows require a [second confirmation](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-111028). **Batalkan** leaves the data intact.

## Interactive lessons

The [local catalog](assets/data/subjects.json) uses the lesson question as the first practice step. Append ordered `followUps` with `prompt`, `choices`, a zero-based `correctIndex`, and `explanation`. An optional `hint` overrides the material and `groups` repeats the first illustration. A retry keeps earlier steps complete. Replay resets practice. Only the quiz awards XP.

The optional `scene` selects a built-in activity. Exploration in **Materi** is optional and separate from **Latihan**. Pause and resume work offline across restarts.

| Scene | Try it | Practice |
| --- | --- | --- |
| [shareOranges](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-99409) | Berbagi rata | Distribute eight oranges to four friends in two rounds, then answer. |
| [village](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-100959) | Foto kampung | Tap a road or house in either picture, or choose the equivalent text. Keep road first and house second in the choices. |
| [rotation](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-112205) | Siang dan malam | Rotate Earth to move the marker between day and night, then answer. |
| [quarters](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-112307) | Kue lapis | Take one quarter of the cake, then answer. The piece can be put back. |

## Quiz content and rewards

The [question banks](assets/data/quizzes.json) cover all 33 distinct [level IDs](assets/data/subjects.json). Grade-specific paths can share a bank. Each child keeps separate attempts and records by grade, path and level. These are sample questions for the preview. Connected downloads include answer keys for offline feedback. The Worker grades each submitted answer against the downloaded revision.

- Each bank contains `questions` with unique IDs. Set `count` to draw a subset. `shuffle` and `shuffleChoices` default to true. The draw stays fixed through pauses, retries and timeouts.
- Omit `seconds` for a regular quiz. A timed quiz has one countdown for the entire first round. Only submitted answers count toward the timed score. Leaving the app, pausing or reading a hint stops the clock. `hints` defaults to true for regular quizzes and false for timed quizzes.
- `passPercent` defaults to 100 for mastery. A lower threshold permits some mistakes. Zero requires answering every question. Corrections count toward completion. First answers determine stars, with two at 70% and three at 90%.
- Regular completion earns the configured level XP. Timed completion earns the maximum multiplied by correct answers submitted on time divided by the question count, rounded down. Keep the highest stars and XP across replays. Only the improvement in XP is added to the child's total.
- The [quiz parser](lib/features/quiz/data/quiz_catalog.dart) accepts single choice, true or false, multiple selection, image choice, matching, ordering, counting and fill-in-the-blank. Blank modes support plain text with alternatives, numbers, decimals, a word bank and letter tiles. See [the tests](test/features/quiz/) for validation, scoring and accessible interaction examples.

## Download levels and play offline

1. After sign-in or restart, select a child. Opening the subject picker fetches maps for that grade. If the request fails, the app uses the last saved maps for the account and grade.
2. Choose a level and tap **Mulai belajar**. The Worker checks the child's access. Flutter validates the map revision, lesson, practice, quiz, bundled artwork keys and embedded lesson PNGs before opening the level. The authenticated download includes the exact PNGs for the selected revision. They stay in the saved lesson for offline play, including after an editor replaces the originals. The package includes answers for offline feedback. Drift stores it separately for each child, grade, path and level.
3. Disconnect and restart. Choose the same child and open **Level tersimpan** to resume or replay. Saved work keeps its original material and questions when a new curriculum is published.
4. Use **Kelola unduhan** to remove a package. Progress, attempts and XP stay on the device. Downloading unfinished work again requests the original revision. Fresh downloads use the current map revision.

Opening the next level retries a pending prerequisite first. The Worker still checks access. A confirmed zero-XP completion counts. If **Level masih terkunci** appears, you can replay saved levels or tap **Coba lagi** when online.

Older connected builds stored simulated downloads. After upgrading, open those levels online once to download real packages. Existing answers and XP remain available.

The standalone preview uses bundled lessons and a simulated 10 MB allowance per child and grade. Two 4 MB levels fit. In debug builds the signal button simulates a connection change. Only the standalone preview uses the two-second sync simulation.

## Sync completed quizzes

- Connected mode saves a completed attempt in Drift before sending it. The Worker receives the original child ID, grade, path, level, revision and answers in play order, including corrections. The Worker keeps a receipt and a digest. Reviewable answers remain on this device.
- Each replay gets a new attempt ID. Retries reuse the same ID and answers. A receipt can reduce the displayed gain if another device earned XP first. A historical receipt cannot lower the best score or count the same gain twice.
- Sync runs on completion, family startup, foreground resume and debug reconnection. After a connection or service failure, Android and iOS network changes prompt a retry while the app is running. If Wi-Fi returns but the Worker is unreachable, the result stays pending until the app receives a valid receipt.
- Temporary failures retry after 30 seconds even if the device reports no network change. Reconnecting or resuming the app cannot shorten that wait after a rate limit. An expired session requires the parent to sign in again. Removing a download preserves pending results.
- A pending result blocks family sign-out and that child’s grade change. Siblings can still learn and sync. Open **Ruang orang tua → Hasil kuis tertunda** to see the child, grade, level and attempt. If the grade changed elsewhere, restore the original grade on the other device and tap **Coba lagi** here.
- The Worker accepts up to 100 answers. For longer attempts, the app omits only whole correction rounds with no new correct answers from the upload. It keeps every answer on this device. First answers, successful corrections and their timestamps stay in order.
- If the result still exceeds 100 answers, the revision is missing, the grade differs or the Worker rejects the attempt or answers, a parent can choose **Simpan di perangkat saja** and verify their PIN again. This stops uploads for that attempt. The answers remain in **Riwayat kuis** on this device. Any provisional rewards and unlocks from that attempt are removed. Replays can still earn XP.
- Offline, storage, service and rate-limit errors, uncertain receipts and locked prerequisites keep the result pending. A parent cannot dismiss these by saving locally.
- Batch 6 results from real downloads join the queue on upgrade. Older timed answers recorded only whether they were on time. They use one millisecond before the deadline for timely answers and the deadline for late ones. New answers use elapsed play time. Results from bundled lessons stay local.

## Try recovery states

On **Perjalananku** in a debug build, **long-press the signal icon** to open **Simulasi pemulihan**. A short tap still toggles connectivity.

- **Peta kosong** and **Materi tidak tersedia** let a child switch subjects or return home. These screens also handle a catalog path with no levels and a missing quiz bank.
- **Versi belum mendukung** offers the parent handoff. **Akses orang tua berakhir** requires fresh confirmation before opening family controls.
- **Kemajuan di perangkat lain** simulates another device reaching the example in the current level. It keeps later practice and quiz work intact and uses the usual download flow if needed.

To try **Simpan kemajuan dulu**, download a level, use the debug signal button to go offline, finish the quiz and try signing out. Return to **Perjalananku** and tap the signal again to reconnect. Device network changes leave this simulation in place. After the Worker confirms the result, retry sign-out. Connected sign-out requires internet to revoke the session.

To test real recovery, leave the debug signal online. Download a level, enable airplane mode and turn off Wi-Fi. Finish the quiz and restart offline. Reopen the same profile and check for **Hasil kuis tersimpan di sini**. Restore connectivity with the app open. Check that the notice clears, XP stays the same and the next level downloads.

## Run

Use Flutter 3.50.3 with Dart 3.14.3, the versions used to verify this project. Start an Android emulator or an iOS simulator on macOS.

```sh
flutter pub get
dart run build_runner build
flutter devices
flutter run -d <device-id>
```

Replace `<device-id>` with an ID from `flutter devices`. With one connected device, use `flutter run`.

## Feature-first architecture

[main.dart](lib/main.dart) registers the font license and starts [ZhafirApp](lib/app/zhafir_app.dart). The app connects the Indonesian locale, [AppTheme](lib/core/theme/app_theme.dart) and `go_router` with [onboarding](lib/core/routes/onboarding_routes.dart), [learning](lib/core/routes/subject_routes.dart) and [parent routes](lib/core/routes/parent_routes.dart).

Features own their presentation, business rules and data access. Onboarding currently needs only presentation.

| Folder | Responsibility |
| --- | --- |
| [Shared models](lib/shared/models/) | Child profiles, study paths, levels and lesson content |
| [Shared widgets](lib/shared/widgets/) | Buttons, cards, grids, headings, icons and lesson pause controls |
| [Shared services](lib/shared/services/) | Font license registration |
| [Onboarding views](lib/features/onboarding/presentation/views/) | Parent and child screens |
| [View models](lib/features/onboarding/presentation/view_models/) | Riverpod controllers, generated providers, saved state and editable drafts |
| [Routes](lib/core/routes/) | App router, transitions and route argument checks |
| [Family](lib/features/family/) | Dio requests, secure sessions, Drift storage and parent verification |
| [Subjects](lib/features/subjects/) | Local catalog, subject and topic choices, and Perjalananku |
| [Adventure](lib/features/adventure/) | Map, level list, locked levels and level details |
| [Downloads](lib/features/downloads/) | Grade maps, versioned downloads, offline access and storage management |
| [Lessons](lib/features/lessons/) | Illustrated material, examples and per-child lesson and practice state |
| [Practice](lib/features/practice/) | Counting, answer choices, feedback and retries |
| [Quiz](lib/features/quiz/) | Offline question banks, activities, timers, review, stars and XP |
| [Progress](lib/features/progress/) | Subject maps, badge milestones and completed quiz history |
| [Recovery](lib/features/recovery/) | Empty maps, unavailable content, parent access and sync notices |
| [Parent area](lib/features/parent/) | Parent handoff, child progress and grade, family settings, sign-out and data removal |
| [Onboarding widgets](lib/features/onboarding/presentation/widgets/) | Welcome illustration and avatar cards |

The root Riverpod `ProviderScope` keeps profiles, saved levels and lesson progress available across routes. Run `dart run build_runner build` after editing Drift tables or annotated controllers such as the [quiz controller](lib/features/quiz/presentation/view_models/quiz_controller.dart). Tests cover [navigation](test/core/routes/), [feature behavior](test/features/) and [bundled assets](test/core/theme/assets_test.dart).

See [AGENTS.md](AGENTS.md) for dependency rules and [CONTEXT.md](CONTEXT.md) for Indonesian product terms.

## Theme and assets

- [AppTheme](lib/core/theme/app_theme.dart) defines typography and Material controls. [AppColors](lib/core/theme/app_colors.dart) holds the palette and [AppLayout](lib/core/theme/app_layout.dart) sets spacing, tap targets and reading width.
- [assets](assets/) holds the files Flutter loads. [pubspec.yaml](pubspec.yaml) declares the artwork, [DM Sans](https://github.com/google/fonts/tree/main/ofl/dmsans) and its [font license](assets/fonts/OFL.txt). Beru, Rubi, Bilu and Luna each have eight SVG poses.
- [Design sources](docs/design/) include the [Figma tokens](docs/design/tokens.json), native icon masters, logos and motion previews. Use the active [Figma design system](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=80-13058) when refreshing exports.
- [The curriculum sample](docs/samples/kurikulum-sd.json) uses paths relative to `assets/`. For example, `subjects/jeruk.svg` resolves to [the orange illustration](assets/subjects/jeruk.svg). Flutter excludes the sample and design sources from the bundle.

## Verify

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter test --flavor staging test/features/onboarding/presentation/views/welcome_view_test.dart
flutter build apk --debug
flutter build apk --debug --flavor staging
flutter build ios --debug --simulator
flutter build ios --debug --simulator --flavor staging
```

Run `flutter test --flavor staging test/features/family/data/staging.dart` for a read-only check of the six live grade catalogs, maps and bundled artwork. This opt-in check uses no parent account.

For a signed-in staging check, use a dedicated test email and a fictional profile. Download a first level, go offline with the debug signal button, finish its quiz, restart and reconnect. Check that the pending notice clears, the next level downloads and a replay adds only improved XP. A fresh sign-in should restore the same score. Keep real email codes and PINs out of logs and screenshots.

To test [Dio against the local Worker](test/features/family/data/local_worker.dart), start the seeded Worker in its own checkout with the following commands. The temporary log contains local verification codes. Keep the path private.

```sh
log=$(mktemp)
echo "$log"
NO_COLOR=1 bun run dev > "$log" 2>&1
```

In the Flutter checkout, use the printed path to run `ZHAFIR_TEST_LOG=/path/to/log flutter test test/features/family/data/local_worker.dart`. The test creates a synthetic family, checks two sessions, grade maps, downloads, zero-XP unlocks, timed corrections, duplicate submissions, grade conflicts and restored scores, then removes the family. Stop the Worker and remove its temporary log afterward. The normal test suite runs without a Worker.

The Android debug build passed with JDK 21. With JDK 27 Gradle reported unsupported class file version 71. To use JDK 21 for a single build, run `GRADLE_OPTS="-Dorg.gradle.java.home=/path/to/jdk21" flutter build apk --debug`. The iOS simulator build used Xcode 27.2 and the iOS 26.5 runtime. Android uses debug signing. Set up release signing separately before distribution.

## Mascot animations

Preview [Beru](docs/design/previews/beru.mp4) and [Rubi, Bilu and Luna](docs/design/previews/companions.mp4). Each [layered Rive scene](docs/design/rive/) has three state machines on its main artboard. `Welcome` plays Wave and `Celebrate` plays Cheer. Both settle into Idle, which can also play on its own. Five additional artboards each have a state machine with the same name. [Preview Swing, Jump, Land, Read and Think](docs/design/previews/mascot-motions.mp4). Jump and Land play once. The companion screen animates the selected friend and keeps the three thumbnails still. Flutter uses SVG poses when motion is disabled or Rive is unavailable.

To rebuild a [bundled animation](assets/rive/), sign in with `rive login` once. The local export uses the workspace’s splash screen settings. The previews show the source animations before export. From the project root, set `mascot` to `beru`, `rubi`, `bilu` or `luna`.

```sh
mascot=rubi
rive "docs/design/rive/$mascot" --verify
rive "docs/design/rive/$mascot" --publish=local --output-dir="$PWD/assets/rive"
```

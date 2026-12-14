# Zhafir

Zhafir is an Indonesian learning adventure for children aged 6–12. The Flutter app targets Android and iOS phones and tablets. Both platforms use `com.nhaidaar.zhafir`.

This offline preview runs from [Selamat datang](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-85345) through [Perjalananku](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-89089). Parent access and consent are simulated. The app makes no backend requests and keeps profiles in memory until restart. Use sample names.

1. Choose **Mulai bersama** → **Lanjutkan masuk** to review consent. After **Saya setuju**, enter a nickname of up to 12 letters and spaces, pick an avatar and choose a grade.
2. Alternatively, choose **Sudah punya akun** → **Lanjutkan masuk** to pick Dara, Bima or another saved child. Use the settings button to rename a child or **Tambah profil** to add one.
3. Review the profile, hand the device to the child and choose Rubi, Bilu or Luna. **Simpan teman** saves the selection for that child. **Selesai** opens subject selection.
4. Choose a subject or open **Perjalananku** to revisit the child's latest selection. The [local catalog](assets/data/subjects.json) uses route IDs and first-level titles from the [curriculum sample](docs/samples/kurikulum-sd.json). Grades 3–6 also offer **Alam** and **Sejarah** under **IPAS**.
5. The journey card previews level 1 with zero XP. **Lanjutkan** opens a preview dialog and **Level tersimpan** shows the empty state. Maps, downloads and lesson progress are outside this preview.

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

[main.dart](lib/main.dart) registers the font license and starts [ZhafirApp](lib/app/zhafir_app.dart). The app connects the Indonesian locale, [AppTheme](lib/core/theme/app_theme.dart) and [onboarding routes](lib/core/routes/onboarding_routes.dart) through `go_router`.

Features own their presentation, business rules and data access. Onboarding currently needs only presentation.

| Folder | Responsibility |
| --- | --- |
| [Shared models](lib/shared/models/) | Immutable child profiles and avatar and companion identifiers |
| [Shared widgets](lib/shared/widgets/) | Buttons, cards, grids, headings and icons |
| [Shared services](lib/shared/services/) | Font license registration |
| [Onboarding views](lib/features/onboarding/presentation/views/) | Parent and child screens |
| [View models](lib/features/onboarding/presentation/view_models/) | Riverpod controllers, generated providers, saved state and editable drafts |
| [Routes](lib/core/routes/) | App router, transitions and missing-draft redirects |
| [Subjects](lib/features/subjects/) | Local catalog, subject and topic choices, and the journey preview |
| [Feature widgets](lib/features/onboarding/presentation/widgets/) | Family illustrations and avatar cards |

The root Riverpod `ProviderScope` keeps profiles available across routes. Regenerate `profiles_controller.g.dart` with `dart run build_runner build` after editing the annotated [controller](lib/features/onboarding/presentation/view_models/profiles_controller.dart). Tests cover [onboarding routes](test/core/routes/), [views](test/features/onboarding/presentation/views/) and [bundled assets](test/core/theme/assets_test.dart).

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
flutter build apk --debug
flutter build ios --debug --simulator
```

The Android build was verified with SDK 36 and JDK 21 and 27. The iOS simulator build used Xcode 27.2 and the iOS 26.5 runtime. Android uses debug signing. Set up release signing separately before distribution.

## Mascot animations

Preview [Beru](docs/design/previews/beru.mp4) and [Rubi, Bilu and Luna](docs/design/previews/companions.mp4). Each [layered Rive scene](docs/design/rive/) has three state machines on its main artboard. `Welcome` plays Wave and `Celebrate` plays Cheer. Both settle into Idle, which can also play on its own. Five additional artboards each have a state machine with the same name. [Preview Swing, Jump, Land, Read and Think](docs/design/previews/mascot-motions.mp4). Jump and Land play once. The companion screen animates the selected friend and keeps the three thumbnails still. Flutter uses SVG poses when motion is disabled or Rive is unavailable.

To rebuild a [bundled animation](assets/rive/), sign in with `rive login` once. The local export uses the workspace’s splash screen settings. The previews show the source animations before export. From the project root, set `mascot` to `beru`, `rubi`, `bilu` or `luna`.

```sh
mascot=rubi
rive "docs/design/rive/$mascot" --verify
rive "docs/design/rive/$mascot" --publish=local --output-dir="$PWD/assets/rive"
```

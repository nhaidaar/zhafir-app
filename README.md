# Zhafir

Zhafir is an Indonesian learning adventure for children aged 6–12. The Flutter app targets Android and iOS phones and tablets. Both platforms use `com.nhaidaar.zhafir`.

This build opens [Selamat datang](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-85345). **Mulai bersama** and **Sudah punya akun** display temporary Indonesian messages. The screen works offline, collects no profile data and makes no account or backend requests.

## Run

Use Flutter 3.50.3 with Dart 3.14.3, the versions used to verify this project. Start an Android emulator or an iOS simulator on macOS.

```sh
flutter pub get
flutter devices
flutter run -d <device-id>
```

Replace `<device-id>` with an ID from `flutter devices`. With one connected device, use `flutter run`.

## Feature-first architecture

[main.dart](lib/main.dart) registers the font license and starts [ZhafirApp](lib/app/zhafir_app.dart). The app connects the Indonesian locale, [AppTheme](lib/core/design_system/app_theme.dart) and [onboarding](lib/features/onboarding/presentation/welcome_screen.dart).

Each feature owns its presentation, business rules and data access. Onboarding currently needs only presentation. Its [island illustration](lib/features/onboarding/presentation/widgets/welcome_island.dart) keeps Beru, objects and scenery on separate layers. Tests mirror the [feature](test/features/onboarding/presentation/welcome_screen_test.dart) and [shared design system](test/core/design_system/assets_test.dart).

See [AGENTS.md](AGENTS.md) for dependency rules and [CONTEXT.md](CONTEXT.md) for Indonesian product terms.

## Design system

- [AppTheme](lib/core/design_system/app_theme.dart) defines typography and Material controls. [AppColors](lib/core/design_system/app_colors.dart) holds the palette and [AppLayout](lib/core/design_system/app_layout.dart) sets spacing, tap targets and reading width.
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

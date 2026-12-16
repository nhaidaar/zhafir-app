# Zhafir

Zhafir is a Flutter learning adventure for Indonesian children aged 6–12 on Android and iOS phones and tablets. Both platforms default to the local flavor (`com.nhaidaar.zhafir`). The staging flavor (`com.nhaidaar.zhafir.staging`) connects to `https://api.zhafir-staging.naufal.work` and sends real email codes.

Read [README.md](README.md) for setup and [CONTEXT.md](CONTEXT.md) for product terms. The runnable app includes lessons, practice, offline quizzes, answer review and sequential progress. Connected mode uses Dio with the separate Zhafir Worker for parent access, consent, profiles and score restoration. Keep credentials in flutter_secure_storage and isolate Drift saves by API origin and parent ID. The standalone preview uses `ZHAFIR_PREVIEW=true` and its own family.json. The preview uses bundled lessons. Connected mode downloads grade maps and child-specific level packages from the Worker. Preserve the revision of saved work. Sync only completed quizzes from downloaded levels. Persist the attempt ID, original child, grade, revision and ordered answers before sending. Reuse them on retries. Keep unfinished work local. Respect the Worker’s level locks.

## Workflow

- Announce applicable skills and why before starting. Apply `karpathy-guidelines` and keep updates concise.
- Use `grill-with-docs` before planning. Resolve facts from the project first. End plans with numbered questions or concrete steps.
- Start execution with `tdd` and use `ponytail:ponytail` at full intensity before writing code. For behavior changes, reproduce the failure through the public interface first. For refactors, check the same behavior before and after.
- Keep changes scoped. Reuse Flutter and existing dependencies. Preserve accessibility, validation, error handling and data safety.

## Feature-first clean architecture

- `lib/main.dart` bootstraps Flutter. `lib/app/` composes the app, locale, theme and features. Wire concrete dependencies here.
- Put feature code in `lib/features/<feature>/`. Create each layer when it has work to do. The current [onboarding feature](lib/features/onboarding/) needs only presentation.
  - `presentation/` owns screens, widgets and UI state. Interact with business rules through the feature's domain interfaces.
  - `domain/` owns entities, rules and repository contracts. Keep it pure Dart and independent of Flutter, storage and transport.
  - `data/` implements domain contracts and owns serialization, network access and local storage. Map external data to domain values here.
- Keep dependencies pointing inward. Presentation and data can import domain. Domain imports neither. Keep concrete data sources out of widgets.
- `lib/core/` holds shared code such as the [app theme](lib/core/theme/). The go_router tables under `lib/core/routes/` compose feature views. Keep the rest of core independent of features. Keep feature-specific helpers with their feature.
- Mirror source paths under `test/`. Test visible behavior and public contracts.
- Use `lib/shared/widgets/` for feature-independent controls, `lib/shared/models/` for shared Dart values and `lib/shared/services/` for common app services. Keep shared code independent of feature imports.
- In each feature's `presentation/`, use `views/*_view.dart` for screens, `widgets/` for feature-specific UI and visual extensions, and `view_models/` for Riverpod controllers and state. Keep temporary input and focus local to the view.
- Pair `<name>_controller.dart` with `<name>_state.dart`. Generate `<name>_controller.g.dart` with `dart run build_runner build` after editing annotated controllers or Drift tables. Keep generated files with their sources and never hand-edit them.
- After editing Flutter code, run `dart format lib test` with the default Dart formatter before verification.

## Design and content

- Use only the 6.3 foundations from the active [Zhafir Figma pages](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-85341). Ignore archived pages and local `.archive/` files. Keep Beru the bear, Rubi the fox, Bilu the frog and Luna the owl consistent.
- Use `AppTheme.light` for Material styling, `AppColors` for the palette and `AppLayout` for shared dimensions. Use generic names in Dart so design version changes stay in the source records.
- Keep bundled files in `assets/` and declare them in [pubspec.yaml](pubspec.yaml). Preserve SVG layers for animation. [Design sources](docs/design/) and [curriculum examples](docs/samples/) stay outside the bundle. Resolve lesson artwork keys relative to `assets/`.
- Use the project skills [kids-ux-design](.agents/skills/kids-ux-design/SKILL.md) for child-facing interactions and [bahasa-indonesia-plain](.agents/skills/bahasa-indonesia-plain/SKILL.md) for Indonesian copy. Keep 56 logical pixels for primary actions and 12 between them. Check insets, rotation and enlarged text.
- Earlier planning documents describe prototypes. Current product decisions allow downloaded lessons and quizzes offline with automatic sync. Each level caps lifetime XP. Regular completion earns the full cap. Timed quizzes earn the proportion correct before timeout, rounded down. Only an improved replay can add the difference. Keep progress separate per child profile.

## Verification

Run `flutter pub get` after package or asset changes. Before handoff run the following from the project root.

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

For packaging changes, check `flutter build apk --debug` and, on macOS, `flutter build ios --debug --simulator`. Inspect `git status --short` for generated files, local settings, signing credentials or archived artwork. Keep `pubspec.lock` with the project.

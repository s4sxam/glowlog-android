# GlowLog Flutter components

This package contains the 100 entries from the GlowLog component guide. The 76 additions include 74 beta entries and two later-release components. The 27 linked [shadcn/ui](https://ui.shadcn.com/) Base Nova patterns informed the Flutter controls. All UI runs locally.

## Check the package

Run these commands in the directory containing this README. The verified toolchain was Flutter 3.50.3 with Dart 3.14.3. The dependency lock is included.

```sh
flutter pub get
flutter gen-l10n
dart format --output=none --set-exit-if-changed --line-length 96 lib/*.dart test
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
```

## Use the library

For a sibling app, add the following entry under its existing dependencies and run `flutter pub get`.

```yaml
dependencies:
  glowlog_components:
    path: ../glowlog_components
```

Import the beta surface with `import 'package:glowlog_components/design_system.dart';`. The two P5 widgets, `EvidenceBlock` and `BadgeMedallion`, require an explicit import of `package:glowlog_components/launch.dart`. The files beginning with `part of` belong to `lib/components.dart`.

- Follow **Host wiring** in the original kit’s Component.md for themes, motion, localized copy, glyphs and picker callbacks. The English source is in `lib/l10n/components_en.arb`. Merge the delegates and locales into the host app.
- Start with `test/catalog_test.dart` for concrete calls to all components and `test/harness.dart` for test-only bindings. The harness uses colored squares for glyphs and synthetic grants for private content. The app must provide its own local icons and native security controls.
- `test/behavior_test.dart` and `test/interaction_test.dart` exercise calculations, transitions, input, disclosure, UI revocation and other behavior.
- Feature controllers own commands, state, safety escalation, authorization, recovery, storage, scheduling and camera access. Implement the native protection and cleanup requirements in the guide before using sensitive inputs. No live Vault, OS scheduling or camera service is included.

This is a component library. Its widget tests run without a signed Android app. The safety text marked `NEEDS_CLINICAL_REVIEW`, security review, device checks and remaining release gates are listed in the guide.

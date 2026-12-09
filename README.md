# Meal Planner — a Flutter REST client

A KBTU student who cooks in the dorm plans the week's meals from a recipe catalogue and gets one shopping list for the whole week.

| ![recipes](docs/recipes.png) | ![recipe](docs/recipe.png) | ![my week](docs/week.png) | ![shopping](docs/shopping.png) |
|---|---|---|---|

## Run it

```
flutter pub get
flutter run --dart-define=USE_FAKES=true   # no network needed: the demo mode
flutter run --dart-define-from-file=env/prod.json
```

Sign-in uses dummyjson.com (test user `emilys` / `emilyspass`). In fakes mode, any username with the password `password` works. Recipes come from TheMealDB with its free test key, so no key file is needed.

Build the release:

```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=releases/<version>/symbols --dart-define-from-file=env/prod.json
```

Release APK (arm64): see **Releases**.

## Architecture (five lines)

- `features/<name>/`: model, repository (`Http…` + `Fake…`), ChangeNotifier, screens, widgets, for meals, plan, shopping, auth, settings
- `core/api/`: ApiClient (Uri.https, 10 s timeout, UTF-8 decoding), a sealed ApiException with 6 subclasses, and typed JSON reads that name the broken field
- `main.dart` is the only file that picks `Http…` or `Fake…` (`USE_FAKES`); `tool/check_layers.sh` checks the layers
- storage: secure storage for the token; shared_preferences through `KeyValueStore` for settings and shopping ticks; a file cache in the documents folder for recipes
- `flutter test`: 63 tests, covering models, the join, error mapping, repositories with MockClient, stale answers, a widget test per feature, and the auth gate

## Team

| Area | Owner | Reviewer |
|---|---|---|
| meals, plan, shopping, auth, settings, core, release | Aihanym Kinayatova | — (individual, allowed by the instructor) |

## Decisions

Fifteen decisions, each with the alternative I rejected: [docs/decisions.md](docs/decisions.md). Backends: [docs/backend.md](docs/backend.md).

## Pre-release checklist

- [x] **Identity:** applicationId `kz.aihanym.mealplanner` (`android/app/build.gradle.kts`)
- [x] **Version:** bumped in pubspec between releases (`1.0.0+1` → `1.1.0+2`); versionCode and versionName from `flutter.*` (arm64 split: 2001 → 2002)
- [x] **Signed with my key:** `apksigner verify --print-certs` shows my name (`docs/signature.txt`)
- [x] **Key backed up**, outside the project (iCloud, with `releases/`)
- [x] **No secrets in git:** `git log --all --diff-filter=A --name-only --pretty=format: | grep -e jks -e key.properties` prints only `android/key.properties.example`
- [x] **Production config:** built with `env/prod.json`; About shows `release · prod` ([screenshot](docs/screenshot_about_release.png))
- [x] **No debug-only features in release**
- [x] **INTERNET** in the main manifest; CAMERA for the dish photo; iOS camera usage string
- [x] **App name** "Meal Planner"
- [x] **Icon and splash**, including Android 12
- [x] **Obfuscated, symbols kept:** `releases/<version>/symbols` (gitignored, backed up)
- [ ] **Real phone:** I have no Android phone. The release APK was installed from the file on a Pixel 7 emulator (API 35) with `adb install`, and v1.1.0 over v1.0.0 with `adb install -r`.
- [x] **Two GitHub Releases:** v1.0.0 and v1.1.0 with the arm64 APK
- [x] **Quality gate:** analyze 0 issues, format clean, tests green, `tool/check_layers.sh` OK

## Quality

```
$ flutter analyze
No issues found!

$ dart format .
Formatted 95 files (0 changed)

$ flutter test
+63: All tests passed!

$ bash tool/check_layers.sh
OK: all 6 layer rules hold.
```

Recording of the main flow (sign in → find a recipe → plan it → shopping list → photo of the dish): `flow.webm` in the assets of the [v1.1.0 release](https://github.com/Aihanymk/meal-planner/releases/tag/v1.1.0).

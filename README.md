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
- `flutter test`: <N> tests, covering models, the join, error mapping, repositories with MockClient, stale answers, a widget test per feature, and the auth gate

## Team

| Area | Owner | Reviewer |
|---|---|---|
| meals, plan, shopping, auth, settings, core, release | Aihanym Kinayatova | — (individual, allowed by the instructor) |

## Decisions

Fifteen decisions, each with the alternative I rejected: [docs/decisions.md](docs/decisions.md). Backends: [docs/backend.md](docs/backend.md).

## Pre-release checklist

- [ ] **Identity:** applicationId `kz.aihanym.mealplanner` (`android/app/build.gradle.kts`)
- [ ] **Version:** bumped in pubspec between releases; versionCode and versionName from `flutter.*`
- [ ] **Signed with my key:** `apksigner verify --print-certs` shows my name (`docs/signature.txt`)
- [ ] **Key backed up**, outside the project
- [ ] **No secrets in git:** `git log --all --diff-filter=A --name-only --pretty=format: | grep -e jks -e key.properties` prints only `android/key.properties.example`
- [ ] **Production config:** built with `env/prod.json`; About shows `release · prod`
- [ ] **No debug-only features in release**
- [ ] **INTERNET** in the main manifest
- [ ] **App name** "Meal Planner"
- [ ] **Icon and splash**, including Android 12
- [ ] **Obfuscated, symbols kept:** `releases/<version>/symbols`
- [ ] **Real phone:** installed from the file
- [ ] **Two GitHub Releases:** v1.0.0 and v1.1.0 with the arm64 APK
- [ ] **Quality gate:** analyze 0 issues, format clean, tests green, `tool/check_layers.sh` OK

## Quality

```
$ flutter analyze
<paste>

$ flutter test
<paste>

$ bash tool/check_layers.sh
<paste>
```

Recording of the main flow: <docs/flow.mp4 or a link>

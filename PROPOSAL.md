# PROPOSAL — Meal Planner

**Author:** Aihanym Kinayatova (individual project, allowed by the instructor) · **Status:** <waiting for approval / approved on <date>>

## The user and the sentence
A KBTU student who cooks in the dorm plans the week's meals from a recipe catalogue and gets one shopping list for the whole week.

## Features (each a folder under `lib/features/`, owner: Aihanym)
1. **meals**: the recipe catalogue. Search as you type, category chips, a recipe with ingredients and the video.
2. **plan**: my week plan, full CRUD. Which meal, which day, breakfast / lunch / dinner, servings, notes, cooked or not.
3. **shopping**: the shopping list for the week. It joins my plan with the recipes' ingredients and lets me tick bought items.
4. **auth**: sign-in that gates the app. The token is in secure storage, sign-out clears it, and a 401 sends me to login.
5. **settings**: dark mode, a default category, onboarding on the first launch, and the About screen.

## Screens (9)
| Screen | What it shows | States |
|---|---|---|
| Onboarding | three lines on what the app does, then "Start" (first launch only) | — |
| Login | username and password | idle · busy · error under the form |
| Recipes | search field, category chips, list (a grid from 600 px) | loading · error/Retry · empty · data · offline banner |
| Recipe | photo, category and area, ingredients with measures, steps, YouTube link, "Add to plan" (two columns from 600 px) | loading · error · data |
| My week | plan entries grouped by day; edit and delete (asks first) | loading · error/Retry · empty → "Find a recipe" · data |
| Plan form | day, meal slot, servings, notes; validators beside the fields | idle · saving · error |
| Shopping list | ingredients for all planned meals, which meals need each one, a tick for "bought" | loading · error · empty → "Plan a meal" · data |
| Settings | dark mode, default category, sign out | — |
| About | version, build mode, environment, hosts | — |

## Data
- **Catalogue (public):** TheMealDB, `https://www.themealdb.com/api/json/v1/1/`, with the free test key `1`, which is allowed for educational use. Endpoints: `search.php?s=` (search as you type, F4), `filter.php?c=` (by category), `lookup.php?i=` (one recipe), `categories.php`.
- **Collection (CRUD):** MockAPI.io, resource `plans`, `https://<project-id>.mockapi.io/api/v1/plans`.
- **Sign-in:** dummyjson.com `/auth/login`.
- **Models:**
  - `Meal(id, name, thumb?, category?, area?, instructions?, youtube?, ingredients: List<Ingredient(name, measure)>)`. The API sends ingredients flat, as `strIngredient1…20` and `strMeasure1…20`, with empty strings and nulls in unused slots. A search with no results sends `"meals": null`, and an empty query sends a string instead of a list, so both must parse to an empty list.
  - `PlanEntry(id?, mealId, mealName, mealThumb?, date, slot: breakfast|lunch|dinner, servings: int, notes?, cooked: bool)`.
- **The join (F5):** the shopping list = my plan entries × `lookup.php` for each planned meal, grouped by ingredient name. It is done in `ShoppingModel` and has a test.

## Storage and device
- token → secure storage; dark mode, default category, onboarding seen, ticked shopping items → shared_preferences; categories and the last recipe list → a JSON file in the documents folder (offline, with a stale banner)
- **Device feature:** the recipe video opens in the YouTube app (url_launcher); a recipe can be copied as text to the clipboard. In v1.1.0, the camera adds a photo of the dish I cooked to a plan entry.

## Split
Individual: every feature, `core/`, the tests and the release are mine (see TEAM.md). `core/` (API client, exceptions, JSON reads, secure store, layer script) is reused from my Lab 2, as the brief allows.

## Milestones
- **v1.0.0 (week 15):** every screen against the fakes and the real APIs, at least 15 tests, signed APK.
- **v1.1.0 (exam):** the camera photo, a widget test per feature, the stale banner showing the cache age, and the recording.

## Risks
1. **TheMealDB changes or is down** (its fields have already grown: `filter.php` now also sends `strCountry`). Mitigation: unknown fields are ignored, every read is typed and names the broken field, the catalogue is cached in a file, and `USE_FAKES=true` runs the whole app with no network.
2. **The test key lists only 100 items**, and `search.php` has no paging. Mitigation: F4 is search as you type with a debounce against `search.php?s=`, which the brief allows instead of pagination. Lists are short by nature.

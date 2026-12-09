# Decisions

One line each: the decision, the alternative I rejected, and why. All owned by Aihanym (individual project).

1. **Repositories behind interfaces, `Http…` and `Fake…` for each, chosen only in `main.dart`.** Rejected: calling `http` from the models. That would have made the error tests and the no-network demo (`USE_FAKES=true`) impossible.
2. **Fake first.** Every screen was built against `FakeMealsRepository` and `FakePlanRepository` before the real APIs were wired. Rejected: building against the real API first. The screens would have been shaped around its quirks, and the demo would depend on the exam room's Wi-Fi.
3. **`core/` reused from my Lab 2**: `ApiClient`, the sealed `ApiException`, typed JSON reads, `SecureStore` and the layer script, as the brief allows. Rejected: writing them again.
4. **TheMealDB's "nothing" (`null`, or a string) becomes an empty list in one place, `_rows()`.** Rejected: treating it as a `BadResponseException`. "No recipe matches" is an empty state, not an error.
5. **Flat `strIngredientN` / `strMeasureN` are turned into `List<Ingredient>` in `Meal.fromJson`.** Rejected: keeping the flat map and reading it in the UI. Every screen would then repeat the 1…20 loop and the "" / null check.
6. **Two meal types: `MealSummary` (id, name, photo) for lists and `Meal` for a recipe.** Rejected: one `Meal` with nullable everything. `filter.php` sends only three fields, so most of a "Meal" would be null in lists.
7. **Search as you type with a 400 ms debounce against `search.php?s=`; each request gets a number, and older answers are ignored.** Rejected: pagination. TheMealDB has none, and the brief accepts search instead.
8. **Picking a category chip clears the search.** Rejected: filtering search results by the chip. `search.php` cannot combine both, and doing it on the phone would be filtering a list I fetched whole.
9. **The shopping list is a join in `ShoppingModel`: plan entries × recipes, grouped by ingredient name, each use listed.** Rejected: adding the measures up. They are free text ("1 tin", "400 g") and cannot be summed honestly.
10. **`ShoppingModel` listens to `PlanModel`** and rebuilds when the plan's list changes (a new list object). Rejected: the screen telling it to reload, which is easy to forget when the plan changes on another tab.
11. **A 401 from the API calls `AuthModel.expire()`; the App listens to AuthModel and moves the whole stack to login.** Rejected: a "Sign in again" button in each error view. That leaves the user inside a dead session.
12. **Small settings and shopping ticks go through a `KeyValueStore` interface** (shared_preferences in the app, memory in tests). Rejected: `SharedPreferencesAsync` directly in the models, which needs a plugin mock in every test.
13. **The plan's date is stored day-only** (`2026-12-16T00:00:00.000`), and "Today / Tomorrow" compares calendar days. Rejected: comparing `Duration.inDays`, which is wrong on daylight-saving days.
14. **The device feature is the camera: a photo of the cooked dish, added in v1.1.0 through a pull request.** The photo is copied into the documents folder, and its path is stored in shared_preferences under `dishPhoto_<id>`. Rejected: sending the photo to MockAPI, which has no file storage. A photo is personal and stays on the phone. The recipe video (url_launcher) and Copy (Clipboard) were there from v1.0.0.
15. **The first loads start in `addPostFrameCallback`** (the "setState() called during build" lesson from Lab 2). Rejected: starting them in `initState`.

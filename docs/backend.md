# Backends

## Recipes: TheMealDB (public catalogue)

Base: `https://www.themealdb.com/api/json/v1/1/`. The `1` is the free test key, which TheMealDB allows for development and educational use. No sign-up is needed.

| What | Request |
|---|---|
| search as you type | `search.php?s=<query>` |
| a category | `filter.php?c=<category>` (id, name and photo only) |
| one recipe | `lookup.php?i=<id>` |
| the chips | `categories.php` |

Quirks the app handles:
- **Nothing found has two shapes.** A search with no match sends `"meals": null`; an empty query sends a string (`"no data found"`). Both become an empty list.
- **Ingredients are flat.** They come as `strIngredient1…20` and `strMeasure1…20`, with `""` or `null` in unused slots.
- **Fields grow over time.** `filter.php` now also sends `strCountry`; unknown fields are ignored.

Postman: `GET https://www.themealdb.com/api/json/v1/1/search.php?s=plov` → screenshot `docs/postman-meals.png`.

## My week: MockAPI.io (CRUD)

1. On mockapi.io, open **New project** → `meal-planner`. Copy the host from the API endpoint shown at the top. It can differ from the id in the browser's address bar, so copy it from the endpoint line.
2. Click **New resource** → `plans`. Keep `id`, delete `createdAt`, `name` and `avatar`, and add:

| Field | Type |
|---|---|
| mealId | String |
| mealName | String |
| mealThumb | String |
| date | String (e.g. 2026-12-16T00:00:00.000) |
| slot | String (breakfast / lunch / dinner) |
| servings | Number |
| notes | String |
| cooked | Boolean |

3. Set the number of records to **0**. Random generated data is not a valid plan.
4. Put the host into `PLANS_HOST` in `env/local.json` and `env/prod.json`.
5. Postman: `GET` (200), `POST` (expect **201**), `PUT /plans/1` (200), `DELETE /plans/1` (200) → screenshot `docs/postman-plans.png`.

## Sign-in: dummyjson.com

`POST https://dummyjson.com/auth/login` with `{"username":"emilys","password":"emilyspass"}` → `accessToken`.

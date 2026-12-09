# TEAM

> The final project is done **individually**: the instructor allowed it. With no second person, the partner review and the 35 % rule cannot apply as written. Every change after v1.0.0 still goes through a pull request.

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| `lib/core` (reused from Lab 2, plus `KeyValueStore`, `confirm`) | Aihanym Kinayatova | self-review in the PR |
| `lib/features/meals` (+ tests) | Aihanym Kinayatova | self-review in the PR |
| `lib/features/plan` (+ tests) | Aihanym Kinayatova | self-review in the PR |
| `lib/features/shopping` (+ tests) | Aihanym Kinayatova | self-review in the PR |
| `lib/features/auth`, `lib/features/settings`, `lib/features/home` | Aihanym Kinayatova | self-review in the PR |
| release (signing, env, icon, GitHub Releases) | Aihanym Kinayatova | — |

## Backends

- **Catalogue:** TheMealDB, `https://www.themealdb.com/api/json/v1/1/` (free test key `1`).
- **Collection:** MockAPI.io, resource `plans`, `https://<project-id>.mockapi.io/api/v1/plans` (`PLANS_HOST`, `PLANS_PATH`).
- **Sign-in:** dummyjson.com `/auth/login`.
- Postman screenshots: `docs/postman-meals.png`, `docs/postman-plans.png`.

## Contributions

```
$ git shortlog -sn
    11  Aihanym Kinayatova
     3  Aihanymk
```

"Aihanymk" are the merge commits of PRs #1–#3, made in the GitHub web interface, which signs them with the GitHub account name. All of the work is mine.
```

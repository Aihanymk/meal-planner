# Changelog

## 1.1.0 (2) — 2026-12-09

- Camera: a photo of the cooked dish on a plan entry (take, retake, remove), with the runtime permission flow; My week shows it (PR #1).
- The offline banner says how old the saved recipes are ("Saved 3 h ago · no connection") (PR #2).
- Widget test for settings, so every feature has one; 63 tests in total.
- iOS: the status bar keys from the splash generator are back in Info.plist.

## 1.0.0 (1) — 2026-12-09

- Recipes from TheMealDB: search as you type (debounced), category chips, list → grid at 600 px, offline file cache with a banner.
- Recipe screen: ingredients, steps, the video in YouTube, copy as text, "Add to my week" (two columns at 600 px).
- My week on MockAPI: create, edit, delete (asks first), mark as cooked, grouped by day.
- Shopping list: the plan joined with the recipes' ingredients; ticks are saved.
- Sign-in gate with the token in secure storage; a 401 returns to login. Onboarding on the first launch, dark mode, a default category, About.
- Signed release APK with my own key, obfuscated, symbols archived.

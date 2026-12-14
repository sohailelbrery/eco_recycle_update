# Technical Issues

How to read this document:

- **Confirmed**: follows directly from the code, configuration or files.
- **Traced**: follows from reading the code against Flutter's documented behaviour or calculating layout sizes, but not reproduced on a device.
- **Needs Verification**: plausible, must be checked.
- Priorities: P0 critical, P1 high, P2 medium, P3 low. "Task" refers to [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md).

## 1. Critical (P0)

### T-01: Most of the project is not committed to git
**Fixed on 14 December 2026.** Task 1.1

- `main` and `origin/main` both point to commit `946dd8d` from December 2025, which has 13 files under `lib/`.
- 40 new files, mostly under `lib/`, are staged but not committed. Others, including `menu_navigator.dart` and `sections_page.dart`, are not tracked at all.
- None of the 102 images in `assets/images/` is tracked.

Losing this folder would lose nearly the whole app, and a fresh clone cannot build a working version. **Fix:** commit and push everything before touching any code.

### T-02: Logout opens the Sections page instead of Sign In
**Fixed on 14 December 2026**, covered by `test/features/settings/logout_test.dart`. Task 1.4 — [settings_page.dart:126](lib/features/settings/presentation/pages/settings_page.dart#L126)

`_confirmLogout` calls `Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.signIn, ...)`. Settings lives inside `MenuNavigator`, so this finds the nested navigator. Its `_buildRoute` has no `/sign-in` case and falls through to `SectionsPage` ([menu_navigator.dart:91](lib/app/menu_navigator.dart#L91)).

**Fix:** use `Navigator.of(context, rootNavigator: true)`, and clear the session once one exists.

### T-03: System back on the Home tab appears to freeze the app
**Fixed on 14 December 2026**, covered by `test/app/back_navigation_test.dart`. A test confirmed the endless loop before the fix. Still to be tried on an Android phone. Tasks 1.2, 1.3 — [main_shell.dart:80](lib/app/main_shell.dart#L80)

`MainShell` sets `PopScope(canPop: false)`. On tab 0, `_handleBack` calls `maybePop()` on the same navigator. That pop is blocked by the same `PopScope`, which calls `_handleBack` again, with no exit condition. Because each step only waits on microtasks, the UI thread would never be released.

**Fix:** set `canPop` to true only when Home is showing with nothing left to pop, and remove the `maybePop()` call.

### T-04: Sign in performs no authentication
**Confirmed. Tasks 2.4, 4.4** — [sign_in_page.dart:127](lib/features/auth/presentation/pages/sign_in_page.dart#L127)

The button navigates to the shell without reading the fields. `_remember` is never used. No route checks for a session, so on web a URL could open inner pages directly (Needs Verification). This is harmless while the data is fake, but blocks any release with real data.

### T-05: Release builds are signed with the debug key
**Confirmed. Task 7.2** — [build.gradle.kts:37](android/app/build.gradle.kts#L37)

Google Play rejects debug-signed builds. **Fix:** create a release keystore and load it from `key.properties`, which `android/.gitignore` already excludes.

## 2. Functional bugs

| ID | Priority | Status | Problem | Location | Fix | Task |
|---|---|---|---|---|---|---|
| T-06 | P1 | Fixed 14 Dec 2026 | Back inside a menu page (e.g. Settings) jumps to Home. The `PopScope` in `MainShell` and the one in `MenuNavigator` both attach to the shell's route, so both handlers run | [main_shell.dart:90](lib/app/main_shell.dart#L90), [menu_navigator.dart:109](lib/app/menu_navigator.dart#L109) | One `PopScope` in the shell that asks the menu navigator first | 1.3 |
| T-07 | P1 | Confirmed | The Categories back arrow does nothing when opened from Home or Add Waste. It is the root of the menu navigator and `onBack` is not passed | [menu_navigator.dart:70](lib/app/menu_navigator.dart#L70) | Pass `onBack: _maybePopOrExit` | 1.5 |
| T-08 | P2 | Confirmed | The Menu tab can reopen on the last page, although a comment says it always starts at Sections. The widget key does not change, so the old state is kept | [main_shell.dart:45](lib/app/main_shell.dart#L45) | Reset the nested navigator explicitly | 1.5 |
| T-09 | P2 | Confirmed | After opening My Recycled from Home, tapping the same tab is ignored and the page offers no way to reach the collected view | [main_shell.dart:43](lib/app/main_shell.dart#L43) | Reset on re-tap; add a visible switch | 1.5, 2.6 |
| T-10 | P1 | Traced | `TotalWasteController.load()` notifies after a delay of at least 1.1 s. If its view is replaced sooner, the controller is already disposed, which throws in debug builds. Example: tapping the recycle icon right after sign-in | [total_waste_controller.dart:33](lib/features/total_waste/presentation/controller/total_waste_controller.dart#L33) | Guard against disposal; remove the artificial delay | 1.6 |
| T-11 | P2 | Confirmed | `TrackRequestsPage` creates a `TextEditingController` in `build`. It is never disposed, and any rebuild clears the typed text | [services_page.dart:319](lib/features/services/presentation/pages/services_page.dart#L319) | Make it a `StatefulWidget` | 1.6 |
| T-12 | P1 | Confirmed | In Arabic, the Price List highlight sits on the opposite side from the selected label. It uses `left:` while the `Row` mirrors | [price_list_page.dart:200](lib/features/price_list/presentation/pages/price_list_page.dart#L200) | `AnimatedPositionedDirectional` with `start:` | 1.8 |
| T-13 | P1 | Confirmed | After confirming an order, "Back" returns to the order page, where Confirm can be pressed again. With a backend this would create duplicates | [confirmation_order_page.dart:101](lib/features/confirmation_order/presentation/pages/confirmation_order_page.dart#L101) | Return to the shell and disable the button while submitting | 3.1 |
| T-14 | P2 | Confirmed | Points bars are always full width regardless of the "4 / 5" value | [points_collection_page.dart:226](lib/features/points_collection/presentation/pages/points_collection_page.dart#L226) | `LinearProgressIndicator` with a real value | 3.4 |
| T-15 | P3 | Confirmed | "Falling" leaves rise half the time because the animation repeats in reverse | [data_display_page.dart:44](lib/features/data_display/presentation/pages/data_display_page.dart#L44) | Use a separate forward-only controller | 5.4 |

### T-16: Inconsistent and misspelled content (P2, Confirmed, Task 1.9)

- The total is 4 kg, but the categories add up to 5 kg ([mock_total_waste_datasource.dart](lib/features/total_waste/data/datasources/mock_total_waste_datasource.dart)).
- Plastic costs $1.50/kg in the price list, but 1 kg earns $2.50 in the mock data. Metal costs $0.50/kg, but 2 kg earns $6.10.
- Wood is a category without a price.
- The total of all materials is labelled "Plastic saved".
- CO₂ shows as "20CO2" with no unit.
- Spelling: "SING IN", "Forget Password?", "metall", "wood" in lower case.
- "Categories" in Arabic is "الفئات" on the page but "التصنيفات" in the ARB file.

## 3. Layout problems

Sizes are calculated from the fixed values in the code, so treat them as approximate. **Traced, P1, Task 1.7** unless noted.

| ID | Problem | When |
|---|---|---|
| T-17 | `SettingsPage` is a fixed `Column` about 630 px tall with no bottom allowance. Logout sits partly or fully behind the bottom bar, and the column overflows on the shortest screens | Below roughly 760 px logical height |
| T-18 | The notification sheet opens inside the menu navigator, so the 104 px bottom bar covers its OK button. `CategoriesPage` already adds an inset to avoid this | Always |
| T-19 | `PointsCollectionPage` needs about 760 px and cannot scroll | Shorter phones, e.g. 667 px |
| T-20 | `DataDisplayPage` cannot scroll: the trees slide behind the bottom bar on short screens, and the column overflows in landscape. Landscape is not disabled | Short screens, landscape |
| T-21 | The FAQ list only has 18 px of bottom padding, so its end can sit behind the bar | Once there are more questions |
| T-22 | The Home greeting (28 px, not flexible) is close to the full width of a 360 px phone | **Needs Verification**: narrow phones or larger system text |

## 4. Theme, localisation and accessibility

| ID | Priority | Status | Problem | Task |
|---|---|---|---|---|
| T-23 | P1 | Confirmed | `MaterialApp` has no `theme`. Filled buttons that set only a background (Confirm, Back, Add payment method, OK, Logout) use Flutter's default purple text, about 2.6:1 against the green | 1.8, 2.2 |
| T-24 | P1 | Confirmed | White text on brand green `#2AB89A` is about 2.5:1, and on the lighter gradient end `#7BCF9A` about 1.9:1. WCAG AA needs 4.5:1, or 3:1 for large text | 2.2, 5.3 |
| T-25 | P1 | Confirmed | Two localisation methods are mixed: ARB keys and inline `isAr ? … : …`. Sign In, Get Started, Services, Price List, Total Waste, Order and Confirmation have no Arabic at all; Settings and Payment are mixed. Four ARB keys are unused | 2.8 |
| T-26 | P2 | Confirmed | The selected language is not saved ([locale_controller.dart](lib/app/locale_controller.dart)) | 2.7 |
| T-27 | P2 | Confirmed | No semantic labels or tooltips anywhere, including the image-only bottom bar. The "Remember" checkbox is 22 px | 5.3 |
| T-28 | P3 | Needs Verification | `arrow_back_ios_new_rounded` may not flip direction in Arabic | 5.3 |

## 5. Code quality

| ID | Priority | Problem | Task |
|---|---|---|---|
| T-29 | P2 | Unused code, listed in [PROJECT_ANALYSIS.md](PROJECT_ANALYSIS.md#unused-code). Two classes named `CategoriesPage` and two `TotalWasteController`s make a wrong import easy | 1.10 |
| T-30 | P2 | No shared design code: brand green repeated 46 times, wave header 17, back button in 6 files, the bottom-sheet option duplicated in Home and Categories. The theme files meant for this are empty | 2.2 |
| T-31 | P2 | `TotalWastePage` creates its own mock and repository, so data cannot be swapped, shared with Home, or tested | 2.3 |
| T-32 | P2 | `CategoriesPage` ignores the existing `CategoriesController` and repository | 2.5 |
| T-33 | P2 | Prices are stored as display text (`'+1.50$'`) and parsed back with a regular expression to sort | 4.5 |
| T-34 | P2 | Errors are shown as raw exception text with no retry ([total_waste_page.dart:93](lib/features/total_waste/presentation/pages/total_waste_page.dart#L93)) | 5.2 |
| T-35 | P3 | 32 of 56 files do not match `dart format`. `data_display_page.dart` (875 lines) and `total_waste_page.dart` (857) should be split | 1.10 |
| T-36 | P3 | `Matrix4.translate` in [app_bottom_bar.dart:103](lib/app/widgets/app_bottom_bar.dart#L103) is likely reported as deprecated (Needs Verification with `flutter analyze`) | 1.2 |
| T-37 | P1 | No automated tests and no CI | 1.11, Phase 6 |

All are Confirmed except where noted.

## 6. Dependencies and configuration

| ID | Priority | Status | Problem | Task |
|---|---|---|---|---|
| T-38 | P1 | Confirmed | The main Android manifest lacks the `INTERNET` permission; only debug and profile have it. Network calls would work in development and fail in release | 4.3 |
| T-39 | P2 | Confirmed | `intl: any` accepts any version. Use the version Flutter resolves | 1.2 |
| T-40 | P2 | Needs Verification | Packages were last resolved with Flutter 3.38.5, and the lock file dates from January 2026. Run `flutter pub outdated` | 1.2 |
| T-41 | P2 | Confirmed | Default template identity: app name "eco_app_front", Flutter icons, "A new Flutter project" descriptions, stock README. Confirm the ID `com.eco.app.eco_app_front` before the first upload, because it cannot change later | 7.1, 7.4 |
| T-42 | P3 | Confirmed | The comment in `l10n.yaml` contradicts its own `output-dir` setting | 1.10 |

No dependency is missing for the current code: every import resolves to a declared package. No secrets were found in the source.

## 7. Performance

| ID | Priority | Status | Problem | Task |
|---|---|---|---|---|
| T-43 | P2 | Confirmed | Icons far larger than displayed. `recycle.png` is 1.76 MB at 1024×1024, shown at about 40 px. `addwaste.png`, `categories icon.png` and `plastic.png` are 912×1600, about 5.8 MB each once decoded | 6.4 |
| T-44 | P2 | Confirmed | 67 of 102 images (1.27 MB) are unused but shipped. `points_bg_top.png` and the leaf images are duplicates | 6.4 |
| T-45 | P2 | Traced | Home and the Total Waste bar animate forever, including when their tab is hidden, because `IndexedStack` keeps animations running. Home rebuilds 21 images per frame | 5.4 |
| T-46 | P3 | Confirmed | All five tabs are built at login, and Total Waste reloads when its starting view changes | 2.3 |

## 8. Security

| Item | Status |
|---|---|
| Authentication and session handling | Missing (T-04) |
| Release signing | Debug key (T-05) |
| Input validation | None on any field |
| Secrets in the repository | None found |
| Card data | The displayed card is fake. Real card numbers must go through a payment provider and never touch the app's own code or server |
| Privacy policy | Placeholder; required by both stores once personal data is collected |
| Points, income and prices | Must be calculated on the server, because values from the app can be altered |

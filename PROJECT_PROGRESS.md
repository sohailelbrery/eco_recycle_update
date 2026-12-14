# Project Progress

Last updated: 14 December 2026. Details for each task are in [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md).

Mark a task `[x]` only when it meets the completion criteria of its phase.

| Phase | Done | Total |
|---|---|---|
| Already in place | 10 | 10 |
| 1. Fix bugs and technical issues | 3 | 11 |
| 2. Complete unfinished features | 0 | 9 |
| 3. Missing core functionality | 0 | 9 |
| 4. Backend and database | 0 | 10 |
| 5. UI/UX | 0 | 6 |
| 6. Testing, optimisation, security | 0 | 6 |
| 7. Production preparation | 0 | 5 |

**Next step:** task 1.5, menu and tab behaviour.

## Already in place

- [x] Flutter project that compiled on 28 April 2026 (debug APK)
- [x] Visual design and image assets for the main screens
- [x] Splash and Get Started flow
- [x] Five-tab shell with nested menu navigation (bugs tracked in 1.3 and 1.5)
- [x] Interface for sign-in, home, points, total waste, pickup, payment, categories, services, settings and price list
- [x] Layered example feature with loading state (`total_waste`, mock data)
- [x] Price list sorting (fixed data)
- [x] Static FAQ
- [x] Localisation setup for English and Arabic (18 keys)
- [x] Language switching while the app is running

## Phase 1: Fix existing bugs and technical issues

- [x] 1.1 Commit and push everything (P0)
- [ ] 1.2 Baseline: Flutter setup, analyze, device check (P0)
- [ ] 1.3 Back button (P0): fixed and tested, still to be tried on an Android phone
- [x] 1.4 Logout (P0)
- [ ] 1.5 Menu and tab behaviour (P1)
- [ ] 1.6 Controller lifetimes (P1)
- [ ] 1.7 Layout on small screens and behind the bottom bar (P1)
- [ ] 1.8 Arabic price tabs and button colours (P1)
- [ ] 1.9 Spelling and mock figures (P2)
- [ ] 1.10 Remove unused code and format (P2)
- [x] 1.11 First tests and CI (P1)

## Phase 2: Complete unfinished features

- [ ] 2.1 Product decisions D1–D7 (P0)
- [ ] 2.2 Design system (P1)
- [ ] 2.3 App state and dependency setup (P1)
- [ ] 2.4 Sign-in, sign-up, password reset, session (P0)
- [ ] 2.5 Categories and waste entry (P1)
- [ ] 2.6 Shared totals, view switch, delete (P1)
- [ ] 2.7 Saved preferences (P2)
- [ ] 2.8 Full localisation (P1)
- [ ] 2.9 Support, FAQ and privacy content (P2)

## Phase 3: Implement missing core functionality

- [ ] 3.1 Pickup request (P1)
- [ ] 3.2 My requests and status (P1)
- [ ] 3.3 Payment choice (P2)
- [ ] 3.4 Points (P2)
- [ ] 3.5 Monthly totals (P2)
- [ ] 3.6 Profile (P1)
- [ ] 3.7 Notification inbox (P2)
- [ ] 3.8 Scanning (P3)
- [ ] 3.9 News and sorting tips (P3)

## Phase 4: Backend and database integration

- [ ] 4.1 Data model and contract (P0)
- [ ] 4.2 Backend setup (P0)
- [ ] 4.3 App connection (P0)
- [ ] 4.4 Real authentication (P0)
- [ ] 4.5 Waste, categories and prices (P1)
- [ ] 4.6 Pickup requests (P1)
- [ ] 4.7 Points on the server (P2)
- [ ] 4.8 Push notifications (P2)
- [ ] 4.9 Offline behaviour (P2)
- [ ] 4.10 Staff tool (P1)

## Phase 5: UI/UX improvements

- [ ] 5.1 Responsive layout (P1)
- [ ] 5.2 Loading, empty, error and success states (P1)
- [ ] 5.3 Accessibility (P1)
- [ ] 5.4 Animation (P2)
- [ ] 5.5 Map (P2)
- [ ] 5.6 Naming and consistency (P2)

## Phase 6: Testing, optimisation and security

- [ ] 6.1 Unit tests (P1)
- [ ] 6.2 Widget tests (P1)
- [ ] 6.3 Integration tests (P1)
- [ ] 6.4 Performance and images (P2)
- [ ] 6.5 Security review (P1)
- [ ] 6.6 Crash reporting (P1)

## Phase 7: Final production preparation

- [ ] 7.1 App identity (P1)
- [ ] 7.2 Signing and environments (P0)
- [ ] 7.3 Store requirements (P0)
- [ ] 7.4 Documentation (P2)
- [ ] 7.5 Beta and release (P1)

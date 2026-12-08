# TFC Official App — Release Audit (8 December 2026)

## Audit basis
This audit is based on the current `main` branch source at commit `a63b677b1b0224ff074b6cd02aa2a6817583e848`, including the Flutter entry point, domain models, local store, match centre, tournament/standings screens, admin review, requirements document, package manifest and Android build workflow.

## Current verified baseline
- Latest known Android APK workflow run before this audit: run #159, successful.
- App version in `pubspec.yaml`: `1.0.2+3`.
- Main navigation and local modules exist for dashboard, news, match centre, clubs, tournaments, annual overview, transfers, admin review, gallery, standings and awards.
- Player, club, tournament, match, transfer and news data are stored through a SharedPreferences-backed local store.
- Build workflow currently analyzes the Dart library and produces a release APK artifact. It does not produce an Android App Bundle (AAB).

## Release blockers / important limitations confirmed in source
1. **No shared cloud database:** `TfcLocalStore` stores JSON on one device. A registration or approval on one phone is not synchronized to other users/devices.
2. **No secure multi-user authentication or server authorization:** the requirements explicitly call for role-based server-side permissions, but the current package manifest has no backend/auth client and the local store is not an authorization boundary.
3. **Admin review is device-local:** approval screens operate on locally stored data. They must not be treated as committee-wide authoritative approvals until backed by a secured service.
4. **Match event statistics are incomplete:** the primary `TfcMatch` model stores only home/away scores and match status. Goalscorers, assists, cards, substitutions, lineups and referee reports are not represented in this model.
5. **Player performance history is not yet a complete feature:** the standings model calculates team league points from confirmed match records, but the current match entry form is score-oriented; player goals/assists/appearances cannot be reliably derived from match events yet.
6. **Build/release pipeline gap:** GitHub Actions builds APK only; AAB is required for a normal Google Play production upload.
7. **No automated test files were present in the repository tree at audit time:** draw generation, standings calculations, JSON compatibility and critical workflows need regression tests.
8. **Monetization is not implemented:** there is no ads SDK or Google Play Billing integration in the current dependency list. Ads and Premium must wait for privacy, consent, billing and backend decisions.

## Safety and privacy requirements
- Blood group is explicitly documented in the model as emergency information and must never be shown in public player profiles or ordinary club directory pages.
- Protect minors' personal information; add guardian/consent handling and restrict sensitive fields before public launch.
- Never present local-only approval or locally stored scores as verified official online records.
- Keep public news, fixtures, results and club information free as specified in the product requirements.
- Any advertisement must be clearly labeled. Do not sell personal player/user data or promise advertising income.

## Recommended delivery sequence
### Phase A — Stability and correctness
- Add regression tests for draw generation, standings, model serialization and legacy data compatibility.
- Review all screens for crashes, invalid inputs, empty states, missing images and Urdu RTL overflow.
- Improve match result validation and prevent negative scores / invalid team pairings.
- Confirm player private fields (especially blood group and date of birth) are not exposed publicly.

### Phase B — Football performance features (local prototype first)
- Add match events: goals, own goals, assists, cards, substitutions and event minute.
- Add lineups/formations and referee match report.
- Calculate player and team statistics only from confirmed match events.
- Add team/player performance pages and awards with transparent calculation rules.
- Add team challenge requests and player availability only after account/identity design is settled.
- Treat YouTube broadcast integration as an optional link/scoreboard feature; do not host or rebroadcast copyrighted matches without rights.

### Phase C — Secure online foundation
- Select and configure a backend, authentication provider, database, media storage and backup strategy.
- Implement server-enforced roles: TFC Admin, President, Club Manager, Player, Referee and Tournament Organizer.
- Add audit logs, data export/correction, account deactivation and a migration plan from existing device-local records.
- Test access rules with separate accounts and devices before describing the app as online.

### Phase D — Release and revenue
- Add AAB build and release signing using protected GitHub secrets; never commit signing keys.
- Prepare privacy policy, Play Console Data safety declarations, age/minor protections and ad consent.
- Integrate ads only after policy and consent review.
- Implement the proposed $1/month Premium using Google Play Billing for digital benefits, with restore/cancel/expiry handling and server-side entitlement verification.
- Run internal and closed testing, then release gradually.

## Versioning
Do not change the app version simply to label the audit. Increment version name/code only when a tested release candidate is ready. The current baseline remains `1.0.2+3` until the next code release is validated.

## Important product boundary
The Jazba-inspired additions are feature references, not a reason to copy Jazba branding, proprietary content or protected assets. TFC retains its own green/gold identity, committee approval process and local rules.

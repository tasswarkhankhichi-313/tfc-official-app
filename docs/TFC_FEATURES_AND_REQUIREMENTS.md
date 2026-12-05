# TFC Official App — Product Requirements

This document records the requested product scope for the Tandlianwala Football Committee Android app. The app is public-facing, bilingual (Urdu/English), and uses TFC's green, gold and white identity.

## 1. Public home and official communications
- Public home dashboard with latest news, notices, announcements, fixtures and results.
- Separate sections for official news, committee announcements, notices, circulars and urgent alerts.
- President's office: authorized President account can publish signed/attributed messages, notices and priority notifications.
- Push notifications with categories, publish time, expiry, audience targeting (public, clubs, players, officials, referees, organizers), and read/unread state where appropriate.
- Admin approval and audit trail for official posts. President-authorized notices have a clear source/author label.
- Bilingual Urdu and English content, with right-to-left layout for Urdu.

## 2. News, media, posters and match coverage
- News articles with title, category, date, cover image, body, author and language versions.
- Media gallery for photos, posters, banners and approved video clips.
- Match media pages linked to the relevant fixture or tournament.
- Upload, draft, preview, schedule, publish, edit, archive and remove workflows.
- Image captions, credits and basic moderation controls.

## 3. Local advertising and revenue
- Admin-managed local business advertisements and tournament sponsorship placements.
- Ad formats: image poster/banner, sponsored news card, sponsor logo, and campaign card; video format can be added after the first release.
- Fields: advertiser/business name, contact person, phone, destination link, image, placement, start/end dates, status, and agreed fee.
- Ad placements clearly labeled "Advertisement" / "اشتہار" or "Sponsored" / "اشتہاری تعاون".
- Campaign status, impression/click reporting where technically available, invoice/payment status recorded by authorized admin, and renewal reminders.
- TFC controls approval and publication. Do not promise guaranteed views, clicks or income.
- Privacy-conscious analytics; no sale of personal player or user data. Any third-party ad network must be reviewed for consent, policy and age-appropriate compliance before integration.

## 4. Clubs, players and officials
- Club directory and club profile pages with badge/logo, photos, location, contact details, history, manager and status.
- Player profiles with photo, full name, date of birth, nationality, club, playing position, shirt number, registration number and season status.
- Officials directory with photo, role/title, club/committee affiliation, term dates and contact visibility controls.
- Authorized users can add/edit records; public sees only approved, publishable fields.
- Bulk import/export (CSV) and record search/filter are planned admin tools.

## 5. Club registration and affiliation
- Guided club application with club name, badge, address, ground, management, contact details, documents and declared affiliation.
- Registration workflow: Draft → Submitted → Under Review → More Information Requested / Approved / Rejected → Active.
- TFC committee approval and renewal/expiry tracking.
- Distinguish TFC local registration from district, provincial, national federation or international association affiliation.
- Store governing body name, country, affiliation/membership number, certificate/document, dates and verification status where provided.
- The app must not imply that TFC registration itself grants national federation, AFC or FIFA recognition. External affiliations require verification by the relevant governing body.

## 6. Competitions, fixtures and performance
- League and knockout tournament formats.
- Team entries, groups, fixtures, venues, match officials and match status.
- Match centre: score, goals, assists (if recorded), cards, substitutions, lineups, referee report and approved match clips/photos.
- Points tables, standings, goal difference and tournament brackets.
- Player rankings and statistics: top goal scorers, assists, appearances, clean sheets (where applicable), cards and player-of-the-match / best-player awards.
- Ranking rules must be visible and configurable; statistics are only as reliable as entered and approved match data.

## 7. Roles and permissions
- Public visitor: read public news, notices, fixtures, results, rankings, gallery and club profiles.
- President: publish authorized President's Office notices and notifications, within configured permissions.
- TFC Admin: full configuration, account/role management, approvals, content, ads, reports and audit logs.
- Club Manager: submit and maintain own club and player records, registration and transfer requests.
- Player: view and request corrections to own profile; view personal statistics.
- Referee: assigned match details and submit match reports.
- Tournament Organizer: manage assigned competition, fixtures and results.
- Sensitive actions require authentication and server-side authorization, not just hidden UI buttons.

## 8. Security, data and operations
- Cloud database and media storage with access rules.
- Server-side role permissions, secure authentication, audit history and backups.
- Consent and privacy notice; protect minors' personal information and restrict public exposure of sensitive data.
- Data export, account deactivation and correction process.
- Test environment before production release.

## 9. Delivery phases
1. Public app foundation, language switch, branding, navigation and content structure.
2. Admin authentication, cloud database, roles, club/player/official data entry and approval.
3. News, President's Office notices, push notifications, gallery and media management.
4. Tournament, fixtures, match centre, standings and player statistics.
5. Local advertising/sponsorship management, reporting and billing records.
6. Security testing, data migration, Android APK/AAB release and Play Store readiness.

## Product status
These are product requirements, not claims that these modules are already implemented. Each module must be built, connected to its backend, tested and verified before being described as complete.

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

## 8. Fees, paid services and free public access
- Downloading the app and creating a basic user account should remain free.
- Public access to ordinary news, notices, fixtures, results, rankings, club profiles and public gallery content should remain free. Do not charge users merely to view normal public information.
- Club registration fee is configurable by the TFC committee. Initial suggested annual options: Basic registration PKR 500 and Premium registration PKR 1,000. These are proposals only; the committee must approve the final amount, what each tier includes, and renewal rules before launch.
- Basic registration may include a club application, standard profile and normal listing. Premium may optionally include extra profile presentation, additional approved photos or a featured placement for a defined period. Approval standards must remain the same for both tiers; payment must not guarantee approval or official external affiliation.
- Keep ordinary in-app downloads of public photos, notices and match information free where permitted. Do not introduce a general download fee that discourages use. Charge only for clearly defined optional services, such as a printed ID card, replacement card, physical certificate/printing or a separately agreed premium promotional service. Any fee for a digital official document must be separately approved and disclosed before the user applies.
- Tournament entry fees, player registration fees, transfer processing fees or other charges must not be assumed; add them only after a separate TFC committee decision and publish the amount and rules transparently.
- Show the fee, purpose, validity period, refund/cancellation rule and payment instructions before payment. Provide a receipt/reference number and a payment status (Pending, Verified/Paid, Rejected, Refunded).
- Initial release may support payment proof upload and manual verification by authorized finance/admin staff. Integrate a payment gateway only after the committee selects a provider and completes merchant onboarding.
- Financial authority remains with the TFC committee. Keep an auditable record of fee changes, payments, refunds and the staff member who verified each transaction. Do not store card numbers, PINs or passwords.
- The app must not block free public content because a user has not paid a club or optional-service fee.

## 9. Security, data and operations
- Cloud database and media storage with access rules.
- Server-side role permissions, secure authentication, audit history and backups.
- Consent and privacy notice; protect minors' personal information and restrict public exposure of sensitive data.
- Data export, account deactivation and correction process.
- Test environment before production release.

## 10. Delivery phases
1. Public app foundation, language switch, branding, navigation and content structure.
2. Admin authentication, cloud database, roles, club/player/official data entry and approval.
3. News, President's Office notices, push notifications, gallery and media management.
4. Tournament, fixtures, match centre, standings and player statistics.
5. Local advertising/sponsorship management, fee configuration, payment verification, reporting and billing records.
6. Security testing, data migration, Android APK/AAB release and Play Store readiness.

## Product status
These are product requirements, not claims that these modules are already implemented. Each module must be built, connected to its backend, tested and verified before being described as complete.


## 11. International football hub and connected feeds
- Add a dedicated International Football area, separate from Local TFC Football, with clear navigation and category folders:
  - International News
  - International Clubs and National Teams
  - AFC competitions
  - UEFA competitions
  - FIFA competitions and national-team tournaments
  - Other recognized leagues and competitions, including domestic leagues from different countries
  - International fixtures, live match status, results, tables and tournament stages
  - International photos, posters and approved video highlights
- International club/team news pages can show club profile basics, recent headlines, upcoming fixtures, results and competition participation, where a reliable data source provides the information.
- Provide filters by competition, country, club/team, men's/women's football and date where supported.
- Keep Local TFC / Pakistan football content prominent and clearly separate from international feeds, while allowing a combined "All Football" latest feed.
- Connect to reputable football data providers and/or official competition feeds for schedules, scores, standings and team information. Use licensed APIs or permitted RSS/official feeds; document provider, coverage, update frequency, attribution, usage limits and costs before choosing a provider.
- Show data freshness and a last-updated timestamp. Handle missing, delayed or unavailable feeds gracefully; never fabricate a fixture, score, ranking or news item.
- News content should use approved feeds, licensed syndication or original editorial summaries with source attribution and links. Do not scrape or republish copyrighted full articles, photos or broadcast footage without permission.
- International fixtures should support upcoming, live and completed states, local-time display, competition labels and links to match details.
- Add an official "Watch" / "Where to Watch" link only when a legitimate broadcaster or competition platform provides a verified viewing link for the user's region. Do not embed or link to unauthorized streams, and do not promise every match will be available to watch inside the TFC app.
- Video highlights and clips may be embedded or linked only where the rights holder permits it; otherwise show an official source link.
- International content should be configurable in the admin panel, with the ability to enable/disable competitions, categories and providers. TFC administrators should not be able to edit official third-party scores as if they were TFC match results.
- International data integration is a separate module and may require a paid API subscription, usage limits, regional rights and provider approval. Final provider selection and any recurring cost require committee approval.


## 12. Visual identity, splash screen and polished interface
- The TFC shield/crest supplied by the committee is the primary visual reference. Preserve the official logo artwork and proportions; do not redraw, distort or recolor the official crest.
- App-wide visual language should match the crest: deep/dark green, gold and white, with restrained supporting neutrals. Use consistent typography, spacing, iconography, borders and surfaces.
- Design polished, responsive cards for news, international news, advertisements, fixtures, live scores, results, standings, clubs, players, tournaments and gallery items. Each card should have clear hierarchy, readable titles, useful imagery, consistent corner radii and accessible contrast.
- Home screen and all main screens should feel like one coherent professional football-committee app, not unrelated templates. Use the TFC crest/shield geometry and subtle football/pitch motifs as supporting design cues without overcrowding screens.
- Create a branded launch experience: TFC official crest prominent in the center; a tasteful reveal/scale or glow animation; subtle rotating football/orbit/ring motion if performance allows; and a lower credit line reading "Powered by Zarar Digital Art" with the approved Zarar Digital Art name/logo.
- Keep the launch sequence short, smooth and skippable by normal app startup behavior. Use a static native launch screen for instant startup, followed by a brief Flutter animated brand screen where supported; respect Android splash-screen behavior and accessibility/reduced-motion preferences.
- The Powered by credit must be visually secondary to the TFC identity and must not imply that Zarar Digital Art owns or governs TFC.
- Use the approved TFC and Zarar Digital Art logo image assets supplied by the user. Do not invent or approximate either official logo. If the Zarar Digital Art logo asset is not yet available in the repository, use the approved text credit temporarily and add the logo after it is supplied.
- Provide polished loading, empty, error, offline and permission states with the same brand system. Cards and media must remain legible on small Android screens and support both English LTR and Urdu RTL layouts.
- Final splash, card and screen designs require visual review on real Android screen sizes before release.


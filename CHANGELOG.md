# Changelog

## Unreleased

- Welcome page for new members. The first time someone joins a family they land on a short page that says what the site is, what they can do and three things to do first, with a button to the home page. It can be opened again later. Members who are already in are marked as welcomed by the migration, so they never see it. Run `bin/rails db:migrate`.

## 0.1.0 (2026-12-23)

First public release.

- Multi-family or dedicated single-family site (`INSTANCE_MODE=dedicated`), invite-only by one-time link or email.
- Family tree from two facts (parent-of, partner-of), households, private details for children.
- Reunions or events with date voting, RSVPs by household, a "what we need" task list, a calendar with a private feed, and a message board.
- Surveys, reminder digests and organizer announcements by email (any SMTP provider), CSV import and export of the people list.
- Owner and organizer roles with a logged, emailed change history.
- Delivery tracking from a signed Resend webhook, and an organizers' "Needs a call" page.
- Appearance screen for organizers (Members page, "Logo, icon and colors"): upload a logo and a browser-tab icon, pick an accent color and a background color. Text, card and border colors follow automatically, button text turns white or near-black for contrast, and a pair of colors too close to each other is refused. Each family sets its own. Images are stored in the database, so no file disk or object storage is needed. Run `bin/rails db:migrate`.
- MIT license. PostgreSQL. Set up with `bin/setup`; `db/setup_database.sql` makes a limited schema and role.

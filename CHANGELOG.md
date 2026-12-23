# Changelog

## 0.1.0 (2026-12-23)

First public release.

- Multi-family or dedicated single-family site (`INSTANCE_MODE=dedicated`), invite-only by one-time link or email.
- Family tree from two facts (parent-of, partner-of), households, private details for children.
- Reunions or events with date voting, RSVPs by household, a "what we need" task list, a calendar with a private feed, and a message board.
- Surveys, reminder digests and organizer announcements by email (any SMTP provider), CSV import and export of the people list.
- Owner and organizer roles with a logged, emailed change history.
- Delivery tracking from a signed Resend webhook, and an organizers' "Needs a call" page.
- MIT license. PostgreSQL. Set up with `bin/setup`; `db/setup_database.sql` makes a limited schema and role.

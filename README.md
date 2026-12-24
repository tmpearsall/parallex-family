# Parallex Family

A private, invite-only Rails app a family, a club or a committee uses to plan a gathering: the family tree,
households, date voting, RSVPs by household, a "what we need" list anyone can claim, surveys, reminders and a
message board. MIT licensed.

- Multi-tenant: many families, each with its own tree, households, reunions and board, under `/f/<family>/...`.
  One account can belong to several families. The family is found only through the signed-in user's own
  memberships, so a family you are not in is a 404. Roles per family: organizer and member.
- Joining is by invitation: an organizer pastes one or more emails on the Members page and copies a one-time link
  (7 days) for each, or has the app email it. A platform administrator creates families (`/platform/families`, or
  `bin/rails 'family:create[Name,organizer@email,slug]'`) and can issue a password link; it sees no family's data.
- The tree stores two facts only: parent-of and partner-of. Siblings, cousins and the rest are derived.
- A child's date of birth, notes and email can be hidden from everyone but an administrator and the child.
- Database: PostgreSQL. `DATABASE_URL` is the connection string; `DB_SCHEMA` (default `family_app`) is the schema.
  `db/setup_database.sql` makes a schema and a limited role that owns only it.
- Colors, logo and browser-tab icon: each family sets its own on the Appearance screen (organizers, Members page).

```
bin/setup   # or: bin/rails db:create db:migrate
bin/rails test
```

## Two ways to run it

One codebase, two deployments. **Multi-tenant** (default, the commercial product): many families under `/f/<family>`,
a platform administrator, a family picker. **Dedicated** (`INSTANCE_MODE=dedicated`,
`DEDICATED_FAMILY_SLUG=<slug>`): one family's own site at the root (`/tree`, `/people`, ...), no `/f/` in any
address, no picker, no platform pages. Routes are built at boot, so the dedicated tests run separately:
`INSTANCE_MODE=dedicated DEDICATED_FAMILY_SLUG=rowe bin/rails test test/dedicated`.
`FAMILY_HOST` (comma-separated) locks the site to those hostnames; `MAIL_HOST` sets the host used in email links.

## Making it yours

Organizers open Members, then "Logo, icon and colors": upload a logo and an icon for the browser tab, and pick an accent color (buttons, links) and a background color. Everything else follows from those two. Each family sets its own look; no code change or redeploy. Images are PNG, JPEG, GIF, WebP or ICO up to 512 KB and live in the database. A site with custom colors shows one light or dark page (whichever the background is); a site with none follows each viewer's dark mode. The site name comes from the family name, and the product name in emails from `PRODUCT_NAME`.

## Email (invitations and reminders)

Mail goes out over any SMTP provider using these variables: `SMTP_ADDRESS`, `SMTP_PORT`
(587; or 465 with `SMTP_TLS=true`), `SMTP_USERNAME`, `SMTP_PASSWORD`, plus `MAIL_FROM`. Cloudflare Email Service: `smtp.mx.cloudflare.net`, port 465, `SMTP_TLS=true`, username `api_token`, password a Cloudflare API token with Email Sending: Edit. With Resend: `smtp.resend.com`, username `resend`,
password = an API key, and a verified sending domain. With no `SMTP_ADDRESS` nothing is sent: the Members page shows
copyable links, and the reminder scheduler stays off.

- Invitations: tick "Email each person their link" on the Members page; Resend makes a fresh link.
- Reminders: one digest per member per day at most (13:00 UTC), run inside the web process
  (`config/initializers/reminder_scheduler.rb`; `REMINDER_SCHEDULER=off` disables it, `bin/rails reminders:send`
  runs it by hand). RSVP deadlines, dates to vote on, claimed tasks, the reunion at 30/7/1 days, events tomorrow.
  `email_deliveries` has a unique index so no one is reminded of the same thing twice. Every digest has an
  unsubscribe link and the one-click header; each member can also switch reminders off on Who's here.

## Contacts, messages and spreadsheets (2026-10-26)

- A person has a mailing address (street 1 and 2, city, state, zip) and a second phone number. The address belongs to
  the person, not the household, so a student on campus has their own. A person marked private hides these from
  everyone but an organizer and themselves, like the rest of their details.
- Access page, invite form: "Not in the list? Add them here" creates the person and, in a family workspace, records
  how they are related to someone already in the tree (child, parent or partner).
- Organizers can send a reminder (`/announcements`): everyone, households that have not answered an RSVP, or people
  with an unfinished task. A preview shows who gets it; nothing sends until confirmed; people who turned reminders off
  are skipped; 60 emails a day per family; every send is recorded.
- Organizers can export the list as a CSV and import one (`/people/import`): ten columns (First name, Last name, Phone,
  Email, Phone 2, Street 1, Street 2, City, State, Zip), only First name required. Import previews first, only adds
  (a matching email or name is skipped), makes no accounts and sends no email. Files over 1 MB or 500 rows are refused.

## Surveys (2026-10-26)

Organizers (Access page, or `/surveys`) write a survey of up to eight questions (pick one, pick any, short answer, long
answer, suggest dates), preview exactly who gets it, and email it. Audiences: everyone with an account, everyone on the
list who has an email, both, or only people who have not answered yet (a reminder). Everyone gets a personal link
(`/s/<token>`, no login); only the SHA-256 digest of the token is stored, a reminder issues a fresh link and the old one
stops working. Answers can be changed until the survey closes (a closing date, or Close now). Results show counts and
written answers; "hide names" hides names in the results (the site still knows who answered, so reminders go only to those
who have not). Suggested dates can be turned into proposed dates on a reunion. Anyone can stop surveys from the link in the
email (`/s/<token>/stop`; stored per family and email, applies to people with or without accounts). Surveys and reminder
messages share a cap of 60 emails a day per family. Questions cannot change after a survey is sent.

## Who can organize (2026-10-26)

Each workspace has one **owner** (`memberships.owner`, one per workspace by a database index): the first organizer of a new
workspace, or whoever ownership is handed to. Only the owner can invite an organizer, promote a member, demote an organizer,
remove an organizer, or hand ownership to another organizer (who must already be an organizer; the old owner stays one).
The owner cannot be demoted or removed until ownership is transferred. Any organizer can invite and remove members. Every
change is logged (`membership_events`), shown on the Access page, and emailed to every organizer.

## Organizers' meetings (2026-10-26)

An event can be **organizers only** (a meeting): only organizers see it on the calendar and in their phone calendar feed,
and only organizers get the day-before reminder; anyone else gets a 404 for it. It can **repeat** (every week, every two
weeks, every month) until a date; with no date it stops at the attached reunion if that has one, and otherwise after two
years. A single date can be cancelled and brought back. Only organizers can make an event organizers-only or repeating.
Reminder keys include the date, so a weekly meeting reminds every week.

## Slack (2026-10-26, commercial site only)

The owner pastes a Slack incoming-webhook address at Admin, Slack. It is stored encrypted (keyed from the app's secret),
never shown again, and only `https://hooks.slack.com/services/...` is accepted. The site then posts, per switch:
tomorrow's organizers' meetings, new forum topics, RSVP deadlines (3 and 1 days out), surveys closing tomorrow, and (off by
default) that an organizer sent a reminder. Messages carry titles, times, counts and display names only. Daily items post
once (`slack_posts`); a Slack failure never breaks a page or the daily run. Not available on a dedicated site.

## Delivery tracking and Needs a call (2026-10-26)

Every outgoing email is logged (`email_logs`: address, kind, subject, status) by a mail interceptor and observer; the
internal marker headers are removed before the message leaves. The mail service (Resend) reports back to
`POST /webhooks/resend` (delivered, bounced, complained, delayed, failed). The request is verified with the Svix scheme
using `RESEND_WEBHOOK_SECRET` (set per service; with no secret the endpoint answers 503 and changes nothing; a bad
signature or a timestamp more than five minutes old is a 401). Statuses show on the Access page and on organizers' Needs a
call page (`/needs_a_call`): bounced or spam-reported addresses, people with no email, members who turned reminders off,
and for each open survey the people who have not answered and whose email is not confirmed delivered. Phone numbers are
shown to organizers. Nothing is sent from that page. Log entries older than 90 days are deleted by the daily run.

## License

MIT. See `LICENSE`. Set `CONTACT_EMAIL` to show a "Get in touch" button on the pricing page.

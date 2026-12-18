# Changelog

All notable changes to myvinyl. Versions follow [semantic versioning](https://semver.org/).

## 0.10.3 - 2026-12-17

### Security
- **`opentelemetry-api` updated from 1.45.1 to 1.45.2** (installed by FastAPI), fixing a
  denial of service through slow `traceparent` header parsing (GHSA-mf5v-w3w3-f6cg,
  CVE-2026-126360).
- **Docker images pinned by digest** ([#7](https://github.com/johnzastrow/myvinyl/issues/7)):
  the Python and uv images can no longer change under an unchanged Dockerfile. The unpinned
  `docker/dockerfile:1` build frontend, which nothing needed, is gone.

### Fixed
- **The Docker image builds again.** 0.10.2 declared `LICENSE` and `NOTICE.md` as license
  files, but the Dockerfile didn't copy them, so `docker compose up -d --build` failed.

### Added
- **Continuous integration** ([#8](https://github.com/johnzastrow/myvinyl/issues/8)):
  tests with the coverage floor, ruff, `pip-audit` against `uv.lock`, and an image build run
  on every push to `main` and every pull request.
- **Dependabot** proposes weekly updates to Python packages, image digests, and GitHub
  Actions.

## 0.10.2 - 2026-10-18

### Added
- **MIT License** (`LICENSE`) and `NOTICE.md`. The notice excludes the album artwork shown
  in three user guide screenshots, states that myvinyl is not affiliated with Discogs and
  that anyone running it must follow the Discogs API Terms of Use, and covers trademarks.
  The license is declared in `pyproject.toml`; the README has a License section.

### Removed
- `.coverage` (a local test-coverage database) from the repository; it is now ignored.

## 0.10.1 - 2026-10-11

### Changed
- **User guide gaps filled** ([#28](https://github.com/johnzastrow/myvinyl/issues/28)). New
  section **How myvinyl uses Discogs**: what a lookup saves, when lookups run, what works
  without a token and the shared request limit, and what each kind of Discogs import
  brings in and skips. Also documented: the Community card, Discogs details, median and
  for-sale counts, picking a pressing, Let myvinyl pick automatically, Most valuable,
  wishlist Check price and Remove, deleting notes, Empty trash, the trash period,
  password lockouts, and the admin Server panel.

## 0.10.0 - 2026-10-11

### Added
- **In-app user guide** ([#21](https://github.com/johnzastrow/myvinyl/issues/21)). **Help**
  in the menu opens the guide for the running version, with a contents list. Most pages
  have a **Help for this page** link to the matching section. Admins also see the admin
  section; members don't.
- **Screenshots in the guide:** a new set taken from a demo collection (no real data) for
  each section, loaded as you scroll. The README uses the same images, which replace the
  0.6.0 set in `docs/screenshots/`.

### Changed
- The guide now lives in the package as Markdown (`src/myvinyl/guide/using.md` and
  `admin.md`), rendered with `markdown-it-py` (new dependency) with raw HTML escaped.
  `USERGUIDE.md` points to it.
- Server operations (commands, `.env` settings, restores, Caddy, troubleshooting) moved
  from `USERGUIDE.md` to `deploy/OPERATIONS.md`, so the in-app guide holds no server details.

## 0.9.0 - 2026-10-11

### Added
- **Sync your own Discogs collection** ([#22](https://github.com/johnzastrow/myvinyl/issues/22),
  plan in [#20](https://github.com/johnzastrow/myvinyl/issues/20)). With your token on the
  Profile page, **Import → Sync my Discogs collection** brings in every copy in every
  folder, including private ones, with its folder, Media and Sleeve Condition, Notes,
  rating, and date added. Re-sync any time. Discogs decides which copies you own, their
  folders, and dates; myvinyl decides grades, notes, and ratings. Fields changed in both
  places, and copies gone from Discogs, are listed on the new **Discogs sync** page for
  you to decide; nothing is removed automatically. Interrupted syncs can be resumed.
  Read-only: nothing is written to Discogs.
- **Sleeve grade** ([#10](https://github.com/johnzastrow/myvinyl/issues/10)): a separate
  sleeve condition (Goldmine grades, Generic, No cover, or not graded) on the album form,
  album page, and CSV export.
- **Discogs folders:** a folder filter on the collection and Stats pages; folder and date
  added on the album page and in the CSV export.

### Changed
- Albums from a sync get a quick lookup of your exact pressing (2 Discogs requests instead
  of about 12); the full range across pressings fills in through the hourly refresh.
- Background Discogs work runs by priority: what you click first, bulk syncs and
  refreshes last. myvinyl reads Discogs' remaining-requests header and pauses before
  running out.
- The Import page's public-collection import is now labelled for other people's
  collections; its outdated note about a server token is gone.

### Security
- Review of the sync code before release: no vulnerabilities; robustness fixes for
  malformed Discogs data, non-ASCII folder filters, edits made during a sync, and log
  growth (SECURITY.md).

### Upgrade notes
- New columns on `albums` and `users` and new tables (`discogs_folders`, `sync_runs`,
  `sync_items`, `sync_log`) are added automatically on startup.
- Users who added a token before 0.9.0 should save it again (Profile → Discogs token) to
  link their Discogs account for syncing.


### Tests
- Coverage raised from 89% (lines) to 96% (lines and branches)
  ([#19](https://github.com/johnzastrow/myvinyl/issues/19)): job queue and periodic tasks
  on real threads, the Discogs client (429 retry, size cap, bad responses, pacing),
  collection/wantlist paging, the credentials helper, access-log redaction, form
  validators, and error paths in jobs, imports, links, wishlist, and admin routes.
- Every test run reports coverage; it fails below 94%.

## 0.8.0 - 2026-10-11

### Changed
- **Per-user Discogs tokens** ([#3](https://github.com/johnzastrow/myvinyl/issues/3)).
  Profile → **Discogs token**: add, replace, or remove your own token (current password
  required). It is checked with Discogs, stored encrypted (AES-256-GCM), and only its last
  4 characters are shown. Your lookups, refreshes, wishlist price checks, imports, barcode
  searches, and covers use it. Without a token, myvinyl uses Discogs' anonymous access
  (slower). Your Discogs username fills in from the token if it was blank.
- Admin **Users** table shows whether each user has a token, with **Clear** (logged).
  Admins can't see tokens.
- Discogs requests share one pace per kind (token / anonymous), because Discogs counts its
  limits per server, not per token.

### Security
- Security review of 0.7.0 and 0.8.0 (SECURITY.md). Fixed: wrong current passwords on
  Profile forms are now rate-limited per account (5 in 15 minutes locks the forms and
  signs the account out everywhere); Discogs work an admin starts while viewing another
  collection uses the admin's own token; disabled accounts' tokens are never used and
  their albums skip scheduled refreshes.

### Removed
- `MYVINYL_DISCOGS_TOKEN` (the shared server token). If still set, it is ignored with a
  warning.

### Upgrade notes
- **New required setting `MYVINYL_TOKEN_KEY`.** Generate it before updating:
  `docker compose run --rm myvinyl python -m myvinyl.credentials --token-key >> .env`.
  Keep a copy: if the key is lost or changed, users must enter their tokens again.
- A `users.discogs_token` column is added automatically on startup.
- New dependency: `cryptography`.

## 0.7.0 - 2026-10-11

### Added
- **Upload your own cover** ([#1](https://github.com/johnzastrow/myvinyl/issues/1)).
  Album page → **Album art** → **Use your own image**: JPEG, PNG, WebP, or GIF up to 5 MB,
  checked by its content rather than its name. It replaces the displayed cover everywhere
  (album page, cover grid, reports) and is never replaced by the weekly Discogs refresh.
  **Remove it** goes back to the Discogs cover; choosing a Discogs image also replaces it.
  Works for albums with no Discogs match too.
- **Edit the barcode or catalog number** ([#2](https://github.com/johnzastrow/myvinyl/issues/2)).
  The Edit page now shows the field. Changing it looks up the pressing on Discogs again,
  as on Add: one match pins it and refreshes value, details, and cover; several matches
  let you choose; no match shows an error and saves nothing. Fields you filled in and your
  format are kept. Clearing it keeps the current pressing.

### Changed
- `deploy/Caddyfile.myvinyl` allows request bodies up to 6 MB on the cover-upload path
  only; every other path keeps the 1 MB limit.

### Upgrade notes
- An `albums.cover_custom` column is added automatically on startup.
- Update the myvinyl block in the server's `/etc/caddy/Caddyfile` from
  `deploy/Caddyfile.myvinyl`, then `sudo caddy validate` and reload. Without it, Caddy
  refuses cover uploads larger than 1 MB.

## 0.6.1 - 2026-10-09

### Added
- **Change usernames.** Users change their own username on the Profile page (current
  password required). Admins can change any account's username from the Users table.
  Sessions, albums, and settings are unaffected.
- **Email addresses.** Optional, unique (ignoring letter case) email per account. It can
  be set on the Profile page (current password required), by admins, or when accepting an
  invite. It isn't used yet; it's stored for planned email features (SMTP2GO).
- Version number in the footer of every page, linking to the changelog.
- `USERGUIDE.md` with concise instructions for using and administering the site.
- `MYVINYL_HOST_PORT` setting for the published host port in `compose.yaml`.

### Upgrade notes
- A `users.email` column and a unique index on it are added automatically on startup.

## 0.6.0 - 2026-10-09

### Added
- **Multiple users.** Each user has a private collection, wishlist, and stats. Admins can
  view and change any collection ("View collection" with a banner), invite people with
  one-time links (7-day expiry), create password-reset links, change roles, and disable
  accounts. The last active admin is protected.
- **Profiles and themes.** Display name, about text, Discogs username (pre-fills imports),
  and a theme per user: Royal blue, Navy, Light, Gray, or Automatic.
- **Trash (soft delete).** Deleted albums go to the trash with all their data; restore
  them, delete them forever, or empty the trash. Trashed albums are purged after
  `MYVINYL_TRASH_DAYS` (default 30).
- **Purchases.** Price paid, date bought, and where, with gain or loss per album and in
  the collection totals.
- **Dated notes** per album, alongside the existing notes field.
- **Wishlist.** Target price, current lowest Discogs price (re-checked weekly), "at or
  below target" highlight, Discogs wantlist import, and "Got it" to move a record into the
  collection with the price paid.
- **Cover grid view** of the collection.
- **Filters** by text, genre or style, decade, format, condition, minimum rating, and value
  range. Totals, stats, CSV export, and reports follow the filters.
- **Stats page** with breakdowns by genre, decade, format, condition, label, and rating,
  plus the most valuable records.
- **Printed reports** of any filtered view, with cover thumbnails and a black-on-white
  print stylesheet.
- **Saved covers.** The displayed cover is downloaded and served locally.
- **Automatic backups** using SQLite's online backup API (`MYVINYL_BACKUP_HOURS`,
  `MYVINYL_BACKUP_KEEP`), plus "Back up now" on the admin page.
- **Deployment:** Dockerfile (non-root, read-only), `compose.yaml`, a Caddy site block for
  `myvinyl.fluidgrid.site`, and `deploy/DEPLOY.md`.
- `/healthz` endpoint for container health checks.
- `SECURITY.md` with the full security review.

### Changed
- Login asks for a username. The first admin is created from `MYVINYL_PASSWORD_HASH`
  (username `MYVINYL_ADMIN_USER`, default `admin`) and owns existing albums.
- The Discogs token is one shared server setting; imports take a Discogs username, so
  each user can import their own public collection or wantlist.
- The database uses WAL mode so pages stay responsive while background jobs write.

### Security
- Password hashing and verification run off the event loop with limited concurrency
  (a login flood could previously stall the whole site).
- "Sign out everywhere" on the profile page.
- Cover downloads refuse HTTP redirects.
- One-time link tokens are redacted from the access log and stored only as hashes.
- No `Server` header; `Permissions-Policy` header added.
- Each account is capped at 20,000 albums so one user can't exhaust the shared Discogs
  quota.

### Upgrade notes
- New tables (`users`, `invites`, `album_notes`, `wishlist`) and album columns are added
  automatically. Keep `MYVINYL_PASSWORD_HASH` set for the first start after upgrading, so
  the admin account can be created.

## 0.5.0 - 2026-10-09

### Added
- **Pick your pressing.** A **Mine** button on every row of the pressings table pins the
  album to that pressing; value, metadata, and art follow it, and refreshes keep it.
  "Let myvinyl pick automatically" undoes it.
- **Add by barcode or catalog number.** An optional field on the Add form finds the exact
  pressing on Discogs and fills in artist, title, year, label, and format. When several
  pressings share a barcode (for example black and colored vinyl), you choose one.
- **Import from Discogs.** Copies the vinyl in your Discogs collection (requires a token),
  with pressings already picked and your Discogs star ratings. Safe to re-run: releases
  already imported are skipped.
- **Value history.** Every lookup is recorded, and the album page charts value and the
  low-high range over time. Albums are re-checked automatically when their prices are
  older than `MYVINYL_REFRESH_DAYS` (default 7; 0 turns it off), a few at a time.
- **Ratings and reviews.** Rate albums from half a star to 5 stars and write a review;
  rate each track and add a short note. Ratings show in the collection and sort.
- CSV export includes pressing picked, barcode/catalog number, rating, and review.

### Changed
- Discogs lookups now run on a single background worker, so new albums, refreshes, and
  imports share the rate limit in order. The collection page shows how many are waiting.

### Upgrade notes
- New columns (`pressing_locked`, `identifier`, `rating`, `review`) and tables
  (`value_history`, `track_ratings`) are added automatically on startup. History starts
  with the next lookup of each album.

## 0.4.0 - 2026-10-09

### Added
- **Value range across pressings.** Every lookup checks the lowest asking price of up to 10
  matching vinyl pressings and records the low, median, and high, plus each pressing's
  price and copies for sale. The collection page shows each album's range and the
  collection's total range.
- **Discogs metadata.** The full Discogs release record for the best-matching pressing is
  stored, and a new album page shows release date, country, label and catalog number,
  format details, genres, styles, barcodes, matrix/runout identifiers, tracklist, credits,
  community have/want counts and rating, and release notes.
- **Fill in the blanks.** An empty label or year is filled from the matched pressing.
  Fields you entered are never overwritten.
- **Album art chooser.** All images on the Discogs release (front, back, labels, inserts)
  are kept; pick which one the album page displays.
- **Optional Discogs token** (`MYVINYL_DISCOGS_TOKEN`) raises the API limit from 25 to 60
  requests per minute. The README explains how to get one.
- Logo (SVG) and favicon (SVG, ICO, and Apple touch icon).
- CSV export now includes value low/median/high, value source, and Discogs release ID.

### Changed
- **Lookups run in the background.** Saving an album returns immediately; the album page
  shows progress and refreshes itself until the lookup finishes. A built-in throttle keeps
  requests under the Discogs rate limit and retries once after a 429 response.
- A value you type is kept when Discogs data refreshes. Clear the value and refresh to go
  back to the Discogs price.
- **Stronger Bills theme.** Royal blue pages (navy in dark mode), a navy header with a
  red-white-red stripe, red and white buttons, white inputs, red-topped cards and
  condition chips.
- Timestamps are displayed in US Eastern time (EST/EDT).
- Edit and Cancel now return to the album page.

### Fixed
- Pressing labels showed every company credit from the search result; only the label is
  kept now.

### Upgrade notes
- The database is upgraded automatically on startup (new `value_*`, `discogs_status`,
  `discogs_checked_at`, and `cover_uri` columns; new `discogs_releases` and
  `discogs_pressings` tables). Click **Refresh from Discogs** on existing albums to fill
  in range, metadata, and art.
- New dependency: `tzdata` (time zone data on Windows). Run `uv sync`.

## 0.3.0 - 2026-10-09

- Automatic street value: when an album is saved without a value, myvinyl picks a matching
  vinyl release on Discogs (structured artist/title search, closest year, official
  pressings first) and stores its lowest current asking price in USD. No API token needed.
- "Look up value on Discogs" button on the edit page; the edit page links to the matched
  release. Typing a value by hand marks it as manual.
- Database: new `value_source` and `discogs_release_id` columns, added automatically to
  existing databases on startup.

## 0.2.0 - 2026-10-09

- New Buffalo Bills color theme (royal blue, red, white, navy) for light and dark mode:
  blue top bar with a red-white-red stripe, red table rule, striped rows.

## 0.1.0 - 2026-10-09

- Initial release: add, edit, delete, search, and sort albums; collection count and value
  totals; CSV export; single-user Argon2id login with rate limiting and CSRF protection.

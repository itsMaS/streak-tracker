# Streak Buddies 🫏🦝🐭🐮🐼

Live: https://itsmas.github.io/streak-tracker/

A minimalist, cute exercise streak tracker. Five animal buddies cheer every
workout, wander across the screen now and then, and make little sounds when
poked.

## Files

- `app.html` — the whole app as a single self-contained fragment (source of truth,
  also what gets published as a Claude artifact for previews)
- `build.sh` — wraps `app.html` into `index.html` (full standalone page)
- `index.html` — generated; ready for GitHub Pages / any static host
- `manifest.webmanifest`, `sw.js` — PWA install + offline support when self-hosted;
  the service worker also shows the angry-raccoon push notification
- `PWA_SETUP.md`: brief on how the web + installable setup is wired (manifest,
  service worker, icons, and the pitfalls that broke installability once)
- `supabase/` — backend reference: `schema.sql` (buddy + push tables/RPCs),
  `functions/send-nags/` (daily raccoon push sender), `DEPLOY_NAGS.md`
  (server setup brief)

## Features

- Daily log with optional plank duration (min:sec) and a migraine checkbox —
  a migraine day is skipped without breaking the streak, but doesn't increase it
- On a migraine day, tap which medication was taken (Maxalt and Dolmen are set up
  by default) on the Today card or in the day editor; it goes into the diary
- Recovery day: the day after a migraine can be marked as recovery (one per
  migraine). Like a migraine day it keeps the streak without growing it;
  removing the migraine clears the recovery day after it
- Migraine tab (bottom tab bar): days migraine-free, one-tap today log, optional
  details per migraine (severity, duration, medication + whether it helped,
  triggers incl. custom ones, symptoms, note), migraine days per month chart,
  diary, patterns (top triggers, weekday, active vs quieter weeks), an
  acute-medication overuse heads-up (8+ days in 30) and a nudge to fill in
  details for a recent migraine
- Doctor report: print / save-as-PDF summary for a neurologist (period presets
  or custom dates, optional name + date of birth): key numbers, month-by-day
  calendar grid, per-month table with a 10+ acute-medication-days flag,
  medication effect, triggers, symptoms and the full diary
- Backup: save everything to a JSON file and restore it later
- Migraine details live in `state.migLog` and never leave the phone; buddy sync
  only carries the migraine / recovery day flags
- Plank line chart over time with 7D / 14D / 30D / All ranges and tap tooltips
- Any past day is editable from the calendar or week strip: mark exercise
  (with plank time), migraine, or clear it
- Streak counter, week strip, monthly calendar, milestone badges
  (3/7/14/21/30/50/75/100) and stats — minimal text
- Celebrations with confetti, haptics, and synthesized animal sounds;
  buddies occasionally wander across the screen (tap them!)
- Optional reminder notification at a configurable time (fires while the app
  is open or installed)
- Buddies: tap **Add buddies** to get a 6-character code; two people who swap
  codes see each other's full streak (calendar, plank chart, badges), ranked
  by current streak, and can send cheers 📣 and nudges 👉 that pop up as
  toasts next time the other opens the app
- Data lives in `localStorage` on the phone — no sign-up. The buddy feature
  syncs your log to Supabase; everything else works fully offline

## Buddy sync backend (Supabase)

Project: `Streak Buddies` (`payvkfccgzwgsiflazuv`, eu-central-1). The embedded
key is the publishable anon key — safe to ship. Design:

- No Supabase Auth: registering returns a device-local `{uid, secret}` pair
  (kept in `localStorage`; the DB stores only a SHA-256 hash of the secret)
- Tables (`profiles`, `friendships`, `events`) have RLS enabled with **no
  policies** and all direct grants revoked — the anon key cannot touch them
- The only API surface is six `security definer` RPCs (`buddy_register`,
  `buddy_sync`, `buddy_add_friend`, `buddy_unfriend`, `buddy_send_event`,
  `buddy_delete`), each of which re-verifies the secret; friendship is
  mutual and instant when someone enters your code
- `buddy_sync` uploads your day log and returns friends' logs plus any
  pending cheer/nudge events (deleted on delivery)
- Erase-all in settings also calls `buddy_delete`, removing the server profile

Losing the phone's site data loses the buddy account (a fresh code must be
shared again) — the streak data itself can keep living on the device.

## Install on Android

Host the repo with GitHub Pages (Settings → Pages → deploy from `main`), open the
URL in Chrome, then **⋮ → Add to Home screen**. It installs like an app, works
offline, and can show notifications.

`PWA_SETUP.md` documents the whole browser-plus-install arrangement, including
the head/manifest and PNG-icon requirements that Chrome enforces silently.

## Angry raccoon (lock-screen nag) 😡🦝

Flip **Settings → Angry raccoon** in the installed app: the phone's push
subscription, reminder time, and timezone are registered in Supabase
(`push_register` RPC). A pg_cron job runs the `send-nags` edge function every
10 minutes, which sends one wake-up push per subscription per *local* day once
its reminder time passes — so every user gets nagged at their own time in
their own timezone. The push wakes the service worker even when the app is
closed and the phone is locked; the worker checks the day log (mirrored into
IndexedDB, never sent to the server for this) and shows either a big angry
raccoon (nothing logged today) or a quiet "streak safe" note. A migraine day
counts as logged.

The nag fires at the Reminder time (default 19:00) whether or not the in-app
Reminder toggle is on. Server setup lives in `supabase/DEPLOY_NAGS.md`; the
VAPID private key is stored in the `push_config` table, never in this repo.
If pushes stop arriving (e.g. after clearing site data), re-toggle Angry
raccoon to re-register.

## Develop

Edit `app.html`, then run `sh build.sh` to regenerate `index.html`.

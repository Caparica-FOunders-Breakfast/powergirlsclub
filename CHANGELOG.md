# Changelog

## 2026-12-16 — Club: photos on posts

Members can add one photo to their own feed post: in the "Workout done!"
sheet before sharing, or later from the post's "..." menu (Add a photo,
Change photo, Remove photo). **Why:** Klarita asked for pictures in the feed.
- Storage: private bucket `club-photos`, files under `<user id>/`. Only
  signed-in members can see photos; the app shows them through signed links
  that last an hour. Members can only add or delete files in their own folder.
- The phone shrinks each photo to 1600px JPEG before upload. **Why:** faster
  uploads and feed, and redrawing drops the photo's location data.
- Deleting a post (or "Delete my past posts") deletes its photo too. Hidden
  posts never show their photo, since the feed never returns hidden posts.
- Database (`20261216130000_club_photos.sql`, run in the Supabase SQL editor):
  `feed_posts.photo_path`, the bucket and its policies,
  `club_set_post_photo()` (members can't update posts directly), and
  `club_feed` now returns `photo_path`.
## 2026-12-16 — Bottom tab bar stuck mid-screen on iPhone

On iPhone (seen in the home-screen app) the bottom tab bar sometimes floated
in the middle of the screen instead of sitting at the bottom. **Why:** after
typing a weight, iOS keeps laying out fixed elements as if the keyboard were
still open. Fix (`useKeyboardOpen`): the tab bar hides while a text field has
focus, and when the keyboard closes the page scrolls 1px and back, which makes
iOS put fixed elements back in place.
## 2026-12-16 — Jump squats: 3 × 10

Jump squats are 3 sets of 10 (were 3 × 5, like every power exercise). The
other power exercises stay at 3 × 5. **Why:** Klarita asked for 10 reps.
- New plans: `usePlan.ts` gives jump squats 10 reps when it builds a plan from
  a template (power exercises get their sets and reps from code, not the
  template tables).
- Saved plans: `20261216120000_saved_plans_jump_squats_3x10.sql` sets jump
  squats to 3 × 10 in plans members already have (run in the Supabase SQL
  editor). Travel rows (day_index >= 100) are skipped.

## 2026-11-18 — Club: feed + challenges

From the power-club-club-feed brief.

**Navigation.** Club is a main tab (brief's icon). Members' bar is This week,
Club, Scorecard, Profile; Challenge is gone from the bar and sidebar and lives
in Club. `/club` = Feed, `/club/challenges` = Challenges, `/teams` redirects
there (query and hash kept). Admin phone bar: This week, Club, Scorecard,
Admin, More; Language moved into More to make room.

**Database** (`20261118120000_club_feed.sql`, run in the Supabase SQL editor):
- `workout_sessions`: one row per finished workout. **Why:** exercise logs
  only record ticks and can't tell a finished day from a half-done one, so
  "workouts this week" and team points need their own record. Written when the
  last exercise is ticked or on Finish workout; removed when a finished day is
  un-ticked. Backfilled for the last 5 weeks from the logs.
- `feed_posts` (+ `dedupe_key` so a workout, a streak week or a sign-up posts
  once; `has_best` for the New bests filter) and `feed_cheers`.
- `profiles.feed_share`, `profiles.feed_show_weights` (default on).
- RLS: members read visible posts, insert/delete only their own posts and
  cheers; admins update `hidden`.
- Feed, stats, team week and admin list go through SECURITY DEFINER functions
  that return only first name, initial colour and the post. **Why:** profiles
  are currently readable by every member (body weight included), so the feed
  never reads them from the client. Hidden weights are removed on the server.
- Notes are trimmed, links stripped and capped at 140 in a trigger (and in
  the app).

**Feed.** Team card (in a team), club stats for Monday to Sunday, Everyone /
New bests chips, posts 20 at a time with load-on-scroll, optimistic cheers
("Welcome" on joined posts), "..." menu to delete your own post, empty state.
Desktop side column: New bests this week (top 5) and Your posts.

**Posts.** Workout: on "Share with the club" in the new "Workout done!" sheet
(preview of the post, optional note, Show my weights for this post only).
Up to 3 lifts in plan order, lifts with a new best always included; a new best
is a higher weight than any earlier log (weighted lifts only), never in a
week 1 base session. "Share with the club" stays under Workout complete! if
the sheet was skipped. Streak: automatic at 3, 6, 9 or 12 weeks of every
planned day. Joined: automatic on the Welcome step. All respect
"Share my workouts"; when it's off the sheet is skipped.

**Challenges.** Rebuilt to the design: team card (Week n of 4 from the 4-week
challenge when one is running, otherwise days left this week), team ranking
(1 point per finished workout), your team this week counted against each
member's planned days, team code with Copy and WhatsApp; or the explainer with
Start a team / Join with a code. The challenge dates, rewards and the admin
team assignment from the old page stay below.

**Profile.** CLUB FEED card with the two switches and "Delete my past posts"
(confirm step). **Admin dashboard:** Club feed list with Hide / Show.

Not in v1: the "3 new cheers" count on the Club tab (optional in the brief).
## 2026-11-17 — Add Power Club to the home screen

From the power-club-home-screen brief:
- **App icon and manifest.** `apple-touch-icon.png`, `icon-192/512.png` and
  `manifest.webmanifest` (standalone, opens on /week). `theme-color` is now plum
  #2B1736 (was #FF2D87), matching the manifest.
- **AddToHomeScreen** card plus sheet (bottom sheet on phones, centered modal
  from 700 px): iPhone / Android switch, looping how-to video, the 4 steps as
  text, Done. Closes with X, Done, Escape or a backdrop tap. Default tab follows
  the device (iPhone otherwise). Desktop gets "Do this on your phone". Videos
  load only when the sheet opens.
- **Already added** (standalone mode): hidden on the Welcome step; Profile shows
  "On your home screen" with a green check.
- **Android shortcut.** `beforeinstallprompt` is caught from main.tsx (it fires
  once, before pages mount); when available the Android tab's button becomes
  "Install now".
- **Placement:** Welcome step below the first workout card, above "See my first
  week"; Profile under the header on mobile, in the side column above
  Membership on desktop.
**Why:** without an icon or manifest, phones showed a generic letter, and most
members didn't know they could open Power Club like an app.

## 2026-11-17 — Saved plans: main lifts 3x10

Members' saved plans now also use 3x10 for Barbell squat, Dumbbell shoulder
press, Push ups and Assisted pull ups. Migration
`20261117130000_saved_plans_3x10_main_lifts.sql` (Supabase SQL editor) matches
the free-text names loosely, changes only sets and reps, skips travel rows and
leaves plain "Pull ups" alone.
**Why:** the templates changed for new members; existing members should train
the same 3x10 that the week 1 base test uses.

## 2026-11-17 — Main lifts are 3x10 in the recommended plans

Barbell squat, Dumbbell shoulder press, Push ups and Assisted pull ups are now
3 sets of 10 in the 2, 3 and 4-day templates (they were 4x6 or 3x8).
Migration `20261117120000_template_3x10_main_lifts.sql`, run in the Supabase
SQL editor. Plans members already saved are not changed.
**Why:** the week 1 base test is 3 rounds of 10 with reps 8 to 10 challenging;
the plan should use the same numbers so the starting weight fits the workout.

## 2026-11-17 — Week 1 base test: 3 rounds of 10

"How week 1 works" told members to start light (empty bar), which gave starting
weights that were too low. The base test is now: pick a weight you can lift 10
times with good form, do 3 rounds of 10, and reps 8, 9 and 10 should feel
challenging with form intact. The box explains Too light (reps 8 to 10 felt
easy) and Too heavy (couldn't finish 10 with good form). The feel question is
now "How did reps 8 to 10 feel?", the exercise tag "Test: 3 × 10" (was "Start
light"), and the Welcome and Plan setup texts match.
**Why:** a starting weight is only useful if it's near a real working weight;
"challenging only on the last 3 reps" is the cue members can actually feel.
## 2026-11-17 — Strength levels show kg ranges on the Scorecard

The Scorecard's "Strength levels" card listed the five levels without numbers,
even after the member set a body weight. Each level now shows its kg range for
that body weight (at 63 kg: under 22, 22–38, 38–54, 54–76, 76 kg and up), and
the member's overall level is marked "You", matching the Profile card.
**Why:** the levels are body-weight ratios, so without kg values a member
couldn't tell what weight gets her to the next level. The bounds and range text
now live in one helper (`levelKgRange`) used by both Profile and Scorecard.

## 2026-11-16 — New member fixes (live sign-up test)

From the sign-up test video in the power-club-design 2 brief, fixed in order:

1. **Blank page after sign-up.** A stale lazy chunk after a deploy left the
   page blank. PageErrorBoundary + `vite:preloadError` reload once ("Getting
   the latest version"), then show "This page didn't load" with Reload. A
   session flag with a timestamp stops loops. vercel.json no longer serves
   index.html for missing `/assets/*` (that caused the MIME-type error).
   The 406 was `.single()` on a missing profile row: useProfile now creates
   it from the sign-up first name. The 422s are Supabase sign-up errors
   (existing email, weak password), now shown in plain words.
2. **Onboarding.** 4-step sign-up (account, about you, your week,
   membership) + welcome screen, landing on This week. Answers ride on the
   auth user's metadata so they survive email confirmation. No plan means
   plan setup (or the recommended plan picked at sign-up); never the old
   5-day default. Real admins are exempt from the plan redirect.
3. **Name and initials.** Sign-up first name everywhere, one initial. "KL"
   came from the email (klara...+pctest), not a hardcoded value.
4. **Body weight.** Asked at sign-up; "What's your body weight?" box on
   Scorecard and Profile when missing; strength levels locked until saved.
   25 to 300 kg, comma or dot.
5. **Week 1 "Find your base".** First session of each training day: no
   readiness check or "Go heavier"; after ticking a kg exercise, Too light /
   Just right / Too heavy sets the starting weight (+2.5 / used / -2.5 kg),
   stored on the plan day (`baseWeight`, `baseWeek`) so logged history stays
   what was lifted. Fixed "kg kg" (placeholder was the unit).
6. **First month from the join date.** Nov 16 to Dec 15, 0 of 13, weeks 1
   to 5; days before joining never count. Profile shows when the first €5
   is due.
7. **Empty states.** Streak "Starts today"; exercise progress "Nothing
   logged yet" with the exercises coming up in the plan.

Why some choices: the starting weight lives on the plan, not in
exercise_logs, so history isn't rewritten; join date is the auth account's
created_at; no migration needed.

## 2026-11-16 — Travel mode: videos and info for every move

- Every travel-mode move (25 bodyweight moves) now has a short demo video,
  so the play button shows on This Week in travel mode. Videos come from
  trusted channels (PureGym, NASM, Nuffield Health, UCLA Health, LIVESTRONG
  and others); each was checked to exist and allow embedding. Saved travel
  edits keep their videos too (`travelVideoFor`, loose name match).
- Every travel move also has a "why it's good for you" note. The info icon now
  shows next to exercise names on This Week (normal and travel mode), not
  only in Profile → Your training plan.
- Notes match exact names first, then loosely; on a loose clash the library
  note wins (e.g. Assisted pull ups vs Pull Ups (park bar)).

## 2026-11-16 — "Why this exercise" info in Your training plan

- Profile → Your training plan: each exercise has a small info icon. It opens
  a short note on why the exercise is good for your body (hover with a mouse,
  tap on a phone). Notes for all 22 library exercises live in
  `src/lib/exerciseBenefits.ts`, matched loosely by name so imported plan
  names (e.g. "Goblet Squats") still find theirs. No note, no icon.
- Why in code, not the database: no migration to run, and the notes ship and
  can be edited with a normal PR. Can move to an `exercises.benefit` column
  later if admins want to edit them in the app.

## 2026-11-16 — "Workout complete!" without "Reopen to edit"

- This Week: once every exercise is ticked, the bottom bar now reads
  "Workout complete!" in the pink finish style from the design, with a tick,
  and is no longer a button. Removed the "Reopen to edit" action (it unticked
  the whole day). Why: the owner didn't like it, and the design shows only
  "Workout complete!". To change a value, untick that one exercise.

## 2026-11-16 — Bodyweight exercises can be ticked off

- This Week: bodyweight moves (e.g. Jump squats) show a "Bodyweight" pill with
  no input box, but ticking them demanded a value first ("Enter a value
  first"), so they could never be completed. They now complete without a
  value, and "Complete day" no longer counts them as missing.

## 2026-11-16 — Power exercises shown in blue

- This Week: power exercises (library type "power") get a blue card
  (`#E3F0FF` background, `#2563EB` border) with a POWER label above the name.
  Done rows keep the pink done style.
- Profile plan card and plan setup: the POWER START block uses the same blue
  instead of lilac. Colours live in `POWER_COLORS` (`src/lib/plan.ts`).
- Why blue: requested by the owner ("real blue", not the lilac/purple
  family), so power work stands apart from the pink/purple brand colours.

## 2026-11-16 — Plan setup save can't hang; "Last time" by exercise; videos from the library

Reported: plan setup stuck on "Saving...", new exercises not showing, missing
video links, and wrong "Last time" weights when switching weeks.

- **Plan setup save** (`useSaveMemberPlan`): every request now has a 20s limit
  and its result is checked, so a stalled request (e.g. the auth lock after an
  iPhone home-screen app resumes) shows an error naming the step instead of
  "Saving..." forever. Order changed: new days are upserted *before* old ones
  are deleted, and the plan header is written last, so a failure part-way can no
  longer leave a member with no plan days (the old order deleted first).
- **"Last time" weights** (`usePriorExerciseWeights`): looked up by *exercise
  name* across all earlier weeks, newest first, instead of by day/slot position.
  Position keys showed another exercise's weight (or "First time") after any
  plan change, reorder or training-day change.
- **How-to videos**: This Week and the Profile plan card fall back to the
  exercise library's video when the plan row has none (older and custom plans
  rarely stored links). Names match loosely (`makeLibraryLookup`):
  "Goblet Squats" = "Goblet squat", "Pull Ups" = "Assisted pull ups",
  "Romanian deadlift" = "Dumbbell Romanian deadlift".

## 2026-11-16 — "Viewing as" toggle matches the design and moves onto the title row

- **`ViewModeToggle`** rebuilt to the mockups' segmented control: "Viewing as"
  in grey sentence case, then **Admin | User** in a 2px plum border with the
  active side filled plum. It replaces the pink uppercase pill with icons. A
  `dark` tone (white border, active side white) is used in the plum mobile
  header, and `compact` drops the label for the 60px bar.
- **Bug fix**: the mobile/tablet header only rendered the toggle when `isAdmin`,
  which is false while *viewing as User*. Switching to User on a phone hid the
  toggle with no way back. It now renders unconditionally; the component hides
  itself for non-admins.
- **Placement**: on desktop the toggle sat alone in a sticky strip above every
  page. It now sits on each page's title row, as in the mockups (This week,
  Scorecard, Dashboard, Users, More), or in a right-aligned row above the hero
  card where the title lives inside one (Challenge, Profile, Language, Meals).
  New `PageViewToggle` renders nothing for non-admins (no empty row or gap) and
  only on desktop; phones keep it in the dark header. Removing the strip also
  drops 48px from the top of every desktop page, matching the mockups' 32px.

## 2026-11-16 — Remove the old onboarding wizard (and fix progression resetting training days)

The new `/plan-setup` flow replaced the old inline onboarding wizard in step 1,
but its code was still in the repo and one piece was still live.

- **Deleted** (2,246 lines, no live importers): `ProfileSetupWizard`,
  `KlaritaSplitPreview`, `PlanGeneratorModal`, `WeekPlanCard` (the whole
  `components/profile-setup/` folder), the `useProfileSetup` hook,
  `ImportWorkoutPlanModal` (plan setup calls the `analyze-workout-image`
  function directly) and `TrainingPreferences` (nothing rendered it).
- **Still live, moved out first**: Profile's "Weekly progression > Change"
  dialog rendered the wizard's `StepProgression`. It is now a standalone
  `ProgressionEditor` (same presets, custom stepper, projection and warning;
  design-system styling, no emoji). The locked strength-levels note (which said
  "set your body weight in step 1") is now inline with a "Set body weight" link.
- **Bug fix**: the old progression save rewrote the whole preferences row,
  resetting `training_days` to the old wizard's default layout and `plan_type`,
  so changing progression silently undid the days picked in `/plan-setup`. The
  new `useSetProgression` writes only `progression_kg_per_week`.

## 2026-11-16 — Training plan feature, step 6 (homepage + login)

The mockup changes were the €5 pricing switch, already shipped in #15/#16,
plus the brief's billing wording. Verified in the browser (public pages).

- **Billing wording**: "€5 a month, paid at the end of the month" in the
  landing hero, pricing card and FAQ, under the login page's join button, and in
  the meta/OG/Twitter descriptions. No Show Up Guarantee or free-month copy
  remains anywhere.
- **Login sample card** to the mockup: "2 of 4 done", pink done days, and a
  "Best streak / 11 days" row (replacing "Current streak 3 days" with an emoji).
- **iOS status bar on public pages**: the app uses the `black-translucent`
  status bar, which draws a white clock over the page. The member area has a
  dark header behind it, but the landing, login, legal and 404 pages have light
  tops, so in the home-screen app the clock was white-on-white. New
  `StatusBarBackdrop` puts a fixed plum band behind the status bar plus a
  matching spacer; it is 0px tall in a normal browser tab. The legal pages'
  sticky header now sticks below the band.
- **No emoji**: SVG heart instead of the emoji on the legal pages and 404; the
  sign-up toast loses its emoji. The 404 heart is kept on the same line as
  "day" (Tailwind's base styles make every SVG `display: block`).


## 2026-11-16 — Training plan feature, step 5 (mobile layouts)

The brief's six `mobile-*.dc.html` mockups are byte-identical to the ones
already implemented (PR #23 + iPhone fixes #25-#28), so this step covers the
new UI from steps 1-4 at phone width:

- **Admin members** (`AdminUsersTable.tsx`): on phones, one card per member
  (avatar, workouts, last active, this-week bar, tap for details) instead of a
  640px table that scrolled sideways, per `mobile-dashboard.dc.html`.
- **Dashboard Weekly plan**: phones show just the three counts (mockup).
- **Challenge**: Start/Join icon tiles hidden on phones (mockup).
- **Plan setup**: the 7-day picker fits a phone (smaller type and gaps; it had
  ~34px per day for a 24px-font "Wed"), with full day names for screen readers.
- **Plan setup header** now pads for the iOS safe area, so the logo doesn't sit
  under the status bar in the home-screen app (same bug fixed for the main
  header in #25). The landing and legal pages have the same gap; they're public
  pages, fixed in step 6.


## 2026-11-16 — Training plan feature, step 4 (Challenge, Profile, admin dashboard)

- **Admin dashboard** (`Dashboard.tsx`), rebuilt to `admin-dashboard.dc.html`:
  KPI row (Members + signup status, Active this week + retention, Workouts this
  month, AI cost vs. the $10 budget), a "Workouts per day" chart for this week,
  a **Weekly plan** card (On plan / Behind / Not started, with the members who
  need a nudge listed first), the members table, and restyled feature switches.
  - **Fix**: "Workouts this month" counted exercise *rows*, so one 5-exercise
    session counted as 5. It now counts sessions (one member, one day), and
    rest/recovery check-ins are excluded everywhere in admin stats.
  - Dropped the "Rate-limit hits: 0" line: it was a hard-coded placeholder,
    nothing records those hits.
  - Feature-switch note now says members get changes on their next page load
    (flags use a 30s cache, not a live push).
- **Members table** (`AdminUsersTable.tsx`, also on the Users page): mockup
  layout with Joined, Last active, a "This week N of M" bar, workouts and a plan
  chip; data now comes from a shared `useAdminMembers` hook so the table and
  the Weekly plan card agree.
- **Challenge** (`TeamManagement.tsx`): icon tiles on Start/Join a team, a
  "Share this code" panel with **Share on WhatsApp**, and the example team board
  for members without a team. Emoji removed from toasts, the challenge card and
  `RewardJourney`.
- **Profile**: already matched `profile-with-plan.dc.html` from step 1; removed
  the remaining visible emoji (toasts, edit-name pencil, "Admin" crown).


## 2026-11-16 — Training plan feature, step 3 (Scorecard)

Matches `scorecard.dc.html`. Activity, strength levels and exercise progress
already matched; the change is Row 1.

- **"This month" card** (`ExerciseScorecard.tsx`): "N of M workouts",
  "N more this week to stay on plan", one tile per week of the month with its
  own N of M, and the page's single yellow CTA ("Start today's workout", or
  "Set up your plan" with no plan yet). Targets come from the member's live
  training weekdays, clipped to days inside the month, so partial edge weeks
  never ask for sessions that can't happen. Rest/recovery check-ins don't
  count as workouts. Week tiles are hidden on mobile (per the mobile mockup).
- **Streak** is now its own card, with best streak in a lilac row.
- Exercise rows get a chevron; the exercise detail screen shows the level as
  segments instead of emoji.


## 2026-11-16 — Training plan feature, step 2 (This Week + exercise editor)

Matches `this-week.dc.html` and `edit-exercises.dc.html` from the brief.

- **This Week** (`CurrentWeek.tsx`):
  - New **"Your week"** card: "N of M workouts" with one goal dot per
    *planned* training day (not out of 7).
  - **"Left this week" bug fixed**: it counted every incomplete planned
    workout, so on a Sunday it reported missed earlier days as "left". It now
    counts only today onward (past weeks: 0, future weeks: all).
  - Week strip: today is the widest tile, training days are tinted by body part
    (lower / upper / core) with dashes in that colour, rest days are narrow
    "Recover" tiles.
  - "Next up" always shows, with a **Change my training days** link to
    `/plan-setup`.
  - No emojis: toasts are plain copy; the rest-day, edit and video icons are
    inline SVGs.
- **Exercise editor** (`ExerciseEditor.tsx`):
  - **Drag to reorder** with a grip handle (framer-motion; only the handle
    drags, so typing in the fields never moves a card).
  - Type picker: pills on desktop (per the desktop mockup), segmented control
    on mobile.
  - SVG icons for remove, video, add and reset (replacing 🗑 ▶ ＋ ↺).
  - Progression unit still follows the type, so bodyweight never shows kg.

Not runtime-verified: the member area is behind login.


## 2026-11-16 — Training plan feature, step 1 (Profile plan + setup flow)

New training-plan system from the `power-club-design` brief. Step 1 only:
Profile plan card + the `/plan-setup` wizard. Later pages untouched.

- **New Supabase tables** (`supabase/migrations/20261116120000_plan_feature.sql`,
  apply via dashboard): `exercises` (library), `plan_templates` /
  `plan_template_days` / `plan_template_items` (2/3/4-day recommended plans),
  `member_plans` (plan header). Seeded from `plans-data.json`. `tracking` is
  inferred (not in the source).
- **Bridge, not a rewrite**: saving a plan writes the member header and projects
  the chosen days into the existing `user_workout_plans` JSONB + numeric
  `training_days`, so This Week and Scorecard keep working unchanged
  (`src/lib/plan.ts`, `src/hooks/usePlan.ts`).
- **`/plan-setup`** (`src/pages/PlanSetup.tsx`): full-page wizard Days -> Plan ->
  Check -> Start. Sources: recommended (with swap), upload a screenshot (reuses
  the `analyze-workout-image` function, inline review + per-line day assignment +
  unclear flags), or build your own (library search, up to 5/day). Starting
  weights auto or manual.
- **Profile** (`TrainingPlanCard`): "Your training plan" card with source/days/
  started tags, per-day exercise lists with how-to video play buttons, and a
  "Set up / Change plan" entry to `/plan-setup`. The old inline onboarding
  wizard is bypassed; body weight and progression stay as settings rows.
- **Bug fix**: strength-level progress no longer targets 1.6x bodyweight (the
  "101 kg at 63 kg" bug) — Very strong (>=1.2x) now reads as a full bar.

Not yet applied/verified: the migration must be run in the dashboard, and the
member-area screens need a logged-in smoke test (can't be done from here).

- **Split the vendor bundle** (`vite.config.ts` `manualChunks`): React,
  react-router, `@supabase/supabase-js` and react-query each get their own
  chunk. The eager `index` chunk dropped ~599 KB → ~187 KB; the ~412 KB of
  vendors now stay cached across app-only deploys instead of re-downloading.
  (First-load total is unchanged — this helps repeat loads.)
- **Branded loading skeleton** (`App.tsx`): while the Supabase session resolves,
  the app shows a dark header + placeholder cards (`AppLoading`) instead of a
  blank screen with a spinner, so the load feels faster. The small spinner
  (`PageFallback`) stays for quick in-app route/chunk transitions.


## 2026-11-16 — Faster load: preconnect Supabase + don't block public pages on auth

Two load-time fixes (the slow "sometimes" was the Supabase session check
blocking first paint, plus a token refresh when the stored token is stale).

- **Preconnect to Supabase** (`index.html`): added `preconnect`/`dns-prefetch`
  to the Supabase origin so the on-load auth/session request skips DNS + TLS
  setup.
- **Public pages no longer wait on the session check** (`App.tsx`): removed the
  global `loading` spinner gate. `/auth`, `/privacy`, `/terms` and
  `/reset-password` now render immediately; only the auth-dependent routes
  ("/" and the protected paths) show a fallback while the session resolves.


## 2026-11-16 — Match mobile mockups: Edit type picker, Challenge steps, Profile stats

- **Edit exercises** (`ExerciseEditor.tsx`): removed the **Rounds** type (now
  Weights / Bodyweight / Time / Assisted) and replaced the wrapping pill row
  with the mockup's segmented 4-up control (tile background, equal columns);
  short labels (Body / Assist) on mobile so four fit. Existing rounds-based
  exercises now read as Weights/Bodyweight and clear the flag when re-saved.
- **Challenge** (`TeamManagement.tsx`): on mobile the how-it-works steps are now
  compact one-line rows (number + short line) instead of tall cards, matching
  the hero in the mockup.
- **Profile** (`Profile.tsx`): header stat tiles no longer overflow on mobile —
  number-only values (dropped "days" from the streak), smaller value/label type,
  and the third tile's label is just "Weeks won" (the "join a challenge" link
  stays desktop-only).


## 2026-11-16 — Fix This week exercise rows wrapping on mobile

On a phone each exercise's weight box wrapped onto a second line under the
name instead of sitting inline on the right like the mockup. The row wrapped
because the name column had a 200px floor (`flex: 1 1 200px`) while the row
allowed wrapping. On mobile the row is now `nowrap` with the name column
`flex: 1 1 0%` (shrinks, `min-width: 0`), and the weight box is trimmed
slightly, so each exercise is a single row: check · name/detail · input.


## 2026-11-16 — Fix mobile bottom tab bar under the iOS home indicator

In standalone (home-screen) mode the bottom tab bar used a fixed `h-[72px]`
with `padding-bottom: env(safe-area-inset-bottom)`; with `box-sizing:
border-box` that inset ate into the 72px, squeezing the tabs against the home
indicator. Restructured so the bar's white background fills the safe-area
inset via padding while a 72px tab row sits above it, and bumped the content's
bottom clearance to `calc(76px + env(safe-area-inset-bottom))`.


## 2026-11-16 — Fix mobile header under the iOS status bar

The dark mobile top bar had no top safe-area inset, so on a notched iPhone
(standalone, `viewport-fit=cover` + `black-translucent` status bar) the
"Power Club" logo collided with the clock/battery. Added
`padding-top: env(safe-area-inset-top)` to the header so its dark background
fills the status-bar area and the logo/avatar row sits below it.


## 2026-11-16 — Applied plan-normalization migration to production

Ran `supabase/migrations/20261014120000_normalize_plan_exercise_rows.sql` in
the Supabase dashboard SQL editor (CLI login lacks push privileges for this
project). Dry-run showed 1 affected row (a Goblet Squats day with empty `reps`,
which rendered as "3 ×"); after applying, the verification query returned 0
rows with empty reps. Fixes QA bug #3; the backfill is idempotent.


## 2026-11-16 — Mobile breakpoint (follow the mobile design mockups)

Make the member area match the six mobile mockups (390px frame) below `lg`.
Desktop (`lg+`) is unchanged; branches use the `useIsMobile` hook (768px).

- **Shell** (`Navigation.tsx`, `App.tsx`): dark 60px top bar with the pink
  logo + avatar (→ Profile), no hamburger; restyled 72px bottom tab bar with a
  pink pill behind the active icon. The bottom bar now covers everything below
  `lg` (phones *and* tablet), where tablet previously relied on the slide-out
  menu. Admins reach Dashboard/Users/Language via their bottom-nav tabs.
- **This week** (`CurrentWeek.tsx`): compact day-dot week strip, segmented
  readiness control, sized-down gradient card and rows, responsive padding.
- **Scorecard** (`ExerciseScorecard.tsx`): mobile heading/padding sizing (it
  already stacked via auto-fit grids).
- **Profile** (`Profile.tsx`, `WeekPlanCard.tsx`): mobile header sizing and a
  vertical day list (day · colour dot · type) in place of the 7-column drag
  grid; drag-to-reorder stays desktop-only.
- **Edit exercises** (`CurrentWeek.tsx` edit header): responsive heading/padding;
  `ExerciseEditor` already went 2-column on mobile via its auto-fit grid.
- **Challenge** (`TeamManagement.tsx`): mobile hero (vertical how-it-works),
  heading and padding sizing; cards already stacked.
- **Dashboard**: already responsive via Tailwind breakpoints, no change.

Verified: `tsc --noEmit` clean, production build clean. Member-area pages are
behind login, so not screenshot-verified here.


## 2026-11-16 — Sidebar + This week + Challenge polish (design reference pass)

Three design-reference tweaks from screenshots.

- **Sidebar** (`Navigation.tsx`): dropped the `💜` from "Stronger Together";
  renamed the `/week` nav item "Exercises" → "This week"; Scorecard icon
  `Trophy` → `BarChart3` (matches the reference); active pill rounded more
  (`rounded-xl` → `rounded-2xl`). Applied across desktop + mobile sidebar and
  the mobile bottom nav so labels stay consistent.
- **This week** (`CurrentWeek.tsx`): reframed the week strip as a bordered
  overview card — header reads "N workouts planned · N left this week" with a
  Lower/Upper/Core colour legend; bigger day tiles with type, per-exercise
  progress dashes, status pills, and a gradient tile for today. Week-nav pill
  rounded to a full pill; range label collapses the month when same-month
  (`Nov 9 – 15`). The interactive focused-day card below is unchanged.
- **Challenge** (`TeamManagement.tsx`): the `ChallengeSection` card was still on
  the old Tailwind type scale (20px heading, 10–12px body) — raised it to the
  design-system scale (32px Bangers heading, 15–17px body, 13px labels) and
  switched its border to 2px `#2B1736` to match the rest of the page.

Verified: `tsc --noEmit` clean, dev server no build/console errors. Member-area
pages are behind login (not screenshot-verified here).


## 2026-11-15 — Design consistency: shell + tokens (`feat/design-consistency`)

Unify the whole app on the new design language.

- Mobile side-menu restyled to the dark sidebar (matches desktop).
- Content ground `#FBF9FB`; mobile header/bottom-nav use 2px `#2B1736` borders.
- `gradient-primary` is now the exact design gradient (`#D1207A` → `#6B2FB3`).
- `--primary` deepened to the design pink `#C21C70` app-wide; `.comic-border`
  slimmed to 2px — so the not-yet-rebuilt pages (Dashboard, Meals, Language,
  More) pick up the new colour/border language too.
- NotFound rebuilt in the new language.


## 2026-11-15 — Profile: match the design more closely (`fix/profile-match-design`)

- Rebuilt the "Your training week" card (`WeekPlanCard`) as the mockup's clean
  7-column day/type grid (Mon–Sun, coloured by rest/train/travel) instead of the
  old emoji tiles, keeping drag-to-reorder.
- Strength-levels card now matches the mockup: segment bars per level, highest
  level first, a "You" badge on your overall level (computed from your kg lifts),
  and correct kg ranges (top level starts at 1.2× body weight, not 1.6×).


## 2026-11-15 — Code-split routes for faster first load (`perf/code-split-routes`)

The whole app shipped as one ~1.4 MB JS chunk, so a first-time visitor downloaded
every page (member area, admin, charts, animations) just to see the landing page.

- Lazy-load every route page with `React.lazy` + a `Suspense` fallback in
  `src/App.tsx`.
- Result: the main chunk drops ~1.4 MB → ~585 KB, and the heavy pieces now load on
  demand — recharts (~367 KB, admin dashboard only), framer-motion (~123 KB), and
  each member page as its own chunk. The landing/login paint no longer pulls any of
  it.


## 2026-11-15 — Profile + Challenge redesign (`feat/profile-challenge-redesign`)

Rebuilt the Profile and Challenge (Teams) pages to the new design, **keeping every
existing feature** (chosen over matching the mockups exactly). Behind auth —
verified by build/typecheck/code-review, not a logged-in click-through.

### Profile (`src/pages/Profile.tsx`)
- Gradient header card (avatar + name + email + Workouts / Best streak / Weeks won
  stats, with a "join a challenge" link). Left: training week (`WeekPlanCard`),
  travel-mode toggle, settings rows (body weight / progression / name / password).
  Right: strength-levels table, sign out.
- **All logic preserved**: body-weight debounced autosave, name blur-save,
  progression dialog, password modal (re-auth + update), travel toggle, drag
  reorder, and the setup wizard / plan generator / import modals / admin API panel.

### Challenge / Teams (`src/pages/TeamManagement.tsx`)
- Hero ("4-week team challenge") + 4-step how-it-works, Start-a-team / Join-a-team
  cards, and a **team board** now wired to the real leaderboard (`useLeaderboard`),
  plus a "your team + code (copy)" card once you're on a team.
- **Kept**: the challenge create/join/leave/delete flow (`ChallengeSection`) and the
  admin "assign members" panel.


## 2026-11-15 — Drop Show Up Guarantee; flat €5/month (`feat/member-area-redesign`)

Pricing pivot: a flat **€5/month**, no "Show Up Guarantee" / free-month mechanic.

- Removed the Show Up Guarantee everywhere: homepage pricing box + FAQ, hero/nav
  copy, login tracker row + join CTA, the Scorecard month card (Row 1 is now just
  the current/best **streak** banner with a "Start today's workout" CTA), and the
  Exercises right-column card. Deleted the `useShowUpGuarantee` hook.
- Pricing is now **€5/month** across the homepage, login, Terms and meta
  description; copy is "flat monthly price · cancel anytime".
- Readiness "Tip" and other copy no longer reference a free month.

## 2026-11-15 — Member-area redesign: Exercises + Scorecard (`feat/member-area-redesign`)

Rebuilt the two core member pages + the edit view to the new design canvas
(`design/power-club-this-week`, `-scorecard`, `-edit-exercises`), keeping the
existing data/logging logic intact. **Behind auth — verified by build/typecheck/
code review, not a logged-in click-through.**

### New features
- **Readiness selector** (Exercises): Ready / So-so / Not ready adjusts the
  *suggested* target weight per exercise. Chosen per day, remembered in
  localStorage. The weight input still starts empty and only persists what you
  enter/confirm — no weight is ever logged that you didn't lift. (This is the one
  deliberate deviation from the mockup's pre-filled input, to protect data.)
- **Show Up Guarantee** tracking: new `useShowUpGuarantee` hook counts distinct
  active days per week (target 3) over a 4-week window (target 12) from completed
  logs. Shown on the Scorecard (month card + 4-week dots) and Exercises (this-week card).
- **Current / best streak** card on the Scorecard (`useStreaks`/`computeStreaks`).

### Scorecard (`Leaderboard` + `ExerciseScorecard`)
- New layout: Show Up Guarantee + streak row; Activity (range toggle, stat tiles,
  graduated year heatmap, legend); Overall strength + strength-levels legend;
  Exercise progress list with group filters, **Level / Sessions / A–Z sort**, level
  segments, PR badges, and show-all. Preserves the exercise derivation, hide/unhide
  + Add exercise, and the `ExerciseDetail` drill-down. `ActivityOverview` and
  `StrengthSummary` folded in and removed.

### Exercises (`CurrentWeek`)
- New focused-day layout: week strip (click a day to focus it), a gradient "today"
  card with readiness + exercise list + finish, and a right column (Show Up
  Guarantee, Next up, Tip). **All logging preserved**: `exercise_logs` write path,
  `-1`=fail ("F"), blur/toggle saves, Complete/Undo, rest-day logging.

### Edit exercises (`ExerciseEditor`)
- Restyled to the design (numbered cards, single-select Type pills — Weights /
  Bodyweight / Time / Rounds / Assisted — Sets/amount/load/progression fields,
  video). Autosave model unchanged.

### Other
- Strength levels relabelled **Beginner / Leveling up / Strong / Advanced / Very
  strong** (ratio thresholds unchanged) across the engines + Profile.
- App sidebar colours aligned to the design (`#2B1736` ground, `#FF8AC4` logo,
  `#E8308C` active).

## 2026-11-15 — Flat €5/month, drop Show Up Guarantee (`fix/flat-5-pricing`)

Pricing pivot on the public pages: a flat **€5/month**, no "Show Up Guarantee" /
free-month mechanic.

- Homepage: pricing is €5/month ("flat monthly price · cancel anytime"); removed
  the Show Up Guarantee box and its FAQ; all "Join for €10" CTAs → €5.
- Login: tracker "guarantee" row → current-streak chip; join CTA + subtext → €5 /
  cancel anytime.
- Terms + meta description → €5/month.

(The member-area pages carry the matching removal in the separate
`feat/member-area-redesign` PR.)

## 2026-11-15 — Homepage + login redesign (`feat/homepage-redesign`)

Rebuilt the public landing page ([src/pages/Landing.tsx](src/pages/Landing.tsx)) and the
log-in page ([src/pages/Auth.tsx](src/pages/Auth.tsx)) to match the approved design canvas
(the "Harley" palette). Source mockups kept in [design/](design/) for reference.

### "Keep me logged in" (now functional) + reset-password restyle
- `src/integrations/supabase/authStorage.ts`: a custom storage adapter so the
  checkbox is real — checked keeps the session in `localStorage` (survives a
  browser restart), unchecked uses `sessionStorage` (cleared when the browser
  closes). `client.ts` now uses it; `Auth.tsx` records the choice before sign-in
  (signups always persist). *Heads-up: `client.ts` is a Lovable-generated file;
  if it's ever regenerated, re-add the `storage: authStorage` line.*
- `src/pages/ResetPassword.tsx` rebuilt in the new design language (gradient +
  hard-shadow card, Bangers headings, pink buttons, show/hide password). Recovery
  logic and all three states (checking / invalid / ready) unchanged.

### Login page (`Auth.tsx`)
- Two-panel layout: gradient brand panel (logo + SVG heart, "Your plan is waiting. Let's
  lift.", a **static** "This week" tracker illustration) + form panel.
- Form: "Back to home", Email, Password with a **show/hide** toggle, "Keep me logged in",
  pink "Let's go!" button, "Join the club for €10/month" (lilac), footer links.
- **Existing auth logic unchanged** — still `signIn` / `signUp` / `resetPasswordForEmail`,
  the `?mode=` param, the signups feature flag, and the forgot-password flow; only the
  layout/styling changed. "Keep me logged in" reflects the app's default persistent
  session (unchecking is cosmetic for now).
- Mobile stacks form-first (brand panel below) so login stays immediately reachable.
- Scoped pink focus ring added in `index.css` (`.pc-auth input:focus`).

### Landing page

- New look: off-white `#FBF9FB` ground, deep-purple `#2B1736` ink/borders with hard
  `4px/8px` offset shadows, a pink→purple gradient hero, yellow CTA, lilac chips.
- New hero **product card** ("Leg day" with per-exercise weight progressions + streak).
- "Our philosophy" (6 cards incl. **Train by readiness** — Ready / So-so / Not ready),
  "Who it's for" chips, "What you get inside" (5 cards), "Stronger together" band,
  pricing, FAQ (`<details>`), dark footer.
- **Pricing model change (from the design):** dropped the "2-week free trial" framing
  in favour of **€10/month + a "Show Up Guarantee"** (train 3×/week for 4 weeks → next
  month free). CTAs now read "Join for €10" and point to `/auth?mode=signup`;
  "Log in" → `/auth?mode=login`; footer Privacy/Terms → their routes. No payment flow
  added — price is still display-only.
- Updated `index.html` meta/OG description to drop "2 weeks free"; hid the native
  `<summary>` disclosure marker in `index.css` for the FAQ.
- Verified desktop + mobile in preview; FAQ toggles; console clean; `tsc`/build pass.

## 2026-10-15 — Data backfill: normalize malformed plan rows (`fix/normalize-plan-exercise-rows`)

Follow-up to bug #3. The structured editor fixed *new* edits, but existing
rows in `default_workout_plans` / `user_workout_plans` still had kg jammed into
`reps` ("3 × 20 Bodyweight") or empty `reps` ("3 ×").

- `supabase/migrations/20261014120000_normalize_plan_exercise_rows.sql` — a
  one-off, **idempotent** backfill. For known weighted lifts whose weight slot
  reads "Bodyweight"/blank and whose `reps` is a number > 15, it moves the
  number to `suggestedWeight` (as kg), resets `reps` to 10, and clears the bogus
  bodyweight flag. Any empty `reps` defaults to 10. Bodyweight/cardio moves and
  rows with a real kg weight are never touched.
- **Not run here** — it mutates production data and there's no local Postgres in
  this environment to execute it against. Review + dry-run (the file documents
  how) before applying to prod. Logic was traced against the three QA-reported
  rows; it is conservative by design (`reps > 15` guard, weighted-lift allowlist).

## 2026-10-14 — Member-area QA bug fixes (`feat/public-landing-page`)

Ten fixes from the 13 Oct QA pass.

1. **Meals flag flash** — `FeatureGate` showed the gated children while the flag
   query was in flight, so a disabled feature briefly flashed its real UI (the
   meal "7-DAY PLAN BUILDER") before the "coming soon" placeholder. Now it shows
   a neutral loader while loading. Also **removed Meals from the nav** until it's
   ready (admins can still reach `/meals` by URL). The flag read/write code
   itself is correct (seed stores `'true'::jsonb`, writes store booleans).
2. **Workout counts** — the admin Users table counted *this-month* distinct days
   under a column headed just "Workouts" (→ 0), while the Scorecard counts
   *all-time* distinct days (→ 66). AdminUsersTable now counts all-time distinct
   workout days, matching the Scorecard (`workouts_this_month` → `workout_days`).
3. **Plan lines (sets/reps/weight)** — the editor had no weight field and a
   free-text reps box, so imports/edits jammed kg into reps ("3 × 40 Bodyweight")
   or left reps blank ("3 ×"). Editor now has structured **Sets / Reps / Weight
   (kg)** number inputs with a kg unit shown, a bodyweight/timed/assisted
   placeholder instead of a weight box where kg doesn't apply, and the mislabeled
   "Weight" flag button is now "Bodyweight". The plan renderer no longer prints
   "3 ×" when reps is empty (shows "3 sets"). *Note: pre-existing bad rows still
   need a re-save to pick up the structured shape — no DB migration was run.*
4. **Exercise names / categories / scale** — added `src/lib/exerciseNormalize.ts`
   (`canonicalExerciseName`) to merge duplicates (Romanian Deadlift/deadlift,
   Goblet Squat/Squats, Bike Sprint/Sprint, Pull Up/Pull Ups, …); the Scorecard
   now groups by canonical name. Gave Leg Extension, Reverse Lunges, Glute Bridges
   proper categories; Glute Bridges is tracked in reps (not the kg scale). Pull
   Ups (assisted) and Bike Sprint (rounds) stay off the kg scale once names merge.
5. **Strength-level gap** — `buildRangeLabel` made "Very Strong" end at
   `thresholds[3]` but "Elite" start at `thresholds[4]`, leaving a gap (e.g.
   76→101 kg). Elite now starts where Very Strong ends.
6. **Tooltips + HIIT filter** — the "NF" (e.g. 1F/2F/3F) badges now have a real
   tooltip explaining they're failed attempts (desktop had none before); "Weeks
   Won" and the other profile stats got explanatory tooltips; the Scorecard
   filter button "HIIT" is renamed "Cardio & Power" to match the exercise tag.
7. **Admin toggle + admin routes** — `AdminOnly` now gates on the *real* admin
   role, so admins can open `/dashboard`, `/learn`, `/meals`, etc. directly by
   URL even while previewing in "user" view (was bouncing to `/week`). The
   view switcher got a "Viewing as" label and a tooltip explaining it.
8. **Teams & Challenges for members** — removed the `AdminOnly` wrapper from
   `/teams`, added "Challenge" to the member nav (sidebar + bottom bar), and
   added an empty state explaining how a 4-week challenge works.
9. **Language vs This Week range** — "This Week" used `addWeeks(start, 1)` (Mon→
   next Mon, "Oct 12–19"); now `addDays(start, 6)` (Mon→Sun, "Oct 12–18") to
   match the Language page.
10. **Console noise + sidebar** — removed the per-load `console.log` debug
    statements in AdminUsersTable; made the desktop dark sidebar stretch to the
    full document height (inner sticky, viewport-tall column) so its background
    runs to the bottom of long pages.

### Not verified
The member area is behind auth, so these were checked via `tsc`, `npm run build`,
a clean dev-server compile, and code review — **not** a live logged-in click-through.
No DB migration was run (bug 2/3 are client-side; bug 3's structured editor fixes
new edits, existing malformed rows need a re-save). Specific member-area console
errors couldn't be reproduced without a session; the known debug noise was removed.

## 2026-10-14 — Public landing page + auth polish (`feat/public-landing-page`)

### Added
- **Public landing page** at `/` for logged-out visitors (`src/pages/Landing.tsx`).
  Sections: header (logo + Log in + Start free trial), hero, How it works (5 cards),
  Who it's for, What you get inside (5 feature cards), Stronger Together Anywhere,
  Pricing (€10/mo, 2 weeks free), FAQ accordion, footer (Caparica Founders Breakfast,
  Privacy, Terms, Contact). Uses the existing Bangers/Nunito + pink/purple comic-border
  design system.
- **`/privacy` and `/terms`** placeholder pages (`src/pages/Privacy.tsx`, `Terms.tsx`,
  shared `LegalPage.tsx`). Placeholder copy, clearly marked "to be reviewed before launch".
- **Branded 404 page** — unknown URLs now render `NotFound` instead of redirecting to `/auth`.

### Changed
- **Routing** (`src/App.tsx`): logged-out visitors see the landing page at `/`; logged-in
  users still go straight to the app shell (Leaderboard at `/`). `/privacy` and `/terms`
  are public for everyone.
  - **Decision:** logged-out visitors hitting a *known* app route (`/week`, `/profile`, …)
    are redirected to `/auth?mode=login` (so they can sign in and reach it), while genuinely
    unknown URLs fall through to the 404 page. This honours "404 for unknown URLs" without
    turning real-but-protected routes into dead ends.
- **Auth card** (`src/pages/Auth.tsx`):
  - Reads `?mode=signup` / `?mode=login` so landing-page CTAs open the right form.
  - Password placeholder is now real hint text ("Enter your password" / "Create a
    password…") in lighter grey, instead of `••••••••` that looked pre-filled.
  - Field labels darkened (`text-muted-foreground` → `text-foreground`) for contrast.
- **`index.html`**: title → "Power Club – Get strong in 30 minutes"; meta/OG/Twitter
  description → the product one-liner.

### Notes
- Verified in the dev preview (desktop + 375px mobile): all sections, FAQ accordion,
  `?mode` switching, `/privacy`, 404, and the logged-out `/week → /auth` redirect. Console clean.
- **Logged-in flow is structurally unchanged** (same `ProtectedLayout` for `/*` when a user
  is present) but was not exercised with a real login — no payments were added, pricing is
  display-only as requested.
- Dev server runs on port **8090** here because 8080 is taken by another local project;
  Vite's own config still defaults to 8080.

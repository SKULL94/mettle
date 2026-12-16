# Mettle

### ▶ [Try it live](https://skull94.github.io/mettle/) · [API health](https://mettle-api-jd5q.onrender.com/healthz)

**AI mock interviews for mobile/Flutter engineers.** Pick a topic, get interviewed by an agent that
probes deeper when an answer is thin, or write and fix real code in a coding round. Either way you
get a rubric-scored breakdown with your progress tracked over time.

Flutter app (Web · Android · iOS) + FastAPI/LangGraph backend in one repo.

**Flutter web is the current priority — the mobile builds are on hold.** The deployed web app is
what's actively developed and the only surface you can try without cloning. Android and iOS build
from the same codebase and still compile, but are paused until the web experience is finished.

> The differentiator is **measurement, not chat**. Anything can ask questions. This scores answers
> against a fixed rubric and shows the trend across sessions.

---

## 🚧 Status

**In active development — M1 complete; M2 (Phase 2) is built, with the coding round waiting on its
reviewed questions before users see it.** The sections below mark what is implemented versus planned, so nothing
here overstates what you'll find if you clone it.

| Milestone | Scope | Status |
|---|---|---|
| **M1** | Splash · Home · Interview · Scorecard · Progress (basic) · Settings (basic). Text only, difficulty-tiered topics, end to end · Auth (Google + email) · Supabase-backed session history · Supabase Postgres store · redesigned dashboard + web shell · verbatim question bank | ✅ Complete |
| **M2** | Phase 2, in this order: **A** answer keys ✅ · **B** shareable scorecard & referral credits ✅ · **C** coding & debug round ✅ | 🚧 Built — C goes live with its questions |
| **M3** | Multi-stack catalogues · onboarding (stack · experience · focus) · JD-targeted questions · progress filters · checkpointer resume · human-in-the-loop · voice answers + waveform · Pro plan · **deployed web build ✅** | 🚧 Started |

### M2 — Phase 2

| Order | Feature | What ships | Depends on |
|---|---|---|---|
| **A** ✅ | **Answer keys & strong answers** | Reviewed key points and a model answer per bank question. Correctness is computed from key-point coverage instead of judged; the scorecard shows each point as covered / partial / missed, with evidence, plus a collapsible strong answer. Old sessions keep the scores they were saved with | — |
| **B** ✅ | **Shareable scorecard & referral credits** | A public share link with a rich preview card (topic, level, scores out of 5, never answers), plus an always-available invite link in Settings. When a new user joins through either and finishes a first interview, the sharer earns one free interview, at most 3 a month. The new user keeps the normal free allowance | — (after A for priority) |
| **C** ✅ | **Coding & debug round** | A second kind of session, in a built-in code editor: write two snippets and fix one broken screen. The AI grades the code, comments on specific lines, asks follow-ups, and the scorecard compares it with a strong answer. Hidden until enough questions are reviewed | A |

Out of scope for M2: voice answers · Pro plan payments · other stacks · retry button · daily
question · timer mode · percentile comparisons · notifications.

---

## Phase 1 scope

One repo, two deployable apps, one working vertical slice between them.

**Definition of done:** a full interview — question, answer, follow-up, scorecard — end to end
against a live model. Verified on an Android device over Wi-Fi driving the containerised backend.

| | Ships in Phase 1 |
|---|---|
| **`app/`** | Splash → Dashboard → Interview → Scorecard, plus basic Progress and Settings. Text only, responsive, all four states on every screen. |
| **`api/`** | The versioned SSE event protocol, the five-node graph with the conditional follow-up edge, the checkpointer, the topic catalogue and the provider adapter. |
| **The seam** | The SSE protocol is the contract; the Dart `TurnEvent` sealed class is its client-side shape. Both halves live in one repo, so a protocol change is one commit. |
| **CI/CD** | Checks on every pull request; the web bundle is built and published to Pages on every push to `main`. The API deploys from the same push via `render.yaml`. |

**Out of scope:** voice input · question coverage · progress filters · notifications · role/JD
onboarding · iOS device testing · running without an API key.

---

## Platform support

| Target | Status | Notes |
|---|---|---|
| **Web** | ✅ **Primary** — [live](https://skull94.github.io/mettle/) | Deployed from CI on every push to `main` |
| **Android** | ⏸️ **On hold** | Developed and run on a real device through M2 |
| **iOS** | ⏸️ **On hold** | Never device-tested — I develop on Windows, and iOS needs macOS and Xcode. No CI job compiles it yet |
| Desktop | ❌ Not a target | |

---

## Auth

Supabase-backed: Google and email/password, password reset, and a remember-this-device toggle.
Splash checks for an existing session and routes to Sign-in or Dashboard. With Supabase configured,
session history persists there; without it the app falls back to local storage.

It shipped *after* the interview loop, deliberately. Identity started device-local, so sessions and
scores worked before there was an account to attach them to — and that time went to the streaming
UI, the agent graph and the scoring rubric instead.

**Sign-in is required by design** — there is no anonymous mode. Scores and progress are tied to an
account, so an interview without one has nothing to attach to.

---

## What it does

| Screen | Purpose |
|---|---|
| **Splash** | The logo, shown as plain HTML while Flutter loads and then by the app. Async bootstrap — DI, Supabase, prefs, device id — then routes to Sign-in or Dashboard |
| **Sign-in** | Google and email/password, sign-up, password reset, remember-this-device. Shows an invite banner when the visitor arrived through a share link |
| **Dashboard** | How interview-ready you are at the chosen level, and what to do next. `GET /v1/readiness` decides the panel: no sessions yet, one round left to unlock a score, an early estimate, or the full verdict. Below it: the level picker, the theory and coding cards, recent sessions and how scoring works. With no free sessions left, the cards become progress and Pro. Free credits include referral bonuses, e.g. *3 of 4 free sessions left (includes 1 bonus)* |
| **Brief** | Pre-interview confirmation — topic, level, question count, duration |
| **Interview** | The core loop: streaming questions, `Q 3 of 5` progress, and a **`↳ FOLLOW-UP`** badge when the agent probes deeper instead of advancing |
| **Coding round** | A code editor with Dart highlighting, auto-indent, paired brackets and quotes, syntax errors by line from Dart's own parser and, on bug questions, a view of what you changed. Follow-ups can be answered in words or code |
| **Scorecard** | Rubric scores (correctness · depth · clarity · structure), overall ring, a covered / partial / missed checklist per answer with a collapsible strong answer, and a *was this helpful?* rating. **Share** opens a sheet with a preview card and LinkedIn · X · copy link · system share, and can turn the link off |
| **History** | Finished sessions grouped by month, with theory and coding averages and this month's stats; any row opens its scorecard |
| **Progress** | Overall readiness for the level chosen on the dashboard, theory and coding scores across all levels, coding skills with the weakest one called out, and the latest sessions |
| **Settings** | Invite a friend (earn a free interview), privacy policy, clear history, delete account, send feedback (bug · idea · other), app version. Reached from the account menu |

Every screen implements all four states — loading, empty, error, loaded — not just the happy path.
Skeletons, never centered spinners.

---

## Architecture — Flutter app

**Clean Architecture** with a strict dependency rule: `presentation → domain ← data`. The domain
layer imports nothing from `data`, `presentation`, or Flutter itself. Enforced in review — the CI
guard for it is still to be written.

```
lib/
├── core/           constants · di · error · network · platform · result · router · storage · theme · usecase · widgets
└── features/<feature>/
    ├── data/           models · datasources · repositories (impl)
    ├── domain/         entities · repository contracts · use cases
    └── presentation/   bloc · pages · widgets
```

| Concern | Choice |
|---|---|
| State management | `flutter_bloc` — one bloc per feature, sealed states, `Cubit` where there are no meaningful events |
| Dependency injection | `get_it`, manual registration in one file — explicit and greppable, no codegen |
| Navigation | `go_router`, flat routes; the sidebar/bottom-nav chrome is a widget (`AppScaffold` + `ShellHost`), not a `StatefulShellRoute` |
| Error handling | A hand-rolled sealed `Result<T>` + Dart 3 pattern matching — no `dartz`, no extra dependency |
| Theming | Material 3, dark only for now (a light theme is defined but not switched on), plus the Mettle design-token layer (`MettleColors` as a `ThemeExtension`, `MettleText`, `MettleSpace`, `SizeClass`) that the dashboard and shell are built on |

Two conventions worth calling out, both documented in [`CONVENTIONS.md`](CONVENTIONS.md):

- **No `build_runner` codegen** — no `freezed`, `injectable`, or `json_serializable` while the app is
  small. Dart 3 sealed classes cover it without a build step. This was the single biggest lever on
  keeping the codebase pleasant to work in.
- **`Page` / `View` split** — `*Page` is the route boundary that reads DI and provides the bloc;
  `*View` is pure UI with no dependencies, which keeps DI out of the widget tree. `sl<T>()` appears
  in exactly one place per feature.

---

## Architecture — backend

FastAPI + LangGraph. **The graph is the product**: an interview is a genuine state machine, which is
why LangGraph earns its place here rather than being bolted onto a single prompt.

```mermaid
stateDiagram-v2
    [*] --> plan_interview
    plan_interview --> ask_question
    ask_question --> await_answer
    await_answer --> grade_answer: answer submitted
    grade_answer --> ask_question: weak answer & depth < 2<br/>(follow-up)
    grade_answer --> ask_question: questions remaining<br/>(new topic)
    grade_answer --> summarize: budget exhausted
    summarize --> [*]
```

Three LangGraph features, each doing real work:

- **A conditional edge** routes on grade — probe deeper on a weak answer (capped at depth 2), else
  advance, else summarize. It's about six lines, and it's the thing worth reading in the whole repo.
- **`interrupt()`** parks the graph while waiting for the user's answer.
- **A checkpointer** (SQLite → Postgres) persists state, so a session resumes days later.

That routing decision travels to the client as a first-class SSE event, which is what makes the
`↳ FOLLOW-UP` badge in the UI truthful rather than cosmetic.

### HTTP surface

```
POST   /v1/sessions                     create a session (interview or coding round)
GET    /v1/sessions/{id}                current session state
GET    /v1/sessions/{id}/turns/stream   SSE — question tokens + grade events
POST   /v1/sessions/{id}/answer         submit an answer (idempotent on turn_id)
POST   /v1/sessions/{id}/skip           skip the current question
GET    /v1/sessions/{id}/scorecard      final scorecard
DELETE /v1/sessions/{id}                delete a session
GET    /v1/me/summary                   dashboard payload — plan · free credits · readiness ·
                                        topic statuses · recent interviews · recommended next
GET    /v1/readiness?level=junior       readiness at a level — overall and per-side scores · next
                                        step · topic scores · recent sessions
DELETE /v1/me                           delete the account and all of its data
POST   /v1/feedback                     app feedback — bug · idea · other (20 a day)
POST   /v1/sessions/{id}/feedback       rate a scorecard — helpful or not, optional comment
POST   /v1/sessions/{id}/share          share link for a finished session (idempotent)
POST   /v1/me/invite                    the caller's invite link (no score attached)
DELETE /v1/shares/{share_id}            turn a share or invite link off
POST   /v1/referrals/claim              claim a saved ref after sign-in — 404 / 409 when ineligible
GET    /v1/topics                       topic catalogue
GET    /v1/meta                         version · model · configured
GET    /healthz                         liveness — backend · model · configured
GET    /s/{share_id}                    public share page: og: tags + JS redirect to the app
GET    /s/{share_id}/og.png             1200×630 share card drawn with Pillow
```

### Share links and referral credits

Share links point at the **API**, not GitHub Pages: LinkedIn, X, Slack and WhatsApp build previews
from `og:` tags in server HTML and never run JavaScript, and Pages can only serve fixed files. So
`/s/{id}` renders a tiny page per share and redirects real visitors to `WEB_APP_URL/?ref={id}` — the
app root with a query, which works whatever the routing strategy. The page and card show topic,
level, question count and scores out of 5; answers, names and emails never leave the API.

```
share → /s/{id} → app/?ref={id} → ref saved in prefs → sign in → POST /v1/referrals/claim
     → new user finishes first interview → settle → +1 credit_grants row for the sharer
```

- **A ledger, not a counter.** Every bonus is a `credit_grants` row, unique per
  `(user, reason, referral)`, so settling twice never grants twice. The free limit is
  `session_limit + sum(credit_grants)`, computed in one place in `store/quota.py`.
- **Eligibility**: account created ≤ 7 days ago, no finished interview yet, never referred before,
  and not the sharer. The cap (3 a month, UTC) is counted under a per-sharer lock.
- **Settlement never breaks an interview.** It runs after the scorecard is saved, inside a
  catch-all, and again on `GET /v1/me/summary` as a self-healing retry.
- Visit counts skip known crawler user agents, so they are approximate. Revoked links show a
  generic card and carry no `ref`.

**Readiness is scored per level, on the server.** The rules are one pure function in
`api/app/readiness.py`. Theory and coding each average their last three scored sessions at that level
and count half each. There is no overall score until both have been tried, and it stays an early
estimate until three sessions are done. The weights, window and bands are `READINESS_*` settings, and
the API returns them, so the app's explanation always matches.

**Free credits are spent on first submission, not on session create** — answering or skipping the
first question books the credit, so abandoning a brief costs you no interviews. The monthly spend
estimate is reserved up front at create, though, so an abandoned brief still counts against the cap.
Create also writes the `sessions` row with `answered_count = 0`, so interviews that were started but
never answered can be counted. The dashboard lists only sessions with an answer, and Progress only
finished ones.

Answer submission and streaming are **separate calls** on purpose: a POST returning
`text/event-stream` is more elegant, but `EventSource` on the web is GET-only, and web is a primary
target. Two cheap round-trips beat a platform-specific transport.

### The provider seam

The model sits behind an `LLMProvider` protocol — `stream_question` and `grade` — so the graph never
imports the SDK and knows nothing about which model answers. Swapping models is one env var, and the
provider adapts to each model's capabilities: questions stream with thinking off at a low `effort`,
grading runs adaptive thinking at a high one, and both are dropped for anything in
`NO_TUNING_PREFIXES` (Haiku 4.5, Sonnet 4.5), which rejects them.

**There is one implementation, and it needs a key.** An earlier design had a second, scripted
provider so the repo would run with no credentials. That was dropped: grading by keyword matching was
far weaker than the rubric. The tradeoff is deliberate and it has a real cost — a reviewer cannot run
this without their own key.

### Question content

Questions come from three sources. Each session draws a random sequence that **alternates bank and
seed questions** (starting with either, at random), so even a 3-question session gets both kinds;
only when a topic's curated questions run out does the model write one from scratch:

| Layer | File | Used how |
|---|---|---|
| **Question bank** | `question_bank.yaml` | Mostly conceptual. Asked **verbatim**, streamed word by word |
| **Seeds** | `question_seeds.yaml` | Practical scenarios, each with a fixed `question` asked **verbatim**, plus what it probes and the points a complete answer reaches (its answer key). A seed with no `question` falls back to the model retelling the scenario |
| **Topic catalogue** | `topics.yaml` (committed) | The fallback — the model writes the question from the topic's description alone |

A session started on a topic draws every question from that topic. Quick check, started without a
topic, draws each question from a different random topic at the chosen level, and each answer
counts toward its own topic's progress.

Curated questions cost no model call to ask. The model writes only follow-ups, which react to the
specific answer just given, and grades every answer.

**Answer keys.** Every bank question and every seed has a `must_cover` list: the 2–6 ideas a complete
answer reaches, written as ideas rather than exact wording. Both files use the same shape, and an
entry can also carry an optional `strong_answer`:

```yaml
fundamentals:
  - question: What is the difference between main and runApp?
    must_cover:
      - main is the Dart entry point where the program starts
      - runApp takes a widget, makes it the root of the tree and attaches it to the screen
      - Setup such as WidgetsFlutterBinding.ensureInitialized goes in main before runApp
      - Returning from main does not end the app; the engine keeps running
    strong_answer: >-
      main is where the Dart program starts…
```

A bank entry can still be a plain string (no key, graded the old way), and `reviewed: false` keeps a
drafted key in the file without using it.

When a question has a key, the grader marks each point covered, partial or missed, quoting the
answer as evidence. **Correctness is then computed, not judged**: `1 + 4 × coverage` (partial counts
half), minus 1 for a factual error, on the same 1–5 scale as the other dimensions, which stay the
model's. Points the answer missed steer the follow-up question. The scorecard shows the checklist and
a collapsed strong answer; neither reaches the client before the answer is submitted. A malformed key
fails startup rather than being skipped.

The bank and seeds are the curated part of the product, so they are **not in the repo** (both are
gitignored and excluded from the Docker image). The API looks for them in `api/app/data/` for local
development, then in `/etc/secrets/`, where Render mounts them as secret files. Without them every
question is generated from `topics.yaml` — the app still works, just with less curated questions. The
startup log reports how many questions and seeds were loaded and where from.

**Coding questions** live in `coding_seeds.yaml`, kept out of the repo the same way. Only entries
marked `reviewed: true` are used, and a level is offered once it has two to write and one to fix.
Setting `CODING_SEEDS_PATH` reads the file from a private Supabase Storage bucket instead and checks
it every few minutes, so questions can change without a deploy.

A coding round is scored on **correctness · edge cases · readability · Flutter idioms**. Correctness
comes from the answer key as above, and a bug fixed without an explanation loses a point. The code
doesn't have to compile: a missing bracket costs nothing, wrong logic does.

---

## Deployment

Three free services, no card on file anywhere. Full runbook in [`docs/deploy.md`](docs/deploy.md).

| Piece | Host | Why there |
|---|---|---|
| Flutter web build | **GitHub Pages** — [skull94.github.io/mettle](https://skull94.github.io/mettle/) | Static files; a CDN, not a server |
| FastAPI + LangGraph | **Render** free web service | Needs a live process holding SSE connections |
| Postgres · auth · checkpoints | **Supabase** | Render's free Postgres expires 30 days after creation |
| Keep-alive ping | **cron-job.org** → `/healthz` every 10 min | Free instances sleep after 15 idle minutes — and a sleeping API makes link-preview crawlers time out |

`git push` to `main` deploys both halves. `.github/workflows/web.yml` analyzes, builds and publishes
to Pages; `render.yaml` describes the API as a Docker service with `/healthz` as its health check,
and Render rebuilds on the same commit. Every pull request runs `checks.yml` first: the app and API
are analyzed and tested, including against a real Postgres.

Two things the deployment forces that are worth knowing before reading the code:

- **One instance, one worker.** The per-session mailbox is process memory, so a second worker would
  break the answer/stream pairing. Redis pub/sub is the fix when it's needed; the Postgres
  checkpointer already covers durability, which is the part that matters.
- **Build-time vs runtime config.** `METTLE_BASE_URL`, `SUPABASE_URL` and `WEB_REDIRECT_URL` are
  compiled into the web bundle from GitHub repository *variables* — not secrets, because anything in
  a web bundle is public. The model key and database URL are runtime environment variables on Render
  and never enter the repo. `API_PUBLIC_URL` (the API's own public URL, used in share links) must be
  set on Render; `WEB_APP_URL` defaults to the Pages URL in `render.yaml`.

A deploy that lands mid-interview leaves an open SSE stream hanging. The session itself resumes from
the checkpoint, but the client has to reconnect — worth knowing before demoing over a push.

---

## Quick start

> Only needed to use your own model key or to work on the code — the
> [live demo](https://skull94.github.io/mettle/) is the same build.
>
> **An Anthropic API key is required.** There is no offline mode: without one the backend starts but
> `POST /v1/sessions` returns `503`. Interviews cost roughly **2–12 cents each**.

### 1. Backend

```bash
cp .env.example .env     # set ANTHROPIC_API_KEY
docker compose up -d     # http://localhost:8000
curl localhost:8000/v1/meta
```

Expect `"configured":true`. Without Docker: `cd api && uv sync && uv run uvicorn app.main:app --port 8000`.

Run **one instance, one worker** — the SSE mailbox lives in process memory, so a second worker
breaks the answer/stream pairing.

### 2. App

Sign-in is required, so Supabase credentials are needed to run the app:

```bash
cp app/dart_defines/local.json.example app/dart_defines/local.json
```

Fill in `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` and `GOOGLE_WEB_CLIENT_ID`, and point
`METTLE_BASE_URL` at `http://localhost:8000`. Then:

```bash
cd app && flutter run -d chrome --web-port 8080 \
  --dart-define-from-file=dart_defines/local.json
```

The fixed port matters — Supabase only redirects back to origins on its allowlist, so a random port
breaks Google sign-in.

Android still runs, though it is on hold: use `dart_defines/emulator.json` (host `10.0.2.2`) or
`device.json` with `adb reverse tcp:8000 tcp:8000`.

### Notes

- `METTLE_BASE_URL` is **compile-time** — changing it needs a restart, not a hot reload.
- `.env` and `local.json` are gitignored. Never pass the model key to `--dart-define-from-file`;
  those values are compiled into the bundle.
- Share links and referrals need Postgres: on the default SQLite store the share and claim
  endpoints return 503. Link previews can't be checked locally — crawlers can't reach `localhost`;
  use LinkedIn Post Inspector after deploying.
- Interviews need the backend up. History, Progress and past scorecards read the session store and
  work without it; the dashboard does not, since it reads `GET /v1/me/summary`.

---

## Repository layout

```
├── app/              Flutter application          ✅ in place
│   ├── lib/core/         constants · di · error · network · platform · result · router · storage · theme · usecase · widgets
│   └── lib/features/     splash · auth · dashboard · history · interview · coding · sessions · progress · pro · settings · share
├── api/              FastAPI + LangGraph service  ✅ in place
│   └── assets/           share-card fonts (OFL) · logo · default share image
├── docs/             product plan · backend plan · auth plan · deployment runbook · brand/ (logo masters)
├── .github/workflows/  pull request checks · web build + GitHub Pages deploy
├── render.yaml       Render blueprint for the API   ✅ deployed
├── CONVENTIONS.md    Flutter conventions (binding, enforced in review)
└── docker-compose.yml                             ✅ in place
```

Platform targets are `android`, `ios`, and `web` only — the desktop platform
folders are deliberately absent rather than carried along unused.

---

## License

MIT

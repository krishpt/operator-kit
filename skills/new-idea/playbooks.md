# Playbooks (read ONLY the section matching the project type; a hybrid reads each part it has)

Skill names here include plugin and built-in skills (`dataviz`, `claude-api`, `anthropic-skills:*`, `ponytail:*`); use one only if it is in the session's skill list, else its `find:` fallback.

Every section: free-tier stack, skills to load (installed unless marked `find:`), milestone skeleton, how to verify it really works, traps. Skills marked `find:` are searched with `npx skills find "<query>"`; take a result only if it passes the vetting rule in new-idea step 3, else write a small project skill with `anthropic-skills:skill-creator`.

## Shared by every type
- Research: `web-reach` (pages, GitHub, YouTube, RSS), Exa search (Reddit/forums demand), `agent-reach` (social platforms, read-only), `anthropic-skills:deep-research` for multi-source questions, `markitdown` for PDFs/Office files, `public-apis` for free data sources.
- Code understanding: `graphify` once code exists. Quality: built-in `/simplify`, `ponytail:ponytail-review`, the kit's `reviewer`/`security-reviewer`.
- Writing anything a human reads (README, landing copy, emails, docs): `humanizer` pass last.
- Diagrams in docs: `archify` (architecture/flows from the repo) or `diagram-design`.
- Charts: `dataviz` before any chart code.
- Connected services (check the session's tool list; use what is there): Composio for actions in the owner's apps (GitHub, Notion, Sheets, Gmail drafts; sending stays a hard stop), the Artifact tool for shareable demos, milestone reports and pitch pages (quickstart first; private by default), Claude Docs for living documents, Claude in Chrome / Playwright MCP for anything that needs a real browser. Media generators that spend credits (e.g. Higgsfield) are a hard stop: quote the cost in NEEDS-YOU.md first.
- Long jobs: `run_in_background` for builds/tests over a minute; the kit's relay for multi-day work; built-in `/schedule` only for cloud jobs that need no local files.

## Make it faster or cheaper (any type)
1. Measure the real workload first: a profiler or flame graph (width = time or memory; wide flat tops are bottlenecks), plus test time, CI time, page weight and agent usage. Never start from "make the code faster".
2. Rank bottlenecks by measured cost and drop the small ones. Early project: only fix what a user would notice.
3. One bottleneck per `builder`, with its baseline number in the brief. If it finds nothing, one second pass that assumes a 10x gain exists and tries a different approach (algorithm, caching, batching, skipping the work). It must be free to report that there is none.
4. Same benchmark 3 times before and after, compare medians, tests still green, revert anything without a clear gain. Report before, after, and exactly what each number covers.

## Facts and rules content (legal, medical, eligibility, prices, news)
- Primary official source for every claim, with a date. A second, independent fact-check agent gets the full list of wording rules up front, so it finds everything in one round.
- Quotes: a deterministic script compares each to its page; agents judge only whether the quote supports the claim.
- Labels are claims: say what the rule does, not what will happen to the reader. A form that writes sentences for a user must have every label say all that its sentence asserts.

## Web app / SaaS
- Stack: Next.js (App Router) + TypeScript + Tailwind, Supabase (auth, Postgres with RLS, storage), Vercel hobby, Resend free for email (`react-email` skill), Stripe TEST mode for billing. Vitest + Playwright.
- Look: the owner picks 1 of 3 real sites this audience trusts -> DESIGN.md names it with its screenshot, before the first screen. `bin/slop-check.sh` at each UI milestone.
- Skills: at most one design skill, for details only; `playwright-cli` for e2e; `claude-api` if it calls Claude.
- Milestones (portfolio): M1 the core user journey end to end on fake data; M2 real data, plus auth + RLS only if the core journey cannot work without a saved account (else skip auth and every later step that needs it); M3 design system pass + responsive + a11y; M4 email + billing (test mode) + settings; M5 deploy + monitoring (Vercel analytics, error boundary logs) + seed/demo account; M6 data lifecycle (export, delete account), docs, landing page.
- Verify: `next build && next start` + Playwright journey per milestone; screenshots reviewed by you, not just exit codes.
- Traps: local e2e with a real `.env.local` writes to the LIVE database (tag test traffic and exclude it from every count); caps and limits belong in a row trigger, not an RLS count; throttle per person, never globally; `next dev` behaves differently from prod here; self-editable fields that grant privileges; RLS off by default on new tables.

## Startup / business idea (the product may be a service, not code)
- First: competitor check + demand evidence (new-idea step 2). The software follows the matching playbook; this section adds the business layer.
- Skills: the `Product Manager`, `Discovery Coach`, `Financial Analyst`, `Legal Compliance Checker` and `Content Creator` agents if installed; `humanizer` on all copy.
- Milestones: M1 landing page with a waitlist/LOI form + pricing hypothesis + unit economics sheet (`anthropic-skills:xlsx`); M2 prospect list + outreach drafts (sending = hard stop, park in NEEDS-YOU.md); M3+ the product per its playbook; final: pitch one-pager + deck (`anthropic-skills:pptx`).
- Verify: BET.md metric with a sample size; LOIs/sign-ups are saved dated artifacts, never "they said sure".
- Traps: commercial email rules apply only to commercial messages; never fake testimonials, stats or logos; legal pages are drafts until the owner signs off (hard stop).

## Game (browser first; ORIGINAL games only - never recreate an existing game's name, characters, art, music or levels)
- Stack: Phaser 3 (2D) or Three.js (3D), Vite, TypeScript; itch.io or GitHub Pages to publish (free). Audio/art: original procedural or CC0 assets with the license recorded in ASSETS.md.
- Skills: `find: phaser game`, `find: game juice`, `find: threejs`; `ui-ux-pro-max` for menus/HUD; `playwright-cli` to playtest.
- Milestones: M1 core loop playable in 60 s (one mechanic, win/lose); M2 game feel (juice: feedback, easing, sound, screen shake); M3 content (levels/waves, difficulty curve) + save; M4 menus, settings, accessibility (remappable keys, reduced motion); M5 publish + trailer GIF.
- Verify: automated playtest: Playwright drives input, asserts state through a debug hook (`window.__game`), and screenshots each milestone. A fresh `exec-chef` role-play as a first-time player at M2 and M4.
- Traps: frame-rate-dependent physics (use delta time); tests that only check "canvas exists".

## Mobile app
- Stack: Expo (React Native) + TypeScript, Supabase backend, EAS free tier for builds; Expo web export for browser-based checks.
- Skills: `ui-ux-pro-max` (native screens), `impeccable`, `find: expo react native`.
- Milestones: like Web app, plus M-final: store assets + TestFlight/internal track (store accounts cost money = hard stop).
- Verify: jest + Expo web export driven by Playwright; native device checks are the owner's (say so).

## Developer tool / CLI / library
- Stack: the language the target users use (Python: uv + pytest + PyPI; Node: TypeScript + npm + vitest). GitHub Actions CI on 3 OS if it touches files/paths.
- Skills: `claude-api` if it wraps Claude; `archify` for the README architecture diagram.
- Milestones: M1 one command doing the core job + tests; M2 errors/edge cases + config; M3 docs site (README + examples) + packaging; M4 release (publishing to a registry under the owner's name = hard stop, prepare everything first).
- Verify: run it as a user would from a clean temp dir; golden-file tests for output.

## AI / data / ML product
- Stack: Python (uv), pandas/polars, DuckDB, scikit-learn; Claude via `claude -p` (no paid key); Streamlit or the Web app stack for UI.
- Skills: `claude-api` (prompting, tool use), `dataviz`, `anthropic-skills:xlsx`, `markitdown` for document inputs; `ok-eval` for every AI output.
- Milestones: M1 baseline on real data with a frozen metric; M2 beat the baseline on a held-out split (fit and score on disjoint IDs); M3 product wrapper; M4 eval report + monitoring of drift.
- Verify: `ok-eval` rubric reads (--n 10, >=3 varied cases) and held-out metrics; segment the error before tuning.
- Traps: leakage between fit and score sets; robots.txt on every host before scraping.

## Browser extension
- Stack: Manifest V3 + Vite + TypeScript. Publish to the Chrome Web Store costs a one-time fee = hard stop; ship as an unpacked zip + GitHub release first.
- Verify: Playwright with the extension loaded (`--load-extension`) against a fixture page.

## Automation / bot / scheduled job
- Stack: Python or Node script + GitHub Actions cron (free) or a macOS LaunchAgent (the kit's relay pattern); secrets only in env files that are gitignored.
- Verify: dry-run mode first, idempotency (re-run makes no duplicates), exit codes classified with stderr.
- Traps: anything that posts or messages is a hard stop until the owner authorizes that exact campaign.

## Content / research / document deliverable
- Skills: `anthropic-skills:deep-research`, `anthropic-skills:docx`/`pdf`/`pptx`, Claude Docs for living docs, `humanizer`, `textcheck` when it must read as the owner's own work.
- Milestones: M1 outline + sources; M2 full draft; M3 fact-check every number against its source (composite facts as whole units); M4 design + export.

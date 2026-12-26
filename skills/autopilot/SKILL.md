---
name: autopilot
description: Execute a project's roadmap end to end with minimal oversight - spec each milestone, split it into tasks with file boundaries and done-checks, run independent tasks in parallel subagent waves (model-routed), review every task with fresh eyes, gate each milestone (tests, real-browser check, security and product review), commit, push, and resume from files after any interruption. Never asks questions: hard stops are parked in NEEDS-YOU.md while unblocked work continues. Use after /new-idea, when the owner says "build it", "keep going", "do it all" or "continue the project"; the relay runs it unattended between sessions.
---

# Autopilot: roadmap -> shipped milestones

The lead session (you) is the orchestrator and integrator. Builders write feature code; you plan, brief, merge, verify and decide. State lives in files, never only in chat, so any new session can resume.

## 0. Load (every run)
Read `~/.claude/operator-profile.md`, the project `CLAUDE.md` (Where we are + Queue), `BET.md`, `docs/ROADMAP.md`, `PLAN.md`, the last 20 lines of `DECISIONS.md` (search it for the rest), `NEEDS-YOU.md` (apply any answers the owner wrote, then check those items off), and the matching sections of `~/.claude/skills/new-idea/playbooks.md` (stack, skills, verification for this project type). Invoke `model-router` before the first spawn and `operator-loop` if BET.md is not filled.
**Older projects (interactive runs only):** if `.claude/settings.json` has no `Stop` hook, merge in `~/.claude/operator-kit/templates/settings.project.json`, and add a root `check.sh`.
**Lock (interactive runs only; the relay manages its own):** if `.operator/lock` says `relay <pid>`, run `bash ~/.claude/operator-kit/bin/relay.sh yield .` to take over. Then `mkdir -p .operator && echo interactive > .operator/lock`, `touch` it after every task, and `rm` it when this run stops, so the relay never runs beside you.
**Sync first (interactive runs):** `git fetch`, then `git log origin/main..HEAD` and `HEAD..origin/main`. Rebase if behind, run the tests, and push stranded commits before any new work.
**Resume check:** compare PLAN.md task states with `git log --oneline -15` and `git status`. A task marked in-progress with no matching commit is redone from its brief, not trusted.

## 1. Spec the current milestone (once per milestone)
Append to `docs/SPEC.md`: user journeys, data model, interfaces/routes, a **file structure plan** (which files exist and who owns them), acceptance checks as runnable commands, and out-of-scope. Architecture, auth, payments or data-model milestones: draft with the `Plan` agent on opus. Milestone 1 and any change to the bet: one `exec-chef` (opus, effort high) read of the spec, max 300 words back.

## 2. Plan tasks
Write the milestone's tasks in `PLAN.md` (template in `templates/PLAN.md`):
`- [ ] T3 | goal | Touches: src/api/** | Depends: T1 | Check: npm test -- api | Agent: builder`
Tasks are small (one builder, under ~300 lines of diff), vertical where possible, and test-first. Touches globs drive parallelism.

## 3. Build in waves
- **2+ areas, or more than 3 code files: use area leads.** Split the milestone into 2-5 areas whose Touches never overlap (shared files such as package.json, the schema and the root layout go first, as a single-builder wave). Spawn one `area-lead` per area in ONE message with its tasks, SPEC excerpt and rules. They share the main tree, run their own builders and a reviewer, and do not commit. When all have reported: run the full build and tests, review only what crosses areas or failed, and commit one area at a time. Skip step 4 for work a lead already had reviewed.
- Fewer tasks: spawn builders yourself, as below. Do not write feature code in this chat because it seems quicker; that fills the context every later step pays for.
- A wave = every unchecked task whose Depends are done and whose Touches do not overlap. Spawn the whole wave in ONE message.
- Each builder gets a brief, not the chat: goal, Touches, Check, the SPEC excerpt it needs, project rules, "do not touch other files". Use the `builder` agent (sonnet). UI tasks name the picked site's screenshot and DESIGN.md; the look is locked there before any lead or builder starts, and nobody invents their own. Name the playbook skills the task needs in its brief.
- 2+ builders touching code in one wave: commit first (worktrees start from your last commit; in projects without `worktree.baseRef: "head"` in `.claude/settings.json`, push too), pass `isolation: "worktree"` and tell each builder "commit your work on the worktree branch"; then merge each returned branch yourself and rerun its Check on the merged tree. A single builder works in the main tree and does not commit.
- Mark tasks `[~]` when spawned, `[x]` when its Check passes after merge.

## 4. Review every task (fresh eyes)
Spawn `reviewer` (sonnet) with only the diff and the standard (SPEC excerpt + Check). Fix, then review the post-fix diff again (second rounds catch what first rounds miss). Stop at a clean pass or 3 loops; report leftovers in Where we are. Never self-certify as reviewed.

## 5. Milestone gate (all must pass before the next milestone)
1. Full test suite, lint/typecheck, production build from clean (`rm -rf .next` first). CI green after push, and check that CI ran the tests: a run of a few seconds tested nothing. Keep a root `check.sh` (typecheck + unit tests, under a minute); the Stop hook runs it.
2. Real-app check: run it and use it. Next.js: `next build && next start`, not `next dev`. Static pages: Playwright MCP with `context.route` + `route.fulfill({path})` on a fake host (file:// and localhost fail in this sandbox).
3. **Product check (green tests do not prove a good product).** Open every tool as each real user type, on a phone-size screen, do the job, and write down what they actually got. A tool that gives someone almost nothing fails the gate. When something is thin, first ask whether it should exist and what only this product can say; never pad it with generic content. **First look, at milestone 1:** put the link or screenshots in NEEDS-YOU.md with one question ("is this the right thing?") and a ready message for 3 target users; log each real reply in `docs/USERS.md` (no names). Until the owner reacts, build only what survives a change of direction (the core tool, checked facts, tests): no accounts, no content at scale, no polish rounds. Cut before adding: long pages and too much at once are the owner's most repeated complaint.
4. `security-reviewer` (opus) if the milestone touches auth, multi-tenant data, payments, user input to an LLM, file upload or secrets: one written exploit per finding; re-review the fix diff.
5. UI: phone screenshots side by side with the picked real site, fix the 3 biggest differences, then `bin/slop-check.sh` on the UI folder.
6. Before real users see anything: one `exec-chef` role-play review of the rendered artifact (target user, skeptic, regulator), legal questions in scope, labelled as simulated wherever it is quoted. Then one `builder` told to PROVE bugs by experiment: offline, error then resubmit, future dates, loading states, private data in URLs. Stop persona rounds when the top request repeats.
7. Commit (conventional message), push, grep the live page for the new text, `git tag m<N>`. First live milestone: run the profile's portfolio documentation step if it has one. Rewrite Where we are (never append; finished work goes to `docs/LOG.md`, CLAUDE.md stays under 8 KB), `graphify update .`, ROI line if the metric moved, one LEARNINGS row.
8. Milestone report: append 10 lines to `docs/MILESTONES.md` (what works, how to see it, what was decided, what is next) and send a push notification if that tool is available. Then go straight to the next milestone unless the owner asked to review each one.

## Decide, don't ask; park, don't block
Every non-trivial choice gets a DECISIONS.md line: `date | decision | options considered | why | confidence | reversible?`. Never ask in chat and wait. A hard stop from the profile (the single source of the ask rules) becomes a NEEDS-YOU.md item: what, why it is a hard stop, your recommendation, what it blocks. Prepare everything up to the hard-stop action itself (drafts, config, test-mode setup), mark the dependent tasks `[!]` in PLAN.md, and keep building everything else. Send a push notification if that tool is available.
**Missing capability mid-build** (a library, an API, a skill): follow new-idea step 3 (installed first, then `npx -y skills find`, vet, pin) and log it; do not stop.

## Stop only when
1. The BET kill line fires: write the read in BET.md, tell the owner, write `.operator/DONE` (unattended runs cannot write `.operator/`: make the last line of the reply exactly `ROADMAP DONE`).
2. Every remaining task is `[!]` (blocked on NEEDS-YOU.md), or waits for a date or for real users (unattended runs: change nothing, add no "rechecked" note, last line exactly `NOTHING TO DO`; the relay then sleeps until something changes), or a blocker survived 3 genuinely different routes (logged as tried X/Y/Z + next lever in NEEDS-YOU.md).
3. Plan usage is nearly out: write a handoff in Where we are (current task, next command, open risks); the relay resumes it.
4. The roadmap is done: run the **retro** (re-score IDEA.md; LEARNINGS rows; stage any project skill that would help other projects in `.operator/promote/<name>/` (generalized, no project data) with a NEEDS-YOU.md item, because the kit repo is public and only an interactive session may commit to it; final README with how to run, screenshots and architecture diagram via `archify`), then the profile's portfolio documentation step if it has one (interactive sessions do it; unattended runs park it in NEEDS-YOU.md), then write `.operator/DONE` (unattended runs: make the last line of the reply exactly `ROADMAP DONE`) so the relay switches itself off.

## Long runs (the relay)
Within a session, keep going milestone after milestone; do not stop to report. Between sessions, `bin/relay.sh start <project dir>` (started by /new-idea) runs `claude -p "/autopilot"` every 2 hours through a LaunchAgent, skips while `.operator/lock` is fresh, pulls new commits first, sleeps without starting Claude when the last run found nothing to do and nothing changed, and switches itself off on `.operator/DONE` or `.operator/STOP`. Unattended runs only get the tools in `~/.claude/operator-relay/<label>/tools.txt` (edit, test, commit, plain push; no deploys, sends or deletes; force-push and edits to `.claude/`/`.operator/` denied; project settings not loaded) and never `--dangerously-skip-permissions`. It is a guardrail, not a sandbox. Anything outside that list becomes a NEEDS-YOU.md item. Logs: `.operator/runs/`.

---
name: autopilot
description: Execute a project's roadmap end to end with minimal oversight - spec each milestone, split it into tasks with file boundaries and done-checks, run independent tasks in parallel subagent waves (model-routed), review every task with fresh eyes, gate each milestone (tests, real-browser check, security and product review), commit, push, and resume from files after any interruption. Use after /new-idea, when the owner says "build it", "keep going", "do it all", "continue the project", or runs /autopilot (also as `/loop /autopilot` for long runs).
---

# Autopilot: roadmap -> shipped milestones

The lead session (you) is the orchestrator and integrator. Builders write feature code; you plan, brief, merge, verify and decide. State lives in files, never only in chat, so any new session can resume.

## 0. Load (every run)
Read `~/.claude/operator-profile.md`, the project `CLAUDE.md` (Where we are + Queue), `BET.md`, `docs/ROADMAP.md`, `PLAN.md`, `DECISIONS.md`. Invoke `model-router` before the first spawn and `operator-loop` if BET.md is not filled.
**Resume check:** compare PLAN.md task states with `git log --oneline -15` and `git status`. A task marked in-progress with no matching commit is redone from its brief, not trusted.

## 1. Spec the current milestone (once per milestone)
Append to `docs/SPEC.md`: user journeys, data model, interfaces/routes, a **file structure plan** (which files exist and who owns them), acceptance checks as runnable commands, and out-of-scope. Architecture, auth, payments or data-model milestones: draft with the `Plan` agent on opus. Milestone 1 and any change to the bet: one `exec-chef` (fable, effort medium) read of the spec, max 300 words back.

## 2. Plan tasks
Write the milestone's tasks in `PLAN.md` (template in `templates/PLAN.md`):
`- [ ] T3 | goal | Touches: src/api/** | Depends: T1 | Check: npm test -- api | Agent: builder`
Tasks are small (one builder, under ~300 lines of diff), vertical where possible, and test-first. Touches globs drive parallelism.

## 3. Build in waves
- A wave = every unchecked task whose Depends are done and whose Touches do not overlap. Spawn the whole wave in ONE message.
- Each builder gets a brief, not the chat: goal, Touches, Check, the SPEC excerpt it needs, project rules, "do not touch other files". Use the `builder` agent (sonnet). UI tasks say: load ui-ux-pro-max / impeccable first.
- 2+ builders touching code in one wave: pass `isolation: "worktree"` and tell each builder "commit your work on the worktree branch"; then merge each returned branch yourself and rerun its Check on the merged tree. A single builder works in the main tree and does not commit.
- Mark tasks `[~]` when spawned, `[x]` when its Check passes after merge.

## 4. Review every task (fresh eyes)
Spawn `reviewer` (sonnet) with only the diff and the standard (SPEC excerpt + Check). Fix, then review the post-fix diff again (second rounds catch what first rounds miss). Stop at a clean pass or 3 loops; report leftovers in Where we are. Never self-certify as reviewed.

## 5. Milestone gate (all must pass before the next milestone)
1. Full test suite, lint/typecheck, production build. CI green after push.
2. Real-app check: run it and use it. Next.js: `next build && next start`, not `next dev`. Static pages: Playwright MCP with `context.route` + `route.fulfill({path})` on a fake host (file:// and localhost fail in this sandbox).
3. `security-reviewer` (opus) if the milestone touches auth, multi-tenant data, payments, user input to an LLM, file upload or secrets: one written exploit per finding; re-review the fix diff.
4. UI: impeccable/taste-skill polish + detect pass.
5. Before real users see anything: one `exec-chef` role-play review of the rendered artifact (target user, skeptic, regulator), legal questions in scope.
6. Commit (conventional message), push, `git tag m<N>`. Update Where we are, `graphify update .`, ROI line if the metric moved, one LEARNINGS row.
7. Milestone report: 10 lines in chat (what works, how to see it, what was decided, what is next) and a push notification if that tool is available. Then continue to the next milestone unless the owner asked to review each one.

## Decide, don't ask
Every non-trivial choice gets a DECISIONS.md line: `date | decision | options considered | why | confidence | reversible?`. Ask the owner only for a hard stop listed in the profile (the single source of the ask rules). Otherwise pick, log, continue.

## Stop only when
A hard stop, the BET kill line fires, a blocker survives 3 genuinely different routes (report tried X/Y/Z and the next lever), the roadmap is done, or plan usage is nearly out. Before stopping for usage: write a handoff in Where we are (current task, next command, open risks) so `/autopilot` resumes cold.

## Long runs
Within a session: `/loop /autopilot` (self-paced). Across days unattended: a LaunchAgent running `claude -p "/autopilot"` from the project dir (verified pattern on macOS; cron untested), set up only after the owner approves it. Never with `--dangerously-skip-permissions`: pass an explicit `--allowedTools` list (edit, test, local git commit) that leaves out push, deploy, network sends and deletes, so hard-stop actions are impossible rather than promised.

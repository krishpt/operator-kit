# operator-kit

Give [Claude Code](https://claude.com/claude-code) one idea; get a judged, scaffolded, built and reviewed project, with you as overseer instead of project manager.

Built on [nueramator/operator-framework](https://github.com/nueramator/operator-framework) (MIT): a frozen bet, a metric and kill line written before running, one queue, fresh-eyes review, and mistakes turned into rules. This kit packages that as Claude Code skills and agents, and adds an execution engine.

## The flow

```
/new-idea <idea>
  0. level: demand test or portfolio-grade product   (the only question asked)
  1. competitor check -> IDEA.md scorecard -> BUILD / TEST FIRST / KILL
  2. pick skills (installed first, then vetted installs)
  3. scaffold.sh: git + private GitHub repo + CI + CLAUDE.md + BET + ROADMAP + resume hook
  4. BET.md frozen, ROADMAP.md milestones
/autopilot   (loops until done, a hard stop, or the kill line)
  spec milestone -> PLAN.md tasks (Touches / Depends / Check)
  -> parallel waves of `builder` agents (worktrees) -> `reviewer` on every diff
  -> milestone gate: tests, CI, real-app check, `security-reviewer`, `exec-chef` product review
  -> commit, push, tag, milestone report -> next milestone
```

Claude decides everything except a short list of **hard stops** (spending money, contacting people, legal commitments, credentials, deleting what it didn't create, moving a kill line). Every other choice goes into `DECISIONS.md` with a confidence and a "reversible?" flag, so you audit after the fact instead of approving before.

## What's inside

| Path | Does |
|---|---|
| `skills/new-idea` | Idea -> scorecard -> tools -> scaffold -> bet -> hand-off |
| `skills/autopilot` | Roadmap -> milestones built by parallel subagents, reviewed and gated; resumes from files |
| `skills/operator-loop` | The evidence loop: BET template, fresh-eyes review, one-move decisions |
| `skills/model-router` | Cheapest model + effort that does the job ("kitchen brigade": fable decides, opus architects and secures, sonnet builds, haiku preps) |
| `agents/` | `scout` (haiku), `builder` (sonnet), `reviewer` (sonnet), `security-reviewer` (opus), `exec-chef` (fable). Model fixed in frontmatter, so routing happens by picking the agent |
| `bin/scaffold.sh` | One-command project skeleton, private repo included |
| `bin/session-start.sh` | SessionStart hook: every new chat opens with "Where we are", open tasks and git state |
| `bin/ok-eval` | Rubric evals on your Claude plan (`claude -p`, no API key), hardened per `docs/eval-hardening.md` |
| `templates/` | CLAUDE.md, BET, IDEA, ROADMAP, PLAN, DECISIONS, CI, operator profile |

Personal settings (name, projects folder, hard stops, hosting defaults) live in `~/.claude/operator-profile.md`, outside the repo. Skills read it; you never edit the skills for personal details.

## Install

```bash
git clone https://github.com/krishpt/operator-kit && cd operator-kit && bash install.sh
```

Symlinks the skills and agents into `~/.claude`, so edits in the repo are live. Existing copies are moved to `~/.claude/backups/` first. Then edit `~/.claude/operator-profile.md` and run `/new-idea <your idea>`.

Tests: `bash tests/test.sh` (offline).

## Honest limits

- Not benchmarked against the original framework or against plain Claude Code. `BET.md` in this repo is the test.
- Autopilot cannot change the chat's model or effort, and it stops when your plan's usage runs out; the handoff note in CLAUDE.md is how it resumes.
- Parallel worktree builds need a git repo and tasks with non-overlapping `Touches`.

## License

MIT. Upstream attribution in `NOTICE`.

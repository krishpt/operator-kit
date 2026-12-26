# operator-kit

Give [Claude Code](https://claude.com/claude-code) one idea; get a judged, scaffolded, built and reviewed project, with you as overseer instead of project manager.

Built on [nueramator/operator-framework](https://github.com/nueramator/operator-framework) (MIT): a frozen bet, a metric and kill line written before running, one queue, fresh-eyes review, and mistakes turned into rules. This kit packages that as Claude Code skills and agents, and adds an execution engine.

## The flow: you type the idea, nothing else

```mermaid
flowchart LR
  I["your idea, in plain words"] --> T[Classify type<br/>load playbook]
  T --> J[Competitor check<br/>IDEA.md verdict]
  J -->|KILL| K[Stop + better idea]
  J -->|BUILD / TEST FIRST| S[Map capabilities<br/>to vetted skills]
  S --> F[scaffold.sh<br/>repo, CI, docs, hook]
  F --> B[BET.md + ROADMAP]
  B --> A["/autopilot"]
  subgraph M[Each milestone]
    direction LR
    P[Spec + tasks] --> W[Parallel builders<br/>sonnet]
    W --> R[Reviewer on<br/>every diff]
    R --> G[Gate: tests, CI,<br/>real app, security]
  end
  A --> M
  G -->|next| P
  G -->|hard stop| N[NEEDS-YOU.md<br/>work continues]
  A -.session ends.-> L[relay.sh<br/>resumes every 2h]
  L -.-> A
```

```
your idea, typed in any new chat       (no command, no questions asked)
  1. classify type (web app, startup, game, mobile, dev tool, AI/data, extension,
     automation, content) -> load that playbook; level defaults to portfolio-grade
  2. competitor check -> IDEA.md scorecard -> BUILD / TEST FIRST / KILL
  3. map every capability to a skill: installed first, then `npx skills find`, vetted + pinned,
     else write a project skill
  4. scaffold.sh: git + private GitHub repo + CI + CLAUDE/BET/ROADMAP/PLAN/DECISIONS/NEEDS-YOU + resume hook
  5. BET.md frozen, ROADMAP.md from the playbook, one exec-chef (opus) read of the plan
  6. /autopilot starts now; relay.sh keeps it going after the session ends
/autopilot   (never asks; loops until done or the kill line)
  spec milestone -> PLAN.md tasks (Touches / Depends / Check)
  -> 2+ parts or more than 3 code files: one `area-lead` per part, each running its own builders and a reviewer
  -> smaller ones: parallel waves of `builder` agents (worktrees) -> `reviewer` on every diff
  -> milestone gate: tests, CI, real-app check, product check as each user type, `security-reviewer`, `exec-chef` product review
  -> commit, push, tag, docs/MILESTONES.md -> next milestone
  -> at the end: retro, README, reusable skills promoted back into this kit
relay.sh     LaunchAgent every 2h: resumes /autopilot headless with an allowlisted toolset,
             skips while you are in a session, sleeps when nothing can move, switches itself off when the roadmap is DONE
```

Claude decides everything. A short list of **hard stops** (spending money, contacting people, legal commitments, credentials, deleting what it didn't create, moving a kill line, low-confidence irreversible calls) is never asked in chat: each is parked in the project's `NEEDS-YOU.md` with a recommendation, its dependent tasks are marked blocked, and everything else keeps building. You get a notification; answer in the file whenever. Every other choice goes into `DECISIONS.md` with a confidence, so you audit after the fact instead of approving before.

## What's inside

| Path | Does |
|---|---|
| `skills/new-idea` | Idea -> scorecard -> skills -> scaffold -> bet -> build. `playbooks.md` holds the stack, skills, milestones, verification and traps per project type |
| `skills/autopilot` | Roadmap -> milestones built by parallel subagents, reviewed and gated; resumes from files |
| `skills/operator-loop` | The evidence loop: BET template, fresh-eyes review, one-move decisions |
| `skills/model-router` | Cheapest model + effort that does the job ("kitchen brigade": opus at high effort decides, opus architects and secures, sonnet builds, haiku preps; fable optional) |
| `rules/operator-kit.md` | Loaded in every chat: turns a plain sentence into the right workflow, loops until the work passes, takes the look from a real site you pick, and holds new features until 3 real people have replied |
| `agents/` | `scout` (haiku), `builder` (sonnet), `area-lead` (sonnet), `reviewer` (sonnet), `security-reviewer` (opus), `exec-chef` (opus, high effort). Model fixed in frontmatter, so routing happens by picking the agent |
| `bin/scaffold.sh` | One-command project skeleton, private repo included |
| `bin/relay.sh` | `start/stop/status <dir>`: unattended continuation via a LaunchAgent, allowlisted tools only (`templates/unattended-tools.txt`) |
| `bin/session-start.sh` | SessionStart hook: every new chat opens with open tasks, parked items and git state |
| `bin/check-done.sh` | Stop hook: Claude cannot end a turn while the project's `check.sh` fails (3 tries, then it tells you) |
| `bin/delegate.sh` | PreToolUse hook: the main chat plans and hands off; it is stopped at a 4th code file per request (lets go after 3 refusals) |
| `bin/check-ran.sh` | Stop hook: code that was changed but never run is sent back, at most 3 times |
| `bin/chat-size.sh` | UserPromptSubmit hook: past about 120K tokens, reminds Claude to save state and start a new chat |
| `bin/slop-check.sh` | Lists common signs of an AI-made page. A clean result does not mean the page is good |
| `bin/ok-eval` | Rubric evals on your Claude plan (`claude -p`, no API key), hardened per `docs/eval-hardening.md` |
| `templates/` | CLAUDE.md, BET, IDEA, ROADMAP, PLAN, DECISIONS, CI, operator profile |

Personal settings (name, projects folder, hard stops, hosting defaults) live in `~/.claude/operator-profile.md`, outside the repo. Skills read it; you never edit the skills for personal details.

## Install

```bash
git clone https://github.com/krishpt/operator-kit && cd operator-kit && bash install.sh
```

Symlinks the skills and agents into `~/.claude`, so edits in the repo are live. Existing copies are moved to `~/.claude/backups/` first. Three hooks are added to `~/.claude/settings.json` (the old file is backed up; your other settings are kept). Then edit `~/.claude/operator-profile.md` and type your idea in a new Claude Code chat.

Tests: `bash tests/test.sh` (offline).

## Honest limits

- Not benchmarked against the original framework or against plain Claude Code. `BET.md` in this repo is the test.
- Autopilot cannot change the chat's model or effort. When plan usage runs out it writes a handoff; the relay resumes after the limit resets, and every relay run draws on the same plan.
- The unattended allowlist is a guardrail, not a sandbox: `node`/`python3` can still run code the agent wrote. Relay is macOS-only (LaunchAgent).
- Parallel worktree builds need a git repo and tasks with non-overlapping `Touches`.

## License

MIT. Upstream attribution in `NOTICE`.

# operator-kit: notes for Claude Code

**Every session: read this file first, including "Where we are". After each task, update it.**

Purpose: the workflow kit every project runs on. The owner types plain sentences; `rules/operator-kit.md` (loaded in every chat) picks the skill: `new-idea` judges and scaffolds, `autopilot` builds. Skills and agents here are SYMLINKED into `~/.claude`, so an edit here is live immediately: run `bash tests/test.sh` after any change to bin/ or install.sh. `rules/operator-kit.md` is COPIED: run `bash install.sh` after editing it.

## Rules
- Public repo: no personal data (names beyond the GitHub handle, emails, addresses, project specifics). Personal settings go in `~/.claude/operator-profile.md`; private lessons in `skills/new-idea/LEARNINGS.md` (gitignored).
- A lesson seen twice in LEARNINGS gets baked into a skill, then its rows are deleted.
- Keep skills short: every line must change what Claude does.

## Where we are
### Now
- v2 shipped 2026-11-30 (autopilot, routed agents, scaffold, resume hook, ok-eval, symlink install, profile).
- 2026-11-30: exec-chef moved from fable to opus/high (owner has no Fable credits). Frontmatter `model:` is honored (verified with fable).
- v3 2026-11-30: zero-question /new-idea, playbooks per project type, NEEDS-YOU.md parking instead of blocking, relay.sh unattended continuation, retro + skill promotion.
- v4 2026-12-26: no command to type; `area-lead` layer for big milestones; relay sleeps when there is nothing to do and pulls before it runs; `check.sh` Stop hook; product check at every gate; CLAUDE.md size cap and lean-instructions rule. Why: on the first project the relay finished 50 runs and about 41 built nothing, the project's CLAUDE.md grew to 36 KB, and tests stayed green while the product was thin.
- v4.1 2026-12-26: measured the first full project. One long main chat was about 65% of usage, subagents 24%, the relay 11% (over half of that on empty runs). Added: chat-size rule, start-folder rule, first look at milestone 1, no accounts by default.
- v4.2 2026-12-26: the owner's loose messages are now Claude's problem to fix: finish line, looks before design, 3 real replies before features (`docs/USERS.md`, shown by the resume hook), owner's to-dos first. `bin/chat-size.sh` is a user-level UserPromptSubmit hook, because project hooks do not load when a chat starts in the home folder. Unproven: whether the written rules hold in a real project.
- v4.3 2026-12-26: the loop now covers every code change, not only autopilot: check, fix, repeat, next task, and come back only when it passes, after 3 failed rounds, or for an owner decision. `bin/check-ran.sh` is a user-level Stop hook that sends back code changed but never run. Unproven in a real chat. If Claude still returns early, try Claude Code's own `/goal` or a prompt-type Stop hook before writing more rules.
- v4.4 2026-12-26: the team (main agent -> area leads -> builders) now starts in any chat, not only autopilot. `bin/delegate.sh` is a user-level PreToolUse hook: the main chat may edit 3 code files per request, then must hand off (lets go after 3 refusals). Looks now start from a real site the owner picks, because three projects in a row were called AI-made while using three design skills each; `bin/slop-check.sh` lists the usual signs. Its list was written partly from those projects, so a low score is not proof of a good design. `install.sh` now adds the three user-level hooks itself.
### Queue (FIFO)
0. The repeated before-v4 lessons in LEARNINGS.md are now in the skills: delete those rows.
1. Run BET.md's read on the next real project (first /new-idea after 2026-11-30).
2. If autopilot's worktree merge step causes friction, write it down in LEARNINGS before changing it.
3. After the first relay run on a real project, read `.operator/runs/*.log` for denied tools and tune `templates/unattended-tools.txt`.
### Bottleneck now
- Unproven: the area-lead layer. Read it on the next milestone with 6+ tasks: did it cost less main-chat context and need fewer review rounds?

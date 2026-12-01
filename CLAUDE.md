# operator-kit: notes for Claude Code

**Every session: read this file first, including "Where we are". After each task, update it.**

Purpose: the workflow kit every project runs on. `/new-idea` judges and scaffolds, `/autopilot` builds. Skills and agents here are SYMLINKED into `~/.claude`, so an edit here is live immediately: run `bash tests/test.sh` after any change to bin/ or install.sh.

## Rules
- Public repo: no personal data (names beyond the GitHub handle, emails, addresses, project specifics). Personal settings go in `~/.claude/operator-profile.md`; private lessons in `skills/new-idea/LEARNINGS.md` (gitignored).
- A lesson seen twice in LEARNINGS gets baked into a skill, then its rows are deleted.
- Keep skills short: every line must change what Claude does.

## Where we are
### Now
- v2 shipped 2026-11-30: autopilot skill, 5 routed agents, scaffold.sh, resume hook, ok-eval (replaces the deleted Bottleneck harness), symlink install, operator profile.
### Queue (FIFO)
1. Run BET.md's read on the next real project (first /new-idea after 2026-11-30).
2. Verify agent frontmatter `model: fable` is honored (spawn exec-chef once, check the transcript's model).
3. If autopilot's worktree merge step causes friction, write it down in LEARNINGS before changing it.
### Bottleneck now
- Unproven: no project has run through /autopilot yet.

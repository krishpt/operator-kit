# operator-kit: notes for Claude Code

**Every session: read this file first, including "Where we are". After each task, update it.**

Purpose: the workflow kit every project runs on. `/new-idea` judges and scaffolds, `/autopilot` builds. Skills and agents here are SYMLINKED into `~/.claude`, so an edit here is live immediately: run `bash tests/test.sh` after any change to bin/ or install.sh.

## Rules
- Public repo: no personal data (names beyond the GitHub handle, emails, addresses, project specifics). Personal settings go in `~/.claude/operator-profile.md`; private lessons in `skills/new-idea/LEARNINGS.md` (gitignored).
- A lesson seen twice in LEARNINGS gets baked into a skill, then its rows are deleted.
- Keep skills short: every line must change what Claude does.

## Where we are
### Now
- v2 shipped 2026-11-30 (autopilot, routed agents, scaffold, resume hook, ok-eval, symlink install, profile).
- 2026-11-30: exec-chef moved from fable to opus/high (owner has no Fable credits). Frontmatter `model:` is honored (verified with fable).
- v3 2026-11-30: zero-question /new-idea, playbooks per project type, NEEDS-YOU.md parking instead of blocking, relay.sh unattended continuation, retro + skill promotion.
### Queue (FIFO)
1. Run BET.md's read on the next real project (first /new-idea after 2026-11-30).
2. If autopilot's worktree merge step causes friction, write it down in LEARNINGS before changing it.
3. After the first relay run on a real project, read `.operator/runs/*.log` for denied tools and tune `templates/unattended-tools.txt`.
### Bottleneck now
- Unproven: no project has run through /autopilot yet.

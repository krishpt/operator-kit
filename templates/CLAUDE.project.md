# <project>: notes for Claude Code

**After each task, update "Where we are".** This file loads into every chat and most agents, so keep it under 8 KB and only write what the code cannot show: finished work goes to `docs/LOG.md`, choices to `DECISIONS.md`. Owner profile and hard stops: `~/.claude/operator-profile.md`. To continue building: `/autopilot`.

Purpose: one paragraph. Verdict from IDEA.md: BUILD / TEST FIRST. Level: demand test / portfolio-grade.
Tools chosen: (skills, stack, hosting) - see IDEA.md for rejected options.

## Where we are
### Now
- Milestone: M1 (see docs/ROADMAP.md). Current task: (PLAN.md id)
- Handoff: (next command to run, open risks; written before any stop)
### Queue (FIFO; append new ideas, never swap them in)
1. ...
### Blockers
- ...
### Bottleneck now
- (the one thing that limits progress; re-ask at the end of every session)

## Rules
- Tests before commit. Least code per feature; scope follows the level in BET.md.
- Evidence over opinion (BET.md). Decisions go in DECISIONS.md, not chat.
- Only the profile's hard stops pause work; everything else: decide, log, continue.
- Never write credentials, phone numbers or addresses into the repo.

## Commands
- test: ...   run: ...   deploy: ...
- `check.sh`: typecheck + unit tests in under a minute. Claude cannot end a turn while it fails.

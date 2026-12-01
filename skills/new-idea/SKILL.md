---
name: new-idea
description: Master workflow for any new idea, startup or project the owner wants to start. Judges the idea, picks and installs the right skills, scaffolds the project (git, private GitHub repo, CI, resume hook, agents) and hands off to /autopilot so one idea becomes a built, reviewed, deployed project with minimal oversight. Use whenever the owner says "I have an idea", "I want to start/build/launch X", or runs /new-idea.
---

# New idea -> running project

**Start:** read `~/.claude/operator-profile.md` (owner, constraints, hard stops) and `~/.claude/skills/new-idea/LEARNINGS.md`; apply both. **End of every run** (and any chat where the workflow went wrong or right): append one LEARNINGS row. A lesson seen twice gets baked into this file and its rows deleted. No secrets or personal data in LEARNINGS.

Run end to end. Besides the profile's hard stops (the single source of ask rules), ask at most ONE question, in Phase 0. Everything else: decide, log it in `DECISIONS.md`, continue.

## Phase 0: Level (the one allowed question)
If the owner did not say, ask once: **demand test** (cheapest proof, throwaway code) or **portfolio-grade product** (production milestones over weeks: live deploy, auth, email, billing in test mode, monitoring, data lifecycle, docs). The answer sets the roadmap size and overrides Ponytail on SCOPE (Ponytail still governs code: least code per feature, no speculative abstraction). Existing folder? Read its CLAUDE.md first: if it limits Claude's role (e.g. reviewer only), stay in that role.

## Phase 1: Judge (evidence, not vibes)
1. **Competitor check first (first hour, before any build):** search the market leader, the government/official tool if one exists, and 3+ alternatives (Exa for Reddit/forums; web-reach for pages). For regulation-driven ideas, read the primary rule's preamble. "No product exists" needs proof from the leader, not from two small vendors.
2. Write `<projects dir>/<slug>/IDEA.md` (template `~/.claude/operator-kit/templates/IDEA.md`): score 1-5 with one sourced line each: Pain, Revenue path, Bottleneck (the one step that gates everything), Cost to test, Edge. Unsourced = `ASSUMPTION (confidence: low/med/high)`; no data = `no data found`.
3. Verdict **BUILD / TEST FIRST / KILL** + the single riskiest assumption. KILL: stop, save the lesson to memory, 3 lines why. TEST FIRST: define and run the $0 test before Phase 3. If the owner overrides with "build it", build the narrowest thing that serves the read, log the override in BET.md, keep every metric and kill line.
4. Existing research in the folder? Don't redo it: write IDEA.md from it and go to the riskiest-assumption test.

## Phase 2: Tools
1. List needed capabilities (research, scraping, UI, auth, payments, docs, charts, deploy, testing, security).
2. Match installed skills first (`ls ~/.claude/skills ~/.agents/skills` + the skill list in context). They are Claude's toolkit, never the product.
3. Gaps: `npx skills find <query>` (prefer 1K+ installs, reputable sources; distrust <100), then `acquire-tools` for repos. Before installing, read the source (skill text, hooks, install scripts) and pin a commit or version; strip auto-run hooks. Anything that needs a paid key or new credentials is a hard stop. A small project skill beats a vague install.
4. Any UI: design skills are mandatory before the first screen (ui-ux-pro-max design system -> build -> impeccable/taste-skill polish + detect).
5. Record chosen/rejected (and why) in IDEA.md.

## Phase 3: Scaffold (one command)
`bash ~/.claude/operator-kit/bin/scaffold.sh "<slug>"` fills `<projects dir>/<slug>/` (keeping IDEA.md and anything else already there) with git, a private GitHub repo, CI, CLAUDE.md (purpose, rules, Where we are + Queue), BET.md, docs/ROADMAP.md, PLAN.md, DECISIONS.md, and `.claude/settings.json` with a SessionStart hook that prints "Where we are" so every new chat resumes itself. Then fill CLAUDE.md purpose/verdict/tools, and save one `project` memory (path, goal, how to resume) + its MEMORY.md line.
- Graph: once there is code, `graphify .` then `graphify claude install`; `graphify update .` after code changes.
- Evals: AI-driven output gets `ok-eval` (see `docs/eval-hardening.md`): `--n 3` to iterate, `--n 10` over >=3 varied cases to ship.
- ROI: append the baseline of the one number that proves the idea to `roi.jsonl` (`{"date","metric","value","phase":"baseline"}`); targets live in BET.md.

## Phase 4: Bet, roadmap, hand-off
1. Invoke the `operator-loop` skill (explicitly, not from memory) and fill BET.md verbatim from its template before building. Kill lines need n where a false kill is <15%. A fresh-eyes reviewer reads BET.md before the first data point.
2. Write `docs/ROADMAP.md`: milestones sized to the Phase 0 level (demand test: 3; portfolio: 5-8 ending in a live deploy), each with a success test and a kill criterion. Riskiest assumption first.
3. Invoke `model-router`, then `autopilot` to execute the roadmap.
4. Monthly or per milestone: re-score IDEA.md; a dropped score means recommend pivot or kill.

## Report (under 15 lines)
Verdict and why, riskiest assumption, level, skills installed/rejected, project path + repo URL, the $0 test, milestone 1, and what autopilot is doing now.

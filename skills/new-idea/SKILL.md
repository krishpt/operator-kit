---
name: new-idea
description: The master workflow for ANY idea - startup, web app, game, mobile app, dev tool, AI/data product, extension, automation, or document. One message with the idea is all the owner types. Judges it, picks the playbook for its type, finds and installs the right skills, scaffolds the project (git, private repo, CI, resume hook), freezes the bet, then builds it through /autopilot and keeps going unattended via the relay. Use whenever the owner gives an idea for something to build, or says "build/make/start/launch X".
user-invocable: false
---

# New idea -> built project (zero questions)

**Start:** read `~/.claude/operator-profile.md` (owner, constraints, hard stops, defaults) and `~/.claude/skills/new-idea/LEARNINGS.md`; apply both. Invoke `model-router` before any subagent. **The owner types the idea and nothing else.** If they named a notes file, read it first: it outranks your assumptions. Never ask a question; every judgment call is decided, logged in `DECISIONS.md` with a confidence, and the run continues. Hard stops are parked in `NEEDS-YOU.md` (never block on them) and work continues on whatever they do not block.

## 1. Read the idea (5 minutes)
- **Type:** classify it into one or more playbook sections in `playbooks.md` (web app, startup/business, game, mobile, dev tool, AI/data, extension, automation, content). Read only those sections.
- **Level:** default from the profile (portfolio-grade). Use "demand test" only if the idea itself says test/validate/quick/MVP. Log the choice.
- **Slug:** short kebab-case name. Existing folder with that name? Read its CLAUDE.md first; if it limits Claude's role (e.g. reviewer only), stay in that role.

## 2. Judge (evidence, not vibes)
1. **Competitor check first:** the market leader, the official/government tool if one exists, and 3+ alternatives (Exa for Reddit/forums, `web-reach` for pages; regulation-driven ideas: read the rule's preamble). For games and tools: the closest existing titles/projects and what players/users complain about. "Nothing like it exists" needs proof from the leader.
2. Write `<projects dir>/<slug>/IDEA.md` (template `~/.claude/operator-kit/templates/IDEA.md`): Pain, Revenue path (or audience for non-commercial work), Bottleneck, Cost to test, Edge, each 1-5 with a sourced line. Unsourced = `ASSUMPTION (confidence)`.
3. Verdict **BUILD / TEST FIRST / KILL** + the riskiest assumption. KILL: stop, save the lesson to memory, tell the owner in 3 lines why, and propose the closest idea that scores better. TEST FIRST: the $0 test becomes milestone 1 (built and run first); if it needs a hard-stop action (e.g. contacting people), prepare it fully, park it in NEEDS-YOU.md, and build in parallel.

## 3. Skills (use the best tool for every capability)
1. List the capabilities the project needs from its playbook(s) + anything specific to the idea.
2. Map each to an installed skill or agent (`ls ~/.claude/skills ~/.agents/skills ~/.claude/agents` + the skill list in context). Installed first; they are Claude's toolkit, never the product.
3. Each gap: `npx -y skills find "<query>"` (and the playbook's `find:` queries). Vet: prefer 1K+ installs and reputable owners; under 100 installs only if the source reads clean and does exactly the job. Read the SKILL.md, hooks and scripts before installing; pin a version or commit; strip auto-run hooks. GitHub repos go through `acquire-tools`. Needs a paid key or new credentials = hard stop.
4. Nothing good: write a small project skill with `anthropic-skills:skill-creator` in the project's `.claude/skills/`.
5. Record chosen / rejected (why) in IDEA.md.

## 4. Scaffold (one command)
`bash ~/.claude/operator-kit/bin/scaffold.sh "<slug>"` fills the folder (keeps IDEA.md) with git, a private GitHub repo, CI, CLAUDE.md, BET.md, docs/ROADMAP.md, PLAN.md, DECISIONS.md, NEEDS-YOU.md and a SessionStart hook that resumes every new chat. Then: fill CLAUDE.md purpose/verdict/type/level/tools; save one `project` memory (path, goal, how to resume) and its MEMORY.md line. ROI: append the baseline of the one number that proves the idea to `roi.jsonl`.

## 5. Bet and roadmap
1. Invoke `operator-loop` and fill BET.md verbatim from its template (metric, sample size, kill line before any build; kill lines need n where a false kill is <15%). One `reviewer` pass on BET.md.
2. `docs/ROADMAP.md`: milestones from the playbook skeleton, sized to the level (demand test 3; portfolio 5-8 ending in a live, public-facing deploy where the type allows), shortest path to the BET read first (not 6 milestones deep), then riskiest assumption, each with a success test and a kill criterion.
3. One `exec-chef` read (opus, effort high, 300 words) of IDEA.md + BET.md + ROADMAP.md: ship/kill/reshape. Apply it, log it.

## 6. Build, and keep building
1. Report to the owner in under 12 lines: verdict, type + level, riskiest assumption, skills installed/rejected, repo URL, roadmap, what is in NEEDS-YOU.md.
2. Start the relay FIRST, so the build continues even if this session dies or hits the usage limit: `bash ~/.claude/operator-kit/bin/relay.sh start "<project dir>"`. Tell the owner the stop command once.
3. Invoke `autopilot` immediately (same session) to execute the roadmap.

## Learn (end of every run)
Append one LEARNINGS row for anything that went wrong or right. A lesson seen twice gets baked into this file, `playbooks.md` or the autopilot skill, and its rows deleted. A project skill that would help other projects gets promoted into the operator-kit repo `skills/` (generalized, no project data; the repo is public, so re-read it for personal data before committing).

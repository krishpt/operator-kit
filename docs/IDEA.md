# IDEA: operator-kit v2 (one idea in, running project out)

## Prior art checked (2026-11-30, via Exa)
| Kit | Borrowed | Not borrowed (why) |
|---|---|---|
| petruseugene/full-development-cycle | tasks with `Touches`/`Depends` globs batched into parallel waves; orchestrator never writes feature code | Node state CLI + dashboard: files + git already hold the state |
| gotalab/cc-sdd | file structure plan drives task boundaries; per-task independent reviewer | 17 skills; too much surface for one person |
| fhhs-skills / AUTO-BUILDER | resume by comparing recorded progress to the repo; decision log with confidence | 31 agent personas; 5 routed agents cover the jobs |
| addyosmani/agent-skills | "remove the human between tasks, not the verification" | generic lifecycle commands already covered by built-ins (/code-review, /simplify) |

## Scorecard
1. Pain 5: the owner's own history: repeated "don't ask me", "keep going", "why is this done in an hour"; 8 lessons repeated in LEARNINGS without being baked in; installed skills had drifted from the repo and pointed at a deleted eval harness.
2. Revenue path 2: none direct; leverage on every future project. Public repo is a portfolio piece.
3. Bottleneck 5: execution between roadmap and shipped milestone had no engine; every project relied on the owner nudging.
4. Cost to test 5: $0; the next project is the test (BET.md).
5. Edge 4: tuned on 6 real projects' mistakes, not generic best practice.

**Verdict:** BUILD.   **Riskiest assumption:** that autopilot's stop rules reduce oversight without letting quality slip (BET.md measures the first half; milestone gates guard the second).

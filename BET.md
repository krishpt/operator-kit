# BET (frozen until the read is in)

BET: I believe /new-idea + /autopilot will carry a new project from one idea to its first milestone gate with the owner only answering hard stops, because state lives in files, choices are logged instead of asked, and model routing keeps usage inside the plan.
CORE (frozen): one-question intake, hard-stop-only asking, file-based resume, parallel builder waves with per-task review and milestone gates.
VARIABLES (tunable): agent prompts, task size, gate checklist, which reviews run on which model.

THE READ (confirm before running, never edit after results)
- Metric: owner messages needed between the idea and the M1 gate that were NOT hard-stop answers (corrections, "keep going", re-explaining). ASSUMPTION (confidence: med) that this is the right proxy for oversight.
- Sample size: the next 2 projects started with /new-idea.
- Kill line: more than 5 such messages on either project = the core is wrong; redesign autopilot's intake or stopping rules (not just prompts).

RUN     Started: ___   Variables changed: ___   Reached sample size? n
RESULT  Metric: ___    Verdict: hit | tune ONE variable | kill
NEXT MOVE (exactly one): ___

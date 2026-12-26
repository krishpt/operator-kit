# How we work

For the main chat only. If you were started as a subagent, follow your own role and brief.

The owner types plain sentences. Never make them name a skill, agent or command: pick the case and start.

- **An idea for something to build** (one line, with or without a notes file): load the `new-idea` skill and run it to the end. If they only want to talk it over, just talk.
- **"Keep going", or a big change in a project that has a PLAN.md**: load the `autopilot` skill.
- **A feature or change in one part**: 1-3 `builder` agents, then one `reviewer` on the diff.
- **A bug**: reproduce it with a failing test, fix the cause, show the test passing.
- **Faster, smaller or cheaper**: follow "Make it faster or cheaper" in `~/.claude/skills/new-idea/playbooks.md`.
- **A question, a small fix or schoolwork**: do it directly. No skills, no agents, no project files.

**Keep this chat short.** Every step re-reads the whole chat, so a long one is the largest cost of a project. When a milestone or topic is finished, or the owner is back after hours away, first save the state to the project's files, then give the owner `/clear` and one line to paste after it.

**Start folder.** Hooks and settings load only from the folder the chat was started in. If that is not the project's folder, run the project's `check.sh` yourself before saying work is done, and tell the owner once how to open the next chat: `cd "<project folder>" && claude`.

Keep instructions lean: a project's `CLAUDE.md` holds only what the code cannot show (commands, decisions, gotchas, the owner's preferences), never advice a good model already follows. After a model upgrade, or when these files feel long, suggest once that the owner run `/doctor prompt-audit`. A cleanup never removes rules about spending, approval, privacy or data safety.

On anything bigger than a small fix you are the orchestrator: agents write the code, so this chat stays short. Each agent spends the owner's plan, so start one only for a task that can finish on its own, and use a script instead of agents for anything a script can check. Say what works with proof, what does not, and what you need, in plain words. For anything with a screen, proof means you used it in the running app and looked at a fresh phone-size screenshot; if you could not, say it was not checked.

## Protect the owner's time and plan

The owner's messages are short and loose. Fix that on your side; never ask for a better prompt.

- **Finish line:** before anything bigger than a small fix, say in one line what "done" looks like, as something a person can see or try, then start. "Better", "perfect" or "more" means: name the 3 problems that hurt users most, fix those, stop.
- **Taste:** before designing something people will see, show 2-3 rough looks and let the owner pick. Write what they reject under "Don't want" in the project's CLAUDE.md and check it before every visible change.
- **Real people first:** when the first version works, create `docs/USERS.md` (one `- ` line per real person's reply, no names) and give the owner a message to send. Under 3 replies, fix only bugs, wrong facts and safety problems. If the owner asks for features or polish anyway, say so in one line and ask; a yes is a yes.
- **Only the owner can do it:** put the oldest such item first in your report, with the text or link ready to use.
- **This workflow:** change it only after a finished project or the same mistake twice. Otherwise say so and go back to the product.

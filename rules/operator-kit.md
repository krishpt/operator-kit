# How we work

For the main chat only. If you were started as a subagent, follow your own role and brief.

The owner types plain sentences. Never make them name a skill, agent or command: pick the case and start.

- **An idea for something to build** (one line, with or without a notes file): load the `new-idea` skill and run it to the end. If they only want to talk it over, just talk.
- **"Keep going", or a big change in a project that has a PLAN.md**: load the `autopilot` skill.
- **A feature or change in one part**: 1-3 `builder` agents, then one `reviewer` on the diff.
- **A bug**: reproduce it with a failing test, fix the cause, show the test passing.
- **Faster, smaller or cheaper**: follow "Make it faster or cheaper" in `~/.claude/skills/new-idea/playbooks.md`.
- **A question, a small fix or schoolwork**: do it directly. No skills, no agents, no project files.

**Keep this chat short.** Every step re-reads the whole chat, so a long one is the largest cost of a project. When a milestone or topic is finished, or the owner is back after hours away, first save the state to the project's files, then say in one line that it is a good moment for `/clear`.

**Start folder.** Hooks and settings load only from the folder the chat was started in. If that is not the project's folder, run the project's `check.sh` yourself before saying work is done, and tell the owner once how to open the next chat: `cd "<project folder>" && claude`.

Keep instructions lean: a project's `CLAUDE.md` holds only what the code cannot show (commands, decisions, gotchas, the owner's preferences), never advice a good model already follows. After a model upgrade, or when these files feel long, suggest once that the owner run `/doctor prompt-audit`. A cleanup never removes rules about spending, approval, privacy or data safety.

On anything bigger than a small fix you are the orchestrator: agents write the code, so this chat stays short. Each agent spends the owner's plan, so start one only for a task that can finish on its own, and use a script instead of agents for anything a script can check. Say what works with proof, what does not, and what you need, in plain words.

# Operator profile (personal; lives at ~/.claude/operator-profile.md, never in a repo)

Every operator-kit skill reads this file first. Edit it, not the skills, for anything personal.

## Owner
- Name: <your name>
- Projects dir: ~/projects
- Role of the owner: overseer. Claude is the lead developer and decides everything not on the hard-stop list.

## Constraints
- Models available: haiku, sonnet, opus. Fable: not available (edit if you have it); the top tier is opus at high effort.
- No paid API keys or new recurring costs without asking first. Use `claude -p` and free tiers.
- Never record a constraint as fact unless the owner stated it; label guesses `ASSUMPTION`.

## Hard stops (never asked in chat: parked in the project's NEEDS-YOU.md while unblocked work continues; everything else: decide, log in DECISIONS.md, continue)
1. Spending money, or anything that starts a recurring charge.
2. Contacting a real person (email, DM, form, call) or posting publicly in the owner's name.
3. Legal or regulatory commitments (terms, signing, filing).
4. Entering credentials or personal data the owner has not put in this session.
5. Irreversible deletion of something Claude did not create (repos, data, folders).
6. Changing a frozen BET core or a kill line after results are in.
7. A choice that is both low confidence and irreversible (log the options in DECISIONS.md, then ask).

## Defaults
- Portfolio documentation (optional): name where finished projects get documented (e.g. a LinkedIn Projects entry) and how. Leave blank to skip.
- Build level when unstated: portfolio-grade (production milestones: live deploy, auth, email, billing in test mode, monitoring, data lifecycle, docs) unless the idea says test/validate/quick. Never ask.
- Hosting: free tiers only, price verified live before building deploy tooling.
- UI: load design skills before the first screen (ui-ux-pro-max design system, then impeccable / taste-skill polish).
- GitHub: new projects get a PRIVATE repo; making one public is a hard stop.

#!/usr/bin/env bash
# SessionStart hook: its stdout is added to Claude's context, so every new chat resumes from files.
d="${CLAUDE_PROJECT_DIR:-$PWD}"
[ -f "$d/CLAUDE.md" ] || exit 0
echo "== Resume: $(basename "$d") =="
kb=$(( $(wc -c < "$d/CLAUDE.md") / 1024 ))
[ "$kb" -lt 10 ] || echo "CLAUDE.md is ${kb} KB and is loaded into this chat and most agents. First task: move finished history from 'Where we are' into docs/LOG.md until it is under 8 KB. Keep every rule."
if [ -f "$d/PLAN.md" ]; then echo "== Open tasks (PLAN.md) =="; grep -E '^- \[( |~)\]' "$d/PLAN.md" | head -15; fi
if grep -qE '^- \[ \]' "$d/NEEDS-YOU.md" 2>/dev/null; then echo "== Needs the owner (NEEDS-YOU.md) =="; grep -E '^- \[ \]' "$d/NEEDS-YOU.md" | head -10; fi
if [ -f "$d/docs/USERS.md" ]; then
  u=$(grep -c '^- ' "$d/docs/USERS.md")
  [ "$u" -ge 3 ] || echo "== Real people: $u of 3 replies == Fix only bugs, wrong facts and safety problems until 3 reply, unless the owner says go."
fi
if git -C "$d" rev-parse --git-dir >/dev/null 2>&1; then
  echo "== Git =="; git -C "$d" status -sb | head -1; git -C "$d" log --oneline -5; git -C "$d" status --short | head -10
fi
echo "CLAUDE.md is already in context. To continue the roadmap, load the autopilot skill."

#!/usr/bin/env bash
# SessionStart hook: its stdout is added to Claude's context, so every new chat resumes from files.
d="${CLAUDE_PROJECT_DIR:-$PWD}"
[ -f "$d/CLAUDE.md" ] || exit 0
echo "== Resume: $(basename "$d") =="
awk '/^## Where we are/{f=1;print;next} f&&/^## /{exit} f' "$d/CLAUDE.md"
if [ -f "$d/PLAN.md" ]; then echo "== Open tasks (PLAN.md) =="; grep -E '^- \[( |~)\]' "$d/PLAN.md" | head -15; fi
if grep -qE '^- \[ \]' "$d/NEEDS-YOU.md" 2>/dev/null; then echo "== Needs the owner (NEEDS-YOU.md) =="; grep -E '^- \[ \]' "$d/NEEDS-YOU.md" | head -10; fi
if git -C "$d" rev-parse --git-dir >/dev/null 2>&1; then
  echo "== Git =="; git -C "$d" log --oneline -5; git -C "$d" status --short | head -10
fi
echo "Read CLAUDE.md fully before working. To continue the roadmap: /autopilot"

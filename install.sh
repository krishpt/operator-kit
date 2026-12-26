#!/usr/bin/env bash
# Links the kit into ~/.claude so edits in this repo are live and committable (one source of truth).
# Re-run safely: existing links are refreshed; an existing real copy is moved to ~/.claude/backups first.
set -euo pipefail
kit=$(cd "$(dirname "$0")" && pwd -P); c="${CLAUDE_HOME:-$HOME/.claude}"
mkdir -p "$c/skills" "$c/agents" "$c/rules"
backup="$c/backups/operator-kit-$(date +%Y%m%d-%H%M%S)"
link() {
  local src=$1 dst=$2
  if [ "$src" -ef "$dst" ] && [ ! -L "$dst" ]; then return; fi  # repo cloned in place: nothing to link
  if [ -L "$dst" ]; then ln -sfn "$src" "$dst"; return; fi
  if [ -e "$dst" ]; then
    # keep the owner's private LEARNINGS (gitignored in the repo)
    if [ -f "$dst/LEARNINGS.md" ]; then
      if [ ! -f "$src/LEARNINGS.md" ]; then cp "$dst/LEARNINGS.md" "$src/LEARNINGS.md"
      elif ! cmp -s "$dst/LEARNINGS.md" "$src/LEARNINGS.md"; then echo "WARNING: two different LEARNINGS.md; old one kept in $backup/$(basename "$dst")/ - merge by hand"; fi
    fi
    mkdir -p "$backup"; mv "$dst" "$backup/"; echo "backed up $(basename "$dst") -> $backup"
  fi
  ln -s "$src" "$dst"; echo "linked $(basename "$dst")"
}
link "$kit" "$c/operator-kit"
for s in "$kit"/skills/*/; do link "${s%/}" "$c/skills/$(basename "$s")"; done
for a in "$kit"/agents/*.md; do link "$a" "$c/agents/$(basename "$a")"; done
# Copied, not linked, so it always loads. Re-run this script after editing it.
r="$c/rules/operator-kit.md"
if [ -f "$r" ] && ! cmp -s "$kit/rules/operator-kit.md" "$r"; then mkdir -p "$backup"; cp "$r" "$backup/"; fi
cp "$kit/rules/operator-kit.md" "$r"
[ -f "$kit/skills/new-idea/LEARNINGS.md" ] || cp "$kit/templates/LEARNINGS.md" "$kit/skills/new-idea/LEARNINGS.md"
[ -f "$c/operator-profile.md" ] || { cp "$kit/templates/operator-profile.md" "$c/operator-profile.md"; echo "created $c/operator-profile.md - edit it"; }
# Hooks that must work in every project live in the user's settings.json. Only the kit's own entries are touched.
if command -v python3 >/dev/null 2>&1; then
  python3 - "$c/settings.json" "$kit" "$backup" <<'PY'
import json, os, shutil, sys
path, kit, backup = sys.argv[1:]
try: s = json.load(open(path, encoding="utf-8")) if os.path.exists(path) else {}
except ValueError: sys.exit("settings.json is not valid JSON: the kit's hooks were not added. Fix it and re-run install.sh.")
before = json.dumps(s, sort_keys=True); hooks = s.setdefault("hooks", {})
for event, script, matcher in (("UserPromptSubmit", "chat-size.sh", None), ("Stop", "check-ran.sh", None),
                               ("PreToolUse", "delegate.sh", "Edit|Write|MultiEdit|NotebookEdit")):
    ev = hooks.setdefault(event, [])
    for g in ev: g["hooks"] = [h for h in g.get("hooks", []) if "operator-kit/bin/" + script not in h.get("command", "")]
    ev[:] = [g for g in ev if g["hooks"]]
    if os.path.exists(os.path.join(kit, "bin", script)):
        g = {"hooks": [{"type": "command", "command": 'bash "$HOME/.claude/operator-kit/bin/%s" 2>/dev/null || true' % script, "timeout": 20}]}
        ev.append({"matcher": matcher, **g} if matcher else g)
    if not ev: del hooks[event]
if not hooks: del s["hooks"]
if json.dumps(s, sort_keys=True) != before:
    if os.path.exists(path): os.makedirs(backup, exist_ok=True); shutil.copy(path, backup)
    with open(path, "w", encoding="utf-8") as f: f.write(json.dumps(s, indent=2, ensure_ascii=False) + "\n")
    print("hooks on in every project: long-chat reminder, unrun-code check, team hand-off")
PY
else echo "python3 is missing, so the kit's hooks were not added"; fi
mkdir -p "$HOME/.local/bin"; link "$kit/bin/ok-eval" "$HOME/.local/bin/ok-eval"
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "add ~/.local/bin to PATH so skills can call ok-eval";; esac
echo "done. Open a new Claude Code chat and type your idea."

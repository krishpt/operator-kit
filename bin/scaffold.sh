#!/usr/bin/env bash
# Usage: scaffold.sh <slug> [--no-github]   Creates <projects dir>/<slug> from the kit templates.
set -euo pipefail
slug=${1:?usage: scaffold.sh <slug> [--no-github]}
[[ $slug =~ ^[a-z0-9][a-z0-9-]*$ ]] || { echo "slug must be lowercase letters, digits and dashes" >&2; exit 2; }
kit=$(cd "$(dirname "$0")/.." && pwd -P)
root=${OK_PROJECTS_DIR:-$(sed -n 's/^- Projects dir: *//p' "$HOME/.claude/operator-profile.md" 2>/dev/null | head -1)}
root=${root:-$HOME/projects}; root=${root/#\~/$HOME}
dir="$root/$slug"
# An existing folder (e.g. holding IDEA.md from Phase 1) is filled in; files already there are never overwritten.
if [ -e "$dir/.git" ]; then echo "already a git repo, not touching it: $dir" >&2; exit 1; fi
t="$kit/templates"
# Files other than IDEA.md (written by /new-idea Phase 1) mean an existing folder: commit only kit files, never push.
preexisting=$([ -d "$dir" ] && [ -n "$(ls -A "$dir" | grep -vx IDEA.md)" ] && echo 1 || true)
mkdir -p "$dir/docs" "$dir/.claude" "$dir/.github/workflows"
put() { [ -e "$2" ] || cp "$1" "$2"; }
[ -e "$dir/CLAUDE.md" ] || sed "s/<project>/$slug/g" "$t/CLAUDE.project.md" > "$dir/CLAUDE.md"
for f in BET.md IDEA.md PLAN.md DECISIONS.md NEEDS-YOU.md; do put "$t/$f" "$dir/$f"; done
put "$t/ROADMAP.md" "$dir/docs/ROADMAP.md"
put "$t/settings.project.json" "$dir/.claude/settings.json"
put "$t/ci.yml" "$dir/.github/workflows/ci.yml"
put "$t/gitignore" "$dir/.gitignore"
grep -qxF '.env*' "$dir/.gitignore" || printf '.env*\n!.env.example\n' >> "$dir/.gitignore"
git -C "$dir" init -q -b main
if [ -n "$preexisting" ]; then
  git -C "$dir" add CLAUDE.md BET.md IDEA.md PLAN.md DECISIONS.md NEEDS-YOU.md docs/ROADMAP.md .claude/settings.json .github/workflows/ci.yml .gitignore
else git -C "$dir" add -A; fi
id=(); git -C "$dir" config user.email >/dev/null || id=(-c user.name=operator-kit -c user.email=operator-kit@localhost)
git -C "$dir" "${id[@]+"${id[@]}"}" commit -qm "chore: scaffold $slug with operator-kit"
if [ -n "$preexisting" ]; then
  echo "folder had other files: only kit files were committed; review the rest, add what belongs, then: gh repo create $slug --private --source \"$dir\" --push" >&2
elif [ "${2:-}" != "--no-github" ] && command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
  if (cd "$dir" && gh repo create "$slug" --private --source . --push >/dev/null 2>&1); then
    echo "repo: $(cd "$dir" && gh repo view --json url -q .url)"
  else echo "github: repo create failed (name taken?); local repo is fine" >&2; fi
fi
echo "$dir"

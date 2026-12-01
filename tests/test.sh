#!/usr/bin/env bash
# Offline tests: install into a fake home, scaffold a project, run the resume hook and ok-eval (stub backend).
set -euo pipefail
kit=$(cd "$(dirname "$0")/.." && pwd -P)
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
fail() { echo "FAIL: $*"; exit 1; }

# install: links, backup of a pre-existing copy, LEARNINGS preserved
mkdir -p "$t/c/skills/new-idea"; echo "old" > "$t/c/skills/new-idea/SKILL.md"; echo "lesson-x" > "$t/c/skills/new-idea/LEARNINGS.md"
cp -R "$kit" "$t/kit"; rm -f "$t/kit/skills/new-idea/LEARNINGS.md"
CLAUDE_HOME="$t/c" HOME="$t" bash "$t/kit/install.sh" >/dev/null
[ -L "$t/c/skills/autopilot" ] || fail "autopilot not linked"
[ -L "$t/c/agents/builder.md" ] || fail "builder agent not linked"
grep -q lesson-x "$t/c/skills/new-idea/LEARNINGS.md" || fail "LEARNINGS lost on install"
ls "$t/c/backups"/operator-kit-*/new-idea/SKILL.md >/dev/null || fail "old copy not backed up"
[ -f "$t/c/operator-profile.md" ] || fail "profile not created"
CLAUDE_HOME="$t/c" HOME="$t" bash "$t/kit/install.sh" >/dev/null || fail "re-install not idempotent"

# scaffold: refuses bad slugs and existing dirs, creates the full skeleton
OK_PROJECTS_DIR="$t/p" HOME="$t" bash "$kit/bin/scaffold.sh" "Bad Slug" --no-github 2>/dev/null && fail "bad slug accepted"
mkdir -p "$t/p/demo-app"; echo "my idea" > "$t/p/demo-app/IDEA.md"
d=$(OK_PROJECTS_DIR="$t/p" HOME="$t" bash "$kit/bin/scaffold.sh" demo-app --no-github | tail -1)
grep -q "my idea" "$d/IDEA.md" || fail "scaffold overwrote an existing IDEA.md"
grep -qxF '.env*' "$d/.gitignore" || fail ".env not ignored"
[ -z "$(git -C "$d" status --short)" ] || fail "IDEA-only folder left untracked files"
mkdir -p "$t/p/old"; echo secret > "$t/p/old/creds.json"
OK_PROJECTS_DIR="$t/p" HOME="$t" bash "$kit/bin/scaffold.sh" old --no-github 2>/dev/null >/dev/null
git -C "$t/p/old" ls-files | grep -q creds.json && fail "committed a preexisting file"
# repo cloned in place at ~/.claude/operator-kit must not be moved into backups
mkdir -p "$t/c2"; cp -R "$kit" "$t/c2/operator-kit"
CLAUDE_HOME="$t/c2" HOME="$t" bash "$t/c2/operator-kit/install.sh" >/dev/null
[ -d "$t/c2/operator-kit/skills" ] && [ ! -L "$t/c2/operator-kit" ] || fail "in-place clone was moved"
[ -f "$t/c2/skills/autopilot/SKILL.md" ] || fail "skill link dangling after in-place install"
for f in CLAUDE.md BET.md IDEA.md PLAN.md DECISIONS.md docs/ROADMAP.md .claude/settings.json .github/workflows/ci.yml .gitignore; do
  [ -f "$d/$f" ] || fail "scaffold missing $f"; done
grep -q "# demo-app:" "$d/CLAUDE.md" || fail "slug not substituted"
python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$d/.claude/settings.json" || fail "settings.json invalid"
[ "$(git -C "$d" log --oneline | wc -l | tr -d ' ')" = 1 ] || fail "no initial commit"
OK_PROJECTS_DIR="$t/p" HOME="$t" bash "$kit/bin/scaffold.sh" demo-app --no-github 2>/dev/null && fail "re-scaffolded an existing git repo"

# resume hook prints Where we are + open tasks
echo "- [ ] T1 | do x | Touches: a | Depends: - | Check: true | Agent: builder" >> "$d/PLAN.md"
out=$(CLAUDE_PROJECT_DIR="$d" bash "$kit/bin/session-start.sh")
grep -q "Where we are" <<<"$out" || fail "hook missing Where we are"
grep -q "T1 | do x" <<<"$out" || fail "hook missing open task"
grep -q "## Rules" <<<"$out" && fail "hook printed past Where we are"
[ -z "$(CLAUDE_PROJECT_DIR="$t" bash "$kit/bin/session-start.sh")" ] || fail "hook noisy outside a project"

# ok-eval (stub): 3 criteria, stub passes 1st and 3rd -> 0.667; INCOMPLETE on bad cases
cd "$t"; printf 'Do: {input}\n' > g.md; printf -- '- a\n- b\n- c\n' > r.md
printf '{"id":"1","input":"x"}\n{"id":"2","input":"y"}\n{"id":"3","input":"z"}\n' > c.jsonl
res=$(OK_EVAL_FAKE=1 python3 "$kit/bin/ok-eval" --prompt g.md --cases c.jsonl --rubric r.md --n 2 --out ev 2>/dev/null)
python3 -c "import json,sys; r=json.loads(sys.argv[1]); assert r['runs']==6 and r['mean']==0.667 and r['pass_rate']==0.0, r" "$res" || fail "ok-eval read wrong: $res"
printf '{"input":"no id"}\n' > bad.jsonl
OK_EVAL_FAKE=1 python3 "$kit/bin/ok-eval" --prompt g.md --cases bad.jsonl --rubric r.md 2>/dev/null && fail "ok-eval accepted case without id"
echo "all tests passed"

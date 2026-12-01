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
# relay: plist written + valid, tick runs claude with the allowlist, honors lock/STOP/DONE, never steals a lock
export OK_LAUNCH_DIR="$t/la" OK_RELAY_CONF="$t/rc" OK_NO_NOTIFY=1 OK_RELAY_HEARTBEAT=1
mkdir -p "$t/bin"; cat > "$t/bin/claude" <<STUB
#!/bin/bash
echo "\$@" > "$t/claude-args"
[ -f "$t/stub-sleep" ] && sleep 2
[ -f "$t/stub-done" ] && printf 'all milestones shipped\nROADMAP DONE\n\n'
[ -f "$t/stub-notdone" ] && echo "M2 next, not ROADMAP DONE"
exit 0
STUB
chmod +x "$t/bin/claude"; export PATH="$t/bin:$PATH"
bash "$kit/bin/relay.sh" start "$d" >/dev/null
pl=$(ls "$t/la"/com.operatorkit.demo-app.*.plist) || fail "relay plist not written"
plutil -lint "$pl" >/dev/null || fail "relay plist invalid"
ls "$t/rc"/*/tools.txt >/dev/null || fail "allowlist not stored outside the project"
OK_RELAY_INTERVAL=abc bash "$kit/bin/relay.sh" start "$d" 2>/dev/null && fail "bad interval accepted"
echo interactive > "$d/.operator/lock"; bash "$kit/bin/relay.sh" tick "$d" | grep -q "skip: lock held" || fail "relay ran beside an interactive session"
rm "$d/.operator/lock"; bash "$kit/bin/relay.sh" tick "$d" >/dev/null
grep -q -- "--allowedTools Read,Edit" "$t/claude-args" || fail "relay did not pass the allowlist"
grep -q -- "--setting-sources user" "$t/claude-args" || fail "relay loads project settings"
grep -q -- "Write(.operator/\*\*)" "$t/claude-args" || fail "relay lets a run edit its own state"
grep -q -- "Write(~/.claude/\*\*)" "$t/claude-args" || fail "relay lets a run edit its allowlist or user settings"
grep -q "git push origin:\*" "$t/rc"/*/tools.txt && fail "prefix push allowed"
grep -q -- "dangerously" "$t/claude-args" && fail "relay skipped permissions"
[ -f "$d/.operator/lock" ] && fail "relay left its lock"
# an interactive session taking the lock mid-run keeps it
touch "$t/stub-sleep"; bash "$kit/bin/relay.sh" tick "$d" >/dev/null & tp=$!
sleep 1; echo interactive > "$d/.operator/lock"; wait $tp; rm -f "$t/stub-sleep"
[ "$(cat "$d/.operator/lock" 2>/dev/null)" = interactive ] || fail "relay deleted an interactive lock"
rm "$d/.operator/lock"
# yield kills a running relay run and frees the lock
touch "$t/stub-sleep"; bash "$kit/bin/relay.sh" tick "$d" >/dev/null & tp=$!
sleep 1; bash "$kit/bin/relay.sh" yield "$d" | grep -q "stopped relay run" || fail "yield found no relay run"
wait $tp || true; rm -f "$t/stub-sleep"; [ -f "$d/.operator/lock" ] && fail "lock left after yield"
# prose mentioning the marker must not end the relay
touch "$t/stub-notdone"; bash "$kit/bin/relay.sh" tick "$d" >/dev/null; rm -f "$t/stub-notdone"
[ -f "$d/.operator/DONE" ] && fail "prose mention ended the relay"
# a stale relay lock naming a non-claude pid is cleared, not killed
echo "relay $$" > "$d/.operator/lock"; bash "$kit/bin/relay.sh" yield "$d" | grep -q "stale" || fail "yield would kill a non-claude pid"
# missing allowlist: tick fails without leaving a lock
mv "$t/rc" "$t/rc.bak"; bash "$kit/bin/relay.sh" tick "$d" 2>/dev/null && fail "tick ran without allowlist"
[ -f "$d/.operator/lock" ] && fail "lock left after failed tick"; mv "$t/rc.bak" "$t/rc"
# ROADMAP DONE in the output -> DONE marker -> next tick removes the relay
touch "$t/stub-done"; bash "$kit/bin/relay.sh" tick "$d" >/dev/null; rm -f "$t/stub-done"
[ -f "$d/.operator/DONE" ] || fail "ROADMAP DONE not detected"
bash "$kit/bin/relay.sh" tick "$d" >/dev/null
ls "$t/la"/*.plist >/dev/null 2>&1 && fail "relay not removed after DONE"
grep -q "operator/" "$d/.gitignore" || fail ".operator not gitignored"
echo "all tests passed"

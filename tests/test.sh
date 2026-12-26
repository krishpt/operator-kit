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
[ -L "$t/c/agents/builder.md" ] && [ -L "$t/c/agents/area-lead.md" ] || fail "agents not linked"
[ -f "$t/c/rules/operator-kit.md" ] && [ ! -L "$t/c/rules/operator-kit.md" ] || fail "always-on rules not copied"
grep -q lesson-x "$t/c/skills/new-idea/LEARNINGS.md" || fail "LEARNINGS lost on install"
ls "$t/c/backups"/operator-kit-*/new-idea/SKILL.md >/dev/null || fail "old copy not backed up"
[ -f "$t/c/operator-profile.md" ] || fail "profile not created"
CLAUDE_HOME="$t/c" HOME="$t" bash "$t/kit/install.sh" >/dev/null || fail "re-install not idempotent"
# user-level hooks: added once, other settings and hooks kept, re-run changes nothing
hs="$t/c/settings.json"; for h in chat-size check-ran delegate; do [ "$(grep -c "bin/$h.sh" "$hs")" = 1 ] || fail "hook $h not added once"; done
echo '{"keep": "caf\u00e9", "hooks": {"Stop": [{"hooks": [{"type": "command", "command": "mine"}]}]}}' > "$hs"
CLAUDE_HOME="$t/c" HOME="$t" bash "$t/kit/install.sh" >/dev/null; cp "$hs" "$t/hs1"; CLAUDE_HOME="$t/c" HOME="$t" bash "$t/kit/install.sh" >/dev/null
cmp -s "$hs" "$t/hs1" || fail "re-install changed settings.json"; grep -q '"mine"' "$hs" && grep -q "café" "$hs" && grep -q "bin/delegate.sh" "$hs" || fail "install lost the owner's settings"
echo '{broken' > "$hs"; CLAUDE_HOME="$t/c" HOME="$t" bash "$t/kit/install.sh" >/dev/null 2>&1 && fail "broken settings.json not reported"; [ "$(cat "$hs")" = "{broken" ] || fail "broken settings.json overwritten"; echo '{}' > "$hs"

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
grep -q "Milestone: M1" <<<"$out" && fail "hook repeats CLAUDE.md, which is already loaded"
grep -q "is loaded into this chat" <<<"$out" && fail "size warning on a small CLAUDE.md"
cp "$d/CLAUDE.md" "$t/claude.bak"; head -c 12000 /dev/zero | tr '\0' 'x' >> "$d/CLAUDE.md"
out2=$(CLAUDE_PROJECT_DIR="$d" bash "$kit/bin/session-start.sh"); grep -q "docs/LOG.md" <<<"$out2" || fail "no warning on a bloated CLAUDE.md"
cp "$t/claude.bak" "$d/CLAUDE.md"
grep -q "T1 | do x" <<<"$out" || fail "hook missing open task"
[ -z "$(CLAUDE_PROJECT_DIR="$t" bash "$kit/bin/session-start.sh")" ] || fail "hook noisy outside a project"

# check-done: silent without check.sh, blocks 3 times on failure, then tells the owner; skips while agents run or nothing changed
cd_() { echo "$1" | CLAUDE_PROJECT_DIR="$d" bash "$kit/bin/check-done.sh" 2>"$t/err"; }
cd_ '{}' || fail "check-done blocked without check.sh"
printf 'echo run >> "%s/runs"\n[ -f ok ] || { echo "No such file"; exit 1; }\n' "$t" > "$d/check.sh"
cd_ '{"background_tasks":[{"type":"subagent"}]}' || fail "check-done blocked while agents work"
for i in 1 2 3; do rc=0; o=$(cd_ '{}') || rc=$?; [ $rc = 2 ] && [ -n "$o" ] || fail "failing check did not block (try $i)"; done
cd_ '{}' | grep -q "not finished" || fail "check-done never gives up"
touch "$d/ok"; cd_ '{}' || fail "passing check blocked"; n=$(wc -l < "$t/runs"); cd_ '{}'; [ "$(wc -l < "$t/runs")" = "$n" ] || fail "check re-ran with nothing changed"
rm "$d/ok" "$d/check.sh"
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
[ -f "$t/stub-idle" ] && { echo note >> PLAN.md; echo "NOTHING TO DO"; }
[ -f "$t/stub-fail" ] && { echo "hit your 5-hour limit"; exit 1; }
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
grep -q -- "Edit(.operator/\*\*)" "$t/claude-args" || fail "relay lets a run edit its own state"
grep -q -- "Edit(~/.claude/\*\*)" "$t/claude-args" || fail "relay lets a run edit its allowlist or user settings"
grep -q "git push origin:\*" "$t/rc"/*/tools.txt && fail "prefix push allowed"
grep -q -- "dangerously" "$t/claude-args" && fail "relay skipped permissions"
[ -f "$d/.operator/lock" ] && fail "relay left its lock"
# nothing changed since a run that did nothing: skip without starting claude; wake when the owner answers
rm -f "$t/claude-args"; bash "$kit/bin/relay.sh" tick "$d" | grep -q "skip: nothing changed" || fail "relay paid for a run with nothing to do"
[ -f "$t/claude-args" ] && fail "idle tick started claude"; [ -f "$d/.operator/lock" ] && fail "idle tick left its lock"
echo "answer: yes" >> "$d/NEEDS-YOU.md"; bash "$kit/bin/relay.sh" tick "$d" >/dev/null; [ -f "$t/claude-args" ] || fail "relay slept through an owner answer"
rm -f "$d/.operator/IDLE" "$t/claude-args"; touch "$t/stub-idle"; bash "$kit/bin/relay.sh" tick "$d" >/dev/null; rm -f "$t/stub-idle"
[ -f "$d/.operator/IDLE" ] || fail "NOTHING TO DO not recorded"
touch -t 202001010000 "$d/.operator/IDLE"; rm -f "$t/claude-args"; touch "$t/stub-fail"; bash "$kit/bin/relay.sh" tick "$d" >/dev/null || true; rm -f "$t/stub-fail"
[ -f "$t/claude-args" ] || fail "relay never wakes after a week"; [ -f "$d/.operator/IDLE" ] && fail "a usage-limit failure was recorded as idle"
# pulls commits pushed from elsewhere before it runs; a conflict is left untouched
git -C "$d" add -A; git -C "$d" -c user.name=t -c user.email=t@t commit -qm wip; git init -q --bare "$t/o.git"; git -C "$d" remote add origin "$t/o.git"; git -C "$d" push -qu origin main
git clone -q -b main "$t/o.git" "$t/other"; echo hi > "$t/other/new.txt"; git -C "$t/other" add -A; git -C "$t/other" -c user.name=t -c user.email=t@t commit -qm remote; git -C "$t/other" push -q
bash "$kit/bin/relay.sh" tick "$d" >/dev/null; [ -f "$d/new.txt" ] || fail "relay did not pull"
git -C "$d" config user.name t; git -C "$d" config user.email t@t
echo A > "$t/other/new.txt"; git -C "$t/other" -c user.name=t -c user.email=t@t commit -qam A; git -C "$t/other" push -q
echo B > "$d/new.txt"; git -C "$d" commit -qam B; out2=$(bash "$kit/bin/relay.sh" tick "$d"); grep -q "sync: conflict" <<<"$out2" || fail "conflict not reported"
[ "$(cat "$d/new.txt")" = B ] && [ -z "$(git -C "$d" status --porcelain)" ] || fail "conflict damaged the working tree"
# an interactive session taking the lock mid-run keeps it
awake() { rm -f "$d/.operator/IDLE"; }
awake; touch "$t/stub-sleep"; bash "$kit/bin/relay.sh" tick "$d" >/dev/null & tp=$!
sleep 1; echo interactive > "$d/.operator/lock"; wait $tp; rm -f "$t/stub-sleep"
[ "$(cat "$d/.operator/lock" 2>/dev/null)" = interactive ] || fail "relay deleted an interactive lock"
rm "$d/.operator/lock"
# yield kills a running relay run and frees the lock
awake; touch "$t/stub-sleep"; bash "$kit/bin/relay.sh" tick "$d" >/dev/null & tp=$!
sleep 1; bash "$kit/bin/relay.sh" yield "$d" | grep -q "stopped relay run" || fail "yield found no relay run"
wait $tp || true; rm -f "$t/stub-sleep"; [ -f "$d/.operator/lock" ] && fail "lock left after yield"
# prose mentioning the marker must not end the relay
awake; touch "$t/stub-notdone"; bash "$kit/bin/relay.sh" tick "$d" >/dev/null; rm -f "$t/stub-notdone"
[ -f "$d/.operator/DONE" ] && fail "prose mention ended the relay"
# a stale relay lock naming a non-claude pid is cleared, not killed
echo "relay $$" > "$d/.operator/lock"; bash "$kit/bin/relay.sh" yield "$d" | grep -q "stale" || fail "yield would kill a non-claude pid"
# missing allowlist: tick fails without leaving a lock
mv "$t/rc" "$t/rc.bak"; bash "$kit/bin/relay.sh" tick "$d" 2>/dev/null && fail "tick ran without allowlist"
[ -f "$d/.operator/lock" ] && fail "lock left after failed tick"; mv "$t/rc.bak" "$t/rc"
# ROADMAP DONE in the output -> DONE marker -> next tick removes the relay
awake; touch "$t/stub-done"; bash "$kit/bin/relay.sh" tick "$d" >/dev/null; rm -f "$t/stub-done"
[ -f "$d/.operator/DONE" ] || fail "ROADMAP DONE not detected"
bash "$kit/bin/relay.sh" tick "$d" >/dev/null
ls "$t/la"/*.plist >/dev/null 2>&1 && fail "relay not removed after DONE"
grep -q "operator/" "$d/.gitignore" || fail ".operator not gitignored"
# long-chat reminder: counts the last real usage entry, ignores the empty one left by a usage-limit error, silent after compaction
cs() { echo "{\"transcript_path\":\"$1\"}" | TMPDIR="$t" bash "$kit/bin/chat-size.sh"; }
big='{"message":{"usage":{"input_tokens":2,"cache_creation_input_tokens":2000,"cache_read_input_tokens":168000,"output_tokens":9}}}'
none='{"message":{"usage":{"output_tokens_details":null,"input_tokens":0,"cache_creation_input_tokens":0,"cache_read_input_tokens":0}}}'
printf '%s\n%s\n' "$big" "$none" > "$t/long chat.jsonl"; cs "$t/long chat.jsonl" | grep "170K" >/dev/null || fail "long chat not flagged"
[ -z "$(cs "$t/long chat.jsonl")" ] || fail "long-chat reminder repeats"
printf '%s\n%s\n' "$big" '{"subtype":"compact_boundary"}' > "$t/compacted.jsonl"; [ -z "$(cs "$t/compacted.jsonl")" ] || fail "compacted chat flagged"
{ printf '\200\201 broken start\n'; echo "$big"; } > "$t/cut.jsonl"; cs "$t/cut.jsonl" | grep "170K" >/dev/null || fail "log cut mid-character not read"
# tester gate shows until 3 real people replied
mkdir -p "$d/docs"; printf -- '- a\n- b\n' > "$d/docs/USERS.md"; CLAUDE_PROJECT_DIR="$d" bash "$kit/bin/session-start.sh" | grep "2 of 3" >/dev/null || fail "tester gate missing"
echo "- c" >> "$d/docs/USERS.md"; CLAUDE_PROJECT_DIR="$d" bash "$kit/bin/session-start.sh" | grep "Real people" >/dev/null && fail "tester gate stuck"; rm "$d/docs/USERS.md"
# check-ran: code that was changed but never run is sent back, once per edit and 3 times at most
E() { echo "{\"message\":{\"content\":[{\"type\":\"tool_use\",\"id\":\"$1\",\"name\":\"Edit\",\"input\":{\"file_path\":\"/p/$2\"}}]}}"; }
U() { echo "{\"message\":{\"content\":[{\"type\":\"tool_use\",\"id\":\"u\",\"name\":\"$1\",\"input\":{\"$2\":\"$3\"}}]}}"; }
cr() { echo "{\"transcript_path\":\"$t/cr.jsonl\"${1:-}}" | TMPDIR="$t" bash "$kit/bin/check-ran.sh"; }
E e1 app.tsx > "$t/cr.jsonl"; cr | grep '"block"' >/dev/null || fail "unrun code accepted"; [ -z "$(cr)" ] || fail "same edit sent back twice"
for i in 2 3; do E e$i app.tsx >> "$t/cr.jsonl"; cr | grep '"block"' >/dev/null || fail "edit $i accepted unrun"; done
E e4 app.tsx >> "$t/cr.jsonl"; [ -z "$(cr)" ] || fail "no 3-round cap"
U Bash command "npm test" >> "$t/cr.jsonl"; [ -z "$(cr)" ] || fail "code that was run got sent back"
E e5 app.tsx >> "$t/cr.jsonl"; [ -z "$(cr ',"background_tasks":[{"type":"subagent"}]')" ] || fail "sent back while helpers were working"; cr | grep '"block"' >/dev/null || fail "cap not reset by a check"
U Agent subagent_type reviewer >> "$t/cr.jsonl"; [ -z "$(cr)" ] || fail "reviewed work sent back"
U Agent subagent_type builder >> "$t/cr.jsonl"; cr | grep "builder" >/dev/null || fail "unreviewed builder work accepted"
E d1 notes.md > "$t/cr.jsonl"; U Bash command "git status" >> "$t/cr.jsonl"; [ -z "$(cr)" ] || fail "a text file was treated as code"
E e6 app.py > "$t/cr.jsonl"; U Bash command "git commit -m x" >> "$t/cr.jsonl"; cr | grep "app.py" >/dev/null || fail "a commit counted as a check"
# delegate: the main chat hands off after 3 code files; helpers and text files are free; a new request resets; never a dead end
dg() { echo "{\"session_id\":\"s1\",\"prompt_id\":\"$1\",\"tool_input\":{\"file_path\":\"/p/$2\"}${3:-}}" | TMPDIR="$t" bash "$kit/bin/delegate.sh"; }
for i in 1 2 3; do [ -z "$(dg p1 f$i.tsx)" ] || fail "main chat stopped too early"; done
[ -z "$(dg p1 f1.tsx)" ] || fail "re-editing a file counted twice"; [ -z "$(dg p1 notes.md)" ] || fail "a text file counted as code"
[ -z "$(dg p1 f4.tsx ',"agent_id":"a1","agent_type":"builder"')" ] || fail "a helper was stopped"
dg p1 f4.tsx | grep '"deny"' >/dev/null || fail "main chat was not told to hand off"
dg p1 f4.tsx >/dev/null; dg p1 f4.tsx >/dev/null; [ -z "$(dg p1 f4.tsx)" ] || fail "delegate never lets go"
[ -z "$(dg p2 f9.tsx)" ] || fail "a new request did not reset the count"
# slop-check: flags a page full of signs, passes a plain one
mkdir -p "$t/bad" "$t/plain"
echo '<p class="eyebrow">New</p><h1>Taxes. No guessing.</h1><div class="ticker"></div><span>01</span>' > "$t/bad/i.html"
printf 'body { background: #ffffff }\n' > "$t/plain/a.css"; echo '<h1>Save money on property taxes</h1>' > "$t/plain/i.html"
bash "$kit/bin/slop-check.sh" "$t/bad" >/dev/null && fail "AI-looking page passed"; bash "$kit/bin/slop-check.sh" "$t/plain" >/dev/null || fail "plain page flagged"
echo "all tests passed"

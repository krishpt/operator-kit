#!/usr/bin/env bash
# relay.sh start|stop|status|tick|yield <project dir>
# start: installs a LaunchAgent that runs `tick` every OK_RELAY_INTERVAL seconds (default 7200).
# tick:  resumes /autopilot headlessly unless the project is done, stopped, or another run holds the lock.
#        After a run that found nothing to do, skips WITHOUT starting Claude until the project changes (or 7 days pass).
# yield: an interactive session takes over: kills a running relay run and frees the lock.
set -euo pipefail
cmd=${1:?usage: relay.sh start|stop|status|tick|yield <project dir>}
dir=$(cd "${2:?project dir}" && pwd -P)
hash=$(printf '%s' "$dir" | shasum | cut -c1-6)
label="com.operatorkit.$(basename "$dir" | tr -c 'a-zA-Z0-9-\n' '-').$hash"
plist="${OK_LAUNCH_DIR:-$HOME/Library/LaunchAgents}/$label.plist"
# The tool allowlist lives OUTSIDE the project so an unattended run cannot widen its own permissions.
conf="${OK_RELAY_CONF:-$HOME/.claude/operator-relay}/$label"
op="$dir/.operator"; lock="$op/lock"
kitbin=$(cd "$(dirname "$0")" && pwd -P); self="$kitbin/relay.sh"
x() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' <<<"$1"; }  # XML-escape for the plist
notify() { [ -z "${OK_NO_NOTIFY:-}" ] && command -v osascript >/dev/null && osascript -e "display notification \"$1\" with title \"operator-kit: $(basename "$dir")\"" >/dev/null 2>&1 || true; }
ts() { date '+%Y-%m-%d %H:%M:%S'; }
unload() {  # plist first, so it is gone even if bootout kills the calling tick
  rm -f "$plist"
  if [ -z "${OK_LAUNCH_DIR:-}" ]; then launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true; fi
}
mkdir -p "$op/runs"
# What a run would act on: owner answers, tasks, roadmap, commits, uncommitted work. Same state = same (empty) result.
state() { (set +e; cd "$dir" && { cat NEEDS-YOU.md PLAN.md docs/ROADMAP.md BET.md; git rev-parse HEAD '@{u}'; git status --porcelain; git diff HEAD; } 2>/dev/null | shasum | cut -d' ' -f1) || true; }
# Bring in commits pushed from elsewhere, so a run never strands its work behind a rejected push.
sync_repo() {
  [ -z "$(git -C "$dir" status --porcelain 2>/dev/null)" ] || return 0
  git -C "$dir" rev-parse '@{u}' >/dev/null 2>&1 || return 0
  GIT_TERMINAL_PROMPT=0 git -C "$dir" fetch -q 2>/dev/null || return 0
  git -C "$dir" rebase -q '@{u}' >/dev/null 2>&1 || { git -C "$dir" rebase --abort 2>/dev/null || true; echo "$(ts) sync: conflict with origin, left as is"; }
}

case "$cmd" in
start)
  [ -f "$dir/CLAUDE.md" ] || { echo "not an operator-kit project (no CLAUDE.md): $dir" >&2; exit 1; }
  claude_bin=$(command -v claude) || { echo "claude not on PATH" >&2; exit 1; }
  interval=${OK_RELAY_INTERVAL:-7200}
  [[ $interval =~ ^[0-9]+$ ]] && [ "$interval" -ge 600 ] || { echo "OK_RELAY_INTERVAL must be an integer >= 600" >&2; exit 2; }
  mkdir -p "$conf" "$(dirname "$plist")"
  [ -f "$conf/tools.txt" ] || cp "$kitbin/../templates/unattended-tools.txt" "$conf/tools.txt"
  rm -f "$op/STOP" "$op/DONE" "$op/IDLE"
  cat > "$plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$label</string>
  <key>ProgramArguments</key><array><string>/bin/bash</string><string>$(x "$self")</string><string>tick</string><string>$(x "$dir")</string></array>
  <key>EnvironmentVariables</key><dict><key>PATH</key><string>$(x "$(dirname "$claude_bin"):/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$HOME/.local/bin")</string></dict>
  <key>StartInterval</key><integer>$interval</integer>
  <key>StandardOutPath</key><string>$(x "$op/relay.log")</string>
  <key>StandardErrorPath</key><string>$(x "$op/relay.log")</string>
</dict></plist>
PL
  if [ -n "${OK_LAUNCH_DIR:-}" ]; then echo "wrote $plist (not loaded: test dir)"; exit 0; fi
  launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$plist" 2>/dev/null || { sleep 1; launchctl bootstrap "gui/$(id -u)" "$plist"; }
  echo "relay on: every ${interval}s. Stop: bash \"$self\" stop \"$dir\"  (allowlist: $conf/tools.txt)";;
stop)
  touch "$op/STOP"; unload; "$self" yield "$dir" >/dev/null; echo "relay off: $label";;
status)
  if [ -f "$plist" ]; then echo "on ($label)"; else echo "off"; fi
  if [ -f "$lock" ]; then echo "lock: $(cat "$lock")"; fi
  if [ -f "$op/IDLE" ]; then echo "idle: nothing to do until the project changes"; fi
  tail -3 "$op/relay.log" 2>/dev/null || true;;
yield)
  # Kill only a live claude process recorded by the relay (a stale lock may name a reused pid).
  if [ -f "$lock" ] && read -r who pid < "$lock" && [ "$who" = relay ]; then
    if ps -p "$pid" -o command= 2>/dev/null | grep -q claude; then kill "$pid" 2>/dev/null || true; echo "stopped relay run $pid"
    else echo "stale relay lock cleared"; fi
    rm -f "$lock"
  else echo "no relay run active"; fi;;
tick)
  if [ -f "$op/STOP" ] || [ -f "$op/DONE" ]; then
    echo "$(ts) done/stopped; removing relay"; [ -f "$op/DONE" ] && notify "Roadmap complete."
    unload; exit 0; fi
  tools=$(grep -vE '^[[:space:]]*(#|$)' "$conf/tools.txt" 2>/dev/null | paste -sd, - || true)
  [ -n "$tools" ] || { echo "$(ts) no allowlist at $conf/tools.txt; run relay.sh start again" >&2; exit 1; }
  deny="Edit(.claude/**),Edit(.operator/**),Edit(~/.claude/**),Edit(~/Library/**),Bash(git push --force:*),Bash(git push -f:*),Bash(git push --delete:*)"
  # Check-and-take the lock under a mutex so two deciders cannot both take over a stale lock.
  mkdir "$op/lock.mutex" 2>/dev/null || { echo "$(ts) skip: another tick is deciding"; exit 0; }
  trap 'rmdir "$op/lock.mutex" 2>/dev/null || true' EXIT
  # A lock touched in the last 90 minutes belongs to a live run (interactive or relay); stale ones are taken over.
  if [ -f "$lock" ] && [ -n "$(find "$lock" -mmin -90 2>/dev/null)" ]; then echo "$(ts) skip: lock held ($(cat "$lock"))"; exit 0; fi
  echo "relay $$" > "$lock"
  rmdir "$op/lock.mutex"; trap - EXIT
  sync_repo
  [ "$(cat "$lock" 2>/dev/null)" = "relay $$" ] || { echo "$(ts) skip: another session took over"; exit 0; }
  if [ -n "$(find "$op/IDLE" -mtime -7 2>/dev/null)" ] && [ "$(cat "$op/IDLE")" = "$(state)" ]; then
    echo "$(ts) skip: nothing changed since the last empty run"; rm -f "$lock"; exit 0; fi
  rm -f "$op/IDLE"; before=$(state)
  log="$op/runs/$(date +%Y%m%d-%H%M%S).log"
  echo "$(ts) run -> $log"
  awake=(); command -v caffeinate >/dev/null && awake=(caffeinate -i)
  # --setting-sources user: project settings.json allow-rules (which a run could edit) are not loaded.
  (cd "$dir" && exec "${awake[@]+"${awake[@]}"}" claude -p "/autopilot  (unattended relay run: never ask; park every hard stop in NEEDS-YOU.md and continue with unblocked work; the relay manages .operator/, never write there; if the roadmap is complete or the kill line fired, make the very last line of your reply exactly: ROADMAP DONE; if nothing is unblocked, change no files and make the very last line exactly: NOTHING TO DO)" \
     --permission-mode acceptEdits --setting-sources user --allowedTools "$tools" --disallowedTools "$deny" --output-format text) >"$log" 2>&1 &
  cpid=$!
  echo "relay $cpid" > "$lock"
  # Release the lock if this tick dies, but only while it is still ours.
  trap '[ "$(cat "$lock" 2>/dev/null)" = "relay $cpid" ] && rm -f "$lock"' EXIT
  while kill -0 "$cpid" 2>/dev/null; do touch "$lock" 2>/dev/null || true; sleep "${OK_RELAY_HEARTBEAT:-300}" & wait $! || true; done
  set +e; wait "$cpid"; rc=$?; set -e
  echo "$(ts) exit $rc"
  last=$(grep -v '^[[:space:]]*$' "$log" | tail -1 || true)
  if [ "$last" = "ROADMAP DONE" ]; then touch "$op/DONE"; fi
  # A failed run (usage limit, network) is never recorded as idle: it must be retried.
  if [ "$rc" = 0 ]; then after=$(state); if [ "$last" = "NOTHING TO DO" ] || [ "$after" = "$before" ]; then echo "$after" > "$op/IDLE"; fi; fi
  if grep -qE '^- \[ \]' "$dir/NEEDS-YOU.md" 2>/dev/null; then notify "Needs you: see NEEDS-YOU.md"; fi;;
*) echo "unknown command: $cmd" >&2; exit 2;;
esac

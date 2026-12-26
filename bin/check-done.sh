#!/usr/bin/env bash
# Stop hook: Claude cannot end its turn while the project's check.sh fails. No check.sh, or nothing changed = no cost.
input=$(cat)
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null && [ -f check.sh ] || exit 0
# Agents still running: the code is allowed to be half done.
grep -Eq '"type":[[:space:]]*"subagent"' <<<"$input" && exit 0
g=$(git rev-parse --absolute-git-dir 2>/dev/null) || exit 0
now=$({ git rev-parse HEAD; git diff HEAD; git ls-files -o --exclude-standard -z | xargs -0 cksum; } 2>/dev/null | cksum)
[ "$now" = "$(cat "$g/ok-check-passed" 2>/dev/null)" ] && exit 0
if out=$(bash check.sh 2>&1); then echo "$now" > "$g/ok-check-passed"; rm -f "$g/ok-check-fails"; exit 0; fi
n=$(( $(cat "$g/ok-check-fails" 2>/dev/null || echo 0) + 1 ))
if [ "$n" -gt 3 ]; then  # stop spending usage; tell the owner instead
  rm -f "$g/ok-check-fails"; echo '{"systemMessage": "check.sh still fails after 3 fix attempts. This is not finished."}'; exit 0; fi
echo "$n" > "$g/ok-check-fails"
echo "check failed"  # Claude Code ignores a block with empty stdout whose stderr says "No such file"
{ echo "check.sh failed (attempt $n of 3). Fix the cause, never weaken the check. Last lines:"; tail -n 40 <<<"$out"; } >&2
exit 2

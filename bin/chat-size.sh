#!/usr/bin/env bash
# UserPromptSubmit hook: when a chat gets big, remind Claude to split topics. Silent otherwise, at most once per 2 hours.
export LC_ALL=C  # the log is cut mid-character below
f=$(sed -n 's/.*"transcript_path":[[:space:]]*"\([^"]*\)".*/\1/p' | head -1); [ -f "$f" ] || exit 0
# Last real token count. A usage-limit error leaves an all-zero entry; after a compaction the old count is stale.
n=0; for x in $(tail -c 400000 "$f" | grep -aoE '"usage":\{[^}]*|compact_boundary' | grep -v '"input_tokens":0,' | tail -1 | grep -oE '"(cache_creation_|cache_read_)?input_tokens":[0-9]+' | grep -oE '[0-9]+$'); do n=$((n + x)); done
[ "$n" -ge 120000 ] || exit 0
m="${TMPDIR:-/tmp}/ok-chat-$(basename "$f" .jsonl)"; [ -z "$(find "$m" -mmin -120 2>/dev/null)" ] || exit 0; : > "$m"
echo "This chat holds about $((n / 1000))K tokens and every step re-reads them. If the owner's message starts a new topic, or the last task is finished, save state to the project's files, then give the owner /clear and one line to paste after it. If not, carry on and do not mention this."

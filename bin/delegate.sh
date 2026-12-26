#!/usr/bin/env bash
# User-level PreToolUse hook (Edit|Write|MultiEdit|NotebookEdit): the main chat plans and joins, helpers write the code.
# After 3 code files in one request the main chat is told to hand off. Helpers are never stopped. Lets go after 3 refusals.
command -v python3 >/dev/null 2>&1 || exit 0
exec python3 -c '
import json, os, re, sys, tempfile
try: h = json.load(sys.stdin)
except Exception: sys.exit(0)
if h.get("agent_id") or h.get("agent_type"): sys.exit(0)
i = h.get("tool_input") or {}; p = i.get("file_path") or i.get("notebook_path") or ""
if not re.search(r"\.(tsx?|jsx?|mjs|cjs|mts|py|sh|css|scss|html|sql|go|rs|java|kt|swift|vue|svelte|rb|php|c|cc|cpp|h|cs|ipynb)$", p): sys.exit(0)
key = re.sub(r"[^\w-]", "", str(h.get("session_id", "")))
if not key: sys.exit(0)
f = os.path.join(tempfile.gettempdir(), "ok-team-" + key)
try: s = json.load(open(f))
except Exception: s = {}
if s.get("prompt") != h.get("prompt_id"): s = {"prompt": h.get("prompt_id"), "files": [], "no": 0}
if p in s["files"]: sys.exit(0)
if len(s["files"]) < 3 or s["no"] >= 3: s["files"].append(p); json.dump(s, open(f, "w")); sys.exit(0)
s["no"] += 1; json.dump(s, open(f, "w"))
print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny", "permissionDecisionReason":
  "This would be the 4th code file this chat edits for one request. You are the main agent, so hand the rest off. Two or more parts: start one area-lead per part, all in one message, each with its files, goal and check; they run their own builders. One part: start 1-3 builders. Then join the results and run the whole thing. If the owner asked you not to use agents, just retry."}}))
'

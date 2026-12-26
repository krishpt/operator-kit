#!/usr/bin/env bash
# User-level Stop hook: Claude cannot hand back code it changed but never ran. Free, at most 3 nudges, then it lets go.
command -v python3 >/dev/null 2>&1 || exit 0
exec python3 -c '
import json, os, re, sys, tempfile
try:
    h = json.load(sys.stdin); path = h["transcript_path"]; size = os.path.getsize(path)
except Exception: sys.exit(0)
if any(t.get("type") == "subagent" for t in h.get("background_tasks") or [] if isinstance(t, dict)): sys.exit(0)  # helpers still working
CODE = re.compile(r"\.(tsx?|jsx?|mjs|cjs|mts|py|sh|css|scss|html|sql|go|rs|java|kt|swift|vue|svelte|rb|php|c|cc|cpp|h|cs)$")
RUN = re.compile(r"\b(test|tests|check|build|lint|tsc|typecheck|pytest|vitest|jest|playwright|python3?|node|tsx|npm|npx|pnpm|yarn|bun|deno|make|cargo|go|swift|java|ruby|php|curl|bash|sh)\b|(^|[;&|]\s*)\./")
edit = None
with open(path, "rb") as f:
    f.seek(max(0, size - 4000000))
    for line in f:
        if b"tool_use" not in line: continue
        try: o = json.loads(line)
        except Exception: continue
        c = (o.get("message") or {}).get("content")
        if o.get("isSidechain") or not isinstance(c, list): continue
        for b in c:
            if not isinstance(b, dict) or b.get("type") != "tool_use": continue
            n, i = b.get("name", ""), b.get("input") or {}
            p = i.get("file_path") or i.get("notebook_path") or ""
            if n in ("Edit", "Write", "MultiEdit", "NotebookEdit"):
                if CODE.search(p) or n == "NotebookEdit": edit = (b.get("id", ""), os.path.basename(p))
            elif n in ("Agent", "Task"):
                kind = i.get("subagent_type", "")
                if kind in ("builder", "area-lead"): edit = (b.get("id", ""), "what a " + kind + " made")
                elif "review" in kind or kind == "exec-chef": edit = None
            elif n == "Bash" and RUN.search(i.get("command", "")): edit = None
            elif re.search(r"playwright|browser|chrome|preview|simulator|screenshot", n, re.I): edit = None
mark = os.path.join(tempfile.gettempdir(), "ok-ran-" + os.path.basename(path)[:-6])
if edit is None:
    if os.path.exists(mark): os.remove(mark)
    sys.exit(0)
try: last, count = open(mark).read().split()
except Exception: last, count = "", 0
if last == edit[0] or int(count) >= 3: sys.exit(0)  # said once for this edit, or 3 rounds are up
open(mark, "w").write((edit[0] or "x") + " " + str(int(count) + 1))
print(json.dumps({"decision": "block", "reason": "You changed " + edit[1] + " after your last check, so nothing proves it works yet. Run it the way a person would (tests, build, or the running app with a phone-size screenshot), compare it with the finish line, fix what fails, then report. If it cannot be run here, say plainly that it was not checked."}))
'

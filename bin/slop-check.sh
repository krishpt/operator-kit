#!/usr/bin/env bash
# Lists the usual signs of an AI-made page. Usage: slop-check.sh <folder or files>. Exit 1 at 3+ kinds of sign.
# Passing only means the obvious signs are gone; it does not mean the page is good.
exec python3 - "$@" <<'PY'
import os, re, sys
EXT = (".css", ".scss", ".tsx", ".jsx", ".html", ".vue", ".svelte", ".astro"); SKIP = {"node_modules", ".next", ".git", "dist", "build", "coverage", ".claude", "test-results"}
files = []
for a in sys.argv[1:] or ["."]:
    if os.path.isfile(a): files.append(a); continue
    for d, ds, fs in os.walk(a):
        ds[:] = [x for x in ds if x not in SKIP]; files += [os.path.join(d, f) for f in fs if f.endswith(EXT)]
def cream(t):
    for m in re.finditer(r"(?<![\w-])(?:--(?:color-)?)?(?:paper|bg|background|cream|canvas)\s*:\s*#([0-9a-fA-F]{6})\b", t):
        r, g, b = (int(m[1][i:i+2], 16) for i in (0, 2, 4))
        if r >= 238 and g >= 228 and 205 <= b <= 243 and r - b >= 8 and r >= g >= b: return m[0]
def rx(p, f=re.I): return lambda t: (lambda m: m and m[0])(re.search(p, t, f))
SIGNS = [
 ("cream 'paper' background", cream),
 ("the fonts AI reaches for", rx(r"Fraunces|Instrument[_ ]Serif|Playfair|Cormorant|DM[_ ]Serif|Space[_ ]Grotesk|Inter[_ ]Tight|Big[_ ]Shoulders|Bricolage")),
 ("typewriter font as decoration", rx(r"JetBrains[_ ]Mono|IBM[_ ]Plex[_ ]Mono|Space[_ ]Mono|Geist[_ ]Mono")),
 ("scrolling ticker", rx(r"\bmarquee\b|\bticker\b")),
 ("small capital label above headings", rx(r"\beyebrow\b|\bkicker\b|uppercase[^\"'`]{0,60}tracking-(?:wide|\[0?\.)|tracking-(?:wide|\[0?\.)[^\"'`]{0,60}uppercase")),
 ("a prop as the concept (receipt, stamp, ticket, torn page)", rx(r"class(?:Name)?=[\"'{`][^\"'`]*\b(?:receipt|stamp|ticket|polaroid|passbook)\b|<(?:Tear|Stamp|Receipt|Ticket)\w*")),
 ("numbered 01 02 03 steps", rx(r">\s*0[1-4]\s*<")),
 ("'How it works' in exactly 3-4 steps", rx(r"\b(?:three|four|3|4) steps\b")),
 ("slogan pairs ('X. No Y.')", rx(r"<h[12][^>]*>[^<]{3,60}[.?]\s*(?:<\w+>)?\s*(?:No|Not|Just|Zero|What we don|Check|Without)\b", 0)),
 ("tilted element", rx(r"rotate\(-?[1-4](?:\.\d+)?deg\)|-?rotate-[123]\b")),
 ("grain or blurry gradient", rx(r"\bgrain\b|blur-3xl|bg-gradient-to")),
 ("arrow in every button", rx(r"<(?:button|a|Link)[^>]*>[^<]{2,40}(?:<span[^>]*>)?\s*(?:&rarr;|\u2192)")),
]
hits = {}
for f in files:
    try: t = open(f, encoding="utf-8", errors="replace").read()
    except OSError: continue
    for name, fn in SIGNS:
        if name not in hits:
            m = fn(t)
            if m: hits[name] = (f, " ".join(m.split())[:70])
for n, (f, m) in hits.items(): print(f"- {n}: {m}  ({os.path.relpath(f)})")
print(f"{len(hits)} of {len(SIGNS)} kinds of sign in {len(files)} files")
sys.exit(1 if len(hits) >= 3 else 0)
PY

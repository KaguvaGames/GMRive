#!/bin/bash
# Builds the GMRive demo for HTML5 (Igor), serves it and runs the autotest in headless Edge: plan_autotest.json.
#     bash tools/web/run_web.sh [work folder]      (Windows, Git Bash)
# QUERY= PLAN=<other plan> plays the demo with real clicks; NOBUILD=1 takes the last build
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; WORK="${1:-${TEMP:-/tmp}/GMRive/web}"; mkdir -p "$WORK"; WORK="$(cd "$WORK" && pwd)"
if [ -z "${NOBUILD:-}" ]; then
  powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$ROOT/tools/web/rv_html5.ps1")" -Out "$(cygpath -w "$WORK")"
  [ -f "$WORK/out/game.zip" ] || { echo "BUILD FAILED"; grep -iE "error" "$WORK/build.log" | head -20; exit 1; }
  rm -rf "$WORK/site"; mkdir -p "$WORK/site"; (cd "$WORK/site" && unzip -q ../out/game.zip)
fi
PORT=$((20000 + RANDOM % 20000))
# a long queue: with http.server's 5 a busy computer refuses some of the game's files
python -c "import http.server as h, functools, sys
class S(h.ThreadingHTTPServer): request_queue_size = 128
S(('127.0.0.1', int(sys.argv[2])), functools.partial(h.SimpleHTTPRequestHandler, directory=sys.argv[1])).serve_forever()" "$(cygpath -w "$WORK/site")" $PORT > "$WORK/serve.log" 2>&1 &
SERVER=$!
sleep 1
RUN="$WORK/run"; rm -rf "$RUN"
node "$ROOT/tools/web/rv_cdp.mjs" "http://127.0.0.1:$PORT/index.html${QUERY-?autotest=1}" "$(cygpath -w "$RUN")" "$(cygpath -w "${PLAN:-$ROOT/tools/web/plan_autotest.json}")"
kill $SERVER 2>/dev/null
rm -rf "$RUN"/profile_*
grep -E "RV: |\[exception\]|\[timeout\]|\[eval\]|Unhandled|\[cdp-error\]|\[error\]|GMRive" "$RUN/console.txt"

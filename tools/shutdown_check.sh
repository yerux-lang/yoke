#!/usr/bin/env bash
# A real server on the loopback: the read timeout, the worker limit and the shutdown on SIGTERM.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
server=""
trap '[[ -z "$server" ]] || kill -9 "$server" 2>/dev/null || true; rm -rf "$work"' EXIT
mkdir "$work/src"
cp "$root/tools/production/main.yx" "$work/src/main.yx"
printf '[package]\nname = "production"\nversion = "0.1.0"\n\n[dependencies]\nyoke = { path = "%s" }\n' "$root" > "$work/yerux.toml"
(cd "$work" && yerux build src/main.yx -o server)

fail() { echo "shutdown check: $1" >&2; cat "$work/log" >&2; exit 1; }

port=$((20000 + $$ % 20000))
PORT=$port YOKE_WORKERS=1 YOKE_READ_TIMEOUT_MS=500 "$work/server" > "$work/log" 2>&1 &
server=$!
for _ in $(seq 100); do
  (exec 3<>"/dev/tcp/127.0.0.1/$port") 2>/dev/null && break
  sleep 0.1
done

# half a request: 408 once the read timeout passes
exec 3<>"/dev/tcp/127.0.0.1/$port"
printf 'GET /slow HTTP/1.1\r\nHost: a\r\n' >&3
answer="$(timeout 10 cat <&3 || true)"
exec 3<&-
[[ "$answer" == "HTTP/1.1 408"* ]] || fail "expected 408, got: $answer"

# one worker: of two requests sent together, the second waits for the first
started=$(date +%s%N)
curl -sS -m 20 -o "$work/first" "http://127.0.0.1:$port/slow" &
first=$!
curl -sS -m 20 -o "$work/second" "http://127.0.0.1:$port/slow" &
second=$!
wait "$first" || fail "first of two requests"
wait "$second" || fail "second of two requests"
(( ($(date +%s%N) - started) / 1000000 >= 2900 )) || fail "the two requests ran at once with one worker"

# SIGTERM while a request is in progress: it is answered, the exit code is 0, nobody listens afterwards
curl -sS -m 20 -o "$work/last" "http://127.0.0.1:$port/slow" &
last=$!
sleep 0.5
kill -TERM "$server"
wait "$last" || fail "the request in progress was lost"
status=0
wait "$server" || status=$?
server=""
[[ "$status" == 0 ]] || fail "exit $status after SIGTERM"
for answer in first second last; do
  [[ "$(cat "$work/$answer")" == done ]] || fail "wrong answer: $answer"
done
! curl -s -m 2 "http://127.0.0.1:$port/slow" > /dev/null || fail "still listening"
echo "shutdown check: ok"

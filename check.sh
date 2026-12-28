#!/usr/bin/env bash
# Test the library and run the local examples and one server on the loopback.
set -euo pipefail
cd "$(dirname "$0")"
want="${YERUX_VERSION:-3.11.0}"
[[ "$(yerux --version)" == "yerux $want" ]] || { echo "check.sh needs yerux $want, found: $(yerux --version)" >&2; exit 1; }
python3 -I docs/check_snippets.py
# the public API is what docs/API.txt says (regenerate with `bash tools/api.sh > docs/API.txt`)
diff -u docs/API.txt <(bash tools/api.sh)
yerux test src tests
for manifest in extensions/*/yerux.toml; do
  (cd "${manifest%/yerux.toml}" && yerux test src tests)
done
for manifest in examples/*/yerux.toml; do
  (
    cd "${manifest%/yerux.toml}"
    if [[ -d tests ]]; then yerux test src tests; else yerux test src; fi
    yerux run src/main.yx
  )
done
(cd bench && yerux build src/main.yx -o "$(mktemp -d)/bench")
# without the optional yoke.shutdown, a server builds for Windows
tools/portable_check.sh
# a real server: timeouts, the worker limit and SIGTERM
tools/shutdown_check.sh

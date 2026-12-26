#!/usr/bin/env bash
# A minimal server builds for Windows: nothing `import yoke` brings links a library of one system.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir "$work/src"
cp "$root/tools/portable/main.yx" "$work/src/main.yx"
printf '[package]\nname = "portable"\nversion = "0.1.0"\n\n[dependencies]\nyoke = { path = "%s" }\n' "$root" > "$work/yerux.toml"
(cd "$work" && yerux build src/main.yx --target windows -o portable.exe)
echo "portable check: ok"

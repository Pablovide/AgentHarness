#!/usr/bin/env bash
# Single verification gate. Usage: bash scripts/verify.sh [--fast]
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

WEB_DIR="${WEB_DIR:-web}"   # folder with package.json; use "." if it is at the root
fast=0
case "${1:-}" in
  "") ;;
  --fast) fast=1 ;;
  *) echo "Unknown option: $1" >&2; exit 2 ;;
esac
ran=0

shopt -s nullglob
solutions=(*.slnx *.sln)
if ((${#solutions[@]})); then
  echo "==> .NET: ${solutions[0]}"
  dotnet build "${solutions[0]}" -warnaserror
  if ((fast)); then
    dotnet test "${solutions[0]}" --no-build --filter "Category!=Integration"
  else
    dotnet test "${solutions[0]}" --no-build
  fi
  ran=1
fi

if [[ -f "$WEB_DIR/package.json" ]]; then
  echo "==> Web: $WEB_DIR"
  (
    cd "$WEB_DIR"
    [[ -d node_modules ]] || npm ci
    npm run lint --if-present
    CI=1 npm run test --if-present
    ((fast)) || npm run build --if-present
  )
  ran=1
fi

# Add other steps here and set ran=1.

if ((ran == 0)); then
  echo "ERROR: nothing to verify. Configure scripts/verify.sh." >&2
  exit 1
fi
echo "==> Verification passed"

#!/usr/bin/env bash
# Usage: bash install.sh /path/to/repo   (never overwrites anything)
set -euo pipefail
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/template"
target="${1:?Usage: bash install.sh /path/to/repo}"
root="$(git -C "$target" rev-parse --show-toplevel)"
cd "$root"

put() {
  if [[ -e "$1" ]]; then echo "exists, left as is: $1"; return; fi
  mkdir -p "$(dirname "$1")"
  cp "$src/$1" "$1"
  echo "created: $1"
}
add_line() {
  if [[ -f "$2" ]] && grep -qxF -- "$1" <(tr -d '\r' < "$2"); then return; fi
  if [[ -s "$2" && -n "$(tail -c1 "$2")" ]]; then echo >> "$2"; fi
  echo "$1" >> "$2"
}

put AGENTS.md
put CLAUDE.md
# Scoped rules only for folders the project already has.
for dir in src tests web; do
  if [[ -d "$dir" ]]; then put "$dir/AGENTS.md"; fi
done
put docs/TASKS.md
put scripts/verify.sh
put .githooks/pre-commit
put .githooks/pre-push
chmod +x scripts/verify.sh .githooks/pre-commit .githooks/pre-push

add_line ".worktrees/" .gitignore
add_line "*.sh text eol=lf" .gitattributes
add_line ".githooks/* text eol=lf" .gitattributes

current="$(git config --get core.hooksPath || true)"
if [[ -z "$current" || "$current" == ".githooks" ]]; then
  git config core.hooksPath .githooks
  echo "hooks enabled (repeat in every clone: git config core.hooksPath .githooks)"
else
  echo "WARNING: core.hooksPath is already '$current'; not changing it. Integrate the hooks by hand."
fi

echo
echo "Next step: complete the placeholders"
grep -rnF "[FILL IN" AGENTS.md src/AGENTS.md tests/AGENTS.md web/AGENTS.md docs/TASKS.md 2>/dev/null | cut -d: -f1 | sort | uniq -c || true
echo "On Windows, keep the executable bit when you commit:"
echo "  git add --chmod=+x scripts/verify.sh .githooks/pre-commit .githooks/pre-push"

#!/usr/bin/env bash
# End-to-end test: installs the template into a throwaway repo and checks the hooks.
set -uo pipefail
installer="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/install.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
failures=0

check() { # check <description> <expected exit code> <command...>
  local name="$1" expected="$2"; shift 2
  "$@" >"$tmp/out.log" 2>&1
  local actual=$?
  if [[ "$actual" == "$expected" ]]; then
    echo "ok   - $name"
  else
    echo "FAIL - $name (expected $expected, got $actual)"; sed 's/^/       /' "$tmp/out.log"
    failures=$((failures + 1))
  fi
}

git init -q --bare "$tmp/origin.git"
git init -q -b main "$tmp/repo"
cd "$tmp/repo" || exit 1
git config user.name test; git config user.email test@example.com
mkdir -p src tests web/node_modules
touch src/.keep tests/.keep
echo '{"scripts":{"test":"echo tests passed","build":"echo build passed"}}' > web/package.json
echo node_modules > .gitignore
git add . && git commit -qm init
git remote add origin "$tmp/origin.git"
git push -q origin main 2>/dev/null

check "installer runs" 0 bash "$installer" .
for f in AGENTS.md CLAUDE.md src/AGENTS.md tests/AGENTS.md web/AGENTS.md docs/TASKS.md \
         scripts/verify.sh .githooks/pre-commit .githooks/pre-push; do
  check "creates $f" 0 test -f "$f"
done
echo "custom" > AGENTS.md
check "second run keeps existing files" 0 bash "$installer" .
check "existing AGENTS.md untouched" 0 grep -qx custom AGENTS.md
check ".worktrees/ added once to .gitignore" 0 test "$(grep -cx '.worktrees/' .gitignore)" = 1

git add .
check "commit on main is blocked" 1 git commit -qm setup
git switch -qc chore/agents
check "commit on a branch works" 0 git commit -qm setup
check "push runs verify.sh and passes" 0 git push -q origin chore/agents

git fetch -q origin main
git worktree add -q .worktrees/t -b feat/t origin/chore/agents
mkdir -p .worktrees/t/web/node_modules
(
  cd .worktrees/t || exit 1
  sed -i.bak 's/echo tests passed/exit 1/' web/package.json && rm web/package.json.bak
  git commit -qam "break tests"
)
check "push with failing tests is blocked" 1 git -C .worktrees/t push -q origin feat/t
check "deleting a remote branch skips verification" 0 git push -q origin :chore/agents

rm web/package.json
check "verify.sh fails when there is nothing to verify" 1 bash scripts/verify.sh

if ((failures)); then echo "$failures failure(s)"; exit 1; fi
echo "all checks passed"

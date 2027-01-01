#!/usr/bin/env bash
# Writes BOOT.md: AGENTS.md, SOUL.md, MEMORY.md and USER.md, whole and in this order, between
# <!-- BOOT --> and <!-- /BOOT -->, each after a comment with its name (<!-- SOUL.md -->), for a client that wakes up from one file (instructions/). Run it
# from the root of the repository. With --push, it commits BOOT.md when it changed and pushes it
# to main, trying again from a newer main if main moved; boot.yml runs it that way.
set -euo pipefail

FILES=(AGENTS.md SOUL.md MEMORY.md USER.md)

write() {
  {
    echo "<!-- BOOT -->"
    for file in "${FILES[@]}"; do
      printf '\n<!-- %s -->\n' "$file"
      cat "$file"
    done
    echo
    echo "<!-- /BOOT -->"
  } > BOOT.md
}

write
[[ "${1:-}" == --push ]] || exit 0

# The agent's name is the heading of AGENTS.md, read here and never written into this script.
name=$(sed -n '1s/^# *//p' AGENTS.md)
git config user.name "${GIT_USER_NAME:-${name:-agent}}"
git config user.email "${GIT_USER_EMAIL:-boot@users.noreply.github.com}"
gh auth setup-git
for attempt in 1 2 3; do
  if git diff --quiet -- BOOT.md && git ls-files --error-unmatch BOOT.md > /dev/null 2>&1; then
    echo "BOOT.md is up to date."
    exit 0
  fi
  git add BOOT.md
  git commit --quiet -m "chore(boot): regenerate BOOT.md"
  if git push --quiet origin HEAD:refs/heads/main; then
    echo "- BOOT.md: \`$(git rev-parse --short HEAD)\`" >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
    exit 0
  fi
  echo "::warning::main moved (attempt $attempt); writing BOOT.md again from the new main."
  git fetch --quiet origin main
  git reset --quiet --hard FETCH_HEAD
  write
done
echo "::error::Could not push BOOT.md after 3 attempts."
exit 1

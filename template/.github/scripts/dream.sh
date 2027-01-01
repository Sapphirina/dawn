#!/usr/bin/env bash
# Dreams the pending days, or DAY (with AGAIN=true, a day already closed), one commit per day,
# each checked with trama validate --expect dream against the engine pinned in the base, then
# pushes to main. Needs trama on the PATH, OPENROUTER_API_KEY and GH_TOKEN; run by dream.yml.
# The commits are signed as GIT_USER_NAME <GIT_USER_EMAIL> when set: the agent's own account.
set -euo pipefail

DAY=${DAY:-}
AGAIN=${AGAIN:-false}
again=()
if [[ -n "$DAY" ]]; then
  days=("$DAY")
  [[ "$AGAIN" == true ]] && again=(--again)
else
  [[ "$AGAIN" != true ]] || { echo "::error::again needs a day."; exit 1; }
  pending=$(trama dream pending)
  days=()
  while IFS= read -r day; do days+=("$day"); done < <(jq -r '.days[]' <<< "$pending")
  if [[ "$(jq -r .alarm <<< "$pending")" == true ]]; then
    echo "::warning::${#days[@]} days wait for the dream: ${days[*]}"
  fi
fi
if [[ ${#days[@]} -eq 0 ]]; then
  echo "No pending day." >> "$GITHUB_STEP_SUMMARY"
  exit 0
fi
[[ -n "${OPENROUTER_API_KEY:-}" ]] || { echo "::error::Set the OPENROUTER_API_KEY secret: the key of the dream's model."; exit 1; }
start=$(git rev-parse HEAD)
# The agent's name is the heading of AGENTS.md, read here and never written into this script.
name=$(sed -n '1s/^# *//p' AGENTS.md)
git config user.name "${GIT_USER_NAME:-Dream of ${name:-the agent}}"
git config user.email "${GIT_USER_EMAIL:-dream@users.noreply.github.com}"
for day in "${days[@]}"; do
  base=$(git rev-parse HEAD)
  trama dream run --day "$day" ${again[@]+"${again[@]}"}
  git add -A
  git commit --quiet -m "chore(dream): dream $day"
  trama validate --expect dream "$base" HEAD
  echo "- $day: \`$(git rev-parse --short HEAD)\`" >> "$GITHUB_STEP_SUMMARY"
done
gh auth setup-git
if ! git push origin HEAD:refs/heads/main; then
  # Only a main that moved during the round is retried, from the new main, after this
  # run ends. Any other refusal fails here, without paying the model again.
  git fetch --quiet origin main
  if [[ "$(git rev-parse FETCH_HEAD)" == "$start" ]]; then
    echo "::error::The push was refused with main unchanged. The dream was not retried."
    exit 1
  fi
  gh workflow run dream.yml --ref main ${DAY:+-f day="$DAY"} ${DAY:+-f again="$AGAIN"}
  echo "::error::main moved during the round. The dream was dispatched again."
  exit 1
fi

#!/usr/bin/env bash
# dawn: make the repository of a new agent, empty and ready for /dawn:birth.
#
#   new-agent.sh <folder> --name <Name> [--lang <language>] [--tz <timezone>] [--repo <owner/name>] [--unreleased]
#
# Copies template/, fills the placeholders and makes the first commit. Only git is needed: the
# agent is born afterwards, inside the repository, with the skill /dawn:birth of the dawn plugin, pinned
# to this dawn's release tag, and the trama engine can be installed whenever the agent needs it. Run it
# from a checkout at a tag (v*); --unreleased pins the checkout's commit instead, for tests.
#
# Everything runs inside main, called on the last line, so that bash reads the whole file before
# running anything: a change to this file while it runs cannot break the run.
set -Eeuo pipefail

DAWN="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() { # usage [code]: 0 for --help, 2 for a wrong call
  sed -n '4p' "$0" | sed 's/^# *//' >&2
  exit "${1:-2}"
}
die() {
  echo "dawn: $*" >&2
  exit 1
}
value() { # value <option> <args...>: the option's value, or the usage when it is missing
  [ $# -ge 2 ] && [ -n "$2" ] || { echo "dawn: $1 needs a value" >&2; usage; }
}
escape() { printf '%s' "$1" | sed -e 's/[\\&|]/\\&/g'; }

main() {
  local target="" name="" lang="English" tz="" repo="" unreleased=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --name) value "$@"; name="$2"; shift 2 ;;
      --lang) value "$@"; lang="$2"; shift 2 ;;
      --tz) value "$@"; tz="$2"; shift 2 ;;
      --repo) value "$@"; repo="$2"; shift 2 ;;
      --unreleased) unreleased=1; shift ;;
      -h | --help) usage 0 ;;
      -*) die "unknown option $1" ;;
      *) [ -z "$target" ] || die "only one folder"; target="$1"; shift ;;
    esac
  done
  [ -n "$target" ] && [ -n "$name" ] && [ -n "$lang" ] || usage
  case "$name$lang" in *'{{'* | *'}}'* | *[[:cntrl:]]*) die "the name and the language cannot hold {{, }}, a newline or another control character" ;; esac

  if [ -z "$tz" ]; then
    tz="$(readlink /etc/localtime 2>/dev/null | sed 's|.*/zoneinfo/||')" || true
    [ -n "$tz" ] || tz="UTC"
  fi
  case "$tz" in *[!A-Za-z0-9_/+-]* | /* | *..*) die "not a timezone: $tz" ;; esac
  [ -f "/usr/share/zoneinfo/$tz" ] || die "unknown timezone: $tz (see /usr/share/zoneinfo)"
  [ -n "$repo" ] || repo="<owner>/$(basename "$target")"
  case "$repo" in *[!A-Za-z0-9._/\<\>-]* | */*/* ) die "not a GitHub repository: $repo" ;; esac

  # The agent pins the dawn plugin, and records its architecture, at this dawn's release tag.
  local version
  git -C "$DAWN" rev-parse HEAD > /dev/null 2>&1 || die "dawn is not a git checkout: clone it with git"
  if ! version="$(git -C "$DAWN" describe --tags --exact-match --match 'v*' HEAD 2>/dev/null)"; then
    [ -n "$unreleased" ] || die "dawn is not at a release tag: git -C $DAWN checkout \"\$(git -C $DAWN tag --list 'v*' --sort=-v:refname | head -1)\", or pass --unreleased to pin its commit"
    version="$(git -C "$DAWN" rev-parse HEAD)"
    echo "dawn: warning: unreleased, the agent pins commit $version" >&2
  fi

  if [ -e "$target" ] && [ -n "$(ls -A "$target" 2>/dev/null)" ]; then
    die "$target exists and is not empty"
  fi
  command -v git > /dev/null || die "git is missing"
  # The first commit is the last step: check what it needs before writing anything.
  local field variable
  for field in name:GIT_AUTHOR_NAME email:GIT_AUTHOR_EMAIL; do
    variable="${field#*:}" field="${field%%:*}"
    if [ -z "${!variable:-}" ] && ! git config "user.$field" > /dev/null; then
      die "git has no user.$field: run git config --global user.$field first"
    fi
  done

  # From here on, a failure removes what this run wrote, so the same command can run again.
  created=""
  [ -e "$target" ] || created="$target"
  # shellcheck disable=SC2329 # called by the traps below
  cleanup() {
    if [ -n "$created" ]; then
      rm -rf "$created"
    else
      find "$target" -mindepth 1 -delete 2>/dev/null || true
    fi
    echo "dawn: stopped; nothing was left in $target, fix the problem and run again" >&2
  }
  trap cleanup ERR
  trap 'cleanup; exit 1' INT TERM

  mkdir -p "$target"
  cp -R "$DAWN/template/." "$target/"

  local file left
  find "$target" -type f ! -path '*/.git/*' -print0 | while IFS= read -r -d '' file; do
    sed -i.dawn \
      -e "s|{{AGENT_NAME}}|$(escape "$name")|g" \
      -e "s|{{LANG}}|$(escape "$lang")|g" \
      -e "s|{{TIMEZONE}}|$(escape "$tz")|g" \
      -e "s|{{REPO}}|$(escape "$repo")|g" \
      -e "s|{{DAWN_VERSION}}|$version|g" \
      "$file"
    rm -f "$file.dawn"
  done
  if left="$(grep -rIl '{{[A-Z_]*}}' "$target")"; then
    echo "dawn: placeholders left in $(printf '%s\n' "$left" | head -1)" >&2
    false
  fi

  (cd "$target" && .github/scripts/boot.sh)
  git -C "$target" init -q -b main
  git -C "$target" add -A
  git -C "$target" commit -q -m "chore: scaffold $name with dawn"
  trap - ERR INT TERM

  cat << EOF
dawn: $name's repository is ready at $target ($lang, $tz).

Next:
  1. Create a private repository on GitHub and add it as the remote, before the birth:
     the interview writes what the person tells about themselves into USER.md and commits it.
  2. cd $target
     CLAUDE_CODE_SYNC_PLUGIN_INSTALL=1 claude -p /usage   (adds the dawn marketplace)
     claude plugin install dawn@dawn --scope project     (the plugin $version: the birth and the memory skills)
  3. claude, then /dawn:birth
EOF
}

# exit on the same line: bash reads nothing after it, even if the file grows meanwhile.
main "$@"; exit

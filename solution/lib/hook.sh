# shellcheck shell=bash
# The start of every hook script here: what Claude Code sent, the project, and where the hook keeps its notes.
# A hook must never get in the way: whatever goes wrong, it says nothing and ends well.
set -uo pipefail
trap 'exit 0' EXIT
exec 2>/dev/null
input="$(cat)"

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
root="$(git rev-parse --show-toplevel || pwd)"
root="$(cd "$root" && pwd -P)" || exit 0
[ "$root" != "$(cd "$HOME" && pwd -P)" ] || exit 0  # the home folder is not a project
cd "$root" || exit 0
# shellcheck source=saved-rules.sh
. "$here/lib/saved-rules.sh"
if git_dir="$(git rev-parse --absolute-git-dir)"; then state="$git_dir/never-say-it-twice"
else git_dir='' state="$config/never-say-it-twice/projects/$(printf '%s' "$root" | cksum | cut -d ' ' -f 1)"; fi

tmp="$(mktemp -d)" || exit 0
trap 'rm -rf "$tmp"; exit 0' EXIT

git() { command git -c core.quotePath=false -c log.showSignature=false -c color.ui=false "$@"; }

# The rules of this project. The developer's rules for all projects don't end because of something in this one.
read_rules() {
  rule_files | grep -vxF -- "$everywhere" > "$tmp/files"
  rule_items paragraphs < "$tmp/files" | while IFS="$S" read -r f _ _ _ _ text; do
    printf '%s\n' "$(shown "$f")$S$text"
  done > "$tmp/rules"
  [ -s "$tmp/rules" ]
}
first_base() {  # where the first check in a project starts: when the instruction file left alone the longest was last changed
  local f tip day
  while IFS= read -r f; do
    tip="$(git log -1 --format='%ct %H' -- "$f")"
    if [ -z "$tip" ]; then
      day="$(date -r "$f" '+%Y-%m-%d %H:%M:%S %z')"
      tip="$(git log -1 --format='%ct %H' --before="$day")"
    fi
    printf '%s\n' "${tip:-0}"
  done < "$tmp/files" | sort -n | head -1 | cut -s -d ' ' -f 2
}
as_json() {  # text as a JSON string, with its quotes
  awk 'BEGIN { printf "\"" }
    { gsub(/\\/, "&&"); gsub(/"/, "\\\""); gsub(/\t/, " "); gsub(/[[:cntrl:]]/, " "); printf "%s\\n", $0 }
    END { printf "\"" }'
}
answer() {  # answer EVENT < TEXT: tells Claude this text
  printf '{"hookSpecificOutput":{"hookEventName":"%s","additionalContext":%s}}\n' "$1" "$(as_json)"
}

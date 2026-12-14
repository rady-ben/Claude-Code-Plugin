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
git_dir="$(git rev-parse --absolute-git-dir)" || git_dir=''
state="$(state_of_project)"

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

# --- What Claude Code sent ----------------------------------------------------------------------------------------
unescape='
  function unescape(t,    part, n, i, out, c, u) {  # a JSON string as the text it stands for
    n = split(t, part, "\\"); out = part[1]
    for (i = 2; i <= n; i++) {
      if (part[i] == "") { out = out "\\" part[++i]; continue }
      c = substr(part[i], 1, 1); u = 2
      if (c == "n") c = "\n"
      else if (c == "t") c = "\t"
      else if (c == "u") {
        c = tolower(substr(part[i], 2, 4)); u = 6
        c = c == "0026" ? "&" : c == "003c" ? "<" : c == "003e" ? ">" : c == "0027" ? "\047" : c == "000a" ? "\n" : "?"
      } else if (c ~ /[rbf]/) c = ""
      out = out c substr(part[i], u)
    }
    return out
  }'
read_input() {  # sets from, session and a few more; the command line goes in $tmp/line
  printf '%s\n' "$input" > "$tmp/input"
  LC_ALL=C awk -f "$here/lib/json.awk" "$tmp/input" | LC_ALL=C awk -F "$S" '$2 !~ /^tool_response\036.*\036/' > "$tmp/fields"
  field "tool_input"$'\036'"command" | head -c 20000 > "$tmp/line"
  from="$(cd "$(field cwd)" && pwd -P)" || from="$root"  # without links, like $root
  session="$(field session_id)" agent="$(field agent_id)"
}
field() { NAME="$1" LC_ALL=C awk -F "$S" "$unescape"' $2 == ENVIRON["NAME"] { print unescape($7); exit }' "$tmp/fields"; }
decide() {  # decide deny|ask|allow < REASON
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"%s","permissionDecisionReason":%s}}\n' "$1" "$(as_json)"
}

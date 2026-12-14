# shellcheck shell=bash
# How often each rule was broken, and when. Used by the hooks and the commands in bin, after saved-rules.sh and secrets.sh,
# in the project's top folder. Kept on this computer only, in .git/never-say-it-twice/ (shared by the project's worktrees),
# or in ~/.claude/never-say-it-twice/ for a rule about all projects:
#   breaks   for each time: when, the project, the rule, the file, and the line of code that broke it
#   raised   the rules that were put to the developer, and how often they were broken by then
most_breaks=3  # what is put to the developer, unless their settings say something else

breaks_files() { printf '%s\n' "$(state_of_project shared)/breaks" "$config/never-say-it-twice/breaks"; }
breaks_of() {  # breaks_of RULE: one line for each time it was broken: when, project, rule, file, code
  local f
  breaks_files | while IFS= read -r f; do [ ! -f "$f" ] || RULE="$1" awk -F "$S" '$3 == ENVIRON["RULE"]' "$f"; done | sort -s -t "$S" -k 1,1
}
note_break() {  # note_break KIND RULE FILE CODE: KIND says who the rule is for
  local f code="$4"
  code="$(printf '%s' "$code" | tr '\n\t\037' '   ' | sed 's/^ *//' | LC_ALL=C cut -c 1-200)"
  if has_secret "$code"; then code='[not kept: it looked like it held a secret]'; fi
  if [ "$1" = everywhere ]; then f="$config/never-say-it-twice/breaks"; else f="$(state_of_project shared)/breaks"; fi
  mkdir -p "${f%/*}" && printf '%s\n' "$(date '+%Y-%m-%d %H:%M')$S$root$S$2$S$3$S$code" >> "$f"
}
forget_breaks() {  # forget_breaks RULE: the count starts again at 0
  local f left
  { breaks_files; echo "$(state_of_project shared)/raised"; } | while IFS= read -r f; do
    [ -f "$f" ] || continue
    left="$(RULE="$1" awk -F "$S" '$1 != ENVIRON["RULE"] && $3 != ENVIRON["RULE"]' "$f")"
    if [ -n "$left" ]; then printf '%s\n' "$left" > "$f"; else rm -f "$f"; fi
  done
}
raised_at() { [ ! -f "$(state_of_project shared)/raised" ] || RULE="$1" awk -F "$S" '$1 == ENVIRON["RULE"] { n = $2 } END { print n }' "$(state_of_project shared)/raised"; }
note_raised() {  # note_raised RULE COUNT
  local f; f="$(state_of_project shared)/raised"
  mkdir -p "${f%/*}" && printf '%s\n' "$1$S$2" >> "$f"
}
threshold() {  # after how many breaks: "env": {"NEVER_SAY_IT_TWICE_BREAKS": "5"} in the settings, the developer's own first
  local kind n
  for kind in personal team everywhere; do
    [ -f "$(settings_of "$kind")" ] || continue
    n="$(LC_ALL=C awk -f "$lib/json.awk" "$(settings_of "$kind")" | awk -F "$S" '$2 == "env\036NEVER_SAY_IT_TWICE_BREAKS" { print $7 }')"
    if [[ "$n" =~ ^[1-9][0-9]{0,3}$ ]]; then echo "$n"; return; fi
  done
  n="${NEVER_SAY_IT_TWICE_BREAKS:-}"
  if [[ "$n" =~ ^[1-9][0-9]{0,3}$ ]]; then echo "$n"; else echo "$most_breaks"; fi
}

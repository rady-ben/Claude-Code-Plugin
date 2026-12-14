# shellcheck shell=bash
# Finds and reads the rules that are saved already. Used by the commands in bin and the hooks, which set
# $root, the project's top folder, before they call anything here.

S=$'\x1f'  # separates columns in the temporary files; never part of a rule
config="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
everywhere="$config/CLAUDE.md"
skip=(-name node_modules -o -name .git -o -name vendor -o -name .venv -o -name dist -o -path '*/.claude/worktrees')
depth=8

view() { echo "$1"; }  # view FILE: where to read it; staging.sh has another one, for changes that aren't written yet

team_file() {  # team_file FOLDER
  if [ ! -e "$1/CLAUDE.md" ] && [ -f "$1/.claude/CLAUDE.md" ]; then echo "$1/.claude/CLAUDE.md"; else echo "$1/CLAUDE.md"; fi
}
folder_of() {  # folder_of FILE: the folder its rules are about
  local path="${1%/*}"
  echo "${path%/.claude}"
}
shown() {  # shown FILE: its name, short
  case "$1" in "$root"/*) echo "${1#"$root"/}" ;; "$HOME"/*) echo "~/${1#"$HOME"/}" ;; *) echo "$1" ;; esac
}
kind_of() {  # kind_of FILE: who its rules are for
  case "$1" in "$everywhere") echo everywhere ;; */CLAUDE.local.md) echo personal ;; *) echo team ;; esac
}

rule_files() {  # rule_files [FOLDER]: every instruction file of the project, in any folder, and the developer's own
  local f beside
  {
    printf '%s\n' "$(team_file "$root")" "$root/CLAUDE.local.md" "$(team_file "${1:-$root}")" "${1:-$root}/CLAUDE.local.md" "$everywhere"
    find "$root" -maxdepth "$depth" \
      \( "${skip[@]}" \) -prune \
      -o \( -name CLAUDE.md -o -name CLAUDE.local.md -o -name AGENTS.md \) -print 2>/dev/null | sort || true
  } | awk '!seen[$0]++' | while IFS= read -r f; do
    [ -f "$f" ] || continue
    case "$f" in */AGENTS.md)  # counts where Claude reads it
      beside="${f%/AGENTS.md}/CLAUDE.md"
      [ ! -f "$beside" ] || grep -q '@\(\./\)\{0,1\}AGENTS\.md' "$beside" || continue ;;
    esac
    printf '%s\n' "$f"
  done
}

# rule_items [paragraphs] < FILES: one line for each list item: file, first line, last line, whether it has points under
# it, its bullet, and its text on one line. With "paragraphs", those too, without a bullet.
rule_items() {
  local f
  while IFS= read -r f; do
    FILE="$f" awk -v S="$S" -v paragraphs="${1:-}" '
      function flush() { if (start) print ENVIRON["FILE"] S start S end S under S bullet S text; start = 0 }
      { sub(/\r$/, "") }
      /^[[:space:]]*(```|~~~)/ { flush(); code = !code; next }
      code { next }
      match($0, /^[[:space:]]*([-*+]|[0-9]+[.)])[[:space:]]+/) {
        mark = substr($0, 1, RLENGTH); rest = substr($0, RLENGTH + 1)
        match(mark, /^[[:space:]]*/); indent = RLENGTH
        if (start && indent > last_indent) under = 1
        flush()
        start = end = NR; under = 0; bullet = mark; text = rest; last_indent = indent
        next
      }
      /^[[:space:]]*$/ || /^#/ || /^[[:space:]]*<!--/ || (paragraphs && /^[[:space:]]*@[^[:space:]]+[[:space:]]*$/) { flush(); next }
      start { sub(/^[[:space:]]+/, ""); text = text " " $0; end = NR; next }
      paragraphs { start = end = NR; under = 0; bullet = ""; text = $0 }
      END { flush() }' "$(view "$f")"
  done
}

# state_of_project: the folder for what the plugin keeps about this project, on this computer only. Run it in $root.
# With "shared", one folder for all git worktrees of the project.
state_of_project() {
  local at
  if at="$(command git rev-parse --absolute-git-dir 2>/dev/null)"; then
    if [ "${1:-}" = shared ]; then at="$(cd "$(command git rev-parse --git-common-dir)" && pwd -P)"; fi
    echo "$at/never-say-it-twice"
  else echo "$config/never-say-it-twice/projects/$(printf '%s' "$root" | cksum | cut -d ' ' -f 1)"; fi
}

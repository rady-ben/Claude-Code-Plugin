# shellcheck shell=bash
# Nothing is written before the developer has seen it. Used by bin/remember-rule, which sets $tmp: every change is first
# made to a copy in there, show_changes says what differs from the real files, and write_changes carries it out.
# Every path is a full one.

view() {  # view FILE: where to read it: the changed copy if there is one
  if [ -e "$tmp/stage$1" ]; then echo "$tmp/stage$1"; elif [ -e "$tmp/gone$1" ]; then echo "$tmp/not-there"; else echo "$1"; fi
}
stage() {  # stage FILE: where to write it: a copy, empty if the file isn't there yet
  if [ ! -e "$tmp/stage$1" ]; then
    mkdir -p "$tmp/stage${1%/*}"
    if [ -f "$1" ] && [ ! -e "$tmp/gone$1" ]; then cat "$1"; fi > "$tmp/stage$1"
    rm -f "$tmp/gone$1"
  fi
  echo "$tmp/stage$1"
}
drop() {  # drop FILE: it goes away
  rm -f "$tmp/stage$1"
  [ ! -e "$1" ] || { mkdir -p "$tmp/gone${1%/*}" && : > "$tmp/gone$1"; }
}
staged() {  # staged stage|gone: the files that are changed, or go away
  [ ! -d "$tmp/$1" ] || find "$tmp/$1" -type f | sort | while IFS= read -r f; do printf '%s\n' "${f#"$tmp/$1"}"; done
}
can_write() {  # can_write FILE: also when it or its folder isn't there yet
  local at="$1"
  while [ ! -e "$at" ]; do at="${at%/*}"; [ -n "$at" ] || return 1; done
  [ -w "$at" ]
}

seen_by() {  # seen_by FILE: what kind of file it is
  case "$1" in
    "$archive") echo 'your archive, on this computer' ;;
    "$config"/*) echo 'only you, in all your projects' ;;
    */info/exclude) echo 'what git ignores, on this computer' ;;
    */CLAUDE.local.md | */.claude/*.local.*) echo 'only you, in this project' ;;
    *) echo 'the whole team, through git' ;;
  esac
}
lines_of() {  # lines_of FILE OLD NEW: the lines that go and come
  { diff "$2" "$3" || true; } | sed -n 's/^< \{0,1\}/- /p; s/^> \{0,1\}/+ /p' | { grep -v '^[-+] *$' || true; } | while IFS= read -r line; do
    # A line that goes away, or any line of a settings file, may not be this plugin's own, so it can hold anything.
    case "$1/$line" in *.md/-* | *.json/*) if has_secret "${line#??}"; then line="${line%"${line#??}"}[a line that looks like it holds a secret]"; fi ;; esac
    printf '  %s\n' "$line"
  done
}
show_changes() {
  local f lines
  staged stage | while IFS= read -r f; do
    if [ -f "$f" ]; then
      lines="$(lines_of "$f" "$f" "$tmp/stage$f")"
      [ -z "$lines" ] || printf 'Change %s (%s):\n%s\n\n' "$(shown "$f")" "$(seen_by "$f")" "$lines"
    else printf 'New file %s (%s):\n%s\n\n' "$(shown "$f")" "$(seen_by "$f")" "$(lines_of "$f" /dev/null "$tmp/stage$f")"; fi
  done
  staged gone | while IFS= read -r f; do
    printf 'Remove the file %s (%s), nothing is left in it:\n%s\n\n' "$(shown "$f")" "$(seen_by "$f")" "$(lines_of "$f" "$f" /dev/null)"
  done
}
write_changes() {
  local f
  staged stage > "$tmp/to-write"; staged gone > "$tmp/to-remove"
  while IFS= read -r f; do can_write "$f" || fail "$(shown "$f") can't be written."; done < "$tmp/to-write"
  while IFS= read -r f; do
    mkdir -p "${f%/*}"
    cmp -s "$tmp/stage$f" "$f" || cat "$tmp/stage$f" > "$f"  # not mv: keeps the file's permissions, and a symlink stays one
  done < "$tmp/to-write"
  while IFS= read -r f; do rm -f "$f"; done < "$tmp/to-remove"
}

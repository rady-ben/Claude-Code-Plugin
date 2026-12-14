# Which new lines of code match a pattern that a rule forbids. Only what a change adds counts: code that was there already
# is not Claude's.  LC_ALL=C awk -v job=JOB -f broken-code.awk
#   -v job=edit  -v was=FILE -v old=FILE -v new=FILE    FILE as it is, and the text that Claude replaces in it, by what
#   -v job=write -v was=FILE -v new=FILE                FILE as it is, and what Claude writes instead
#   -v job=marks -v was=FILE                            prints a number for each line of FILE, and nothing of what is in it
#   -v job=shell -v was=MARKS -v new=FILE               those numbers from before a command, and FILE after it
# with -v patterns=FILE: number, \037, extended regular expression. Prints: number, \037, the line, three for each at most.
function slurp(f,    s, l, n) { s = ""; n = 0; while ((getline l < f) > 0) { sub(/\r$/, "", l); s = s (n++ ? "\n" : "") l }; close(f); return s }
function whole(f,    s) { s = slurp(f); sub(/\001$/, "", s); return s }  # text from a hook ends in \001, to keep its last newline
function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
function mark(s,    h, n, i, c) { h = 5381; n = split(s, c, ""); for (i = 1; i <= n; i++) h = (h * 33 + code[c[i]]) % 4294967296; return h }
BEGIN {
  S = "\037"
  if (job == "marks" || job == "shell") for (i = 1; i < 256; i++) code[sprintf("%c", i)] = i
  if (job == "marks") { while ((getline l < was) > 0) { sub(/\r$/, "", l); if ((l = trim(l)) != "") print mark(l) }; exit }
  after = whole(new)
  if (job == "write") before = slurp(was)
  if (job == "edit") {
    before = whole(old); file = slurp(was)
    if (before != "" && (at = index(file, before))) {  # whole lines, also when only a part of a line changes
      head = substr(file, 1, at - 1); sub(/.*\n/, "", head)
      tail = substr(file, at + length(before)); sub(/\n.*/, "", tail)
      before = head before tail; after = head after tail
    }
  }
  if (job == "shell") while ((getline l < was) > 0) had[l]++
  else { n = split(before, w, "\n"); for (i = 1; i <= n; i++) had[trim(w[i])]++ }
  m = split(after, a, "\n"); added = 0
  for (i = 1; i <= m; i++) { l = trim(a[i]); if (l == "") continue; k = job == "shell" ? mark(l) : l; if (had[k] > 0) had[k]--; else plus[++added] = l }
  while ((getline l < patterns) > 0) {
    at = index(l, S); id = substr(l, 1, at - 1); p = substr(l, at + 1); shown = 0; split("", gone)
    # A line that had it already and only changed elsewhere doesn't count.
    if (job != "shell") for (k in had) for (i = 1; i <= had[k]; i++) if (match(k, p)) gone[substr(k, RSTART, RLENGTH)]++
    for (i = 1; i <= added && shown < 3; i++) if (match(plus[i], p)) {
      k = substr(plus[i], RSTART, RLENGTH)
      if (gone[k] > 0) { gone[k]--; continue }
      shown++; print id S plus[i]
    }
  }
}

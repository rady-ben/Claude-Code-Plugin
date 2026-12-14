# Reads the files that hold a project's commands and prints one line for each command, with columns separated by \037:
#   file, name, what it runs (on one line), "command" or "setting", the commands it runs first
# and one line with only the file name for each file, or with "broken" if it is not valid JSON (then it has no commands). JSON files come in through json.awk, as the file "-"; the others
# are read here: Makefile, justfile, Taskfile.yml, pyproject.toml and Pipfile.
BEGIN { S = OFS = "\037"; sq = "\047" }
function trim(t) { gsub(/^[ \t\r]+|[ \t\r]+$/, "", t); return t }
function plain(t) {  # a string from JSON or TOML as the shell sees it, on one line
  gsub(/\\\\/, "\001", t); gsub(/\\"/, "\"", t); gsub(/\\\//, "/", t); gsub(/\\[nrt]/, " ", t)
  gsub(/\\u0026/, "\\&", t); gsub(/\\u003[cC]/, "<", t); gsub(/\\u003[eE]/, ">", t); gsub(/\001/, "\\", t)
  return t
}
function found(f, name, body, kind, first) {
  body = trim(body); gsub(/[\037\036\t]/, " ", body)
  if (name != "") print f, name, body, kind ? kind : "command", first
}
function flush() { if (name != "") { for (i = 1; i <= names; i++) found(here, all[i], text, "", first) } name = text = first = ""; names = 0 }
function more(t) { t = trim(t); if (t != "") text = text (text != "" ? " && " : "") t }

# --- JSON, already taken apart ---
FILENAME == "-" {
  n = split($0, c, S); split(c[2], p, "\036"); f = c[1]; sub(/^\.\//, "", f); type = f; sub(/.*\//, "", type)
  if (!(f in listed)) { listed[f] = 1; print f, "", "", "", "" }
  if (c[3] == "error") { broken[f] = 1; print f, "", "", "broken", "" }
  if (c[3] != "string") next
  top = type ~ /^deno/ ? "tasks" : "scripts"; value = plain(c[7]); for (i = 8; i <= n; i++) value = value " " c[i]
  if (p[1] == top && p[2] != "" && (p[3] == "" || p[3] ~ /^[0-9]+$/ || p[3] == "command")) {
    k = f S plain(p[2]); if (!(k in script)) order[++total] = k
    script[k] = script[k] (script[k] != "" ? " && " : "") value
  } else if (type == "package.json" && (c[2] == "packageManager" || p[1] == "engines" && p[3] == "")) found(f, plain(p[1] (p[2] ? "." p[2] : "")), value, "setting")
  next
}

# --- The others ---
FNR == 1 {
  flush(); here = FILENAME; sub(/^\.\//, "", here); type = tolower(here); sub(/.*\//, "", type)
  type = type ~ /makefile$/ ? "make" : type ~ /justfile$/ ? "just" : type ~ /^taskfile/ ? "task" : "toml"
  section = open = ""; in_tasks = 0; level = -1
  print here, "", "", "", ""
}
{ sub(/\r$/, "") }

type == "make" || type == "just" {
  if (/^[ \t]+[^ \t]/ && name != "" && (type == "just" || /^\t/)) {
    line = $0; sub(open == "" ? /^[ \t]+[-@+]*/ : /^[ \t]+/, "", line)
    if (sub(/\\$/, "", line)) { open = open line; next }
    if (line !~ /^#/) more(open line)
    open = ""; next
  }
  if (/^[ \t]*(#|$)/) next
  flush()
  if (type == "make" && /^[A-Za-z0-9_.\/ -]+::?([^=:]|$)/ && !/^\./) {
    head = $0; sub(/:.*/, "", head); rest = $0; sub(/^[^:]*::?/, "", rest)
    if (rest ~ /^[^;]*[^;=]=/) next  # a variable for one target
    if (match(rest, /;/)) { more(substr(rest, RSTART + 1)); rest = substr(rest, 1, RSTART - 1) }
    sub(/#.*/, "", rest); sub(/\|.*/, "", rest)
    names = split(trim(head), all, /[ \t]+/); name = all[1]; first = trim(rest)
  } else if (type == "just" && /^@?[A-Za-z_][A-Za-z0-9_-]*([ \t][^:]*)?:([^=]|$)/ && !/^(set|export|alias|import|mod)[ \t]/) {
    head = $0; sub(/^@/, "", head); sub(/[ \t:].*/, "", head); rest = $0; sub(/^[^:]*:/, "", rest); sub(/#.*/, "", rest)
    names = 1; name = all[1] = head; first = trim(rest)
  }
  next
}

type == "task" {
  if (/^[ \t]*(#|$)/) next
  match($0, /^ */); indent = RLENGTH; line = trim($0)
  if (!indent) { flush(); in_tasks = line ~ /^tasks:/; level = -1; next }
  if (!in_tasks) next
  if (level < 0) level = indent
  if (indent == level && match(line, /^("[^"]+"|'[^']+'|[^ "'][^ ]*):([ \t]|$)/)) {
    flush(); head = substr(line, 1, RLENGTH); sub(/:[ \t]*$/, "", head); gsub(/^["']|["']$/, "", head)
    names = 1; name = all[1] = head; rest = trim(substr(line, RLENGTH + 1)); part = ""
    if (rest != "" && rest !~ /^[{[]/) more(rest)
    next
  }
  if (line ~ /^[a-z]+:/ && line !~ /^- /) {
    part = line; sub(/:.*/, "", part); rest = line; sub(/^[a-z]+:[ \t]*/, "", rest)
    if (part ~ /^cmds?$/ && rest !~ /^[|>]?-?$/) more(rest)
    if (part == "deps") { gsub(/[][,]/, " ", rest); first = trim(rest) }
    next
  }
  if (part == "deps") { sub(/^- /, "", line); sub(/^task:[ \t]*/, "", line); first = trim(first " " line) }
  else if (part ~ /^cmds?$/) { sub(/^- /, "", line); sub(/^cmd:[ \t]*/, "", line); if (sub(/^task:[ \t]*/, "", line)) line = "task " line; if (line !~ /^[|>]-?$/) more(line) }
  next
}

# pyproject.toml, Pipfile. Each tool has its own table for this.
function toml_name(t) { t = trim(t); gsub(/^["']|["']$/, "", t); return t }
function toml_value(t,    q) {
  t = trim(t)
  if (t ~ /^\{/) { if (!match(t, /(cmd|shell|script|composite|sequence|chain)[ \t]*=[ \t]*/)) return t; t = substr(t, RSTART + RLENGTH) }
  if (t ~ /^\[/) { gsub(/^\[|\].*$/, "", t); gsub(/["'][ \t]*,[ \t]*["']/, " ", t); gsub(/["',]/, " ", t); gsub(/[ \t]+/, " ", t); return trim(t) }
  gsub(/^("""|''')|("""|''')$/, "", t)
  q = substr(t, 1, 1)
  if (q == "\"" && match(t, /^"([^"\\]|\\.)*"/) || q == sq && match(t, /^'[^']*'/)) t = substr(t, 2, RLENGTH - 2)
  return plain(t)
}
function toml_line(t,    k, v) {
  if (!match(t, /^[ \t]*("[^"]+"|'[^']+'|[A-Za-z0-9_.:-]+)[ \t]*=/)) return
  k = toml_name(substr(t, 1, RLENGTH - 1)); v = substr(t, RLENGTH + 1)
  if (section ~ /^(project|tool\.(poetry|pdm|rye))\.scripts$|^tool\.(poe|taskipy|pixi)\.tasks$|^scripts$/) found(here, k, toml_value(v))
  else if (section ~ /^tool\.hatch\.envs\.[^.]+\.scripts$/) { split(section, p, "."); found(here, (p[4] == "default" ? "" : p[4] ":") k, toml_value(v)) }
  else if (section ~ /^tool\.(poe|pixi)\.tasks\./ && k ~ /^(cmd|shell|script|sequence|expr)$/) { v = toml_value(v); k = section; sub(/^tool\.(poe|pixi)\.tasks\./, "", k); found(here, toml_name(k), v) }
}
type == "toml" {
  if (open != "") {
    open = open " " trim($0)
    if (until == "]" ? /\]/ : index($0, until)) { toml_line(open); open = "" }
    next
  }
  if (/^[ \t]*\[/) { section = trim($0); sub(/^\[+[ \t]*/, "", section); sub(/[ \t]*\].*$/, "", section); next }
  if (/^[ \t]*(#|$)/) next
  if (/=[ \t]*\[[^]]*$/) { until = "]"; open = $0; next }
  if (/=[ \t]*("""|''')/) { until = index($0, "\"\"\"") ? "\"\"\"" : "'''"; line = $0; if (gsub(until, "", line) < 2) { open = $0; next } }
  toml_line($0)
}

END { flush(); for (i = 1; i <= total; i++) { split(order[i], p, S); if (!(p[1] in broken)) found(p[1], p[2], script[order[i]]) } }

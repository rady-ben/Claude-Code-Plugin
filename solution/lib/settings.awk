# Adds one entry to a list of permission rules in a Claude Code settings file, or takes it out again, and leaves the rest
# of the file as it is.  VALUE="Bash(npm install *)" awk -v job=add|remove -v list=deny -f settings.awk VALUES FILE
# VALUES is what json.awk says about FILE. Exits with 4 when there is nothing to change, and with 3 when it can't.
BEGIN { S = "\037"; new = ENVIRON["VALUE"]; gsub(/\\/, "&&", new); gsub(/"/, "\\\"", new) }
function above(p) { return p ~ /\036/ ? substr(p, 1, match(p, /\036[^\036]*$/) - 1) : "" }
function children(p,    i, j, t) {  # child: what is in this object or array, in order
  kids = 0
  for (i = 1; i <= n; i++) if (path[i] != "" && above(path[i]) == p) {
    for (j = ++kids; j > 1 && began[child[j - 1]] > began[i]; j--) child[j] = child[j - 1]
    child[j] = i
  }
}
function indent(at,    t) { t = substr(text, 1, at - 1); sub(/.*\n/, "", t); return t ~ /^[ \t]*$/ ? t : "" }
function put(at, from, with) { text = substr(text, 1, at - 1) with substr(text, from) }
function insert(p, what, rows,    i, gap, ind) {  # at the start of object or array p
  i = at[p]; children(p)
  if (kids) {
    gap = substr(text, from[i] + 1, began[child[1]] - from[i] - 1)
    put(began[child[1]], began[child[1]], rows (gap == "" ? " " : gap)); return
  }
  ind = indent(began[i]); put(from[i] + 1, to[i], "\n" ind unit what "\n" ind)
}
function list_at(ind) { return "\"" list "\": [\n" ind unit "\"" new "\"\n" ind "]" }
function cut(i,    p, j, me) {
  p = above(path[i]); children(p)
  for (j = 1; j <= kids; j++) if (child[j] == i) me = j
  if (me < kids) put(began[i], began[child[me + 1]], "")
  else if (me > 1) put(to[child[me - 1]] + 1, to[i] + 1, "")
  else if (p == "") text = "{}"
  else cut(at[p])
}
FILENAME == ARGV[1] { split($0, c, S); if (c[3] == "error") exit failed = 3; n++; path[n] = c[2]; type[n] = c[3]; from[n] = c[4]; to[n] = c[5]; began[n] = c[6]; value[n] = c[7]; at[c[2]] = n; next }
{ text = text (lines++ ? "\n" : "") $0 }
END {
  if (failed) exit failed
  p = "permissions"; l = p "\036" list
  if (!("" in at) || type[at[""]] != "{" || ((p in at) && type[at[p]] != "{") || ((l in at) && type[at[l]] != "[")) exit 3
  children(""); unit = kids ? indent(began[child[1]]) : ""; if (unit == "") unit = "  "
  found = 0; if (l in at) { children(l); for (i = 1; i <= kids; i++) if (type[child[i]] == "string" && value[child[i]] == new) found = child[i] }
  if (job == "remove") { if (!found) exit 4; cut(found) }
  else if (found) exit 4
  else if (l in at) insert(l, "\"" new "\"", "\"" new "\",")
  else if (p in at) { children(p); ind = kids ? indent(began[child[1]]) : indent(began[at[p]]) unit; insert(p, list_at(ind), list_at(ind) ",") }
  else insert("", "\"permissions\": {\n" unit unit list_at(unit unit) "\n" unit "}", "\"permissions\": {\n" unit unit list_at(unit unit) "\n" unit "},")
  print text
}

# Reads JSON files and prints one line for each value in them, with columns separated by \037:
#   file, path (its parts separated by \036), type, first character, last character, first character of "key": value,
#   the value as it is written (a string without its quotes, and still escaped; nothing for an object or an array)
# Objects and arrays come after what is in them. Line comments are skipped. A file that isn't valid JSON ends with a
# line of the type "error". Run it with LC_ALL=C, so that positions count bytes.
function path(    i, p) { for (i = 1; i <= deep; i++) p = p (i > 1 ? "\036" : "") part[i]; return p }
function put(type, from, to, value,    began) {
  began = (deep && kind[deep] == "{") ? key_at[deep] : from
  print file, path(), type, from, to, began, value
  wants = deep ? "," : "end"
}
function value_next() { if (kind[deep] == "[" && wants != ":") part[deep] = ++count[deep] }
function opens(c, at) { value_next(); deep++; kind[deep] = c; open_at[deep] = at; count[deep] = 0; part[deep] = ""; wants = "first" }
function closes(c, at,    from) {
  if (!deep || kind[deep] != c || wants == ":" || wants == "value") return 0
  from = open_at[deep]; deep--
  put(c, from, at, "")
  return 1
}
function ends() { if (file != "" && !broken && (deep || wants != "end")) print file, "", "error", 0, 0, 0, "" }
function token(t, at,    c) {
  c = substr(t, 1, 1)
  if (c == "{" || c == "[") { if (wants == "," || wants == "end" || (kind[deep] == "{" && deep && wants != "value")) return 0; opens(c, at); return 1 }
  if (c == "}") return closes("{", at)
  if (c == "]") return closes("[", at)
  if (c == ",") { if (wants != "," || !deep) return 0; wants = kind[deep] == "{" ? "key" : "value"; return 1 }
  if (c == ":") { if (wants != ":") return 0; wants = "value"; return 1 }
  if (deep && kind[deep] == "{" && (wants == "first" || wants == "key")) {
    if (c != "\"") return 0
    part[deep] = substr(t, 2, length(t) - 2); key_at[deep] = at; wants = ":"
    return 1
  }
  if (wants == "," || wants == ":" || wants == "end") return 0
  value_next()
  if (c == "\"") put("string", at, at + length(t) - 1, substr(t, 2, length(t) - 2))
  else put("other", at, at + length(t) - 1, t)
  return 1
}
BEGIN { OFS = "\037" }
FNR == 1 { ends(); file = FILENAME; deep = broken = at = 0; wants = "value" }
broken { next }
{
  rest = $0; col = at + 1; at += length($0) + 1
  while (rest != "") {
    if (match(rest, /^[ \t\r]+/)) { col += RLENGTH; rest = substr(rest, RLENGTH + 1); continue }
    if (rest ~ /^\/\//) break
    if (!match(rest, /^"([^"\\]|\\.)*"/) && !match(rest, /^[-+.0-9A-Za-z]+/) && !match(rest, /^[][{},:]/) || !token(substr(rest, 1, RLENGTH), col)) {
      broken = 1; print file, "", "error", 0, 0, 0, ""; next
    }
    col += RLENGTH; rest = substr(rest, RLENGTH + 1)
  }
}
END { ends() }

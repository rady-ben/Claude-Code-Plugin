# Which checks are about which files.  awk -f paths.awk CHECKS PATHS
# CHECKS: one on each line, as watch-for-breaks keeps them. PATHS: files, from the top folder of the project.
# Prints for each file and each check about it: the file, and the check.
function pattern(p,    out, i, n, c, deep) {  # like in .gitignore: without a / in it, at any depth; a folder is all that is in it
  sub(/^\//, "", p); deep = p !~ /\//
  n = length(p); out = ""
  for (i = 1; i <= n; i++) {
    c = substr(p, i, 1)
    if (substr(p, i, 3) == "**/") { out = out "(.*/)?"; i += 2 }
    else if (substr(p, i, 2) == "**") { out = out ".*"; i++ }
    else if (c == "*") out = out "[^/]*"
    else if (c == "?") out = out "[^/]"
    else if (c ~ /[A-Za-z0-9_\/ -]/) out = out c
    else if (c == "\\" || c == "^") out = out "\\" c
    else out = out "[" c "]"
  }
  if (p ~ /\/$/) return "^" out
  return (deep ? "(^|/)" : "^") out "(/|$)"
}
function about(file, list,    w, n, i) {
  n = split(list, w, "\036")
  for (i = 1; i <= n; i++) if (w[i] != "" && file ~ pattern(w[i])) return 1
  return 0
}
BEGIN { FS = "\037" }
FILENAME == ARGV[1] { n++; line[n] = $0; folder[n] = $2; what[n] = $3; value[n] = $4; files[n] = $6; next }
{
  own = $0 ~ /(^|\/)(CLAUDE(\.local)?|AGENTS)\.md$/ || $0 ~ /(^|\/)\.claude\//  # rules are not code
  for (i = 1; i <= n; i++) {
    if (what[i] == "command") continue
    inside = folder[i] == "." || index($0, folder[i] "/") == 1
    if (what[i] == "protects") { if ((inside || value[i] ~ /\//) && about($0, value[i])) print $0 "\037" line[i]; continue }
    if (own || !inside || (files[i] != "" && !about($0, files[i]))) continue
    print $0 "\037" line[i]
  }
}

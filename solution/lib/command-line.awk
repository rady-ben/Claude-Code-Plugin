# Works out what a shell command line runs, also through &&, cd, sudo, npx, $( ) and scripts that call other scripts, and
# which guards it meets. It only reads the text: nothing is run. Run it with LC_ALL=C.
#
#   awk -v root=/project -v from=/project/web -f command-line.awk COMMANDS GUARDS LINE
#
# COMMANDS: from project-commands.awk. GUARDS: number, folder it holds in, and either the words of a command, such as
# "npm install", or a command of the project: "deploy in package.json". LINE: the command line.
# It prints, with columns separated by \037:
#   ran, file, name, partial, typed   a command of the project that the line runs (partial: not all of it; typed: not by its
#                                     name, but with what it runs)
#   missing, file, name               one that isn't there
#   words, the command                each command on the line itself, without sudo and the like
#   writes, file                      a file of the project that the line itself changes: > file, tee, sed -i, cp, mv, rm...
#   hit, guard number, sure, passed   a guard that the line meets. sure: if the line ends well, this command did too.
#                                     passed: the guards met earlier on the line, if this only runs when they ended well.
BEGIN { S = "\037"; sq = "\047"; folder = place(from == "" ? root : from, "") }

# --- Folders, from the top of the project ---
function place(p, dir,    part, n, i, out) {
  if (p ~ /^~/) return "//"
  if (p ~ /^\//) { if (p == root) return ""; if (index(p, root "/") != 1) return "//"; p = substr(p, length(root) + 2) }
  else if (dir == "//") return dir
  else p = dir "/" p
  n = split(p, part, "/"); out = ""
  for (i = 1; i <= n; i++) {
    if (part[i] == "" || part[i] == ".") continue
    if (part[i] != "..") { out = out (out != "" ? "/" : "") part[i]; continue }
    if (out == "") return "//"
    if (!sub(/\/[^\/]*$/, "", out)) out = ""
  }
  return out
}
function within(dir, top) { return top == "" ? 1 : dir == top || index(dir, top "/") == 1 }

function writes(p, dir) {
  if (p == "" || p ~ /[$`]/ || (p = place(p, dir)) == "//" || p == "" || (p in written)) return
  written[p] = 1; print "writes" S p
}
function file_command(b, m, dir,    a, f, i, n, x, t, last) {  # a command that changes the files it is given
  for (i = 1; i <= m; i++) a[i] = b[i]
  t = a[1]; if (t == "git" && a[2] ~ /^(mv|rm)$/) { t = a[2]; a[2] = "-" }
  if (t !~ /^(tee|touch|truncate|rm|unlink|rmdir|mv|cp|ln|install|sed|gsed|perl)$/) return
  if (t ~ /^(sed|gsed|perl)$/) { last = 0; for (i = 2; i <= m; i++) { if (a[i] ~ /^(-[A-Za-z]*i|--in-place)/) last = 1; if (a[i] ~ /^-[A-Za-z]*[ef]$/) n = 1 }; if (!last) return }
  x = 0
  for (i = 2; i <= m; i++) {
    if (a[i] == "" || (a[i] ~ /^-/ && a[i] != "-")) { if (a[i] ~ /^-[A-Za-z]*[ef]$/ && t ~ /^(sed|gsed|perl)$/) i++; continue }
    if (a[i] == "-") continue
    if (t ~ /^(sed|gsed|perl)$/ && !n) { n = 1; continue }  # the script
    f[++x] = a[i]
  }
  if (t ~ /^(cp|ln|install|mv)$/) {
    if (x < 2) return
    last = f[x]; writes(last, dir)
    for (i = 1; i < x; i++) { if (t == "mv") writes(f[i], dir); n = f[i]; sub(/\/+$/, "", n); sub(/.*\//, "", n); if (n != "" && n != "." && last !~ /^\/dev\//) writes(last "/" n, dir) }
  } else for (i = 1; i <= x; i++) writes(f[i], dir)
}

# --- The line ---
function inner(ch, n, i,    deep, quote) {  # from $( or a backtick on: got is what is in it; returns where it ends
  got = ""
  if (ch[i] == "`") { for (i++; i <= n && ch[i] != "`"; i++) got = got ch[i]; return i }
  deep = 1; quote = ""
  for (i += 2; i <= n; i++) {
    if (quote != "") { if (ch[i] == quote) quote = "" }
    else if (ch[i] == sq || ch[i] == "\"") quote = ch[i]
    else if (ch[i] == "(") deep++
    else if (ch[i] == ")" && !--deep) return i
    got = got ch[i]
  }
  return i
}
function read_line(text, dir, depth,    ch, n, i, c, w, has, word, k, op, skip, up, ups, stop, stops, t, above) {
  if (depth > 6) return
  above = level; level = depth
  n = split(text, ch, ""); w = ""; has = k = skip = ups = stops = 0
  for (i = 1; i <= n + 1; i++) {
    c = i <= n ? ch[i] : "\n"
    if (c == "\\" && i < n) { i++; if (ch[i] != "\n") { w = w ch[i]; has = 1 }; continue }
    if (c == sq) { has = 1; for (i++; i <= n && ch[i] != sq; i++) w = w ch[i]; continue }
    if (c == "\"") {
      has = 1
      for (i++; i <= n && ch[i] != "\""; i++) {
        if (ch[i] == "\\" && i < n) { i++; w = w ch[i] }
        else if (ch[i] == "`" || (ch[i] == "$" && ch[i + 1] == "(")) { i = inner(ch, n, i); t = got; read_line(t, dir, depth + 1); w = w "$" }
        else w = w ch[i]
      }
      continue
    }
    if (c == "`" || (c == "$" && ch[i + 1] == "(")) { i = inner(ch, n, i); t = got; read_line(t, dir, depth + 1); w = w "$"; has = 1; continue }
    if (c == "#" && !has) { while (i <= n && ch[i] != "\n") i++; i--; continue }
    if (c == "<" || c == ">" || (c == "&" && ch[i + 1] == ">")) {  # to or from a file
      if (w ~ /^[0-9]+$/) { w = ""; has = 0 }
      if (has) { if (skip) { if (skip == 2 && !expanding) writes(w, dir); skip = 0 } else word[++k] = w; w = ""; has = 0 }
      if (c != "&" && ch[i + 1] == "(") { i = inner(ch, n, i); t = got; read_line(t, dir, depth + 1); w = "$"; has = 1; continue }
      if (c == "<" && ch[i + 1] == "<" && ch[i + 2] != "<") {  # text that follows on the next lines
        i += 2; if (ch[i] == "-") i++
        while (ch[i] == " ") i++
        for (t = ""; i <= n && ch[i] !~ /[ \t\n;&|)]/; i++) if (ch[i] != "\"" && ch[i] != sq && ch[i] != "\\") t = t ch[i]
        stop[++stops] = t; i--; continue
      }
      op = c == "<" ? 1 : 2
      while (ch[i + 1] ~ /^[<>&|]$/) { i++; if (ch[i] == "&" && c != "&") op = 1 }  # 2>&1 is no file
      skip = op; continue
    }
    if (c == " " || c == "\t") { if (has) { if (skip) { if (skip == 2 && !expanding) writes(w, dir); skip = 0 } else word[++k] = w; w = ""; has = 0 }; continue }
    if (c !~ /[\n;&|()]/) { w = w c; has = 1; continue }
    if (has) { if (skip) { if (skip == 2 && !expanding) writes(w, dir); skip = 0 } else word[++k] = w; w = ""; has = 0 }
    skip = 0; op = i > n ? "end" : c
    if ((c == "&" || c == "|") && ch[i + 1] == c) { op = c c; i++ }
    if (k) { dir = one(word, k, dir, op, depth); k = 0 }
    else if (op == ";" || op == "|" || op == "||" || op == "&") after(op, depth)
    if (c == "(") up[++ups] = dir
    if (c == ")" && ups) dir = up[ups--]
    if (c == "\n" && stops) {
      for (t = 1; t <= stops; t++) while (i < n) {
        for (w = ""; ++i <= n && ch[i] != "\n"; ) w = w ch[i]
        sub(/^\t+/, "", w); if (w == stop[t]) break
      }
      stops = 0; w = ""
    }
  }
  level = above
}
function after(op, depth,    i) {  # what comes next: does it only run when everything so far ended well?
  if (depth || op == "&&" || op == ")" || op == "end" || op == "(") return
  passed = ""
  for (i = first_hit; i <= hits; i++) hit_sure[i] = 0
  first_hit = hits + 1
}

# --- One command of it ---
function one(word, k, dir, op, depth,    a, m, s, w, i, t) {
  for (s = 1; s <= k; s++) {
    w = word[s]
    if (w ~ /^(if|then|do|else|elif|while|until|!|\{|\}|done|fi|esac)$/ || w ~ /^[A-Za-z_][A-Za-z0-9_]*\+?=/) continue
    if (w !~ /^(command|builtin|exec|nohup|noglob|corepack|caffeinate|sudo|doas|env|timeout|gtimeout|nice|stdbuf|time|xargs)$/) break
    while (word[s + 1] ~ /^-/ && s < k) { s++; if (word[s] ~ /^-[ugChnskIPLdE]$/ && word[s + 1] !~ /^-/) s++ }
    if (w ~ /timeout/) s++
  }
  m = 0; for (; s <= k; s++) a[++m] = word[s]
  if (m) {
    sub(/^.*\/\.?bin\//, "", a[1])
    if (a[1] == "cd" || a[1] == "pushd") {
      t = a[2] == "--" ? a[3] : a[2]
      if (t !~ /\$/ && t != "-") dir = t == "" ? "//" : place(t, dir)
    } else if (a[1] ~ /^(ba|z|da|k)?sh$/ && a[2] ~ /^-[a-z]*c$/) read_line(a[3], dir, depth + 1)
    else if (a[1] == "eval") { t = ""; for (i = 2; i <= m; i++) t = t " " a[i]; read_line(t, dir, depth + 1) }
    else plain(a, m, dir, depth)
  }
  after(op, depth)
  return dir
}
function plain(a, m, dir, depth,    v, n, i, w, t, b, k, any, file, name) {
  if (!expanding) file_command(a, m, dir)
  t = a[1]; n = 0; any = 0; file = ""
  for (i = 1; i <= m; i++) {  # v: without the options that say where it runs
    w = a[i]
    if ((t ~ /^(npm|pnpm|yarn|bun)$/ && w ~ /^(--prefix|--dir|--cwd|-C)$/) || (t ~ /^(git|make|gmake|task)$/ && w ~ /^(-C|--directory|-d)$/) || (t == "composer" && w == "-d")) { dir = place(a[++i], dir); continue }
    if ((t ~ /^(npm|pnpm|yarn|bun)$/ && w ~ /^--(prefix|dir|cwd)=/) || (t ~ /^(g?make|composer)$/ && w ~ /^--(directory|working-dir)=/)) { sub(/^[^=]*=/, "", w); dir = place(w, dir); continue }
    if (t ~ /^(npm|pnpm|bun)$/ && w ~ /^(--filter|-F|--workspace)(=|$)/ || t == "npm" && w == "-w") { any = 1; if (w !~ /=/) i++; continue }
    if (t == "yarn" && w == "workspace" && n == 1) { any = 1; i++; continue }
    if (t == "git" && w == "-c") { i++; continue }
    if (t ~ /^(g?make|just)$/ && w == "-f") { file = place(a[++i], dir); continue }
    v[++n] = w
  }
  if (dir != "//" && !expanding && !depth) {
    t = v[1]; for (i = 2; i <= n; i++) t = t " " v[i]
    print "words" S t
  }
  if (!expanding) meet(v, n, dir)
  project(v, n, dir, any, file)
  if (expanding) return
  # npx jest, pnpm exec jest, poetry run pytest: the command in it
  t = v[1]; i = 0
  if (t ~ /^(npx|pnpx|bunx|uvx)$/) i = 2
  else if ((t ~ /^(npm|pnpm|yarn|bundle|composer)$/ && v[2] ~ /^(exec|dlx|x)$/) || (t == "bun" && v[2] == "x") || (t ~ /^(poetry|uv|pipenv|pdm|rye|hatch|pixi)$/ && v[2] == "run")) i = 3
  if (!i) return
  while (i < n && v[i] ~ /^-/) i += v[i] ~ /^(-p|--package|--with)$/ ? 2 : 1
  k = 0; for (; i <= n; i++) b[++k] = v[i]
  if (k) { sub(/@[^@\/]*$/, "", b[1]); sub(/^.*\/\.?bin\//, "", b[1]); meet(b, k, dir); project(b, k, dir, any, "") }
}

# --- Commands of the project ---
function near(dir, type, any,    d) {  # the nearest file of this type, in this folder or above it
  for (d = dir; d != "//"; ) {
    if ((d, type) in file_at) return file_at[d, type]
    if (d == "" || type == "make") return ""
    if (!sub(/\/[^\/]*$/, "", d)) d = ""
  }
  return ""
}
function type_of(f) {
  f = tolower(f); sub(/.*\//, "", f)
  return f ~ /makefile$/ ? "make" : f ~ /justfile$/ ? "just" : f ~ /^taskfile/ ? "task" : f ~ /^deno/ ? "deno" : f
}
function project(v, n, dir, any, file,    t, w, i, j, x, nx, name, type, sure, f, args, p) {
  if (dir == "//") return
  nx = 0; for (i = 2; i <= n; i++) if (v[i] !~ /^-/ ) x[++nx] = v[i]
  t = v[1]; w = x[1]; type = ""; args = nx; sure = 1
  if (t == "npm" && w ~ /^(run|run-script|rum)$/ || t ~ /^(pnpm|yarn|bun)$/ && w == "run") { type = "package.json"; name = x[2]; args -= 2 }
  else if (t ~ /^(npm|pnpm)$/ && w ~ /^(test|t|tst|start|stop|restart)$/) { type = "package.json"; name = w ~ /^(t|tst)$/ ? "test" : w; args-- }
  else if (t ~ /^(pnpm|yarn|bun)$/ && !(t == "bun" && w == "test")) { type = "package.json"; name = w; args--; sure = 0 }
  else if (t == "node" && v[2] == "--run") { type = "package.json"; name = v[3]; args-- }
  else if (t == "composer") { type = "composer.json"; if (w ~ /^run(-script)?$/) { name = x[2]; args -= 2 } else { name = w; args--; sure = 0 } }
  else if (t == "deno" && w == "task") { type = "deno"; name = x[2]; args -= 2 }
  else if (t == "just" || t == "task") { type = t; name = w; args-- }
  else if (t == "poe") { type = "pyproject.toml"; name = w; args-- }
  else if (t ~ /^(poetry|uv|pdm|rye|hatch|pixi)$/ && w == "run") { type = "pyproject.toml"; name = x[2]; args -= 2; sure = 0 }
  else if (t == "pipenv" && w == "run") { type = "pipfile"; name = x[2]; args -= 2; sure = 0 }
  else if (t ~ /^g?make$/) {
    f = file != "" ? file : near(dir, "make"); if (f == "") return
    for (i = j = 1; i <= nx; i++) if (x[i] !~ /=/) { ran(f, x[i], 0, dir, 1); j = 0 }
    if (j && (f in default_of)) ran(f, default_of[f], 0, dir, 1)
    return
  }
  if (type != "" && name != "") {
    if (any) {
      for (i = 1; i <= files; i++) if (type_of(file_name[i]) == type && ((file_name[i], name) in body)) ran(file_name[i], name, args > 0, dir, 1)
      return
    }
    f = near(dir, type)
    if (f == "" && type == "task") f = near(dir, type = "pyproject.toml")
    if (f == "") return
    if (sure || ((f, name) in body)) { ran(f, name, args > 0, dir, sure); return }
  }
  if (expanding) return
  # What a command of the project runs, typed out instead of by its name.
  p = v[1]; for (i = 2; i <= n; i++) p = p " " v[i]
  for (i = 1; i <= commands; i++) {
    t = plain_body[i]
    if (t == "" || (index(p " ", t " ") != 1)) continue
    if (t !~ / / && t !~ /\// && t != p) continue
    w = command_file[i]; if (!sub(/\/[^\/]*$/, "", w)) w = ""
    if (within(dir, w)) { typed = 1; ran(command_file[i], command_name[i], substr(p, length(t) + 1) ~ / [^-]/, dir, 1); typed = 0 }
  }
}
function ran(f, name, partial, dir, sure,    i, g, part, n, was, was_loose) {
  if (!((f, name) in body)) { if (!expanding) print "missing" S f S name; return }
  if ((f, name) in running) return
  if (!expanding && !((f, name, partial) in told)) { told[f, name, partial] = 1; print "ran" S f S name S partial S typed + 0 }
  for (g = 1; g <= guards; g++) if (guard_file[g] == f && guard_name[g] == name && within(dir, guard_folder[g])) hit(g, partial)
  running[f, name] = 1; was = expanding; was_loose = loose; expanding = 1
  i = f; if (!sub(/\/[^\/]*$/, "", i)) i = ""
  if (type_of(f) ~ /^(package|composer)\.json$/) { if ((f, "pre" name) in body) ran(f, "pre" name, 0, i, 1); if ((f, "post" name) in body) ran(f, "post" name, 0, i, 1) }
  n = split(first[f, name], part, /[ \t]+/)
  for (g = 1; g <= n; g++) if ((f, part[g]) in body) ran(f, part[g], 0, i, 1)
  g = body[f, name]; gsub(/@php /, "php ", g); if (f ~ /composer\.json$/) gsub(/(^|&& )@/, "&composer run ", g); gsub(/@composer/, "composer", g)
  gsub(/\$\(MAKE\)|\$\{MAKE\}/, "make", g)
  if (partial || g ~ /;|\|/) loose = 1  # it can end well although a command in it failed
  read_line(g, i, 1)
  expanding = was; loose = was_loose; delete running[f, name]
}

# --- Guards ---
function meet(v, n, dir,    g, i, j, k, ok, w) {
  for (g = 1; g <= guards; g++) {
    if (guard_name[g] != "" || !within(dir == "//" ? "" : dir, guard_folder[g]) || (dir == "//" && guard_folder[g] != "")) continue
    k = split(guard_text[g], w, " "); ok = 1; j = 1
    for (i = 1; i <= k && ok; i++) {
      if (w[i] ~ /^-/) { ok = has_flag(v, n, w[i]); continue }
      while (j <= n && v[j] ~ /^-/) j++
      if (v[j] != w[i]) ok = 0
      j++
    }
    if (ok) hit(g, 0)
  }
}
function has_flag(v, n, flag,    i, j, all, c) {
  for (i = 2; i <= n; i++) if (v[i] == flag || index(v[i], flag "=") == 1) return 1
  if (flag !~ /^-[A-Za-z]+$/) return 0
  all = 1
  for (j = 2; j <= length(flag); j++) { c = 0; for (i = 2; i <= n; i++) if (v[i] ~ /^-[A-Za-z]+$/ && index(v[i], substr(flag, j, 1))) c = 1; all = all && c }
  return all
}
function hit(g, partial) {
  hits++; hit_guard[hits] = guard_id[g]; hit_sure[hits] = !partial && !loose && level <= (expanding ? 1 : 0); hit_passed[hits] = passed
  if (!partial && level <= (expanding ? 1 : 0)) passed = passed (passed != "" ? "," : "") guard_id[g]
}

FILENAME == ARGV[1] {
  split($0, c, S)
  if (c[2] == "") { files++; file_name[files] = c[1]; t = c[1]; if (!sub(/\/[^\/]*$/, "", t)) t = ""; if (!((t, type_of(c[1])) in file_at)) file_at[t, type_of(c[1])] = c[1]; next }
  if (c[4] != "command") next
  if (!(c[1] in default_of)) default_of[c[1]] = c[2]
  body[c[1], c[2]] = c[3]; first[c[1], c[2]] = c[5]
  commands++; command_file[commands] = c[1]; command_name[commands] = c[2]
  t = c[3]; if (t ~ /[;&|<>]/) t = ""; gsub(/["'\\]/, "", t); gsub(/[ \t]+/, " ", t); plain_body[commands] = t
  next
}
FILENAME == ARGV[2] {
  split($0, c, S); guards++; guard_id[guards] = c[1]; guard_folder[guards] = c[2] == "." ? "" : c[2]; guard_text[guards] = c[3]
  if ((t = index(c[3], " in ")) && type_of(substr(c[3], t + 4)) ~ /^(make|just|task|deno|package\.json|composer\.json|pyproject\.toml|pipfile)$/) { guard_name[guards] = substr(c[3], 1, t - 1); guard_file[guards] = substr(c[3], t + 4) }
  next
}
{ line = line (lines++ ? "\n" : "") $0 }
END {
  first_hit = 1; read_line(line, folder, 0)
  for (i = 1; i <= hits; i++) print "hit" S hit_guard[i] S hit_sure[i] S hit_passed[i]
}

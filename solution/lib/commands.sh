# shellcheck shell=bash
# The commands of a project, and what enforces the rules about them. Used by bin/remember-rule and hooks/watch-for-commands,
# which set $root and $tmp and load saved-rules.sh first. The commands themselves stay in the project's own files
# (package.json, Makefile...): they are read there each time, and no copy of them is kept.

lib="${BASH_SOURCE[0]%/*}"
command_file_names=(package.json composer.json deno.json deno.jsonc pyproject.toml Pipfile Makefile makefile GNUmakefile justfile Justfile .justfile Taskfile.yml Taskfile.yaml taskfile.yml)

command_files() {  # every file with commands, from the top of the project
  local name look=()
  if command git rev-parse --git-dir > /dev/null 2>&1; then
    for name in "${command_file_names[@]}"; do look[${#look[@]}]="$name"; look[${#look[@]}]="*/$name"; done
    command git -c core.quotePath=false ls-files -co --exclude-standard -- "${look[@]}"
  else
    for name in "${command_file_names[@]}"; do look[${#look[@]}]=-o; look[${#look[@]}]=-name; look[${#look[@]}]="$name"; done
    find . -maxdepth "$depth" \( "${skip[@]}" \) -prune -o -type f \( -false "${look[@]}" \) -print 2>/dev/null | sed 's|^\./||'
  fi | { grep -vE '(^|/)(node_modules|vendor|\.venv|dist|fixtures|testdata)/' || true; } | sort -u | head -300 |
    while IFS= read -r name; do [ ! -f "$name" ] || printf '%s\n' "$name"; done
}
project_commands() {  # project_commands < FILES: what is in them (see project-commands.awk)
  local f json=() other=()
  while IFS= read -r f; do
    case "$f" in *.json | *.jsonc) json[${#json[@]}]="./$f" ;; *) other[${#other[@]}]="./$f" ;; esac
  done
  { [ "${#json[@]}" = 0 ] || LC_ALL=C awk -f "$lib/json.awk" "${json[@]}"; } |
    LC_ALL=C awk -f "$lib/project-commands.awk" - ${other[@]+"${other[@]}"}
}
what_runs() {  # what_runs COMMANDS GUARDS LINE [FOLDER]: the first three are files (see command-line.awk)
  LC_ALL=C awk -v root="$root" -v from="${4:-$root}" -f "$lib/command-line.awk" "$1" "$2" "$3"
}
word_for() {  # word_for FILE: what its commands are called
  case "${1##*/}" in *akefile) echo target ;; *ustfile) echo recipe ;; *askfile.y* | deno.json*) echo task ;; pyproject.toml) echo command ;; *) echo script ;; esac
}
masked() {  # hides passwords and the like that are part of a command
  LC_ALL=C sed -E 's/([A-Za-z0-9_]*(TOKEN|SECRET|PASS|PWD|KEY|CRED|AUTH|token|secret|passw)[A-Za-z0-9_]*[= ])[^[:space:]"`]+/\1[hidden]/g; s#(://[^/[:space:]:@]+:)[^/[:space:]@]+@#\1[hidden]@#g'
}

# --- Settings files of Claude Code --------------------------------------------------------------------------------
settings_of() {  # settings_of team|personal|everywhere
  case "$1" in team) echo "$root/.claude/settings.json" ;; personal) echo "$root/.claude/settings.local.json" ;; *) echo "$config/settings.json" ;; esac
}
in_settings() {  # in_settings FILE LIST: the permission rules in its "deny" or "ask" list
  local at; at="$(view "$1")"
  [ -f "$at" ] || return 0
  LC_ALL=C awk -f "$lib/json.awk" "$at" |
    LC_ALL=C awk -F '\037' -v list="$2" '$3 == "string" && index($2, "permissions\036" list "\036") == 1 { gsub(/\\"/, "\"", $7); gsub(/\\\\/, "\\", $7); print $7 }'
}
change_settings() {  # change_settings FILE add|remove LIST RULE: in the copy that staging.sh keeps until it is written
  local at code
  if [ ! -s "$(view "$1")" ]; then
    [ "$2" = add ] || return 0
    at="$(stage "$1")"; echo '{}' > "$at"
  fi
  can_write "$1" || return 1
  at="$(stage "$1")"
  LC_ALL=C awk -f "$lib/json.awk" "$at" > "$tmp/values"
  VALUE="$4" LC_ALL=C awk -v "job=$2" -v "list=$3" -f "$lib/settings.awk" "$tmp/values" "$at" > "$tmp/settings" && code=0 || code=$?
  [ "$code" != 4 ] || return 0
  [ "$code" = 0 ] || return 1
  if [ "$(cat "$tmp/settings")" = '{}' ] && ! command git -C "$root" ls-files --error-unmatch -- "$1" > /dev/null 2>&1; then drop "$1"; return 0; fi
  cat "$tmp/settings" > "$at"
}

# --- What enforces which rule -------------------------------------------------------------------------------------
# One small text file beside the settings. Each block is one rule, as it is in the instruction file, what kind it is, what
# breaks it, and whether that is stopped:
#   rule: Install packages with pnpm, never npm.
#   kind: action                            what Claude does: the files it changes, the commands it runs; or
#   kind: style, mechanical                 how the code looks, and a pattern can tell; or
#   kind: style, judgment                   only someone who reads the code can tell
#   blocks: npm install                     never runs
#   asks: deploy in package.json            runs only after the developer said yes
#   before: git commit                      runs only once each "first:" ran well after the last change; or
#   before: finishing                         Claude is done only then
#   first: test in package.json
#   protects: src/checkout/                 Claude doesn't change these files
#   forbids: style=[{]                      code that Claude doesn't write (an extended regular expression, for one line)
#   in: *.tsx                               the files that forbids or the judgment is about
#   instead: Use a class from theme.css.    what Claude should do, said when it is stopped
#   until-merged: redesign                  the rule is over once this branch is merged
#   enforced: yes                           stopped before it happens. "no": only counted when it happens. Without this line,
#                                           commands are stopped, and files and code are counted
#   permission: deny Bash(npm install *)    the permission rule that was added for it; without one, the plugin's hook does it
enforced_file() {  # enforced_file team|personal|everywhere
  case "$1" in
    team) echo "$root/.claude/command-rules.txt" ;; personal) echo "$root/.claude/command-rules.local.txt" ;;
    *) echo "$config/never-say-it-twice/command-rules.txt" ;;
  esac
}
enforced() {  # one line for each line in those files: team|personal|everywhere, number of the block, rule, what, value
  local kind f
  for kind in team personal everywhere; do
    f="$(view "$(enforced_file "$kind")")"
    [ ! -f "$f" ] || awk -v kind="$kind" -v S="$S" '
      { sub(/\r$/, "") }
      /^rule: / { block++; rule = substr($0, 7); next }
      block && match($0, /^(kind|blocks|asks|before|first|protects|forbids|in|instead|until-merged|enforced|permission): /) { print kind S kind block S rule S substr($0, 1, RLENGTH - 2) S substr($0, RLENGTH + 1) }' "$f"
  done
}
merged_branch() {  # merged_branch BRANCH: is it merged in the main branch?
  local into tip
  for into in "$(command git symbolic-ref -q --short refs/remotes/origin/HEAD)" origin/main origin/master main master; do
    [ -n "$into" ] && command git rev-parse -q --verify "$into^{commit}" || continue
    if command git log -n 2000 --merges --format=%s "$into" | B="$1" awk '
      { s = $0; b = ENVIRON["B"]; if (index(s, "Merge branch \047" b "\047") == 1 || index(s, "Merge remote-tracking branch \047origin/" b "\047") == 1) found = 1
        if (s ~ /^Merge pull request #[0-9]+ from /) { sub(/^Merge pull request #[0-9]+ from [^\/]*\//, "", s); if (s == b) found = 1 } }
      END { exit !found }'; then return 0; fi
    # Without a commit that says so: its last commit is in there, and not as one that the branch merely started from.
    for tip in "$1" "origin/$1"; do
      tip="$(command git rev-parse -q --verify "$tip^{commit}")" || continue
      command git merge-base --is-ancestor "$tip" "$into" || continue
      command git rev-list --first-parent "$into" | grep -qxF "$tip" || return 0
    done
  done > /dev/null 2>&1
  return 1
}
in_force() {  # enforced, without the rules that a merged branch ended
  local branch
  enforced > "$tmp/all-enforced"
  awk -F "$S" '$4 == "until-merged" { print $5 }' "$tmp/all-enforced" | sort -u | while IFS= read -r branch; do
    if merged_branch "$branch"; then printf '%s\n' "$branch"; fi
  done > "$tmp/merged"
  awk -F "$S" '
    pass == 1 { merged[$0] = 1; next }
    pass == 2 { if ($4 == "until-merged" && ($5 in merged)) over[$2] = 1; next }
    !($2 in over)' pass=1 "$tmp/merged" pass=2 "$tmp/all-enforced" pass=3 "$tmp/all-enforced"
}
# holding_rule: an awk condition: does the saved text T start with exactly the rule R?
holding_rule='function holds_rule(T, R) { return T == R || (index(T, R " ") == 1 && substr(T, length(R) + 2) ~ /^(Applies: |Until: |Ticket: |Why: |\([^()]*, [0-9-]+\)$)/) }'

# --- A command in a rule ------------------------------------------------------------------------------------------
# copied COMMANDS ITEMS FOLDER < TEXT: the commands that a rule holds a copy of, instead of their name. Prints
#   copy, what the text says, file, name      a command of the project, by how it is started or by what it runs
#   loose, what the text says                 another command, in backticks, that is not in ITEMS (what the rule enforces)
copied() {
  LC_ALL=C awk -F "$S" -v S="$S" -v folder="$3" '
    function holds(text, word,    at, from, b, a) {
      from = 1
      while (at = index(substr(text, from), word)) {
        at += from - 1; b = at > 1 ? substr(text, at - 1, 1) : " "; a = substr(text, at + length(word), 2)
        if (b !~ /[A-Za-z0-9_\/-]/ && a !~ /^([A-Za-z0-9_-]|[:.\/][A-Za-z0-9])/) return at
        from = at + 1
      }
      return 0
    }
    function better(f) { return best == "" || (folder != "" && index(f, folder "/") == 1 && index(best, folder "/") != 1) }
    function look(i, how, plain,    at) {  # is command i written as this? plain: the words are ordinary English too
      how = how (how != "" ? " " : "") name[i]; at = holds(text, how); if (!at) return
      if (plain && substr(text, 1, at - 1) !~ /(`|(^|[^A-Za-z])([Rr]un|[Ww]ith|[Uu]se|[Uu]sing|[Vv]ia|[Tt]hrough|[Cc]all|[Tt]ype) )$/) return
      if (better(file[i])) { best = file[i]; best_name = name[i]; as = how }
    }
    FILENAME == ARGV[1] { if ($4 == "command") { n++; file[n] = $1; name[n] = $2; b = $3; gsub(/["\047`]/, "", b); gsub(/[ \t]+/, " ", b); body[n] = b }; next }
    FILENAME == ARGV[2] { item[++items] = $0; next }
    {
      text = $0; bare = text; gsub(/["\047`]/, "", bare); gsub(/[ \t]+/, " ", bare); best = ""
      for (i = 1; i <= n; i++) {
        t = file[i]; sub(/.*\//, "", t)
        if (t == "package.json") {
          k = split("npm run,npm run-script,pnpm run,yarn run,bun run,yarn,pnpm,node --run", w, ","); for (j = 1; j <= k; j++) look(i, w[j])
          if (name[i] ~ /^(test|start|stop|restart)$/) look(i, "npm")
        } else if (t == "composer.json") { look(i, "composer"); look(i, "composer run"); look(i, "composer run-script") }
        else if (t ~ /^deno/) look(i, "deno task")
        else if (t ~ /akefile$/) look(i, "make", 1)
        else if (t ~ /ustfile$/) look(i, "just", 1)
        else if (t ~ /^[Tt]askfile/) look(i, "task", 1)
        else if (t == "Pipfile") look(i, "pipenv run")
        else { k = split("poe,poetry run,uv run,pdm run,hatch run,rye run,pixi run", w, ","); for (j = 1; j <= k; j++) look(i, w[j]) }
        if (body[i] ~ / / && holds(bare, body[i]) && better(file[i])) { best = file[i]; best_name = name[i]; as = body[i] }
      }
      if (best != "") { print "copy" S as S best S best_name; exit }
      k = split(text, w, "`")
      for (j = 2; j < k; j += 2) {
        if (w[j] !~ /^[^ ]+ [^ ]/ || (w[j] !~ / --?[A-Za-z]/ && w[j] !~ /^(sudo|npm|npx|pnpm|yarn|bun|bunx|node|deno|python3?|pip3?|pipx|poetry|uv|pdm|pytest|tox|ruff|make|just|docker|docker-compose|podman|git|gh|composer|php|bundle|rails|rake|cargo|go|mvn|gradle|\.\/[^ ]+|kubectl|helm|terraform|aws|gcloud|psql|prisma|vitest|jest|eslint|tsc|vite|next|curl|bash|sh) /)) continue
        for (i = 1; i <= items; i++) if (index(w[j] " ", item[i] " ") == 1 || index(item[i] " ", w[j] " ") == 1) break
        if (i > items) { print "loose" S w[j]; exit }
      }
    }' "$1" "$2" -
}

# --- Writing what enforces the rules ------------------------------------------------------------------------------
# enforce_rules: brings the command-rules files and the permission rules in line with the instruction files. Reads
#   $tmp/new-enforced   rule, what, item        what one rule enforces from now on, instead of what it did
#   $tmp/reworded       old wording, new wording
#   $tmp/removed        rules that went away, or - with "all" - every rule that is no longer there
#   $tmp/about          the rules to say it for
# and prints what changed. What is the best way depends on where the rule is saved, so a rule that moves takes it along.
enforce_rules() {
  local f kind at_top ends rule what item was_by list permission file settings message
  touch "$tmp/new-enforced" "$tmp/reworded" "$tmp/removed" "$tmp/about"
  enforced > "$tmp/was"
  [ -s "$tmp/was" ] || [ -s "$tmp/new-enforced" ] || return 0
  { rule_files; staged stage | grep -E '/(CLAUDE(\.local)?|AGENTS)\.md$' || true; } | awk '!seen[$0]++' | while IFS= read -r f; do
    [ ! -f "$(view "$f")" ] || printf '%s\n' "$f"
  done > "$tmp/holders"
  rule_items paragraphs < "$tmp/holders" | while IFS="$S" read -r f _ _ _ _ text; do
    at_top=0; if [ "$f" = "$everywhere" ] || [ "$(folder_of "$f")" = "$root" ]; then at_top=1; fi
    printf '%s\n' "$(kind_of "$f")$S$at_top$S$text"
  done > "$tmp/holding"
  # kind, can it be a permission rule (the top folder, always), rule, what, item, does it always hold
  awk -F "$S" -v S="$S" "$holding_rule"'
    function add(rule, what, item, kind, by) { if (!((rule, what, item) in seen)) { seen[rule, what, item] = 1; n++; r[n] = rule; w[n] = what; i[n] = item; k[n] = kind; b[n] = by } }
    FILENAME != now { now = FILENAME }
    now ~ /\/reworded$/ { becomes[$1] = $2; next }
    now ~ /\/removed$/ { if ($0 == "all") all = 1; else gone[$0] = 1; next }
    now ~ /\/new-enforced$/ { fresh[$1] = 1; if ($3 != "none") add($1, $2, $3, "", 0); next }
    now ~ /\/was$/ { if ($4 == "permission") { had[$1, $2] = 1; next } old[++m] = $0; next }
    { t = ++holders; kind[t] = $1; top[t] = $2; text[t] = $3 }
    END {
      for (j = 1; j <= m; j++) {
        split(old[j], c, S); rule = (c[3] in becomes) ? becomes[c[3]] : c[3]
        if (!(rule in fresh)) add(rule, c[4], c[5], c[1], ((c[1], c[2]) in had))
      }
      for (j = 1; j <= n; j++) {
        split("", is); split("", low); split("", ends)
        for (t = 1; t <= holders; t++) if (holds_rule(text[t], r[j])) {
          is[kind[t]] = 1; if (!top[t]) low[kind[t]] = 1
          rest = substr(text[t], length(r[j]) + 1); if (rest ~ /^ (Applies|Until): /) ends[kind[t]] = 1
        }
        found = 0
        for (t in is) { found = 1; print t S (!(t in low) && !(t in ends)) S r[j] S w[j] S i[j] S !(t in ends) }
        if (!found && !all && !(r[j] in gone) && k[j] != "") print k[j] S b[j] S r[j] S w[j] S i[j] S b[j]
      }
    }' "$tmp/reworded" "$tmp/removed" "$tmp/new-enforced" "$tmp/was" "$tmp/holding" > "$tmp/want"

  for kind in team personal everywhere; do
    file="$(enforced_file "$kind")" settings="$(settings_of "$kind")"
    awk -F "$S" -v kind="$kind" '$1 == kind' "$tmp/want" > "$tmp/mine"
    awk -F "$S" -v kind="$kind" '$1 == kind && $4 == "permission" { print $5 }' "$tmp/was" | sort -u > "$tmp/had"
    [ -s "$tmp/mine" ] || [ -f "$file" ] || continue
    # Which of these a permission rule can do, always and everywhere: a tool command, as it starts, or files by their path.
    # One in the developer's own settings can't name the files of a project.
    awk -F "$S" -v S="$S" -v kind="$kind" '
      FILENAME == ARGV[1] && FNR == NR { if ($4 == "enforced") on[$3] = $5; next }
      ($4 == "blocks" || $4 == "asks") && on[$3] != "no" && $2 == 1 && $5 ~ /^[A-Za-z0-9._][A-Za-z0-9._\/:@-]*( [A-Za-z0-9._\/:@][A-Za-z0-9._\/:@-]*)*$/ && $5 !~ / in / { print $3 S $5 S ($4 == "blocks" ? "deny" : "ask") " Bash(" $5 " *)" }
      $4 == "protects" && on[$3] == "yes" && kind != "everywhere" && ($2 == 1 || ($6 == 1 && $5 ~ /\//)) && $5 ~ /^[A-Za-z0-9._\/*@+-]+$/ {
        print $3 S $5 S "deny Edit(" ($5 ~ /\/./ || ($5 ~ /\/$/) ? "/" : "/**/") $5 ($5 ~ /\/$/ ? "**" : "") ")" }' "$tmp/mine" "$tmp/mine" > "$tmp/can"
    cut -d "$S" -f 3 "$tmp/can" | sort -u > "$tmp/need"
    { grep -vxF -f "$tmp/need" "$tmp/had" || true; } | while IFS= read -r permission; do
      change_settings "$settings" remove "${permission%% *}" "${permission#* }" || echo "Tell the developer: the permission rule ${permission#* } is no longer needed, but $(shown "$settings") could not be changed."
    done
    : > "$tmp/ours"
    while IFS= read -r permission; do
      list="${permission%% *}"
      if in_settings "$settings" "$list" | grep -qxF -- "${permission#* }"; then
        if grep -qxF -- "$permission" "$tmp/had"; then printf '%s\n' "$permission" >> "$tmp/ours"; fi  # otherwise the developer had it already
      elif change_settings "$settings" add "$list" "${permission#* }"; then printf '%s\n' "$permission" >> "$tmp/ours"; fi
    done < "$tmp/need"
    if [ -s "$tmp/mine" ]; then
      if ! can_write "$file"; then echo "Tell the developer: $(shown "$file") can't be written, so the rule is saved but not enforced."; continue; fi
      {
        echo "# What the never-say-it-twice plugin knows about the rules in the instruction files: what breaks them, and what it stops."
        echo "# Each block is one rule. remember-rule writes this file: change the rule with it, and this follows."
        awk -F "$S" -v S="$S" '
          FILENAME ~ /\/ours$/ { ours[$0] = 1; next }
          FILENAME ~ /\/can$/ { can[$1, $2] = $3; next }
          { if (!($3 in block)) order[++n] = $3
            block[$3] = block[$3] "\n" $4 ": " $5; p = can[$3, $5]
            if (($4 == "blocks" || $4 == "asks" || $4 == "protects") && p != "" && (p in ours)) permissions[$3] = permissions[$3] "\npermission: " p }
          END { for (j = 1; j <= n; j++) print "\nrule: " order[j] block[order[j]] permissions[order[j]] }' "$tmp/ours" "$tmp/can" "$tmp/mine"
      } > "$(stage "$file")"
    else drop "$file"; fi
    # Say it for the rules this was about.
    awk -F "$S" -v S="$S" -v settings="$(shown "$settings")" -v file="$(shown "$file")" -v kind="$kind" '
      FILENAME ~ /\/about$/ { about[$0] = 1; next }
      FILENAME ~ /\/ours$/ { ours[$0] = 1; next }
      FILENAME ~ /\/can$/ { can[$1, $2] = $3; next }
      !($3 in about) { next }
      function more(list, name) { return list (list && name ? ", " : "") name }
      { name = "`" $5 "`"; if ($4 !~ /^(protects|forbids)$/ && $5 ~ / in /) sub(/ in /, "` in ", name) && sub(/`$/, "", name); p = can[$3, $5] }
      $4 == "kind" { type = $5; next }
      $4 == "enforced" { on = $5; next }
      $4 == "in" { where = more(where, name); next }
      $4 == "until-merged" { branch = $5; next }
      $4 == "instead" { next }
      { if (p != "" && (p in ours)) by[$4] = more(by[$4], name)
        else if ($4 == "before") before = more(before, $5 == "finishing" ? "Claude is done" : name)
        else if ($4 == "first") first = more(first, name)
        else hook[$4] = more(hook[$4], name) }
      END {
        commands = by["blocks"] by["asks"] hook["blocks"] hook["asks"] before; code = by["protects"] hook["protects"] hook["forbids"]
        if (on == "no" && commands) print "Not stopped, only counted when Claude runs it: " more(hook["blocks"], hook["asks"]) "."
        if (on != "no") {
          if (by["blocks"]) print "Enforced by permission rules in " settings ", because it always holds: never runs " by["blocks"] "."
          if (by["asks"]) print "Enforced by permission rules in " settings ", because it always holds: needs the developer\047s OK for " by["asks"] "."
          if (hook["blocks"]) print "Enforced by a hook of this plugin, because it depends on more than how the command starts: stops " hook["blocks"] "."
          if (hook["asks"]) print "Enforced by a hook of this plugin, because it depends on more than how the command starts: needs the developer\047s OK for " hook["asks"] "."
          if (before) print "Enforced by a hook of this plugin, because it depends on what ran before: before " before ", " first " has to end well."
        }
        if (on == "yes") {
          if (by["protects"]) print "Enforced by permission rules in " settings ", because it always holds: Claude can\047t change " by["protects"] ". Claude Code says only that it is denied by the permission settings: this rule is why."
          if (hook["protects"]) print "Enforced by a hook of this plugin, because it depends on more than the path: Claude can\047t change " hook["protects"] "."
          if (hook["forbids"]) print "Enforced by a hook of this plugin, which reads the code before it is written: stops " hook["forbids"] (where ? " in " where : "") "."
          if (type ~ /judgment/ && !code && !commands) print "Only judgment can tell whether this rule is broken, so it can\047t be blocked reliably. Instead, a hook of this plugin shows Claude the rule just before it changes " (where ? where : "a file") "."
        } else {
          if (code) print "Not stopped, only checked after Claude changes a file, and counted: " more(more(by["protects"], hook["protects"]), hook["forbids"]) (where ? " in " where : "") "."
          if (type ~ /judgment/ && !code && !commands && where) print "Claude checks its own changes against this rule, in " where "."
        }
        if (branch) print "It is over once the branch `" branch "` is merged: nothing is stopped or counted after that."
        if (type || commands || code) print "This is kept in " file ", which belongs with the rule" (kind == "team" ? ": commit them together." : ".")
      }' "$tmp/about" "$tmp/ours" "$tmp/can" "$tmp/mine"
  done
  # Rules that were stopped before and no longer are.
  awk -F "$S" '
    function stops(what, value, on) { return what ~ /^(blocks|asks|before)$/ ? on != "no" : on == "yes" && (what ~ /^(protects|forbids)$/ || (what == "kind" && value ~ /judgment/)) }
    FILENAME ~ /\/reworded$/ { renamed[$1] = 1; next }
    { now = FILENAME ~ /\/want$/; if ($4 == "enforced") on[now, $3] = $5; line[++n] = $0; is_now[n] = now }
    END {
      for (i = 1; i <= n; i++) if (is_now[i]) { split(line[i], c, FS); if (stops(c[4], c[5], on[1, c[3]])) there[c[3]] = 1 }
      for (i = 1; i <= n; i++) if (!is_now[i]) {
        split(line[i], c, FS)
        if (stops(c[4], c[5], on[0, c[3]]) && !(c[3] in there) && !(c[3] in renamed) && !seen[c[3]]++) print "No longer enforced: " c[3]
      }
    }' "$tmp/want" "$tmp/reworded" "$tmp/was"
}

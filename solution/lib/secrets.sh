# shellcheck shell=bash
# Tells whether a text holds a secret, which the plugin never keeps. Needs $root, $depth and $skip (saved-rules.sh).
has_secret() {  # has_secret TEXT [pattern]: a pattern names things such as "password =" without holding one
  local text="$1" env line value
  # Known key formats, private keys, logins in URLs, and long random-looking strings.
  if printf '%s\n' "$text" | grep -qE \
    -e 'sk-[A-Za-z0-9_-]{16,}|[sr]k_(live|test)_[A-Za-z0-9]+|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]+|glpat-[A-Za-z0-9_-]+' \
    -e 'npm_[A-Za-z0-9]{20,}|A(KIA|SIA)[0-9A-Z]{16}|AIza[A-Za-z0-9_-]{30,}|xox[abeprs]-[A-Za-z0-9-]+|eyJ[A-Za-z0-9_-]{10,}\.' \
    -e 'PRIVATE KEY|://[^/[:space:]:@]+:[^/[:space:]@]+@' \
    -e '[0-9a-f]{32,}|[0-9a-f]{8}-([0-9a-f]{4}-){3}[0-9a-f]{12}'; then return 0; fi
  if [ "${2:-}" != pattern ]; then
    # NAME=value pairs, "password is hunter2", "api key: abc123", "token=whatever"
    if printf '%s\n' "$text" | grep -qE '(^|[^A-Za-z0-9_])[A-Z][A-Z0-9_]{2,}=[^[:space:]]+'; then return 0; fi
    if printf '%s\n' "$text" | grep -qiE \
      -e '(passw(or)?d|passphrase|secret|token|api[ _-]?key|access[ _-]?key|credentials?|pin)[^[:alnum:]]*=[^[:alnum:]]*[^[:space:]]+' \
      -e '(passw(or)?d|passphrase|secret|token|key|credentials?|pin)["'\''`]?( is|:)[[:space:]]+[^[:space:]]*[0-9][^[:space:]]*'; then return 0; fi
  fi
  # A run of 20+ characters that mixes capitals, small letters and digits.
  if printf '%s\n' "$text" | grep -oE '[A-Za-z0-9+_-]{20,}' | grep '[A-Z]' | grep '[a-z]' | grep -q '[0-9]'; then return 0; fi
  # Any password, key or token that is in the project's own .env files, in any module. The values are only compared,
  # never printed.
  while IFS= read -r env; do
    case "$env" in *.example | *.sample | *.template) continue ;; esac
    [ -f "$env" ] || continue
    while IFS= read -r line || [ -n "$line" ]; do
      printf '%s' "${line%%=*}" | grep -qiE 'pass|pwd|secret|token|key|cred|dsn|auth|_url' || continue
      value="$(printf '%s' "${line#*=}" | tr -d "\"'\r")"
      [ "${#value}" -ge 6 ] || continue  # skips values like "true", which ordinary rules contain too
      case "$text" in *"$value"*) return 0 ;; esac
    done < <(grep '=' "$env" || true)
  done < <(find "$root" -maxdepth "$depth" \( "${skip[@]}" \) -prune -o -name '.env*' -print 2>/dev/null)
  return 1
}

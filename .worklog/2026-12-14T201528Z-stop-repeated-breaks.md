# Stop a rule being broken again and again

**Their words:**

[pasted: the spec of a new feature that stops a rule from being broken again and again: detecting breaks, first and repeated breaks, how and where to enforce, keeping enforcement in sync, enforcing at once, and asking for confirmation before any change, about 60 lines]

They sent nothing besides the pasted text.

**What I did:**

- I built the feature. A new hook checks what Claude changes against the saved rules, tells Claude what to fix, counts breaks per rule, and after 3 (a setting) has Claude ask: enforce, reformulate, archive or keep as a reminder.
- I extended `remember-rule` with the kind of rule, what breaks it (files, code patterns) and `enforce: yes`, which adds a permission rule or uses a hook. What enforces a rule moves, changes and goes away with it.
- I made every change to rules and settings show its exact lines first. Claude Code then asks the developer before it is written. This also goes for the older features, which saved rules without asking.
- The spec said the plugin already recorded whether a rule is about actions or style. It didn't, so I added that.
- I opened the code of the repo. One of my commands would also have printed two earlier work log entries; it was refused, and I read the code without them.
- A helper agent read the Claude Code docs on hooks and permissions for me.
- I wrote a new test suite, changed the helpers of the three older ones for the extra confirmation step, and tried the plugin in real Claude sessions on a throwaway project. Those showed that Claude Code runs no hook when a permission rule refuses an edit, so the reason is now told at the start of a session and when Claude reads such a file.

**Files changed:**

- new: `solution/hooks/watch-for-breaks`, `solution/hooks/watch-for-breaks.md`, `solution/hooks/confirm-changes`, `solution/bin/rule-breaks`, `solution/lib/breaks.sh`, `solution/lib/staging.sh`, `solution/lib/secrets.sh`, `solution/lib/paths.awk`, `solution/lib/broken-code.awk`, `solution/lib/when-a-change-is-stopped.md`, `solution/lib/when-a-rule-is-broken.md`, `solution/lib/when-a-rule-keeps-breaking.md`, `solution/lib/when-comparing-changes.md`, `tests/watch-for-breaks`
- changed: `solution/bin/remember-rule`, `solution/hooks/hooks.json`, `solution/hooks/reminder.md`, `solution/hooks/watch-for-commands`, `solution/hooks/watch-for-commands.md`, `solution/hooks/watch-for-rules.md`, `solution/lib/command-line.awk`, `solution/lib/commands.sh`, `solution/lib/hook.sh`, `solution/lib/saved-rules.sh`, `solution/.claude-plugin/plugin.json`, `tests/remember-rule`, `tests/watch-for-changes`, `tests/watch-for-commands`

**Where it stands:** done, not committed. All four test suites pass. Not tried: clicking through the menu and the confirmation prompt in an interactive session. `./check` still fails on `README.md`, which is the challenge brief.

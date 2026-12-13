# Plugin notices rules and saves them in CLAUDE.md

**Their words:**

> I want to update this plugin so it will be able to 
> Watches the discussion between Claude and the developer.
> Notices when the developer says a rule worth saving (a habit installation, a constraint, a standard)
> Saves this rule in the Claude.md files with who said it, when, and the reason behind it (if the reason behind it is not said in the discussion, the plugin should ask the developer why this rule is important)

**What I did:**

- I built the first working version of the plugin; `solution/` held only the manifest before.
- I added two hooks: one tells Claude at session start what counts as a rule and how to save it, the other is a short reminder with each message.
- I wrote `remember-rule`, a script that writes the rule in the right CLAUDE.md with the reason, the git user name and the date. It refuses secrets, skips exact duplicates and can replace an outdated line.
- When no reason was given, the rule is saved as "not given yet", Claude asks why, and the answer completes the line.
- I tested the script on edge cases and fixed one flaw I found: adding a reason later overwrote who said the rule and when.
- I ran Claude with only this plugin on a throwaway project, 9 cases on the default model and 2 on Haiku. All behaved as intended, including a password that was left out and a new session that used a saved rule.
- In those runs I had allowed `remember-rule` in advance. I did not test the permission prompt in an interactive session.
- I ran `./check`: one FAIL, because README.md is still the challenge brief. I did not change it.

**Files changed:**

- `solution/.claude-plugin/plugin.json` (description)
- `solution/hooks/hooks.json`
- `solution/hooks/watch-for-rules.md`
- `solution/hooks/reminder.md`
- `solution/bin/remember-rule`

**Where it stands:** done for what was asked, not committed. README.md still has to be replaced before hand-in.

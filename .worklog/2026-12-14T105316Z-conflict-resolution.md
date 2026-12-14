# Contradicting rules: the developer decides

**Their words:**

> I want to add a conflict-resolution feature to the plugin.
>
> Before saving a new rule, the plugin should check whether it contradicts any existing rule (in CLAUDE.md, CLAUDE.local.md, or the plugin's own storage).
>
>
> If there is a conflict, the plugin should show the developer both rules side by side and offer these options:
>
> 1. Replace: the new rule wins. The old rule is archived, with a note saying what replaced it and when. Keep the archived rules out of the CLAUDE.md / CLAUDE.local.md file. Never inject into Claude's context
> 2. Keep the old rule: the new rule is discarded.
> 3. Scope both: both rules stay, but each gets an explicit scope (which files/folders, which time period, or team vs. personal), so they no longer overlap. The plugin should suggest a scope split, and the developer can accept or edit it.
> 4. Reformulate: the developer rewrites one or both rules, and the plugin checks the result again for conflicts.

**What I did:**

- I made `remember-rule` refuse to save a new rule until Claude has compared it with the rules already in place. It lists them from every CLAUDE.md and CLAUDE.local.md in the project, the AGENTS.md files Claude reads, and `~/.claude/CLAUDE.md`. Rewording a rule makes it compare again.
- On a conflict, the command prints both rules side by side, the question for the menu and the steps for the four choices.
- I chose to keep the archive in `~/.claude/never-say-it-twice/archive.md`, outside the project, so Claude doesn't find it in a search. An old rule that looks like it holds a secret is not copied there.
- I wrote `tests/remember-rule`. It ends at 93 checks passed. On the way it caught two mistakes of mine, which I fixed.
- I ran 13 real Claude sessions on throwaway projects, with a script answering the menus and the archive pointed at a fake folder: each of the four choices, a split typed by hand, a closed menu, a personal exception to a team rule, and rules that don't conflict. Three were on Haiku.
- Those runs showed that my first version made the session-start text too long, so Claude Code cut it. I moved the conflict steps into the command's output.
- The default model skipped the side-by-side table in its reply in the runs I read. The menu question now holds both rules, one above the other, so they are always shown. Haiku showed both.
- I did not test the menu with a real keyboard.
- My mistake: I opened the three log entries from 13 December, which `CLAUDE.md` forbids. I changed nothing in them.
- I ran `./check`: one FAIL, because `README.md` is still the challenge brief.

**Files changed:**

- `solution/bin/remember-rule`
- `solution/lib/when-rules-contradict.md` (new)
- `solution/hooks/watch-for-rules.md`
- `solution/hooks/reminder.md`
- `solution/hooks/hooks.json` (description)
- `solution/.claude-plugin/plugin.json` (description)
- `tests/remember-rule` (new)

**Where it stands:** done for what was asked, not committed. Still to do by them: try the menu by hand in a terminal, and replace the README before hand-in.

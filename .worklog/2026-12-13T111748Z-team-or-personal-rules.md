# Rules go in the team's file or the developer's own

**Their words:**

> I want to add more specifications about how the plugin should save the rule.
> - The plugin should try to understand whether the rules apply only to the current developer or to all developers working on this project. If the plugin doesn't get this information from the developer prompt, it should ask explicitly. So the rules will be saved on the correct file 
> If it is a personal rule, it should be saved in CLAUDE.local.md or ~/.claude, if it is a team rule, it should be saved in CLAUDE.md

**What I did:**

- I added a `scope` to each rule: team goes to `CLAUDE.md`, personal to `CLAUDE.local.md`, and personal for all projects to `~/.claude/CLAUDE.md`.
- I told Claude how to recognise each one from what the developer says, and to ask when it can't tell. It asks about the scope and the reason in one question.
- I chose to keep a rule with unknown scope in `CLAUDE.local.md` until the developer answers. The answer then moves it, keeping who said it, when and why.
- The script also makes git ignore `CLAUDE.local.md` through `.git/info/exclude`, and won't remove someone else's team rule.
- I ran 16 script cases and the earlier ones again. All passed after one fix I made before running them: it now asks for missing information only once.
- I ran Claude with only this plugin on a throwaway project: 6 conversations, one of them on Haiku. Each rule went to the right file.
- For the "all my projects" conversation I blocked the save, so only Claude's command was checked live. The writing was tested with a fake `~/.claude` folder.
- In a later conversation Haiku used bullet points although a saved personal rule said not to.

**Files changed:**

- `solution/bin/remember-rule`
- `solution/hooks/watch-for-rules.md`
- `solution/hooks/reminder.md`
- `solution/hooks/hooks.json` (description)
- `solution/.claude-plugin/plugin.json` (description)

**Where it stands:** done for what was asked, not committed. README.md is still the challenge brief.

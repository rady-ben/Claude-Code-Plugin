# Rules for the whole project or for one module

**Their words:**

> I want to make the rule apply only where it belongs:
> I have already covered the case when the plugin checks if the rule is related to the team or personal to the current developer for the current project, personal to the current developer for all projects, in the prompt “2026-12-13T111748Z-team-or-personal-rules.md”.
> But I want to extend that.
> I want the plugin to check if the rule is related to only one module of the project (database, authentication, user, etc.) or if it is for the entire project.
> If it is for the global project, it should be in the project root CLAUDE.md file.
> Otherwise, it should be in the specific module. (For example, if it is related to the database, it should be in the “/database/CLAUDE.md”.
> If the plugin is not sure about where the rules should apply, it can ask the developer explicitly

**What I did:**

- I did not open the log entry they named, because `CLAUDE.md` forbids it; their message was enough.
- I told Claude how to decide between the whole project and one module, by what the rule is about and not by the task at hand, and to ask with a menu when it can't tell.
- I changed `remember-rule` so a rule goes in the top folder or in the module's own folder, for team and personal rules. If the place isn't known, the rule waits in the top folder and the answer moves it.
- I made "Scope both" able to move an old rule into its module's file, and a rule that goes from one module to the whole project is compared for contradictions again.
- I closed a gap in the secret check: it now looks at the `.env` files of every module, not only the top folder and the rule's own folder.
- I added cases to `tests/remember-rule`: 153 checks pass. They caught one mistake of mine, a rule losing its team scope when it became project-wide, which I fixed.
- I ran 18 real Claude sessions on throwaway projects with a script answering the menus, two of them on Haiku. Each rule went where it should.
- Those runs showed that a module's rules are missed when Claude creates a file or uses the shell without first reading a file there. I added an instruction to read that folder's rules first, and the cases that had failed then passed. It is an instruction, not a block.
- I did not test the menu with a real keyboard.
- I ran `./check`: one FAIL, because `README.md` is still the challenge brief.

**Files changed:**

- `solution/bin/remember-rule`
- `solution/hooks/watch-for-rules.md`
- `solution/hooks/reminder.md`
- `solution/lib/when-rules-contradict.md`
- `solution/hooks/hooks.json` (description)
- `solution/.claude-plugin/plugin.json` (description)
- `tests/remember-rule`

**Where it stands:** done for what was asked, not committed. README.md still has to be replaced before hand-in.

Find the cause before you run it again or try something else. Look at all of these, not only at the first that fits:
- **a rule**: it tells you to use a command, an option or a tool that doesn't work (any more)
- **the command itself**: in package.json, the Makefile and so on: renamed, gone, or running something that moved
- **the code**: a bug, or a test that is right to fail
- **the configuration**: a version, a missing package, a service that isn't running, a variable that isn't set (say its name, never its value)
- **a permission rule** in `.claude/settings.json`, `.claude/settings.local.json` or `~/.claude/settings.json`, or **a hook** there, in a plugin or in git (`.git/hooks`, `.husky`)

Then:
- It is your own slip, or part of the work you are doing, such as a typo or a test that is red because of code you are writing: fix it and go on. No question.
- Two things in the project contradict each other, such as a rule and the command file, a rule and the configuration, or a permission rule and what the task needs: that is for the developer. Don't work around it silently. Show them what failed, the cause and where it is, and what it contradicts. Ask now if you can't go on without the answer, otherwise after the task, with one `AskUserQuestion` menu whose question quotes both sides. The options, the one that fits best first:
  - **Update** the side that is wrong, with the new wording of the rule or the change to the file in the option
  - **Archive** the rule, if its reason is gone
  - **Keep it as it is**
  The menu adds a choice for typing something else by itself.
- You found out how the project really works, and the next session would fail the same way ("the tests need the database to be up"): say so, and offer in a menu to save it as a rule. It names commands by where they are, such as "the `db` script in package.json".

Carry out the answer. A rule, with `remember-rule` and without a `rule:` line: `ended:` and `ended-why:` to archive, `old:` and `old-rule:` to update; what enforces it changes with it. A command, in the file it is in, never in CLAUDE.md. A permission rule or a hook that this plugin didn't make, in its own file. If the menu isn't available, ask in plain text with the choices numbered.

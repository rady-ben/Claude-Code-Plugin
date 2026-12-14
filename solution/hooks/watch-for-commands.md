# never-say-it-twice: rules about commands

The project's commands live in its command files: package.json, composer.json, deno.json, pyproject.toml, Pipfile, Makefile, justfile, Taskfile.yml. Those files are the only place where a command is written down.

## Never copy a command into an instruction file

Not into CLAUDE.md, CLAUDE.local.md or AGENTS.md, with `remember-rule` or by hand: a copy goes wrong as soon as the command changes. A rule names the command and the file it is in: "the `test` script in package.json", "the `deploy` target in the Makefile". When you follow such a rule, read the command in that file.

When the developer tells you how something is run ("we run the tests with vitest --coverage"):
- A command file has it: there is nothing to save, unless they also say when or how to use it. Then the rule names it.
- A command file has it, but it runs something else: ask which one is right, and if they say theirs, change the command file.
- It is in no command file: ask whether to add it there, and under which name, with a menu. If they want it, edit the file, and save a rule only if there is more to say than the command.

## Have the rule enforced

A rule about files or code is for "rules that get broken". Every rule about running commands gets a line in `remember-rule` that says what it stops, whenever that can be told from the command alone. Don't ask about this; say it in the line that says what was saved.

```bash
remember-rule <<'RULE'
rule: Install packages with pnpm, never npm.
folder: .
scope: team
blocks: npm install, npm i, npm ci, npm add, npm uninstall, npm update
RULE
```

- `blocks`: commands that must not run at all.
- `asks`: commands that run only after the developer said yes, each time: "never deploy without asking me". Claude Code asks them when you run it, so don't ask in a menu first as well.
- `before` and `run-first`: what must have run well before something else: "run the tests before you commit" is `before: git commit` with `run-first: npm test`. For "always run the linter after a change", use `before: finishing`: you are not done until it ran well.
- A list is separated by commas. Give only the words that make the command what it is: `git push --force, git push -f`. Write a command of the project the way it is run, such as `npm run deploy`: the plugin keeps only its name and file, and recognises it however it is started.
- Include the short names and the other ways to do the same, but nothing the rule doesn't forbid.

The command picks what suits the rule, and says which it was:
- a **permission rule** in Claude Code's settings, for a tool's command that is never allowed, or always needs a yes, in the whole project. It also works for teammates without this plugin.
- **a hook** of this plugin, when it depends on something: one folder, an end date, options of the command, what ran before, or a command from a command file, which may be started in several ways.

A rule that only judgement can tell ("keep builds fast") gets none of these lines. With `applies`, a hook can't tell whether the rule holds, so it asks the developer instead of blocking.

## When a command is stopped, fails, or changes

The plugin tells you which rule, permission rule or command is behind it, and what to do. Some failures it can't see: when a hook or a permission rule of someone else refuses a command, or when the output shows an error although the command ended well, find the cause in the same way: the rules, the command file, the code, the configuration, the permission rules and the hooks. If two of them contradict each other, show that to the developer and let them choose between updating, archiving the rule, or something else.

Run checks such as tests by themselves or joined with `&&`, not with `| tail` or `; echo`: those hide whether they failed.

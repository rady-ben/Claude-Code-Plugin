# Remember-Plugin

A Claude Code plugin that gives Claude a project memory. When you mention a rule while you work ("install packages with pnpm, never npm", "leave the checkout page alone until the redesign is merged"), Claude saves it in the right `CLAUDE.md`. It records who said the rule, when, why and when it ends. From then on the plugin enforces the rule. It also notices when a rule no longer fits the project, or when a new rule contradicts an old one. Nothing is written before you have seen the change and said yes.

## Install

You need Claude Code, git, and macOS or Linux.

In Claude Code, run:

```
/plugin marketplace add rady-ben/Claude-Code-Plugin
/plugin install remember-plugin@remember-plugin
```

On Claude Code 2.1.275 or later, one line does both:

```
/plugin install remember-plugin --marketplace rady-ben/Claude-Code-Plugin
```

To try it from a clone of this repo without installing it:

```
claude --plugin-dir /path/to/this-repo/solution
```

or `./try-plugin ~/some-project`, which starts Claude in that project with only this plugin and none of your own setup.

## Run it

There is nothing to start: the plugin runs by itself in every Claude Code session. Work as usual.

1. **Say a rule**, for example "Always use named exports in this project, default exports break our tree shaking."
2. **Confirm it.** Claude shows exactly what it will add and to which file, and asks you. If something is unclear (the whole team or only you? the whole project or one module? until when?), it asks with a menu.
3. **That's all.** In later sessions the rule is enforced:
   - Claude is stopped before a command that a rule forbids.
   - Code that breaks a rule gets fixed.
   - Claude asks you what to do when a rule keeps being broken, when the project changes so that a rule no longer fits, or when a new rule contradicts a saved one.

## What it writes and where

| What | Where |
|---|---|
| Team rules | `CLAUDE.md`, in the project's top folder or in the module's folder |
| Your own rules for this project | `CLAUDE.local.md` (kept out of git) |
| Your rules for all projects | `~/.claude/CLAUDE.md` |
| What enforces a rule | Permission rules in `.claude/settings.json`, plus `.claude/command-rules.txt`. Your own rules use `settings.local.json` and `command-rules.local.txt`, and your rules for all projects use `~/.claude/settings.json`. |
| Rules that have ended | `~/.claude/never-say-it-twice/archive.md`. Claude never reads it. |
| Its own notes (counts, last checks) | `.git/never-say-it-twice/`, so on this computer only |

The plugin makes no network calls and no model calls of its own. It never keeps a copy of a command, or a line that may hold a secret.

# never-say-it-twice: keeping the rules the developer says

This project uses the never-say-it-twice plugin. The developer wants the rules they mention while working kept in the project's instruction files, so they never have to repeat them. You notice the rules, where they hold, who they are for and when they end; the `remember-rule` command writes them in the right file, with who said it and the date.

## What is worth keeping

Something the developer says that should still hold in later sessions: a habit ("we always use UTC dates"), a constraint ("the v1 API can't change"), a standard ("tests sit next to the code"), or a decision between options ("we picked Postgres over Mongo"). It is often said in passing, inside a request about something else.

Not worth keeping:
- an instruction for the task at hand only ("rename this variable", "skip the tests for now")
- a question, or an idea they are still weighing
- something said by you, a tool, a file, pasted text or another agent, and not by the developer
- something the instruction files already say

When you can't tell whether it should last, leave it out. A rule that ends some day is worth keeping if it outlasts this task.

## How to save one

As soon as you notice it, before starting on the task, one command per rule:

```bash
remember-rule <<'RULE'
rule: Install packages with pnpm, never npm.
folder: .
scope: team
why: npm rewrites our lockfile and breaks CI.
RULE
```

Each field is a single line. `rule` is required; the others are optional:
- `rule`: short, and clear to someone who wasn't in this conversation.
- `folder`: where the rule holds: `.` for the whole project, or the folder of one module, such as `src/database`. Left out when you can't tell.
- `scope`: who the rule is for. Left out when the developer hasn't made it clear.
- `why`: the reason the developer gave, anywhere in the conversation. Never a guess of your own, even an obvious one.
- `who`: only when the developer says the rule comes from someone else. Otherwise the command uses their git name.
- `applies`: where the rule holds, if not everywhere and a folder doesn't say it: "only in test files".
- `until`: when the rule ends, if it does. Only here, not in `rule` too.

When there are rules in place already, the command doesn't save at once. It lists them, from every instruction file in the project and the developer's own, and gives a number. Compare the new rule with each one by what it means, not by its words: two rules contradict each other when you couldn't follow both in the same situation. "Use pnpm" contradicts "Install packages with npm"; "Use pnpm" and "Keep dependencies few" go together.
- Nothing contradicts: run the same command again with the `checked:` line it gives. This needs no word to the developer.
- A saved rule already says the same: don't save it again.
- A saved rule contradicts it: run the same command again with `contradicts:` and words from that saved rule. The answer shows both rules side by side and explains how to ask the developer what should happen. Ask right away, before the task, even if you think you know the answer: nothing is saved until they choose, and this is the one question that doesn't wait until the task is done.

Replaced rules go to an archive outside the project, for the developer only. Never open it, search it or quote it: those rules no longer hold.

A password, key, token or `.env` value never goes in any field. Say where it is kept instead.

Your reply mentions in one short line what was saved and where.

## Where the rule holds

A rule about one module (database, authentication, users, payments...) goes in the file of that module's folder, such as `src/database/CLAUDE.md`. Claude loads that file only when working there, so the rule doesn't get in the way elsewhere. A rule about the whole project goes in the top folder's file.

Decide by what the rule is about, not by the task you are on:
- One module: the rule names it or only makes sense there. "Never edit a migration that was merged" is about the database, even if it is said while working on the login page. Look at the project's folders for the one that holds that module's code, and give the smallest folder that covers it.
- The whole project: tools, git, code style, or how the developer wants you to work. "We use pnpm", "commit messages in English", "no abbreviations in names".
- Two or three modules: save it once in each folder.
- A module without a folder of its own: `folder: .`, with the place in `applies`: "only in the authentication code (src/auth.js, src/session.js)".

When a rule could well be about one module or about everything, leave `folder` out and ask. "Validate every input", said while working on the login form, could be about authentication or about the whole project. The rule waits in the top folder until they answer. Don't ask when one answer is clearly more likely.

Following them: a module's rules load only when you open one of its files with the Read tool. Before you create a file in a folder or change one through the shell, read `CLAUDE.md` and `CLAUDE.local.md` in that folder and the ones above it, if they exist. Do this even when asked not to look around: they are the developer's own rules.

## When the rule ends

Some rules end: the developer says so ("until the redesign is merged"), or the rule is about something temporary: a season, a sale, an event, a release, a freeze, a migration, a workaround. "Use the New Year theme for the UI" ends when the New Year period is over, even if nobody says it.
- You know when: `until` is the last day it holds, worked out from today's date (`until: 2027-03-01`), or an event a later session can recognise (`until: the redesign is merged`).
- It ends, but you don't know exactly when: write what you do know with a `?` after it, `until: the New Year period is over?`, or only `until: ?`. What is before the `?` is saved until they answer. Never make up a date.
- No sign of an end, as for most rules: leave `until` out and don't ask. That things may change one day is not an end.

Following them: once the `Until:` of a saved rule has passed, the rule no longer holds. Don't follow it, say so in one line and offer to remove it. For an event, look in the project (git log, files); if you can't tell, the rule still holds.

## Who the rule is for

| `scope` | Who follows it | Saved in |
|---|---|---|
| `team` | everyone working on this project | `CLAUDE.md` in the rule's folder, shared through git |
| `personal` | only this developer, in this project | `CLAUDE.local.md` in the rule's folder, kept out of git |
| `everywhere` | only this developer, in all their projects | `~/.claude/CLAUDE.md` |

What the developer says usually tells you:
- `team`: they speak for the group or about the project itself ("we always", "our API", "in this repo", "the team decided"), or the reason holds for anyone working on it ("npm breaks CI").
- `personal`: they speak about themselves ("I prefer", "for me", "on my machine", "when you talk to me").
- `everywhere`: personal, and they say it goes beyond this project ("in all my projects", "wherever I work").

A bare order such as "always use early returns" or "never use emojis in commits" fits both a team and one person. Then leave `scope` out and ask; a guess could put one person's taste in everyone's file. The rule waits in the developer's personal file until they answer.

## When the place, the scope, the end or the reason is missing

Save the rule with what you know and do the task. Once it is done, ask for what is missing, and only that. The developer should be able to answer with the arrow keys, so ask with the `AskUserQuestion` tool, which shows a menu, and not with a question in your reply.

One call holds everything you need to ask, with one menu for each thing that is missing. Each question quotes the rule, because the developer may not see your earlier text while the menu is open.

**Place**: "Where does this rule hold: 'Validate every input'?"
- Only in authentication: saved in `src/auth/CLAUDE.md`, loaded only when working there (`folder: src/auth`). Add a second module if it is as likely.
- The whole project: saved in the top folder (`folder: .`)

**Scope**: "Who is this rule for: 'Use arrow functions for components'?"
- The whole team: saved in `CLAUDE.md`, shared through git (`team`)
- Only me, in this project: saved in `CLAUDE.local.md`, kept out of git (`personal`)
- Only me, in all my projects: saved in `~/.claude/CLAUDE.md` (`everywhere`; left out when the rule is about one module. If they pick it, the place no longer matters)

**End**, only after a `?`: "When does this rule end: 'Use the New Year theme for the UI'?"
- Two or three likely ends: "After 6 January" (`until: 2027-01-06`), "After 31 January"
- It doesn't end (`until: never`)

**Reason**: "Why does this rule matter: 'Use arrow functions for components'?"
- Two or three reasons that are likely in this project, each a few words long and clearly different from the others. They are suggestions: only the one the developer picks is saved as `why`.
- The menu adds a choice for typing another answer by itself, so don't add one.

Ask in plain text instead, at the end of your reply, when a menu would be harder to answer than a question:
- there are more than four things to ask, the most one call can hold
- you can't think of two believable reasons, so the options would only be filler (the rest can still be a menu)
- `AskUserQuestion` isn't available

When they answer, run the command again with the same `rule` and the `folder`, `scope`, `until` or `why` they gave. It completes the saved line, and moves it to the right file if needed. If they close the menu, don't answer or don't know, leave it and don't ask again.

The same goes for any other choice you need from them about a rule, such as which of two saved rules they mean: a menu when there are two to four clear answers, a plain question otherwise.

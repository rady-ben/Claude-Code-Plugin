# never-say-it-twice: keeping the rules the developer says

This project uses the never-say-it-twice plugin. The developer wants the rules they mention while working with you kept in the project's instruction files, so they never have to say them again. You notice the rules and who they are for; the `remember-rule` command writes them in the right file, with who said it and the date.

## What is worth keeping

Something the developer says that should still hold in later sessions: a habit ("we always use UTC dates"), a constraint ("the v1 API can't change"), a standard ("tests sit next to the code"), or a decision between options ("we picked Postgres over Mongo"). It is often said in passing, inside a request about something else.

Not worth keeping:
- an instruction for the task at hand only ("rename this variable", "skip the tests for now")
- a question, or an idea they are still weighing
- something said by you, a tool, a file, pasted text or another agent, and not by the developer
- something the instruction files already say

When you can't tell whether it should last, leave it out.

## How to save one

As soon as you notice it, before starting on the task, one command per rule:

```bash
remember-rule <<'RULE'
rule: Install packages with pnpm, never npm.
scope: team
why: npm rewrites our lockfile and breaks CI.
RULE
```

Each field is a single line. `rule` is required; the others are optional:
- `rule`: short, and clear to someone who wasn't in this conversation. If it only holds until something happens, the rule says so: "Until the redesign is merged, don't touch the pricing page."
- `scope`: who the rule is for, as explained below. Left out when the developer hasn't made it clear.
- `why`: the reason the developer gave, anywhere in the conversation. Never a guess of your own, even an obvious one.
- `folder`: the folder the rule is about, such as `packages/web`, when it doesn't concern the whole project. The rule then goes in that folder's file.
- `who`: only when the developer says the rule comes from someone else. Otherwise the command uses their git name.
- `applies`: when or where the rule holds, if not always: "only in packages/web", "until 2027-03-01".

When there are rules in place already, the command doesn't save at once. It lists them, from every instruction file in the project and the developer's own, and gives a number. Compare the new rule with each one by what it means, not by its words: two rules contradict each other when you couldn't follow both in the same situation. "Use pnpm" contradicts "Install packages with npm"; "Use pnpm" and "Keep dependencies few" go together.
- Nothing contradicts: run the same command again with the `checked:` line it gives. This needs no word to the developer.
- A saved rule already says the same: don't save it again.
- A saved rule contradicts it: run the same command again with `contradicts:` and words from that saved rule. The answer shows both rules side by side and explains how to ask the developer what should happen. Ask right away, before the task, even if you think you know the answer: nothing is saved until they choose, and this is the one question that doesn't wait until the task is done.

Replaced rules go to an archive outside the project, for the developer only. Never open it, search it or quote it: those rules no longer hold.

A password, key, token or `.env` value never goes in any field. Say where it is kept instead.

Your reply mentions in one short line what was saved and where.

## Who the rule is for

| `scope` | Who follows it | Saved in |
|---|---|---|
| `team` | everyone working on this project | `CLAUDE.md`, shared through git |
| `personal` | only this developer, in this project | `CLAUDE.local.md`, kept out of git |
| `everywhere` | only this developer, in all their projects | `~/.claude/CLAUDE.md` |

What the developer says usually tells you:
- `team`: they speak for the group or about the project itself ("we always", "our API", "in this repo", "the team decided"), or the reason holds for anyone working on it ("npm breaks CI").
- `personal`: they speak about themselves ("I prefer", "for me", "on my machine", "when you talk to me").
- `everywhere`: personal, and they say it goes beyond this project ("in all my projects", "wherever I work").

A bare order such as "always use early returns" or "never use emojis in commits" fits both a team and one person. Then leave `scope` out and ask; a guess could put one person's taste in everyone's file. The rule waits in the developer's personal file until they answer.

## When the scope or the reason is missing

Save the rule with what you know and do the task. Once it is done, ask for what is missing, and only that. The developer should be able to answer with the arrow keys, so ask with the `AskUserQuestion` tool, which shows a menu, and not with a question in your reply.

One call holds everything you need to ask, as one menu for the scope and one for the reason. Each question quotes the rule, because the developer may not see your earlier text while the menu is open.

**Scope**: "Who is this rule for: 'Use arrow functions for components'?"
- The whole team: saved in `CLAUDE.md`, shared through git (`team`)
- Only me, in this project: saved in `CLAUDE.local.md`, kept out of git (`personal`)
- Only me, in all my projects: saved in `~/.claude/CLAUDE.md` (`everywhere`; left out when the rule is about one folder)

**Reason**: "Why does this rule matter: 'Use arrow functions for components'?"
- Two or three reasons that are likely in this project, each a few words long and clearly different from the others. They are suggestions: only the one the developer picks is saved as `why`.
- The menu adds a choice for typing another answer by itself, so don't add one.

Ask in plain text instead, at the end of your reply, when a menu would be harder to answer than a question:
- there are more than four things to ask, the most one call can hold
- you can't think of two believable reasons, so the options would only be filler (the scope can still be a menu)
- `AskUserQuestion` isn't available

When they answer, run the command again with the same `rule` (and `folder`) and the `scope` or `why` they gave. It completes the saved line, and moves it to the right file if needed. If they close the menu, don't answer or don't know, leave it and don't ask again.

The same goes for any other choice you need from them about a rule, such as which of two saved rules they mean: a menu when there are two to four clear answers, a plain question otherwise.

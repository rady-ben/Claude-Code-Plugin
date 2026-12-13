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
- `replaces`: words from the one saved line that this rule makes outdated. That line is replaced, so the files never say two opposite things. Without `scope`, the new rule stays in the file the old line was in. A developer's own preference doesn't replace a team rule.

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

Save the rule with what you know, do the task, then end your reply by asking for what is missing: whether the rule is for the whole team or only for them, why it matters, or both in one short question per rule. Ask only for what they haven't said.

When they answer, run the command again with the same `rule` (and `folder`) and the `scope` or `why` they gave. It completes the saved line, and moves it to the right file if needed. If they don't answer or don't know, leave it and don't ask again.

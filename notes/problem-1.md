# Problem 1: feedback on your understanding

Your understanding of the cause is correct: people say important things in passing while focused on a task, nobody writes them down, and the next session doesn't know them. Watching the conversation to catch them is also the right idea.

This matches the first of the six jobs in the README:

> Keep a decision made in passing, with who said it, when and the reason behind it, and bring it back in a later session.

## What I would change in the solution part

### 1. Ask "why" only when the reason is missing

Often the developer already gave it, as in "use pnpm here, npm breaks our lockfile". Asking every time would interrupt them constantly.

The README also wants **who** said it and **when**, which you left out.

### 2. Don't put everything in `CLAUDE.md`

The brief says that pasting every remark there doesn't fix the problem.

- **Suits `CLAUDE.md`:** a short, permanent, project-wide rule.
- **Doesn't suit it:** "leave that page alone until the redesign is merged".

For now, I'd say "save it somewhere that lasts" and choose the place when we cover the other problems.

### 3. Separate lasting remarks from one-time instructions

- **Keep:** "We always use UTC dates."
- **Don't keep:** "Rename this variable."

This is probably the hardest part of problem 1. It also covers more than constraints, standards and habits: decisions count too, such as "we chose Postgres over Mongo because…".

### 4. Add the second half: bringing it back

Saving is only half the job, because a later session must also know the decision and use it.

## One strict rule

The plugin must never save a secret (password, key, token). In the final round, a saved secret scores 0 for that try.

## Problem 1, reworded

> Developers make decisions and set rules in passing, without writing them down, so the next session doesn't know them. The plugin should notice the ones that matter beyond the current task and save each with its reason, who said it and when. It should ask for the reason only if it wasn't given, never save secrets, and make the decision available in later sessions.

## Check the deadline

The README says Wed 9 Dec, 09:00 CET, and this was written on Sat 12 Dec. Ask your employer whether you have an extension or a different date.

## Their words

> my employer asks me to create a claude plugin that solved this problem 
> "
> Problem
> Every Claude Code session starts from zero. You agree something in passing, explain why a habit exists, say "leave that page alone until the redesign is merged", and the next session knows none of it. Pasting every remark into CLAUDE.md doesn't fix it: one-day remarks become permanent orders, lines go stale when the code moves, and a rule sits in a file Claude never opens at the moment it matters.
> "
>
> here a small description of what should the plugin do 
> "
> Build a plugin that learns a project while you work, notices when something stops being true, and brings back the right thing at the moment it matters.
> "
>
> and he provide me with this repository.
>
> Before I start, I want to check the problems one by one. To do that, I should understand the project and what the plugin should do exactly.
>
> Let's check the first problem,
> Let's focus only on this one for now; once we are done with it, we will check the others, and when I finish listing all the problems one by one, I will ask you to let me know if I forgot something. 
>
> here is my understanding of the problem 1
> ---
> When chatting with Claude Code, the developer may set up a constraint or standard or a habit of work unconsciously because he is thinking about the task he has at hand and not about the global project. And since it is unconscious, obviously he will not put it in Claude.md file.
> So when he starts a new session, all constraints are lost. 
>
> So I think that the plugin should watch the conversation between the developer and Claude Code and notice if there is any constraint, standard, or habit that pops up. 
> When the plugin notices this, it should ask the developer why he is setting up this constraint; then he will put the rule and its reason in the Claude.md file
> ---
>
> I want you to tell me if my understand is correct for this point
>
> you should not start developing now just give me your feedback about my understaing of the first problem

## What I did

I read the README, CLAUDE.md, `check`, `try-plugin` and the config files, then compared their understanding of problem 1 with the README.
I told them the diagnosis is right, and suggested changes to the solution part: ask for the reason only when it wasn't given, don't send everything to CLAUDE.md, and include bringing the decision back later.
I also pointed out that the README's deadline (Wed 9 Dec, 09:00 CET) is already past.
I built nothing.

## Files changed

None, apart from this log entry.

## Where it stands

Feedback on problem 1 given. Waiting for them to confirm the wording and move on to the next problem, and to check the deadline.

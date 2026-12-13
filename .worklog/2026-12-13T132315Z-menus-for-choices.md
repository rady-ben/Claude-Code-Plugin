# Menus for choices

## Their words

> I want to add another update: My goal is to make it easy for the developer to make a choice when the plugin gives him a list of choices, and he should select one.
>
> For example: 
> Instead of saying 
> ---
> Is this rule, "Arrow functions for components,"  for the whole team or only for you, and why does it matter?
> ---
>
> the plugin should present the list of options to the developer, and the user can select one option using the arrows on his keyboard. (like when selecting the "model" or the effort on the Claude Code console)
>
> If there are a lot of options and you see that this approach is confusing, you can just ask the developer

> Tool loaded.

## What I did

- I changed the plugin's instructions so Claude asks who a rule is for, and why it matters, with Claude Code's own menu (`AskUserQuestion`) once the task is done. The reason menu offers two or three suggestions, and only what the developer picks or types is saved.
- I kept a plain question for when there are more than four things to ask, when there are no believable options, or when the menu isn't available.
- I ran the plugin with `try-plugin` in small demo projects, with a script answering the menus: picking options, typing a reason, closing the menu, a rule with nothing missing (no menu), and four rules at once (plain question). All behaved as intended.
- I did not test the menu with a real keyboard. My one try at driving the real screen stopped at Claude Code's "do you trust this folder" question.
- One of my commands was blocked: it would also have opened an earlier log entry, which `CLAUDE.md` forbids. I left that entry unopened.
- I ran `./check`: one FAIL, because `README.md` is still the challenge brief.

## Files changed

- `solution/hooks/watch-for-rules.md`
- `solution/hooks/reminder.md`
- `solution/bin/remember-rule`

## Where it stands

Done, not committed. Still to do by them: try the menu by hand in a terminal. The README also still has to be replaced before hand-in.

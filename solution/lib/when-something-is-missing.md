Do the task first. Once it is done, ask for what is missing, and only that. The developer should be able to answer with the arrow keys, so ask with the `AskUserQuestion` tool, which shows a menu, and not with a question in your reply.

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

**Ticket**: "Is there a pull request, issue or ticket for the checkout redesign? The rule 'Don't change src/payments' ends with it."
- A number you came across in this project, such as in a branch name or a commit message, if there is one: "PR #42" (`ticket: PR #42`). Never one you made up.
- "Yes, I'll type the number": if they pick this without a number, ask for it in plain text.
- "No, there isn't one": leave `ticket` out.

**Reason**: "Why does this rule matter: 'Use arrow functions for components'?"
- Two or three reasons that are likely in this project, each a few words long and clearly different from the others. They are suggestions: only the one the developer picks is saved as `why`.
- The menu adds a choice for typing another answer by itself, so don't add one.

Ask in plain text instead, at the end of your reply, when a menu would be harder to answer than a question:
- there are more than four things to ask, the most one call can hold
- you can't think of two believable reasons, so the options would only be filler (the rest can still be a menu)
- `AskUserQuestion` isn't available

When they answer, run the command again with the same `rule` and the `folder`, `scope`, `until`, `ticket` or `why` they gave. Save the number as they gave it, with what it is if they said so: "PR #42", "issue #17", "SHOP-123". The command completes the saved line, and moves it to the right file if needed. If they close the menu, don't answer or don't know, leave it and don't ask again.

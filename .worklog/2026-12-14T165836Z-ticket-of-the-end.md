# The pull request, issue or ticket a rule waits for

**Their words:**

> I want to add another detail about the end condition. 
> When the plugin feels like the end condition is related to an ongoing task on the project. it should ask the developer whether there is a related pull request, an issue number, or a ticket number related to this rule, and save the PR, issue, or ticket number.

**What I did:**

- I gave `remember-rule` a `ticket:` line, saved after the end: "Until: the checkout redesign is merged. Ticket: PR #42." With `ticket: ?` the rule is saved without a number and Claude is told to ask after the task. A ticket without an end is refused, and a number Claude isn't sure about is not saved.
- I told Claude to do this only when the end is work going on in the project, such as a redesign, a migration or a bug to fix, and not for a date, a season or an audit. If the developer already gave the number, it doesn't ask.
- I told Claude to look the number up later, in the git log or with a tool such as `gh`, to see whether the rule has ended.
- The session-start text was nearly at the length where Claude Code cuts it. I moved the part on how to ask into a file that the command prints only when something is missing.
- I added cases to `tests/remember-rule`: 204 checks pass.
- I ran six real Claude sessions on throwaway projects, with a script answering the menus. Two rules waiting for work got the ticket question: one was answered with "PR #42", which was saved, and one with "there isn't one", and nothing was added. A rule that already named issue #17 and a New Year theme didn't get the question. A rule waiting for PR #42 was dropped when the git log showed the merge, and still followed when it didn't.
- In that last session Claude tried to look the pull request up with `gh`, which my test setup blocked, so I did not test a real lookup on GitHub. I also did not test the menu with a real keyboard.

**Files changed:**

- `solution/bin/remember-rule`
- `solution/hooks/watch-for-rules.md`
- `solution/hooks/reminder.md`
- `solution/lib/when-something-is-missing.md` (new)
- `tests/remember-rule`

**Where it stands:** done for what was asked, not committed. `README.md` is still the challenge brief, so `./check` gives one FAIL until it is replaced.

First judge each change above. A rule that still fits the command as it is now needs nothing, and then there is no question. Look at the commit (`git show`) when the words alone don't tell.

1. Tell the developer in one short line what changed: "package.json changed: `test` now runs Vitest instead of Jest". Leave it out when you made that change for them yourself in this conversation.
2. For each rule that no longer fits (it names a command that was renamed or is gone, or describes what the command did before), show the rule, the file it is in and the change, and ask with one `AskUserQuestion` call, one question for each rule, four at most. The menu may hide your message, so the question quotes both: "The rule 'Run the `test:unit` script in package.json before you push' names a command that is now called `test` (commit 1a2b3c, Julia). What should happen to it?" The options, the one that fits best first:
   - **Update it**: with the new wording in the option. Name the command, don't copy it: "the `test` script in package.json".
   - **Archive it**: the rule no longer holds and leaves the instruction files. For a team rule, say that it goes for the whole team.
   - **Keep it as it is**
   The menu adds a choice for typing something else by itself.
3. Carry out the answer with `remember-rule`, without a `rule:` line. What enforces the rule changes or goes away with it.

Archive:

    ended: words from the saved rule
    ended-why: the test:unit script is gone since commit 1a2b3c

Update. Add `blocks:`, `asks:`, or `before:` and `run-first:` only if what it enforces is different from now on:

    old: words from the saved rule
    old-rule: Run the `test` script in package.json before you push.
    before: git push
    run-first: npm test

Until they answer, the rule holds as it is written. If they keep the rule, close the menu or don't answer, run nothing and don't ask about this change again. If the menu isn't available, ask the same in plain text at the end of your reply, with the choices numbered.

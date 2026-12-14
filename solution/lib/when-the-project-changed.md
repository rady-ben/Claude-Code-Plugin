First judge each change above yourself. Look at the commit (`git show`) or the file when the words alone don't tell. A commit that only mentions the same subject changes nothing, and neither does one from before the rule was said, or one the rule already fits. Most changes touch no rule: then say nothing about this at all.

A rule needs the developer when:
- its end is reached, or its reason is gone: the bug it works around is fixed, the work it waits for is merged
- it names something that now has another name or place, or that is gone
- it describes the project as it was before the change

Never change such a rule by yourself. Show the developer, in your message, each rule, the file it is in, and the change with its commit. Then ask with one `AskUserQuestion` call, one question for each rule (four at most, the rest in a next call). The menu may hide your message, so the question quotes the rule and the change: "The rule 'Never call /api/login, it has a bug' may be over: commit 1a2b3c, 'Login bug is fixed'. What should happen to it?" The options, the one that fits best first:
- **Archive it**: the rule no longer holds and leaves the instruction files. For a team rule, say that it goes for the whole team.
- **Update it**: with the new wording in the option, such as "Data in Products.json is valid JSON". If you can't tell what it should say, "Update it: I'll tell you how".
- **Keep it as it is**
The menu adds a choice for typing something else by itself.

Until they answer, the rule holds as it is written. If the menu isn't available, do the task first and ask the same in plain text at the end, with the choices numbered.

Carry out the answer with `remember-rule`, without a `rule:` line. Several rules can go in one command.

Archive:

    ended: words from the saved rule
    ended-why: the bug is fixed in commit 1a2b3c

Update, with only the lines that change (`old-rule`, `old-until`, `old-applies`, `old-folder`). `old-rule` is the wording alone; the reason, the end, who said it and the date stay:

    old: words from the saved rule
    old-rule: Data in Products.json is valid JSON.

If the reason or the meaning changes too, save the new wording as a new rule, with `replaces:` and words from the old one. If they type something else, do that. If they keep the rule, close the menu or don't answer, run nothing and don't ask about this change again.

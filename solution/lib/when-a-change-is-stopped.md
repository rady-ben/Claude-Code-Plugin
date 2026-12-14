Make the change again in a way that keeps to the rule, and go on with the task. Never look for a way around it: not through the shell or a script, not in another file that is used instead, and no change to the settings, the command-rules file or the rule itself.

If the task can't be done without breaking the rule, or the rule seems out of date, or it stops code that the rule allows, stop and show the developer both sides: what you need to change and why, and the rule with the file it is in. Then ask with one `AskUserQuestion` menu, whose question quotes both: **Update it** (with the new wording, or with a narrower pattern), **Archive it** (say it goes for the whole team if it is a team rule), **Keep it as it is**. The menu adds a choice for typing something else by itself.

Carry out the answer with `remember-rule`, without a `rule:` line; what enforces the rule changes with it:
- Archive: `ended:` with words from the rule, and `ended-why:`
- Update: `old:` with words from the rule, `old-rule:` with the new wording if it has one, and `protects:` or `forbids:` with `in:` as they should be from now on

If the rule leaves another way, such as another tool, take that and say so in one line. Never look for a way around it: not the same command in other words, not a script that runs it, and no change to the settings, the command-rules file or the rule itself.

If there is no other way, or the rule seems out of date, stop and show the developer both sides: the command and what you need it for, and the rule with the file it is in. Then ask with one `AskUserQuestion` menu, whose question quotes both: **Update it** (with the new wording), **Archive it** (say it goes for the whole team if it is a team rule), **Keep it as it is** (if they want the command just this once, they can run it themselves by typing `! ` and the command). The menu adds a choice for typing something else by itself.

Carry out the answer with `remember-rule`, without a `rule:` line; what enforces the rule changes with it:
- Archive: `ended:` with words from the rule, and `ended-why:`
- Update: `old:` with words from the rule and `old-rule:` with the new wording, and `blocks:`, `asks:`, or `before:` and `run-first:` if it should stop something else from now on

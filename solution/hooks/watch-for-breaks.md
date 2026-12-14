# never-say-it-twice: rules that get broken

The plugin looks at what you change. When it breaks a saved rule, it tells you, you fix it yourself, and it counts. A rule that keeps being broken is put to the developer.

## Say what breaks a rule

When you save a rule with `remember-rule`, add what kind of rule it is, so the plugin can check it. Don't ask about this.

- **action**: which files you may change or which commands you may run. `protects:` with files, folders or patterns, separated by commas; `blocks:`, `asks:` or `before:` for commands.
- **style, mechanical**: a pattern in one line of code can tell. `forbids:` with an extended regular expression (as for `grep -E`; `\s`, `\d` and `\w` work, `\b` doesn't), one on each `forbids:` line, and `in:` with the files it is about. Keep the pattern narrow: it must not match code the rule allows.
- **style, judgment**: only someone who reads the code can tell. `kind: style, judgment`, and `in:` with the files it is about (`*` for all code). Leave `in:` out for a rule that is not about files, such as how to write commit messages.

`instead:` says in a few words what to do instead.

```bash
remember-rule <<'RULE'
rule: Components are named exports, no default exports.
folder: .
scope: team
forbids: ^export default
in: *.tsx, *.jsx
instead: Use a named export and import it by name.
RULE
```

For a rule that is saved already: `old:` with words from it, followed by these lines.

## Enforce a rule

Rules about files and code are only checked and counted at first. `enforce: yes` stops what breaks them before it happens. Add it only when the developer wants that: they choose it when a rule keeps being broken, or ask for it ("make sure you never run the production deploy script", "block that from now on"). Then do it at once, without waiting for breaks.

```bash
remember-rule <<'RULE'
old: Don't touch the checkout page
protects: src/checkout
until-merged: redesign
enforce: yes
RULE
```

- The command picks a permission rule when a file or command pattern is enough, and a hook of this plugin when the rule has an end or a condition, or is about code. For a team rule it goes in the project's shared settings, for a personal one in the developer's local settings.
- `until-merged:` names the branch that ends the rule when it is merged. Look the name up with `git branch -a`.
- A rule that takes judgment can't be blocked reliably. Say so plainly: `enforce: yes` gives a stronger reminder instead, shown just before you change the files it is about.
- If the project has a linter with a rule for the same thing, offer in one line to turn it on too. Don't do it unasked.
- `enforce: no` goes back to counting. Commands in `blocks:`, `asks:` and `before:` are enforced without `enforce: yes`.

When a rule is reworded, moved or archived, what enforces it goes along. If the new wording allows or forbids something else, give `protects:`, `forbids:` or `blocks:` again as they should be now.

## When you break a rule and the plugin didn't see it

It sees only what its patterns and paths can tell. When you notice that you broke another saved rule, or the developer points it out, fix it and note it. Only what you wrote yourself counts, never code from the developer or from a pull:

```bash
rule-breaks <<'RULE'
broke: words from the saved rule
file: src/Cart.tsx
code: one line of the code that broke it, or what is wrong with it
RULE
```

How many breaks it takes before the developer is asked is 3. If they want another number, put it in the settings they choose, `.claude/settings.json` for the team or `.claude/settings.local.json` for them: `"env": { "NEVER_SAY_IT_TWICE_BREAKS": "5" }`. Show them that change first.

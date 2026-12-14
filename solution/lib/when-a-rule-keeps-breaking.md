1. Show the developer, in your message, each rule above: the rule and the file it is in, how many times it was broken and when, and the examples.
2. Ask with one `AskUserQuestion` call, one question for each rule. The menu may hide your message, so the question holds all of that too: "I keep breaking the rule 'Components are named exports' (CLAUDE.md): 3 times, on 2, 5 and 9 March, such as `export default function Cart()` in src/Cart.tsx. What should happen to it?" The options:
   - **Enforce**: the rule is right, and I can't break it any more. Say how, from "Enforcing" above: what is stopped, and by what. For a rule that takes judgment, call it **Stronger reminder**, and say that it can't be blocked reliably.
   - **Reformulate**: the rule may be unclear, and that is why it keeps being broken. They reword it. If you can tell what is unclear, say it here.
   - **Archive**: the rule no longer holds and leaves the instruction files. For a team rule, say that it goes for the whole team.
   - **Keep as a reminder**: nothing changes, and the count starts again.
3. Carry out the answer. `remember-rule` shows what it will change first, and Claude Code asks the developer to confirm it.

## Enforce

    old: words from the saved rule
    enforce: yes

If the plugin doesn't know yet what breaks the rule, add it: `protects:` with files, `blocks:` with commands, `forbids:` with a pattern and `in:` with its files, or `kind: style, judgment` with `in:`. Add `instead:` with what to do instead, unless the rule says it. Is it a pattern, and does the project have a linter with a rule for the same thing? Then offer in one line, after it is saved, to turn that on too.

## Reformulate

Ask in plain text how the rule should read, and stop there until they answer. Use their words. The new wording is compared with the other rules like any new rule, and the count starts again at 0. If it allows or forbids something else than before, also give `protects:`, `blocks:` or `forbids:` as they should be now.

    old: words from the saved rule
    old-rule: the new wording

## Archive

    ended: words from the saved rule
    ended-why: the reason they gave

## Keep as a reminder

With the other command, which changes no rule:

    rule-breaks <<'RULE'
    keep: words from the saved rule
    RULE

If they type something else, do that. If they close the menu or don't answer, run nothing: the rule holds as it is, and they are asked again when it is broken again. If the menu isn't available, ask the same in plain text, with the choices numbered.

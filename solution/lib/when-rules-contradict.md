Nothing is saved until the developer has chosen. Do these steps now, before the task.

1. Start your next message with the table above, as text. The developer can't see this output, so without it they don't see the rules side by side.
2. In the same message, ask with one `AskUserQuestion` menu. Copy the question above word for word, with its line breaks: the table may be hidden while the menu is open. The options:
   - **Replace**: the new rule wins and the old one moves to the archive. If the old rule is the team's, or holds in all their projects, say here that it changes there too. If the new rule ends some day (`until:`), say here that the old one won't come back by itself then.
   - **Keep the old rule**: the new one is not saved.
   - **Scope both**: both stay, each where it belongs. Say your suggestion here in a few words: "npm only in packages/legacy, pnpm everywhere else". If the new rule ends some day and the old one would hold again after that, suggest that split.
   - **Reformulate**: they reword one rule or both.
3. Carry out the answer with the same command as before, without `contradicts:` and with the lines below.

## Replace

`replaces` holds words from the old rule. Keep the `folder` and `scope` you had for the new rule; without them, it goes in the file the old one was in. A developer's own rule can't replace a team rule: if they choose Replace there, the new rule becomes the team's (`scope: team`).

    rule: Install packages with pnpm, never npm.
    replaces: Install packages with npm
    checked: (the number below)

## Keep the old rule

Run nothing, follow the old rule, and don't bring the new one up again.

## Scope both

Suggest a split that leaves no situation where both hold, based on what you know of the project: by files or folders, by period (a date or an event), or team and personal. Ask with a second menu that quotes both rules as they would read, with "Use this split" first and another sensible split if there is one. They can type their own instead. If theirs still overlaps, say where and ask again.

    rule: Install packages with pnpm, never npm.
    folder: .
    applies: everywhere except packages/legacy
    old: Install packages with npm
    old-folder: packages/legacy
    checked: (the number below)

A rule that from now on holds in one folder moves to that folder's file: `old-folder` for the old rule, `folder` for the new one. The rule for the rest of the project says which folder it leaves out, with `applies` or `old-applies`. A split by files uses `applies` and `old-applies` for both. In a split by period, the rule that ends gets `until` (or `old-until`) with the last day it holds or the event, and the other one gets `old-applies` (or `applies`): `from 2027-01-07`, or `once the redesign is merged`.

For team and personal, the team's line doesn't name the developer: `applies: only to me, instead of the team rule` with `scope: personal`, and `old-applies: to everyone without a rule of their own in CLAUDE.local.md`.

## Reformulate

Ask in plain text how the rules should read, and stop there until they answer. Use their words. If only the new rule changes, save it like any new rule. If the old one changes too, add `old` and `old-rule`. If they merge both into one, save that one with `replaces`. Leave out `checked:`, because a new wording is compared with every saved rule again. If the reworded rules contradict each other or another saved rule, start again from step 1.

    rule: Install packages with pnpm.
    old: Install packages with npm
    old-rule: Publish packages with npm.

## Otherwise

- Several saved rules contradict the new one: ask about each, then run one command with a `replaces` or `old` line for each.
- The menu isn't available: ask the same in plain text, with the four choices numbered, and stop there.
- They close the menu or don't answer: save nothing, do the task the way they just asked, and say in one line that the saved rule is unchanged.

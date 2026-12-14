Look only at what you wrote yourself since the developer's last message. Code that was there before, from the developer or from a pull, doesn't count. Skip rules that aren't about what you changed, and what the plugin already told you about.

- Nothing breaks a rule: you are done. Don't write about this check.
- Something you wrote breaks one: fix it now, without asking, and note it:

      rule-breaks <<'RULE'
      broke: words from the saved rule
      file: src/Cart.tsx
      code: one line of the code that broke it, or what is wrong with it
      RULE

  Several can go in one command: each `broke:` starts a new one. Then say in one line what you corrected.

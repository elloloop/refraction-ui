---
'@refraction-ui/react': minor
---

`RefractionComposer` does everything a coding agent's prompt box does.

- `prefixModes` lets a leading symbol switch the message into a mode, as a `!` runs a shell command. The symbol is not kept, a badge names the mode, Backspace on the empty field leaves it, a trigger arms inside a mode only when its own `prefixModes` lists it, and the submission's `prefixMode` names it.
- `history` (with `maxHistory`, default 500) brings back sent messages: ArrowUp on the first line and ArrowDown on the last walk them and bring the draft back, and Ctrl+R opens a search over them. Each sent message is added.
- `collapsePastes` folds a long paste (10 lines or 1000 characters by default) into one atomic "[Pasted text #1 +42 lines]" token; the submission, `serialize`, copy, cut and the validator all get the whole text.
- A suggestion's `hint` shows as ghost text after its committed token until its arguments are typed, as `/review <pull request>`.

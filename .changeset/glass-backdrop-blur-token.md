---
'@refraction-ui/tailwind-config': patch
---

Use `var(--backdrop-blur, 12px)` in the `.glass` utility instead of a hardcoded `blur(12px)`. With the default theme the blur of `.glass` goes from `12px` to `8px`, because that theme sets `--backdrop-blur: 8px`. Themes with `0px` lose the blur, as intended.

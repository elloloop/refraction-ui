---
"@refraction-ui/react": minor
"@refraction-ui/astro": minor
---

Set every part of a component with a CSS property

- Every visual component reads its own custom properties: colours, corners, edges, shadows, sizes and text. Set them on `:root` for the whole app, or on one element: `--rfr-button-radius`, `--rfr-card-bg`, `--rfr-dialog-overlay-bg`. Each one falls back to a token of the theme, so nothing has to be set.
- The names follow one pattern, `--rfr-<component>-<part>-<property>`. The exported token contracts, such as `buttonTokens` and `cardTokens`, list them with their defaults.
- **Changed:** Properties that these contracts named before now work. Most were never read, so a `--rfr-button-bg` or `--rfr-card-bg` that did nothing in your CSS takes effect now. Search your code for `--rfr-` before you upgrade.
- **Changed:** Some of the names that were never read are different now: `--rfr-diff-*` is `--rfr-diff-viewer-*`, `--rfr-markdown-*` is `--rfr-markdown-renderer-*`, `--rfr-otp-*` is `--rfr-otp-input-*`, `--rfr-slide-*` is `--rfr-slide-viewer-*`, `--rfr-switch-thumb` is `--rfr-switch-thumb-bg`, and `--rfr-mascot-primary`, `-secondary` and `-accent` are one property for each part of the mascot. `--rfr-diff-header-bg` and `--rfr-code-editor-line-number` are gone. The full list is in https://github.com/elloloop/refraction-ui/blob/main/docs/upgrading.md#renamed-properties.
- `--rfr-voice-pill-accent` can be set from outside. The component wrote over it before.

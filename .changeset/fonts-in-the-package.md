---
'@refraction-ui/react': minor
'@refraction-ui/astro': minor
---

`styles.css` brings Inter for text and JetBrains Mono (without ligatures) for code, and every theme
names them, so an app looks the same on every device. The new `./fonts.css` export has the fonts
alone. A page gets them where it uses `var(--font-sans)` and `var(--font-mono)`, as the Tailwind
preset and the templates do; your own values of these and of `--font-heading` still win. A page in
English loads 64 KB, and 40 KB more when it shows code.

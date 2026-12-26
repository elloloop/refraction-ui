---
"@refraction-ui/react": minor
"@refraction-ui/astro": minor
"@refraction-ui/tailwind-config": minor
---

Theme colours that can be read, and tokens for coloured text

- **Changed:** In every theme, `--success`, `--positive`, `--info` and `--done` are darker in light mode. The words on `--pending`, and in dark mode on `--success`, `--info` and `--positive`, are near-black instead of white. `--placeholder` has more contrast.
- Add `--primary-text`, `--destructive-text`, `--success-text`, `--warning-text`, `--info-text` and `--pending-text`: each colour as words or an icon on a surface, as `text-success-text` in the Tailwind preset. A theme without them uses the fill colour, as before.
- **Changed:** `colors.category` of the Tailwind preset has flat keys: `category['1-wash']` instead of `category[1].wash`, and `category['1']` instead of `category[1].DEFAULT`. The class names are the same, and Tailwind CSS 4 now builds them.
- **Changed:** `--chart-2` to `--chart-5` in every theme. In light mode all are 3:1 on a card, where some were 1.5:1, and any two of the five can be told apart by people who see less red or green. The hues are the same, a little darker or lighter, and `mono` has its grays in another order. `--chart-1` is still the primary colour.
- Themes set `color-scheme`, so scrollbars and the browser's own controls follow light and dark. A part of a page can have the other mode with `.light`, `.dark` or `data-theme`.
- The classes of the components need Tailwind CSS 4 and the browsers it asks for.
- **Changed:** `--secondary-foreground` stands out from `--muted-foreground` in every theme, light and dark. Secondary buttons and badges had the grey of muted text and looked disabled.
- The faint red behind an error, a failed file and a deleted line can be seen in dark mode: it is made from `--destructive-text`, as the others were.

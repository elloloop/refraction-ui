---
"@refraction-ui/react": minor
"@refraction-ui/astro": minor
---

Charts, code and diffs take the colours of the theme

- **Changed:** `Bars`, `Line`, `Circles`, `Histogram`, `ScatterPlot` and `PieChart` start with the theme's colours for series. They were `currentColor`, `steelblue` or a fixed list. `fill`, `stroke` and `colors` set them as before.
- **Changed:** `CodeBlock` follows the page. It was always dark. `className="dark"` keeps it dark.
- **Changed:** `DiffViewer` draws the code in its own colours, which you can set. `monacoTheme="vs-dark"` brings the old ones back.
- **Changed:** `Waveform` falls back to `--primary` in a theme without `--accent-2`.
- **Changed:** `Bars` are at most 40 px wide and stand on a zero line, with negative ones below it. `Histogram` labels the edges of its bins. The slices of a `PieChart` have a small gap.
- **Changed:** the text on the axes of `LineChart` is 12 px, was 9 px, and labels that would meet are left out. The tooltip sits beside the line under the pointer, not over the points.

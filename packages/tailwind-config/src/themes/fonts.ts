/**
 * The stacks of every theme: the two fonts that the React and Astro packages ship
 * in their `styles.css`, and behind them those of the system, for the scripts
 * that the two lack. Code takes a sign that its own font lacks (↵) from Inter
 * before the system, so that the sign is the same on every device.
 */
export const sansFonts = "'Inter', system-ui, -apple-system, 'Segoe UI', sans-serif"
export const monoFonts = "'JetBrains Mono', 'Inter', ui-monospace, SFMono-Regular, Menlo, monospace"

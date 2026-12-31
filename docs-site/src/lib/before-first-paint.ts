/** The key of the chosen theme, shared with the theme playground. */
export const STORAGE_KEY = 'rfr-theme-preset'
/** The theme's CSS, so that it can be used before the first paint. */
export const CSS_STORAGE_KEY = 'rfr-theme-css'
/** The CSS that was pasted into the config editor, as it was written. */
export const CUSTOM_STORAGE_KEY = 'rfr-theme-custom'
export const STYLE_ID = 'site-theme'

/** Runs in the page head: the stored colours and mode are there before anything is drawn. */
export const beforeFirstPaint = `(function () {
  try {
    var mode = localStorage.getItem('rfr-theme');
    var dark = mode === 'dark' || (mode === 'system' && matchMedia('(prefers-color-scheme: dark)').matches);
    document.documentElement.classList.toggle('dark', dark);
    var css = localStorage.getItem('${CSS_STORAGE_KEY}');
    if (css) {
      var style = document.createElement('style');
      style.id = '${STYLE_ID}';
      style.textContent = css;
      document.head.appendChild(style);
    }
  } catch (e) {}
})();`

export { refractionPreset } from './preset.js'
export { colors } from './colors.js'
export { keyframes, animation } from './animations.js'
export { utilitiesPlugin } from './utilities.js'

// Theme system
export {
  // Types
  type ThemeDefinition,
  type ThemeShadows,
  // Individual themes
  refractionTheme,
  luxeTheme,
  warmTheme,
  signalTheme,
  pulseTheme,
  monoTheme,
  // Registry
  THEMES,
  DEFAULT_THEME,
  // Backward compat
  glassaTheme,
  // Utilities
  generateThemeCSS,
  getDepthVariables,
  getThemeVariableNames,
} from './themes/glassa.js'

// The themes that began in the Flutter package
export { minimalTheme, fintechTheme, wellnessTheme, creativeTheme, productivityTheme } from './themes/palettes.js'

// Categorical palette (dot / wash / foreground per category)
export { CATEGORY_COUNT, categoryTokens, categoryVariableNames } from './themes/categories.js'

// Accessibility: WCAG contrast ratio validation
export {
  parseHSL,
  hslToLuminance,
  contrastRatio,
  meetsWCAG_AA,
  meetsWCAG_AAA,
  validateThemeContrast,
} from './contrast.js'

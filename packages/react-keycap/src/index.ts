export {
  Keycap,
  KeyLegend,
  type KeycapProps,
  type KeyLegendProps,
  type KeyboardPlatform,
  type KeycapPlatform,
  type KeycapSize,
  type KeyLegendSide,
  type KeyLegendShow,
} from './keycap.js'

export {
  keycapTokens,
  keycapVariants,
  keyLegendClass,
  keyLegendSideClass,
  keyLegendIconClass,
  createKeyLegend,
  getKeyLegendGlyph,
  getKeyLegendName,
  formatKeyLegendLabel,
  detectKeycapPlatform,
  resolveKeycapPlatform,
  DEFAULT_KEYCAP_PLATFORM,
  KEY_LEGEND_PRIMARY_MODIFIER,
  type KeyLegendAPI,
} from '@refraction-ui/keycap'

// Scales
export {
  createLinearScale,
  createBandScale,
  createTimeScale,
} from './scales.js'

export type {
  LinearScale,
  BandScale,
  TimeScale,
} from './scales.js'

// Data utilities
export {
  computeExtent,
  computeMean,
  computeHistogramBins,
  normalizeData,
} from './data.js'

export type { HistogramBin } from './data.js'

// Geometry
export {
  linePath,
  areaPath,
  arcPath,
} from './geometry.js'

export type { Point } from './geometry.js'

// Where everything in a chart goes
export {
  axisTicks,
  computeBarLabels,
  computeBars,
  computeDomain,
  computeHistogram,
  computeLine,
  computeLineArea,
  layoutHistogram,
  computePie,
  computeScatter,
  niceDomain,
  seriesOpacity,
  thinLabels,
  AXIS_LABEL_ROOM,
  DEFAULT_SERIES_COLOR,
  SERIES_COLORS,
} from './layout.js'

export type {
  AxisTick,
  BarRect,
  HistogramLayout,
  LineArea,
  LineLayout,
  PieLayout,
  ScatterLayout,
  TickOptions,
} from './layout.js'

// How it is drawn in the width it has
export {
  fitChart,
  partTransform,
  plotTransform,
  watchWidth,
  NO_MARGIN,
  NO_STRETCH,
} from './fit.js'

export type { ChartFit, Stretch } from './fit.js'

// The value of one bar, point or slice
export {
  barMark,
  chartMarks,
  describeMarks,
  formatChartValue,
  markAt,
  markAttributes,
  markText,
  nextMark,
  readMark,
  tooltipBox,
  ACTIVE_POINT_RADIUS,
} from './marks.js'

export type { ChartMark, DrawnMark } from './marks.js'

// Styles
export { chartsClasses, chartsTokens } from './charts.styles.js'

// Chart
export {
  createChart,
  combineDimensions,
} from './chart.js'

export type {
  ChartConfig,
  ChartAPI,
  Dimensions,
  Margin,
} from './chart.js'

// Axis
export {
  generateTicks,
  formatTick,
} from './axis.js'

// Colorblind-safe palette & patterns
export {
  COLORBLIND_SAFE_PALETTE,
  hexToHSL,
  getChartColor,
  getPatternDef,
  PATTERNS,
} from './colorblind.js'

export type { PatternType } from './colorblind.js'

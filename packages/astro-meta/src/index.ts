/**
 * @refraction-ui/astro
 *
 * Meta package that re-exports all @refraction-ui/astro-* component packages,
 * so consumers install a single package and import every component from it.
 */

// Embedded shared utilities — `@refraction-ui/shared` is private and copied
// into the shipped artifact by the meta build, so the meta re-exports it
// directly instead of referencing the package.
export * from '@refraction-ui/shared'

// Core / theme
export * from '@refraction-ui/astro-theme'

// Components (alphabetical)
export * from '@refraction-ui/astro-accordion'
export * from '@refraction-ui/astro-ai'
export * from '@refraction-ui/astro-animated-text'
export * from '@refraction-ui/astro-app-shell'
export * from '@refraction-ui/astro-auth'
export * from '@refraction-ui/astro-avatar'
export * from '@refraction-ui/astro-avatar-group'
export * from '@refraction-ui/astro-badge'
export * from '@refraction-ui/astro-bottom-nav'
export * from '@refraction-ui/astro-breadcrumbs'
export * from '@refraction-ui/astro-button'
export * from '@refraction-ui/astro-calendar'
export * from '@refraction-ui/astro-card'
export * from '@refraction-ui/astro-charts'
export * from '@refraction-ui/astro-checkbox'
export * from '@refraction-ui/astro-code-editor'
export * from '@refraction-ui/astro-collapsible'
export * from '@refraction-ui/astro-command'
export * from '@refraction-ui/astro-composer'
export * from '@refraction-ui/astro-conversation'
export * from '@refraction-ui/astro-content-protection'
export * from '@refraction-ui/astro-cookie-consent'
export * from '@refraction-ui/astro-data-table'
export * from '@refraction-ui/astro-date-picker'
export * from '@refraction-ui/astro-device-frame'
export * from '@refraction-ui/astro-dialog'
export * from '@refraction-ui/astro-diff-viewer'
export * from '@refraction-ui/astro-dropdown-menu'
export * from '@refraction-ui/astro-emoji-picker'
export * from '@refraction-ui/astro-feedback-dialog'
export * from '@refraction-ui/astro-file-upload'
export * from '@refraction-ui/astro-footer'
export * from '@refraction-ui/astro-inline-editor'
export * from '@refraction-ui/astro-input'
export * from '@refraction-ui/astro-input-group'
export * from '@refraction-ui/astro-install-prompt'
export * from '@refraction-ui/astro-keyboard-shortcut'
export * from '@refraction-ui/astro-language-selector'
export * from '@refraction-ui/astro-location-selector'
export * from '@refraction-ui/astro-markdown-renderer'
export * from '@refraction-ui/astro-mascot'
export * from '@refraction-ui/astro-media-frame'
export * from '@refraction-ui/astro-mobile-nav'
export * from '@refraction-ui/astro-navbar'
export * from '@refraction-ui/astro-otp-input'
export * from '@refraction-ui/astro-popover'
export * from '@refraction-ui/astro-presence-indicator'
export * from '@refraction-ui/astro-progress-display'
export * from '@refraction-ui/astro-radio'
export * from '@refraction-ui/astro-rating-scale'
export * from '@refraction-ui/astro-reaction-bar'
export * from '@refraction-ui/astro-resizable-layout'
export * from '@refraction-ui/astro-rich-editor'
export * from '@refraction-ui/astro-search-bar'
export * from '@refraction-ui/astro-select'
export * from '@refraction-ui/astro-sidebar'
export * from '@refraction-ui/astro-sheet'
export * from '@refraction-ui/astro-skeleton'
export * from '@refraction-ui/astro-spinner'
export * from '@refraction-ui/astro-slide-viewer'
export * from '@refraction-ui/astro-status-indicator'
export * from '@refraction-ui/astro-switch'
export * from '@refraction-ui/astro-tabs'
export * from '@refraction-ui/astro-textarea'
export * from '@refraction-ui/astro-thread-view'
export * from '@refraction-ui/astro-toast'
export * from '@refraction-ui/astro-tooltip'
export * from '@refraction-ui/astro-version-selector'
export * from '@refraction-ui/astro-video-player'

export * from '@refraction-ui/astro-table-of-contents'
export * from '@refraction-ui/astro-carousel'
export * from '@refraction-ui/astro-slider'
export * from '@refraction-ui/astro-pagination'

export * from '@refraction-ui/astro-callout'
export * from '@refraction-ui/astro-steps'
export * from '@refraction-ui/astro-file-tree'
export * from '@refraction-ui/astro-icon-system'
export * from '@refraction-ui/astro-skip-to-content'
export * from '@refraction-ui/astro-code-block'
export * from '@refraction-ui/astro-link-card'
export * from '@refraction-ui/astro-card-grid'


export * from '@refraction-ui/astro-payment'



export * from '@refraction-ui/astro-command-input'
export * from '@refraction-ui/astro-log-viewer'
export * from '@refraction-ui/astro-logger'

// astro-analytics: selective re-export, not `export *` — astro-logger (above)
// already surfaces `createConsoleSink`, `createMockSink` and the
// `ConsoleSinkOptions` type from its own headless core, so a wildcard here
// collides (TS2308) and, worse, makes all three names unreachable at runtime
// (ambiguous star exports are dropped from the ESM namespace). Keep the
// pre-existing logger names stable — the same canonical surface react-meta
// exposes — and ship the analytics variants under aliases instead.
export {
  AnalyticsScript,
  createAnalytics,
  createHttpSink,
  createConsoleSink as createAnalyticsConsoleSink,
  createMockSink as createAnalyticsMockSink,
  createSession,
  createIdentity,
  createConsent,
  createRedactor,
  createMemoryStorage,
  createLocalStorageAdapter,
  createCookieAdapter,
  resolveStorage,
  campaignFingerprint,
  uuidv4,
  isUuidV4,
  UUID_V4_RE,
  PII_DENY_LIST,
  PII_EXACT_KEYS,
  REDACTED,
  SCHEMA_VERSION,
  DEFAULT_SESSION_TIMEOUT_MS,
  createGA4Sink,
  createGA4HttpSink,
  createGA4ClientSdkSink,
  createAppInsightsSink,
  createPostHogSink,
  createPostHogHttpSink,
  createPostHogClientSdkSink,
  startSessionReplay,
  type Analytics,
  type AnalyticsConfig,
  type AnalyticsEvent,
  type AnalyticsEventType,
  type AnalyticsProperties,
  type AnalyticsContext,
  type AnalyticsSink,
  type AnalyticsStorage,
  type SinkInitContext,
  type SinkDeliverContext,
  type SessionConfig,
  type SessionAPI,
  type IdentityConfig,
  type ConsentConfig,
  type ConsentAPI,
  type HttpSinkOptions,
  type CallOptions,
  type ConsoleSinkOptions as AnalyticsConsoleSinkOptions,
  type MockSink,
  type CreateMockSinkOptions,
  type Redactor,
  type GA4SinkOptions,
  type GA4HttpOptions,
  type GA4ClientSdkOptions,
  type GA4ConsentBridge,
  type ConsentState,
  type GtagFn,
  type AppInsightsSinkOptions,
  type AppInsightsSinkMode,
  type ClientSdkOptions,
  type HttpOptions,
  type AppInsightsLike,
  type PostHogSinkMode,
  type PostHogSinkOptions,
  type PostHogHttpSinkOptions,
  type PostHogClientSdkSinkOptions,
  type SessionReplayOptions,
  type SessionReplayHandle,
} from '@refraction-ui/astro-analytics'

// Voice primitives — siblings of @refraction-ui/react-voice-pill / -waveform.
// Issues #191, #192.
export * from '@refraction-ui/astro-voice-pill'
export * from '@refraction-ui/astro-waveform'

// Issues #330-#334 — auth surface components
export * from '@refraction-ui/astro-segmented-control'
export * from '@refraction-ui/astro-password-input'
export * from '@refraction-ui/astro-social-auth-button'
export * from '@refraction-ui/astro-separator'
export * from '@refraction-ui/astro-empty-state'

// Design parity, wave 1
export * from '@refraction-ui/astro-wizard'
export * from '@refraction-ui/astro-radial-gauge'
export * from '@refraction-ui/astro-timeline'
export * from '@refraction-ui/astro-checklist'
export * from '@refraction-ui/astro-editor-tabs'
export * from '@refraction-ui/astro-terminal'
export * from '@refraction-ui/astro-test-results'
export * from '@refraction-ui/astro-editor-status-bar'

// Design parity, wave 2 — video
export * from '@refraction-ui/astro-video-tile'
export * from '@refraction-ui/astro-video-grid'
export * from '@refraction-ui/astro-call-controls'
export * from '@refraction-ui/astro-live-captions'
export * from '@refraction-ui/astro-live-transcript'
export * from '@refraction-ui/astro-audio-room'
export * from '@refraction-ui/astro-floating-reactions'
export * from '@refraction-ui/astro-pre-call-lobby'

// Design parity, wave 3 — canvas
export * from '@refraction-ui/astro-infinite-canvas'
export * from '@refraction-ui/astro-sticky-note'
export * from '@refraction-ui/astro-flow-editor'
export * from '@refraction-ui/astro-graph-view'
export * from '@refraction-ui/astro-live-cursors'
export * from '@refraction-ui/astro-mini-map'

// Marketing components
export * from '@refraction-ui/astro-section-head'
export * from '@refraction-ui/astro-stat-grid'
export * from '@refraction-ui/astro-numbered-steps'
export * from '@refraction-ui/astro-pricing-card'
export * from '@refraction-ui/astro-brand-network-cell'
export * from '@refraction-ui/astro-marquee-strip'
export * from '@refraction-ui/astro-browser-chrome-mock'
export * from '@refraction-ui/astro-mastery-bar'
export * from '@refraction-ui/astro-audience-feature-card'

// Pipeline components
export * from '@refraction-ui/astro-sortable-list'
export * from '@refraction-ui/astro-kanban-board'
export * from '@refraction-ui/astro-slot-picker'
export * from '@refraction-ui/astro-action-list'
export * from '@refraction-ui/astro-funnel-chart'
export * from '@refraction-ui/astro-line-chart'
export * from '@refraction-ui/astro-page-header'
export * from '@refraction-ui/astro-table'
export * from '@refraction-ui/astro-native-select'
export * from '@refraction-ui/astro-field'

export { default as EmojiText } from './astro-emoji-picker/EmojiText.astro'
export { default as EmojiPicker } from './astro-emoji-picker/EmojiPicker.astro'
export { default as MarkdownRenderer } from './astro-markdown-renderer/MarkdownRenderer.astro'
export { default as RefractionComposer } from './astro-composer/Composer.astro'

'use client'

import { useState, useMemo } from 'react'
import Link from 'next/link'

const components = [
  // Core UI
  { name: 'Button', href: '/components/button', description: 'Clickable button with 6 variants, 5 sizes, loading and disabled states.', category: 'Core UI' },
  { name: 'Input', href: '/components/input', description: 'Text input with size variants, validation states, and multiple input types.', category: 'Core UI' },
  { name: 'Textarea', href: '/components/textarea', description: 'Multi-line text input with size variants, placeholder, and disabled states.', category: 'Core UI' },
  { name: 'Select', href: '/components/select', description: 'Dropdown select with compound component pattern and keyboard navigation.', category: 'Core UI' },
  { name: 'Native Select', href: '/components/native-select', description: 'Styled native select with platform pickers and form semantics.', category: 'Forms' },
  { name: 'Checkbox', href: '/components/checkbox', description: 'Checkbox with checked, unchecked, and indeterminate states.', category: 'Core UI' },
  { name: 'Switch', href: '/components/switch', description: 'Toggle switch with three sizes and disabled state.', category: 'Core UI' },
  { name: 'OTP Input', href: '/components/otp-input', description: 'One-time password input with auto-advance and paste support.', category: 'Core UI' },
  { name: 'Badge', href: '/components/badge', description: 'Status badge with 7 variants including semantic success, warning, and destructive.', category: 'Core UI' },
  { name: 'Skeleton', href: '/components/skeleton', description: 'Placeholder loading elements with rectangle, circle, and text shapes.', category: 'Core UI' },
  { name: 'Avatar', href: '/components/avatar', description: 'Circular avatar with image support and fallback initials in 5 sizes.', category: 'Core UI' },
  { name: 'Calendar', href: '/components/calendar', description: 'Month-view calendar with date selection and navigation.', category: 'Core UI' },
  { name: 'Tooltip', href: '/components/tooltip', description: 'Hover-triggered tooltip with configurable delay and placement.', category: 'Core UI' },
  { name: 'Popover', href: '/components/popover', description: 'Popup content panel with trigger, controlled/uncontrolled modes.', category: 'Core UI' },
  { name: 'Collapsible', href: '/components/collapsible', description: 'Toggle content visibility with compound trigger and content.', category: 'Core UI' },
  { name: 'Dialog', href: '/components/dialog', description: 'Modal dialog with compound components: trigger, overlay, content, header, footer.', category: 'Core UI' },
  { name: 'Dropdown Menu', href: '/components/dropdown-menu', description: 'Dropdown menu with items, separators, labels, and keyboard navigation.', category: 'Core UI' },
  { name: 'Command', href: '/components/command', description: 'Searchable command palette with groups and keyboard navigation.', category: 'Core UI' },
  { name: 'Toast', href: '/components/toast', description: 'Notification toasts with auto-dismiss, hover pause, and 4 variants.', category: 'Core UI' },
  { name: 'Snackbar', href: '/components/snackbar', description: 'A transient message with at most one action, such as Undo, that closes by itself.', category: 'Core UI' },
  { name: 'Tabs', href: '/components/tabs', description: 'Tabbed interface with keyboard navigation and ARIA support.', category: 'Core UI' },
  { name: 'Accordion', href: '/components/accordion', description: 'Vertically stacked headings that each reveal a section of content.', category: 'Core UI' },
  { name: 'Password Input', href: '/components/password-input', description: 'Password field with a built-in reveal/hide toggle.', category: 'Core UI' },
  { name: 'Separator', href: '/components/separator', description: 'Thin rule that visually divides content, horizontal or vertical.', category: 'Core UI' },
  { name: 'Sheet', href: '/components/sheet', description: 'Panel that slides in from any screen edge via a portal with focus management.', category: 'Core UI' },

  // Layout
  { name: 'Card', href: '/components/card', description: 'Container with header, content, and footer compound components.', category: 'Layout' },
  { name: 'Navbar', href: '/components/navbar', description: 'Sticky header with navigation links, logo, and action slots.', category: 'Layout' },
  { name: 'Sidebar', href: '/components/sidebar-component', description: 'Vertical navigation panel with sections, items, and collapsed mode.', category: 'Layout' },
  { name: 'Breadcrumbs', href: '/components/breadcrumbs', description: 'Breadcrumb trail auto-generated from pathname or manual items.', category: 'Layout' },
  { name: 'Footer', href: '/components/footer', description: 'Site footer with link columns, copyright, and social links.', category: 'Layout' },
  { name: 'Bottom Nav', href: '/components/bottom-nav', description: 'Mobile tab bar fixed to the bottom of the viewport.', category: 'Layout' },
  { name: 'Adaptive Tab Nav', href: '/components/adaptive-tab-nav', description: 'Pill tabs in a top bar that dock to the bottom as a tab bar on narrow screens.', category: 'Layout' },
  { name: 'App Shell', href: '/components/app-shell', description: 'Responsive app layout with collapsible sidebar and sticky header.', category: 'Layout' },
  { name: 'Collapsible Rail', href: '/components/collapsible-rail', description: 'Side navigation rail with a remembered collapsed width that becomes an overlay on narrow screens.', category: 'Layout' },
  { name: 'Card Grid', href: '/components/card-grid', description: 'Layout container arranging cards into responsive columns.', category: 'Layout' },
  { name: 'Mobile Nav', href: '/components/mobile-nav', description: 'Compound navigation with hamburger trigger and collapsible link panel.', category: 'Layout' },
  { name: 'Pagination', href: '/components/pagination', description: 'Lightweight, unstyled wrapper for building page navigation.', category: 'Layout' },
  { name: 'Resizable Layout', href: '/components/resizable-layout', description: 'Flex panes separated by draggable dividers.', category: 'Layout' },
  { name: 'Skip to Content', href: '/components/skip-to-content', description: 'Accessible skip link that jumps straight to the main content.', category: 'Layout' },
  { name: 'Steps', href: '/components/steps', description: 'Composable step indicator for multi-stage flows like checkout and onboarding.', category: 'Layout' },
  { name: 'Table of Contents', href: '/components/table-of-contents', description: 'Navigable outline auto-generated from page headings with active highlight.', category: 'Layout' },

  // Data
  { name: 'Data Table', href: '/components/data-table', description: 'Sortable, filterable data table with column definitions.', category: 'Data' },
  { name: 'Action List', href: '/components/action-list', description: 'Vertical list whose rows are each one keyboard-reachable action.', category: 'Data' },
  { name: 'Table', href: '/components/table', description: 'Composable semantic table primitives for cells that hold components.', category: 'Data' },
  { name: 'Progress Display', href: '/components/progress-display', description: 'Stats grid, progress bar, and badge display components.', category: 'Data' },
  { name: 'Charts', href: '/components/charts', description: 'Composable SVG chart primitives for data visualization.', category: 'Data' },
  { name: 'Line Chart', href: '/components/line-chart', description: 'Responsive multi-series line chart on a shared scale with tooltip and legend.', category: 'Data' },
  { name: 'Funnel Chart', href: '/components/funnel-chart', description: 'Stepped conversion funnel with share, continue-rate and drop-off.', category: 'Data' },

  // Forms
  { name: 'Search Bar', href: '/components/search-bar', description: 'Search input with debounced search and suggestions dropdown.', category: 'Forms' },
  { name: 'Language Selector', href: '/components/language-selector', description: 'Dropdown language selector with single and multi-select.', category: 'Forms' },
  { name: 'Version Selector', href: '/components/version-selector', description: 'Version dropdown with "Latest" badge indicator.', category: 'Forms' },
  { name: 'Feedback Dialog', href: '/components/feedback-dialog', description: 'Feedback form dialog with trigger button and submit callback.', category: 'Forms' },
  { name: 'Inline Editor', href: '/components/inline-editor', description: 'Inline view/edit toggle for editing text content in place.', category: 'Forms' },
  { name: 'Combobox', href: '/components/combobox', description: 'Searchable select with text filtering and controlled/uncontrolled modes.', category: 'Forms' },
  { name: 'Command Input', href: '/components/command-input', description: 'Contenteditable input that detects trigger characters like @ and /.', category: 'Forms' },
  { name: 'Form', href: '/components/form', description: 'Accessible form primitives on react-hook-form wiring labels, errors, and ARIA ids.', category: 'Forms' },
  { name: 'Field', href: '/components/field', description: 'Labelled form control with an optional hint, for any control and any form library.', category: 'Forms' },
  { name: 'Input Group', href: '/components/input-group', description: 'Flex container joining inputs with addons, icons, and buttons.', category: 'Forms' },
  { name: 'Location Selector', href: '/components/location-selector', description: 'Paired country and language selects with built-in option lists.', category: 'Forms' },
  { name: 'Payment', href: '/components/payment', description: 'Styled card surface for building checkout and payment forms.', category: 'Forms' },
  { name: 'Radio', href: '/components/radio', description: 'Single-select group of radio options with keyboard and ARIA support.', category: 'Forms' },
  { name: 'Segmented Control', href: '/components/segmented-control', description: 'Pill-shaped single-select for switching between a small set of options.', category: 'Forms' },
  { name: 'Slider', href: '/components/slider', description: 'Control for selecting a numeric value from a continuous range.', category: 'Forms' },
  { name: 'Swatch Picker', href: '/components/swatch-picker', description: 'One colour from a few, as round swatches that are native radios.', category: 'Forms' },
  { name: 'Social Auth Button', href: '/components/social-auth-button', description: 'Branded social sign-in buttons for Google, GitHub, Microsoft, and Apple.', category: 'Forms' },

  // Media
  { name: 'Video Player', href: '/components/video-player', description: 'Video player with custom controls, progress, and fullscreen.', category: 'Media' },
  { name: 'Media Frame', href: '/components/media-frame', description: 'Fixed-aspect box for images, video and previews, with a corner caption.', category: 'Media' },
  { name: 'Markdown Renderer', href: '/components/markdown-renderer', description: 'Renders markdown content as styled HTML with prose typography.', category: 'Media' },
  { name: 'Code Editor', href: '/components/code-editor', description: 'Code editor with syntax highlighting and editing support.', category: 'Media' },
  { name: 'Slide Viewer', href: '/components/slide-viewer', description: 'Slide presentation viewer with navigation and progress.', category: 'Media' },
  { name: 'Animated Text', href: '/components/animated-text', description: 'Word carousel and typewriter text animation components.', category: 'Media' },
  { name: 'Callout', href: '/components/callout', description: 'Bordered message block for contextual information, tips, and warnings.', category: 'Media' },
  { name: 'Carousel', href: '/components/carousel', description: 'Collapsible expand/collapse panel set for FAQs and disclosure sections.', category: 'Media' },
  { name: 'Code Block', href: '/components/code-block', description: 'Styled container for source code with optional header and content blocks.', category: 'Media' },
  { name: 'Diff Viewer', href: '/components/diff-viewer', description: 'Monaco-powered side-by-side and inline diff viewer with file sidebar.', category: 'Media' },
  { name: 'File Tree', href: '/components/file-tree', description: 'Hierarchical view of files and folders (early-stage primitive).', category: 'Media' },
  { name: 'Hierarchy Canvas', href: '/components/hierarchy-canvas', description: 'Scrollable top-down and left-to-right hierarchies with real DOM cards.', category: 'Media' },
  { name: 'Link Card', href: '/components/link-card', description: 'Anchor wrapping an entire card so the whole surface is clickable.', category: 'Media' },
  // AI
  { name: 'Voice Pill', href: '/components/voice-pill', description: 'Floating speaker indicator with intensity-driven pulse and mute control.', category: 'AI' },
  { name: 'Waveform', href: '/components/waveform', description: 'Canvas audio visualization for live analysers, samples, or intensity streams.', category: 'AI' },
  { name: 'Composer', href: '/components/composer', description: 'Chat message composer with auto-grow and inline @mention and /command triggers.', category: 'AI' },
  { name: 'Conversation', href: '/components/conversation', description: 'Full chat UI with conversations and reply threads; backend-agnostic.', category: 'AI' },
  { name: 'Thread View', href: '/components/thread-view', description: 'Conversation thread with avatars, relative timestamps, and reactions.', category: 'AI' },

  // Workplace
  { name: 'Date Picker', href: '/components/date-picker', description: 'Date picker with calendar dropdown and time selection.', category: 'Workplace' },
  { name: 'Emoji Picker', href: '/components/emoji-picker', description: 'Emoji picker with categories, search, and click-to-select.', category: 'Workplace' },
  { name: 'File Upload', href: '/components/file-upload', description: 'Drag and drop file upload zone with file list and validation.', category: 'Workplace' },
  { name: 'Avatar Group', href: '/components/avatar-group', description: 'Overlapping avatar stack with overflow badge.', category: 'Workplace' },
  { name: 'Presence Indicator', href: '/components/presence-indicator', description: 'Colored status dots: online, away, busy, offline.', category: 'Workplace' },
  { name: 'Reaction Bar', href: '/components/reaction-bar', description: 'Emoji reaction pills with counts and toggle state.', category: 'Workplace' },
  { name: 'Status Indicator', href: '/components/status-indicator', description: 'System status dots with labels and optional pulse animation.', category: 'Workplace' },
  { name: 'Keyboard Shortcut', href: '/components/keyboard-shortcut', description: 'Keyboard shortcut badge display and key listener.', category: 'Workplace' },
  { name: 'Rich Editor', href: '/components/rich-editor', description: 'Rich text editor (coming soon).', category: 'Workplace' },

  // Telemetry
  { name: 'Logger', href: '/components/logger', description: 'Headless telemetry with a privacy policy: exceptions, events, child loggers, spans, React hooks.', category: 'Telemetry' },

  // Other
  { name: 'Install Prompt', href: '/components/install-prompt', description: 'PWA install banner with install and dismiss actions.', category: 'Other' },
  { name: 'Content Protection', href: '/components/content-protection', description: 'Watermark overlay and copy/right-click protection.', category: 'Other' },
  { name: 'Device Frame', href: '/components/device-frame', description: 'iPhone, iPad, and device mockup frames for screenshots.', category: 'Other' },
  { name: 'Cookie Consent', href: '/components/cookie-consent', description: 'GDPR-style consent banner with per-category opt-in and versioned persistence.', category: 'Other' },
  { name: 'Empty State', href: '/components/empty-state', description: 'Centered column for empty and zero-result states with inline confirmations.', category: 'Other' },

  { name: 'Section Head', href: '/components/section-head', description: 'Section header with title, subtitle, and action buttons.', category: 'Layout' },
  { name: 'Page Header', href: '/components/page-header', description: 'App page heading with kicker, title, description and trailing actions.', category: 'Layout' },
  { name: 'Stat Grid', href: '/components/stat-grid', description: 'Grid display for key metrics, growth rates, and trends.', category: 'Data' },
  { name: 'Numbered Steps', href: '/components/numbered-steps', description: 'Sequential guide list with status indicators.', category: 'Layout' },
  { name: 'Pricing Card', href: '/components/pricing-card', description: 'Feature lists and tier details for subscriptions.', category: 'Other' },
  { name: 'Brand Network Cell', href: '/components/brand-network-cell', description: 'Interactive network node displaying brand metrics.', category: 'Other' },
  { name: 'Marquee Strip', href: '/components/marquee-strip', description: 'Auto-scrolling banner for brand logos or notices.', category: 'Media' },
  { name: 'Browser Chrome Mock', href: '/components/browser-chrome-mock', description: 'Mock browser shell for displaying web previews.', category: 'Other' },
  { name: 'Mastery Bar', href: '/components/mastery-bar', description: 'Progress bar indicating skill or completeness levels.', category: 'Data' },
  { name: 'Audience Feature Card', href: '/components/audience-feature-card', description: 'Descriptive card highlighting target audiences.', category: 'Layout' },
  { name: 'Sortable List', href: '/components/sortable-list', description: 'Drag-and-drop sortable list of items.', category: 'Workplace' },
  { name: 'Kanban Board', href: '/components/kanban-board', description: 'Board with columns for task status management.', category: 'Workplace' },
  { name: 'Slot Picker', href: '/components/slot-picker', description: 'Time/date slot selection grid.', category: 'Forms' },
  { name: 'Editor Tabs', href: '/components/editor-tabs', description: 'IDE-style horizontal file/tab navigation bar.', category: 'Core UI' },
  { name: 'Editor Status Bar', href: '/components/editor-status-bar', description: 'Horizontal bottom bar displaying status information.', category: 'Layout' },
  { name: 'Terminal', href: '/components/terminal', description: 'Mock interactive command line terminal.', category: 'Workplace' },
  { name: 'Test Results', href: '/components/test-results', description: 'Visual representation of unit test suite executions.', category: 'Data' },
  { name: 'Video Tile', href: '/components/video-tile', description: 'Call participant video tile with status overlays.', category: 'Media' },
  { name: 'Video Grid', href: '/components/video-grid', description: 'Grid container for multiple video tiles.', category: 'Media' },
  { name: 'Video Stage', href: '/components/video-stage', description: 'Call stage with paging, pin, spotlight and zoom.', category: 'Media' },
  { name: 'Call Controls', href: '/components/call-controls', description: 'Actions bar for managing audio, video, and screenshare.', category: 'Media' },
  { name: 'Live Captions', href: '/components/live-captions', description: 'Real-time speech-to-text subtitle overlay.', category: 'Media' },
  { name: 'Live Transcript', href: '/components/live-transcript', description: 'Speaker-attributed call transcript with interim lines and auto-follow.', category: 'Media' },
  { name: 'Audio Room', href: '/components/audio-room', description: 'Voice chat channel grid with speaker focus states.', category: 'Media' },
  { name: 'Floating Reactions', href: '/components/floating-reactions', description: 'Floating emoji reaction overlays.', category: 'Media' },
  { name: 'Pre Call Lobby', href: '/components/pre-call-lobby', description: 'Device setup and test screen before joining calls.', category: 'Media' },
  { name: 'Infinite Canvas', href: '/components/infinite-canvas', description: 'Zoomable, pannable layout for diagramming.', category: 'Workplace' },
  { name: 'Sticky Note', href: '/components/sticky-note', description: 'Interactive canvas sticky note with customizable colors.', category: 'Workplace' },
  { name: 'Flow Editor', href: '/components/flow-editor', description: 'Interactive node-based flowchart editor.', category: 'Workplace' },
  { name: 'Graph View', href: '/components/graph-view', description: 'Interactive visualization of relational graphs.', category: 'Workplace' },
  { name: 'Live Cursors', href: '/components/live-cursors', description: 'Real-time collaborative cursor indicator overlays.', category: 'Workplace' },
  { name: 'Mini Map', href: '/components/mini-map', description: 'Overview map overlay for infinite canvas navigation.', category: 'Workplace' },
  { name: 'Live Dot', href: '/components/live-dot', description: 'A status dot whose halo breathes while something is live.', category: 'Workplace' },
  { name: 'Icon Button', href: '/components/icon-button', description: 'Icon-only button with a required label, tooltip and a 44 px hit area.', category: 'Workplace' },
  { name: 'Split Button', href: '/components/split-button', description: 'A primary action fused with a caret that opens a menu of secondary actions.', category: 'Workplace' },
  { name: 'Highlight Text', href: '/components/highlight-text', description: 'Marks the matched parts of a text with accessible highlights.', category: 'Workplace' },
  { name: 'Markup Text', href: '/components/markup-text', description: 'Bold runs, inline tokens, mentions and safe links in message text.', category: 'Workplace' },
  { name: 'Virtual List', href: '/components/virtual-list', description: 'Virtualised list for long, variable-height, bottom-anchored histories.', category: 'Workplace' },
  { name: 'Keycap', href: '/components/keycap', description: 'A key as it is printed, with side, pressed and highlighted states.', category: 'Workplace' },
  { name: 'Status Badge', href: '/components/status-badge', description: 'A badge with a leading dot or icon, pulsing while pending.', category: 'Workplace' },
  { name: 'Step Card', href: '/components/step-card', description: 'Setup steps with live status and numbered instructions.', category: 'Workplace' },
  { name: 'Pinned Bar', href: '/components/pinned-bar', description: 'The pinned-items strip above a conversation.', category: 'Workplace' },
  { name: 'Link Preview', href: '/components/link-preview', description: 'An unfurled link card under a message.', category: 'Workplace' },
  { name: 'Context Menu', href: '/components/context-menu', description: 'A menu opened at the pointer or focused element, with submenus.', category: 'Workplace' },
  { name: 'List Item', href: '/components/list-item', description: 'Selectable row with leading, meta, trailing and unread emphasis.', category: 'Workplace' },
  { name: 'Nav Item', href: '/components/nav-item', description: 'Sidebar and rail destination with a capped count badge.', category: 'Workplace' },
  { name: 'Pane Header', href: '/components/pane-header', description: 'The bar across the top of a pane: back, avatar, title and actions.', category: 'Workplace' },
  { name: 'Thread Summary', href: '/components/thread-summary', description: 'The replies line under a message that opens its thread.', category: 'Workplace' },
  { name: 'Reaction Tray', href: '/components/reaction-tray', description: 'Quick reactions grid with more and fewer.', category: 'Workplace' },
  { name: 'Multi Combobox', href: '/components/multi-combobox', description: 'Multi-select combobox with removable chips and async options.', category: 'Workplace' },
  { name: 'Emoji Glyph', href: '/components/emoji-glyph', description: 'An emoji drawn from bundled art, animated where art exists.', category: 'Workplace' },
  { name: 'Task List', href: '/components/task-list', description: 'Grouped tasks with folding groups and bulk selection.', category: 'Workplace' },
  { name: 'Sandbox Frame', href: '/components/sandbox-frame', description: 'Shows untrusted HTML in a locked-down, auto-height iframe.', category: 'Workplace' },
  { name: 'GIF Picker', href: '/components/gif-picker', description: 'Searchable, provider-agnostic GIF grid with tabs.', category: 'Workplace' },
  { name: 'Time Picker', href: '/components/time-picker', description: 'Time-of-day input with forgiving parsing and suggestions.', category: 'Workplace' },
  { name: 'Event Calendar', href: '/components/event-calendar', description: 'Day, week and month views on a pure lane-layout core.', category: 'Workplace' },
  { name: 'Incoming Call Card', href: '/components/incoming-call-card', description: 'A ringing call with accept and decline.', category: 'Workplace' },
  { name: 'Level Bars', href: '/components/level-bars', description: 'Audio level meters, static or live scrolling history.', category: 'Workplace' },
  { name: 'Floating Panel', href: '/components/floating-panel', description: 'A draggable mini panel that snaps to a corner.', category: 'Workplace' },
  { name: 'Voice Note', href: '/components/voice-note', description: 'Audio message player with a waveform scrubber.', category: 'Workplace' },
  { name: 'File Card', href: '/components/file-card', description: 'Attachment card with kind, size and upload states.', category: 'Workplace' },
  { name: 'Jump To Latest', href: '/components/jump-to-latest', description: 'A pill that returns a scrolled-back reader to the newest item.', category: 'Workplace' },
  { name: 'Command Dialog', href: '/components/command-dialog', description: 'A command palette in a dialog, with filter chips.', category: 'Workplace' },
  { name: 'Shortcuts Dialog', href: '/components/shortcuts-dialog', description: 'Keyboard shortcut help generated from the shortcut registry.', category: 'Workplace' },
  { name: 'Color Chip', href: '/components/color-chip', description: 'A categorical colour chip with an optional edit action.', category: 'Workplace' },
  { name: 'Message Row', href: '/components/message-row', description: 'Chat message row with a hover and keyboard toolbar, quote and tombstone.', category: 'Workplace' },
  { name: 'Image Viewer', href: '/components/image-viewer', description: 'A lightbox with zoom and pan.', category: 'Workplace' },
  { name: 'Rating Scale', href: '/components/rating-scale', description: 'Visual rating input with customizable range.', category: 'Forms' },
  { name: 'Wizard', href: '/components/wizard', description: 'Multi-step form wizard with progress indicators.', category: 'Forms' },
  { name: 'Radial Gauge', href: '/components/radial-gauge', description: 'Circular dial gauge for displaying percentage values.', category: 'Data' },
  { name: 'Timeline', href: '/components/timeline', description: 'Vertical sequence flow displaying chronological events.', category: 'Data' },
  { name: 'Checklist', href: '/components/checklist', description: 'To-do list with interactive check states.', category: 'Forms' },
]

const categories = ['All', 'Core UI', 'Layout', 'Data', 'Forms', 'Media', 'AI', 'Workplace', 'Telemetry', 'Other']

const categoryColors: Record<string, string> = {
  'Core UI': 'bg-primary/10 text-primary ring-primary/20',
  Layout: 'bg-blue-500/10 text-blue-600 ring-blue-500/20 dark:text-blue-400',
  Data: 'bg-emerald-500/10 text-emerald-600 ring-emerald-500/20 dark:text-emerald-400',
  Forms: 'bg-amber-500/10 text-amber-600 ring-amber-500/20 dark:text-amber-400',
  Media: 'bg-pink-500/10 text-pink-600 ring-pink-500/20 dark:text-pink-400',
  AI: 'bg-cyan-500/10 text-cyan-600 ring-cyan-500/20 dark:text-cyan-400',
  Workplace: 'bg-violet-500/10 text-violet-600 ring-violet-500/20 dark:text-violet-400',
  Other: 'bg-muted text-muted-foreground ring-border',
}

export default function ComponentsPage() {
  const [search, setSearch] = useState('')
  const [activeCategory, setActiveCategory] = useState('All')

  const filtered = useMemo(() => {
    return components.filter((c) => {
      const matchesSearch = search === '' ||
        c.name.toLowerCase().includes(search.toLowerCase()) ||
        c.description.toLowerCase().includes(search.toLowerCase())
      const matchesCategory = activeCategory === 'All' || c.category === activeCategory
      return matchesSearch && matchesCategory
    })
  }, [search, activeCategory])

  const groupedByCategory = useMemo(() => {
    const groups: Record<string, typeof components> = {}
    for (const c of filtered) {
      if (!groups[c.category]) groups[c.category] = []
      groups[c.category].push(c)
    }
    return groups
  }, [filtered])

  return (
    <div className="space-y-10">
      {/* Header */}
      <div>
        <h1 className="text-4xl font-bold tracking-tight text-foreground">Components</h1>
        <p className="mt-3 text-lg text-muted-foreground max-w-2xl leading-relaxed">
          {components.length} production-ready components, each with live examples, copy-paste code, and a complete props reference.
        </p>
      </div>

      {/* Search */}
      <div className="space-y-4">
        <div className="relative">
          <svg className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" fill="none" viewBox="0 0 24 24" strokeWidth={2} stroke="currentColor">
            <path strokeLinecap="round" strokeLinejoin="round" d="m21 21-5.197-5.197m0 0A7.5 7.5 0 1 0 5.196 5.196a7.5 7.5 0 0 0 10.607 10.607Z" />
          </svg>
          <input
            type="text"
            placeholder="Search components..."
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="w-full rounded-lg border border-border bg-card pl-10 pr-4 py-2.5 text-sm text-foreground placeholder:text-muted-foreground/60 focus:border-primary focus:outline-none focus:ring-2 focus:ring-primary/20"
          />
        </div>

        {/* Category filters */}
        <div className="flex flex-wrap gap-2">
          {categories.map((cat) => (
            <button
              key={cat}
              onClick={() => setActiveCategory(cat)}
              className={`rounded-full px-3.5 py-1.5 text-xs font-medium transition-all ${
                activeCategory === cat
                  ? 'bg-primary text-primary-foreground shadow-sm'
                  : 'bg-muted text-muted-foreground hover:bg-accent hover:text-accent-foreground'
              }`}
            >
              {cat}
              {cat !== 'All' && (
                <span className="ml-1.5 opacity-60">
                  {components.filter((c) => c.category === cat).length}
                </span>
              )}
            </button>
          ))}
        </div>
      </div>

      {/* Results count */}
      <p className="text-sm text-muted-foreground">
        Showing {filtered.length} of {components.length} components
      </p>

      {/* Component grid grouped by category */}
      {Object.entries(groupedByCategory).map(([category, items]) => (
        <div key={category} className="space-y-4">
          <div className="flex items-center gap-2">
            <h2 className="text-sm font-semibold uppercase tracking-wider text-muted-foreground">
              {category}
            </h2>
            <div className="h-px flex-1 bg-border" />
          </div>
          <div className="grid gap-3 sm:grid-cols-2">
            {items.map((component) => (
              <Link
                key={component.href}
                href={component.href}
                className="group relative rounded-xl border border-border bg-card p-5 transition-all duration-200 hover:border-primary/40 hover:shadow-lg hover:shadow-primary/5 hover:-translate-y-0.5"
              >
                <div className="flex items-start justify-between gap-3">
                  <div className="flex-1 min-w-0">
                    <div className="flex items-center gap-2.5 mb-2">
                      <h3 className="font-semibold text-foreground group-hover:text-primary transition-colors">
                        {component.name}
                      </h3>
                      <span className={`inline-flex rounded-full px-2 py-0.5 text-[10px] font-medium ring-1 ring-inset ${categoryColors[component.category] || ''}`}>
                        {component.category}
                      </span>
                    </div>
                    <p className="text-sm text-muted-foreground leading-relaxed line-clamp-2">
                      {component.description}
                    </p>
                  </div>
                  <svg className="h-4 w-4 shrink-0 text-muted-foreground/30 transition-all group-hover:text-primary group-hover:translate-x-0.5" fill="none" viewBox="0 0 24 24" strokeWidth={2} stroke="currentColor">
                    <path strokeLinecap="round" strokeLinejoin="round" d="M13.5 4.5 21 12m0 0-7.5 7.5M21 12H3" />
                  </svg>
                </div>
              </Link>
            ))}
          </div>
        </div>
      ))}

      {filtered.length === 0 && (
        <div className="py-16 text-center">
          <p className="text-muted-foreground">No components match your search.</p>
          <button
            onClick={() => { setSearch(''); setActiveCategory('All') }}
            className="mt-2 text-sm text-primary hover:underline"
          >
            Clear filters
          </button>
        </div>
      )}
    </div>
  )
}

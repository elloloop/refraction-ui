import { GifPicker } from '@refraction-ui/react-gif-picker'
import { CATALOG, GifPickerExamples, OWN_GIFS } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Chat & AI/GifPicker' }
export default meta

export const Basic = { render: () => <GifPickerExamples section="basic" /> }
export const States = { render: () => <GifPickerExamples section="states" /> }
export const ReducedMotion = {
  render: () => <GifPickerExamples section="reduced-motion" />,
}

const nothing = () => {}

export const Everything = {
  render: () => (
    <div className="flex flex-wrap items-start gap-6">
      <GifPicker
        results={CATALOG}
        reducedMotion
        onSelect={nothing}
        hasMore
        onLoadMore={nothing}
        attribution={<span>Drawn for this page</span>}
      />
      <GifPicker results={OWN_GIFS} tab="yours" reducedMotion onSelect={nothing} size="sm" columns={2} status="loading" />
      <GifPicker
        results={CATALOG.slice(0, 2)}
        reducedMotion
        onSelect={nothing}
        size="sm"
        columns={2}
        status="error"
        onRetry={nothing}
      />
      <GifPicker results={[]} status="loading" onSelect={nothing} size="sm" />
      <GifPicker results={[]} status="error" onRetry={nothing} onSelect={nothing} size="sm" />
      <GifPicker results={[]} defaultTab="recent" onSelect={nothing} size="sm" />
      <GifPicker
        results={[]}
        defaultQuery="a search so long that it does not fit the field it is written in"
        onSelect={nothing}
        size="sm"
      />
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <GifPicker
      results={[...OWN_GIFS, ...CATALOG]}
      reducedMotion
      onSelect={nothing}
      attribution={<span>Drawn for this page</span>}
      className="[--rfr-gif-picker-badge-bg:hsl(var(--foreground))] [--rfr-gif-picker-badge-fg:hsl(var(--background))] [--rfr-gif-picker-badge-radius:0] [--rfr-gif-picker-item-gap:0.75rem] [--rfr-gif-picker-item-radius:1rem] [--rfr-gif-picker-max-height:26rem] [--rfr-gif-picker-padding:1rem] [--rfr-input-bg:hsl(var(--muted))] [--rfr-input-border:transparent] [--rfr-input-placeholder:hsl(var(--foreground)/0.7)] [--rfr-input-radius:999px] [--rfr-menu-border:hsl(var(--foreground))] [--rfr-menu-border-width:2px] [--rfr-menu-label-fg:hsl(var(--foreground))] [--rfr-menu-radius:1.75rem] [--rfr-menu-shadow:0.375rem_0.375rem_0_hsl(var(--foreground))]"
    />
  ),
}

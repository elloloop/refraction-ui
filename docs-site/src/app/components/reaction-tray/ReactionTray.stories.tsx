import { ReactionTray } from '@refraction-ui/react-reaction-tray'
import { REACTIONS, ReactionTrayExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Chat & AI/ReactionTray' }
export default meta

export const Basic = { render: () => <ReactionTrayExamples section="basic" /> }
export const Expanded = {
  render: () => <ReactionTrayExamples section="expanded" />,
}
export const Sizes = { render: () => <ReactionTrayExamples section="sizes" /> }
export const CustomGlyph = {
  render: () => <ReactionTrayExamples section="custom-glyph" />,
}

const picked = REACTIONS.map((option) => ({
  ...option,
  isActive: ['heart', 'fire'].includes(option.id),
}))

const Star = () => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinejoin="round" className="size-5">
    <path d="m12 3 2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 16.8l-5.4 2.9 1.1-6.1-4.5-4.2 6.1-.8z" />
  </svg>
)

/** Every state side by side: closed, open, yours, no more to show, text and icons, a narrow place. */
export const Everything = {
  render: () => (
    <div className="flex flex-wrap items-start gap-6">
      <ReactionTray options={picked} />
      <ReactionTray options={picked} initiallyExpanded />
      <ReactionTray options={picked.slice(0, 3)} />
      <ReactionTray
        options={[
          { id: 'one', glyph: <span className="text-sm font-medium">+1</span>, label: 'Agree' },
          { id: 'star', glyph: <Star />, label: 'Star', isActive: true },
          { id: 'star-off', glyph: <Star />, label: 'Star, not chosen' },
        ]}
      />
      <ReactionTray options={picked} inlineCount={4} cellSize={56} glyphSize={32} />
      <div className="w-60">
        <ReactionTray options={picked} />
      </div>
    </div>
  ),
}

/** Another product's look, made with custom properties alone. */
export const Branded = {
  render: () => (
    <div className="p-2 [--rfr-menu-border-width:2px] [--rfr-menu-border:hsl(var(--foreground))] [--rfr-menu-padding-x:0.5rem] [--rfr-menu-padding-y:0.5rem] [--rfr-menu-radius:2rem] [--rfr-menu-shadow:4px_4px_0_hsl(var(--foreground))] [--rfr-reaction-tray-bg-selected:hsl(var(--foreground))] [--rfr-reaction-tray-border-selected:transparent] [--rfr-reaction-tray-cell-size:3rem] [--rfr-reaction-tray-glyph-size:1.75rem]">
      <ReactionTray options={picked} inlineCount={5} />
    </div>
  ),
}

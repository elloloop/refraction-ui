import type * as React from 'react'
import { LinkPreview } from '@refraction-ui/react-link-preview'
import { LinkPreviewExamples, article, release } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Chat & AI/LinkPreview' }
export default meta

export const Full = { render: () => <LinkPreviewExamples section="full" /> }
export const Compact = {
  render: () => <LinkPreviewExamples section="compact" />,
}
export const Dismissible = {
  render: () => <LinkPreviewExamples section="dismissible" />,
}
export const Fallbacks = {
  render: () => <LinkPreviewExamples section="fallbacks" />,
}
export const InAMessage = {
  render: () => <LinkPreviewExamples section="message" />,
}

const nothing = () => {}

const long = {
  url: 'https://a-subdomain-that-is-rather-long.documentation.example.org/one',
  siteName: 'A site whose name is a good deal longer than anybody expected it to be',
  siteIcon: release.siteIcon,
  title:
    'A title that runs well past the two lines it is given, with_a_word_nobody_can_break_because_it_has_no_spaces_in_it_at_all, and then some more after that',
  description:
    'A description that is far longer than three lines, so it has to end in an ellipsis. It goes on about the thing, and then about the other thing, and then it says again what it said at the start, because whoever wrote it was paid by the word and had an hour left to fill.',
}

/** Both variants with everything, with nothing, with an image that failed, and with text that is too long. */
export const Everything = {
  render: () => (
    <div className="flex flex-wrap items-start gap-4">
      <div className="w-80 space-y-4">
        <LinkPreview {...release} onDismiss={nothing} />
        <LinkPreview {...long} onDismiss={nothing} />
        <LinkPreview {...article} image={{ src: 'data:image/png;base64,broken', width: 1200, height: 400 }} />
      </div>
      <div className="w-96 space-y-4">
        <LinkPreview {...release} variant="compact" />
        <LinkPreview {...article} variant="compact" onDismiss={nothing} />
        <LinkPreview {...long} variant="compact" onDismiss={nothing} />
        <LinkPreview {...article} variant="compact" image={{ src: 'data:image/png;base64,broken' }} />
        <LinkPreview url="https://example.com/some/page" variant="compact" />
        <LinkPreview url="https://example.com/some/page" />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex flex-wrap items-start gap-4"
      style={{
        '--rfr-link-preview-width': '22rem',
        '--rfr-link-preview-radius': '1.25rem',
        '--rfr-link-preview-bg': 'hsl(var(--primary-soft))',
        '--rfr-link-preview-border': 'hsl(var(--primary))',
        '--rfr-link-preview-border-width': '2px',
        '--rfr-link-preview-shadow': 'var(--shadow-md)',
        '--rfr-link-preview-padding': '1.25rem',
        '--rfr-link-preview-padding-compact': '1rem',
        '--rfr-link-preview-media-radius': '999px',
        '--rfr-link-preview-site-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-link-preview-title-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-link-preview-title-font-weight': '700',
        '--rfr-link-preview-title-font-size': '1.125rem',
        '--rfr-link-preview-description-fg': 'hsl(var(--foreground))',
      } as React.CSSProperties}
    >
      <LinkPreview {...release} />
      <LinkPreview {...article} variant="compact" />
    </div>
  ),
}

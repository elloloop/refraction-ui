import { LinkPreviewExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const linkPreviewProps = [
  {
    name: 'url',
    type: 'string',
    description: 'The page it leads to. Only a full `http` or `https` address draws a card.',
  },
  { name: 'title', type: 'string', description: 'Title of the page. Without one it shows the host.' },
  { name: 'siteName', type: 'string', description: 'Name of the site, beside its icon.' },
  { name: 'siteIcon', type: 'string', description: 'Address of the site’s icon. Left out when it does not load.' },
  { name: 'description', type: 'string', description: 'A few words about the page: three lines at most, or one when compact.' },
  {
    name: 'image',
    type: '{ src: string; width?: number; height?: number; alt?: string }',
    description: 'Picture of the page. Its size keeps the room free until it has loaded; without one, 1200 by 630.',
  },
  {
    name: 'variant',
    type: "'full' | 'compact'",
    default: "'full'",
    description: 'A wide picture above the words, or a small square one beside them.',
  },
  {
    name: 'target',
    type: 'HTMLAttributeAnchorTarget',
    default: "'_blank'",
    description: 'Where the page opens.',
  },
  {
    name: 'newTabLabel',
    type: 'string',
    default: "'opens in a new tab'",
    description: 'What a screen reader adds to the name when the page opens in a new tab.',
  },
  { name: 'onDismiss', type: '() => void', description: 'Shows a button in the corner, and is called when it is pressed.' },
  { name: 'dismissLabel', type: 'string', default: "'Remove preview'", description: 'Name and tooltip of that button.' },
  { name: 'dismissIcon', type: 'React.ReactNode', default: '×', description: 'Icon of that button.' },
  { name: 'className', type: 'string', description: 'Classes for the card.' },
]

const usageCode = `import { LinkPreview } from '@refraction-ui/react'

export function Message() {
  return (
    <LinkPreview
      url="https://walks.example.com/lake-path"
      siteName="Example Walks"
      siteIcon="https://walks.example.com/icon.png"
      title="The lake path in autumn"
      description="Eleven kilometers through the old forest."
      image={{ src: 'https://walks.example.com/lake.jpg', width: 1200, height: 630 }}
    />
  )
}`

const brandCode = `/* Once for the whole app, or on any element around some previews. */
:root {
  --rfr-link-preview-width: 32rem;
  --rfr-link-preview-radius: 0.5rem;
  --rfr-link-preview-bg: hsl(var(--muted));
  --rfr-link-preview-border: transparent;
  --rfr-link-preview-title-fg: hsl(var(--primary-text));
}`

export default function LinkPreviewPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Link Preview</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Shows what is behind a link before anybody opens it: the site, the title, a few words and a picture.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In a message</h2>
        <p className="text-sm text-muted-foreground">
          The whole card is one link. The room for the picture is kept free, so the conversation does not jump when it loads.
        </p>
        <LinkPreviewExamples section="message" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          The title, the words and the picture come from you: read them from the page on your server. The component itself
          asks the network for nothing but the pictures.
        </p>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Compact</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>variant=&quot;compact&quot;</code> keeps the title and the words to one line each, with a small picture
          beside them.
        </p>
        <LinkPreviewExamples section="compact" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Removing it</h2>
        <p className="text-sm text-muted-foreground">
          With <code className={code}>onDismiss</code> it has a button in the corner. The card is gone after that, so move the focus to
          something near it, such as the link in the message.
        </p>
        <LinkPreviewExamples section="dismissible" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">When something is missing</h2>
        <p className="text-sm text-muted-foreground">
          Without a picture there are only words, and without a title the host takes its place. An address that is not{' '}
          <code className={code}>http</code> or <code className={code}>https</code> draws nothing at all.
        </p>
        <LinkPreviewExamples section="fallbacks" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Link Card or Link Preview</h2>
        <p className="text-sm text-muted-foreground">
          Take Link Preview for an address that somebody else wrote: it checks the address, always shows the real host and
          tells the page behind it nothing about yours. Take Link Card for a link you write yourself.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            A screen reader reads one link: the title, the site and that it opens in a new tab. The host and the
            description follow as its description.
          </li>
          <li>
            The host comes from the address and not from what the page says about itself. Letters from other alphabets show
            in their plain form, such as <code className={code}>xn--mnchen-3ya.de</code>, so a look-alike stands out.
          </li>
          <li>
            The button to remove it is a stop of its own after the link, and as easy to hit as any other button.
          </li>
          <li>
            Under the pointer the title gets a line as well as the card a tint, so it does not rest on color alone.
          </li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colors, corners, outline, shadow and sizes are custom properties. What you leave out follows the theme;{' '}
          <code className={code}>linkPreviewTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={linkPreviewProps} />
      </section>
    </div>
  )
}

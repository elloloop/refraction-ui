import { LinkPreview } from '@refraction-ui/react-link-preview'
import type { Examples } from '../main'

const picture = { src: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAHgAAAA/CAIAAACkW5tRAAAAkElEQVR42u3SMQ0AIBAEwe/RgTJ8YZCa/lVQXJhkBVwmV3OduO4ecRVo0KBBgwYNGjRo0KBBgwYNGjRo0KBBgwYNGjRo0KBBgwYNGjRo0KBBgwYNGjRo0KCfQyeOTjwHaNCgQYMGDRo0aNCgQYMGDRo0aNCgQYMGDRo0aNCgQYMGDRo0aNCgQYMGDRo06J+hG8KhSagLUTkWAAAAAElFTkSuQmCC', width: 120, height: 63 }
const siteIcon = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAAAFklEQVR42mMQW+xFEmIY1TCqYfhqAAB+RAMQac+IlwAAAABJRU5ErkJggg=='
const nothing = () => {}

const page = {
  url: 'https://www.example.com/notes',
  siteName: 'The Workshop',
  title: 'Notes on the analytical engine',
  description: 'What Ada Lovelace saw that the machine could do beyond numbers.',
}

const examples: Examples = {
  full: () => <LinkPreview {...page} siteIcon={siteIcon} image={picture} />,
  compact: () => <LinkPreview {...page} siteIcon={siteIcon} image={picture} variant="compact" onDismiss={nothing} />,
  noimage: () => <LinkPreview {...page} onDismiss={nothing} />,
  address: () => (
    <div className="flex flex-col gap-3">
      <LinkPreview url="https://www.example.com:8443/a/path" />
      <LinkPreview url="https://münchen.example/brief" title="A title without a site name" />
      <LinkPreview url="https://example.org" siteName="Only a site name" variant="compact" />
    </div>
  ),
  long: () => (
    <div className="flex flex-col gap-3">
      {(['full', 'compact'] as const).map((variant) => (
        <LinkPreview
          key={variant}
          variant={variant}
          url="https://a-very-long-subdomain-of-the-workshop.example.com/notes"
          siteName="The Society for the Study of Analytical Engines and Their Uses"
          title="Notes on the analytical engine, with every table that was drawn for it and a long account of each of the steps"
          description="A long description that goes on to a second, a third and a fourth line, and says in full what the page holds, who wrote it, when it was written, why it still matters, and what came of it in the years that followed."
          onDismiss={nothing}
        />
      ))}
    </div>
  ),
  broken: () => (
    <LinkPreview {...page} siteIcon="data:image/png;base64,AAAA" image={{ src: 'data:image/png;base64,AAAA' }} />
  ),
  invalid: () => (
    <div>
      <LinkPreview url="javascript:alert(1)" title="Never shown" />
      <p>Nothing above this line.</p>
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <LinkPreview {...page} siteIcon={siteIcon} image={picture} variant="compact" onDismiss={nothing} />
    </div>
  ),
}
export default examples

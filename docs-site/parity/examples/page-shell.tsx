import * as React from 'react'
import { PageShell } from '@refraction-ui/react-app-shell'
import type { Examples } from '../main'

const Frame = ({ children }: { children: React.ReactNode }) => <div className="h-[752px] overflow-auto">{children}</div>

const Bar = () => (
  <PageShell.Nav>
    <span className="text-[14px] leading-[21px] font-semibold">Analytical Engine</span>
    <span className="ms-auto text-[14px] leading-[21px]">Pricing</span>
  </PageShell.Nav>
)

const Words = ({ title }: { title: string }) => (
  <div className="flex flex-col gap-3 text-[14px] leading-[21px]">
    <span className="font-semibold">{title}</span>
    <span>Write a lesson once and let every learner play it at their own pace, on a phone or at a desk.</span>
  </div>
)

const Foot = ({ columns }: { columns: number }) => (
  <PageShell.Footer>
    {Array.from({ length: columns }, (_, i) => (
      <div key={i} className="flex flex-col gap-2 text-[14px] leading-[21px]">
        <span className="font-semibold">{`Column ${i + 1}`}</span>
        <span>About us</span>
        <span>Contact</span>
      </div>
    ))}
  </PageShell.Footer>
)

const Long = () => (
  <>
    <PageShell.Section>
      <Words title="Lessons that play" />
    </PageShell.Section>
    <PageShell.Section background="muted">
      <Words title="For teachers" />
    </PageShell.Section>
    {[1, 2, 3, 4, 5].map((n) => (
      <PageShell.Section key={n}>
        <Words title={`Chapter ${n}`} />
      </PageShell.Section>
    ))}
  </>
)

const Site = ({ config }: { config?: React.ComponentProps<typeof PageShell>['config'] }) => (
  <Frame>
    <PageShell config={config}>
      <Bar />
      <Long />
      <Foot columns={config?.footerColumns ?? 4} />
    </PageShell>
  </Frame>
)

const examples: Examples = {
  site: () => <Site />,
  backgrounds: () => (
    <Frame>
      <PageShell>
        {(['default', 'muted', 'primary', 'none'] as const).map((background) => (
          <PageShell.Section key={background} background={background}>
            <span className="text-[14px] leading-[21px]">{`Background ${background}`}</span>
          </PageShell.Section>
        ))}
        <PageShell.Section>
          <p>Words with no size of their own.</p>
        </PageShell.Section>
        <PageShell.Section padding={false}>
          <span className="text-[14px] leading-[21px]">No padding</span>
        </PageShell.Section>
      </PageShell>
    </Frame>
  ),
  'narrow-width': () => <Site config={{ maxWidth: '32rem', navHeight: '6rem' }} />,
  'full-width': () => (
    <Frame>
      <PageShell config={{ maxWidth: '32rem' }}>
        <Bar />
        <PageShell.Section fullWidth background="muted">
          <Words title="As wide as the window" />
        </PageShell.Section>
        <PageShell.Section maxWidth="xs" background="muted">
          <Words title="A narrow section of its own" />
        </PageShell.Section>
      </PageShell>
    </Frame>
  ),
  'nav-not-sticky': () => <Site config={{ navSticky: false }} />,
  'transparent-nav': () => <Site config={{ navTransparent: true }} />,
  'two-columns': () => (
    <Frame>
      <PageShell config={{ footerColumns: 2 }}>
        <Foot columns={2} />
      </PageShell>
    </Frame>
  ),
  rtl: () => (
    <div dir="rtl">
      <Site />
    </div>
  ),
}
export default examples

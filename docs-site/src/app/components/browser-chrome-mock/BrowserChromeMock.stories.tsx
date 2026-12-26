import type * as React from 'react'
import { BrowserChromeMock } from '@refraction-ui/react-browser-chrome-mock'
import { BrowserChromeMockExamples, DashboardPage, VideoPage } from './examples'

const meta = { title: 'Marketing/BrowserChromeMock' }
export default meta

export const Basic = { render: () => <BrowserChromeMockExamples section="basic" /> }
export const Status = { render: () => <BrowserChromeMockExamples section="status" /> }

/** Every status, an address with a scheme, one too long for its field, an empty page, and narrow windows. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      <BrowserChromeMock url="https://app.example.com">
        <DashboardPage />
      </BrowserChromeMock>
      <div className="grid gap-6 sm:grid-cols-2">
        <BrowserChromeMock url="app.example.com/r/7k2f" status="live">
          <VideoPage scene="sea" title="Sunrise over the north bay" line="1,204 people watching" />
        </BrowserChromeMock>
        <BrowserChromeMock
          url="app.example.com/recordings/2024/spring/a-walk-through-the-dashboard?from=email"
          status="rec"
        >
          <VideoPage scene="forest" title="A walk through the pine valley" line="02:41 recorded" />
        </BrowserChromeMock>
      </div>
      <div className="flex flex-wrap items-start gap-6">
        <BrowserChromeMock url="app.example.com" className="w-72">
          <div className="h-24" />
        </BrowserChromeMock>
        <BrowserChromeMock url="app.example.com/settings/profile" status="live" className="w-72">
          <div className="h-24" />
        </BrowserChromeMock>
        <BrowserChromeMock url="app.example.com/settings/profile" status="rec" className="w-56">
          <div className="h-24" />
        </BrowserChromeMock>
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="space-y-6"
      style={{
        '--rfr-browser-chrome-mock-radius': '1.25rem',
        '--rfr-browser-chrome-mock-shadow': 'var(--shadow-lg)',
        '--rfr-browser-chrome-mock-bar-bg': 'hsl(var(--primary))',
        '--rfr-browser-chrome-mock-bar-padding-x': '1.25rem',
        '--rfr-browser-chrome-mock-bar-padding-y': '0.75rem',
        '--rfr-browser-chrome-mock-dot-close-bg': 'hsl(var(--primary-foreground)/0.5)',
        '--rfr-browser-chrome-mock-dot-minimize-bg': 'hsl(var(--primary-foreground)/0.5)',
        '--rfr-browser-chrome-mock-dot-zoom-bg': 'hsl(var(--primary-foreground)/0.5)',
        '--rfr-browser-chrome-mock-url-radius': '9999px',
        '--rfr-browser-chrome-mock-url-border': 'transparent',
        '--rfr-browser-chrome-mock-url-font-size': '0.8125rem',
        '--rfr-browser-chrome-mock-badge-live-bg': 'hsl(var(--primary-foreground))',
        '--rfr-browser-chrome-mock-badge-live-fg': 'hsl(var(--primary))',
        '--rfr-browser-chrome-mock-badge-radius': '0.25rem',
      } as React.CSSProperties}
    >
      <BrowserChromeMock url="app.example.com/r/7k2f" status="live">
        <DashboardPage />
      </BrowserChromeMock>
    </div>
  ),
}

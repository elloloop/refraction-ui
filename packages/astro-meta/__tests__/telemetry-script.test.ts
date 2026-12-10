import { describe, it, expect } from 'vitest'
import { experimental_AstroContainer as AstroContainer } from 'astro/container'
import TelemetryScript from '../dist/astro-logger/TelemetryScript.astro'

/**
 * The Astro TelemetryScript as consumers install it: what it hands
 * createTelemetry must include the receiver's labels, or the logger's
 * collector never starts and nothing is sent.
 */
async function configOf(props: Record<string, unknown>): Promise<Record<string, unknown>> {
  const container = await AstroContainer.create()
  const html = await container.renderToString(
    TelemetryScript as Parameters<AstroContainer['renderToString']>[0],
    { props },
  )
  const match = /data-rfr-telemetry-config="([^"]*)"/.exec(html)
  if (match === null) throw new Error('no telemetry config rendered')
  const json = match[1]!.replace(/&quot;/g, '"').replace(/&#34;/g, '"').replace(/&amp;/g, '&')
  return JSON.parse(json) as Record<string, unknown>
}

describe('TelemetryScript', () => {
  it('hands createTelemetry the receiver, the release and the environment', async () => {
    const config = await configOf({
      app: 'web',
      env: 'production',
      endpoint: 'https://telemetry.example.test/collect',
      release: '1.2.3+abcdef',
      environment: 'prod',
    })
    expect(config).toMatchObject({
      app: 'web',
      env: 'production',
      endpoint: 'https://telemetry.example.test/collect',
      release: '1.2.3+abcdef',
      environment: 'prod',
    })
  })
})

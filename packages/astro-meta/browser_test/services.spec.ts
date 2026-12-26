import { drive, expect } from './drive'

// These draw nothing. They hold a place on `window` that the page's own script
// fills with the real client, which cannot be imported from an inline script.
for (const [slug, example, name, methods, config] of [
  ['ai', 'text', '__rfr_ai', ['generateText', 'generateJSON', 'addProvider', 'removeProvider'], { default: 'local', fallback: ['remote'] }],
  ['ai', 'speech', '__rfr_tts', ['speak', 'stop', 'addProvider'], { default: 'local' }],
  [
    'analytics',
    'default',
    '__rfr_analytics',
    ['track', 'identify', 'page', 'screen', 'group', 'alias', 'flush', 'reset'],
    { app: 'shop', env: 'production', endpoint: '/relay' },
  ],
  [
    'logger',
    'default',
    '__rfr_telemetry',
    ['debug', 'info', 'warn', 'error', 'fatal', 'child', 'startSpan', 'flush', 'addSink', 'removeSink'],
    { app: 'shop', env: 'production' },
  ],
] as const)
  drive(slug, `hands ${name} the client of the page`, async ({ page }) => {
    const seen = await page.evaluate(
      ([name, methods]) => {
        const client = (window as never as Record<string, Record<string, (...args: unknown[]) => unknown>>)[name]
        const early = (() => {
          try {
            client[methods[0]]()
          } catch (error) {
            return (error as Error).message
          }
        })()
        let given: unknown
        client.init((config: unknown) => {
          given = config
          return Object.fromEntries(methods.map((method) => [method, () => method]))
        })
        return { early, given, answers: methods.map((method) => client[method]()) }
      },
      [name, methods as readonly string[]] as const,
    )
    expect(seen.early).toMatch(/not initialized/)
    expect(seen.given).toEqual(config)
    expect(seen.answers).toEqual(methods)
  }, { example })

drive('auth', 'shows what the visitor may see', async ({ page, one }) => {
  const signIn = (user: unknown) =>
    page.evaluate((user) => window.dispatchEvent(new CustomEvent('rfr:auth:state', { detail: { user } })), user)
  await expect(one).toContainText('Checking who you are')
  await expect(one.getByText('Your orders')).toBeHidden()
  await signIn({ roles: ['admin'] })
  await expect(one.getByText('Your orders')).toBeVisible()
  await expect(one.getByText('Checking who you are')).toBeHidden()
  await signIn({ roles: ['reader'] })
  await expect(one.getByRole('alert')).toHaveText('You do not have permission to view this content.')
  await expect(one.getByText('Your orders')).toBeHidden()
  await signIn(null)
  await expect(page).toHaveURL('/sign-in')
})

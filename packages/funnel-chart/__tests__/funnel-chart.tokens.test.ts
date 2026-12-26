import { describe, it, expect } from 'vitest'
import { funnelChartClasses, funnelChartTokens } from '../src/index.js'

const classes = Object.values(funnelChartClasses).join(' ')

describe('funnelChartTokens', () => {
  it.each(Object.entries(funnelChartTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-funnel-chart-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('starts what is between two steps under the name of the step', () => {
    const inset = funnelChartClasses.transition
    for (const part of ['border-width', 'padding-x', 'gap']) {
      expect(inset).toContain(`var(${funnelChartTokens.tokens[part].variable},`)
    }
  })
})

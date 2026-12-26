import { describe, it, expect } from 'vitest'
import { nativeSelectTokens } from '@refraction-ui/native-select'
import {
  locationSelectorClass,
  locationSelectorControlClass,
  locationSelectorIconClass,
  locationSelectorLabelClass,
  locationSelectorSelectClass,
  locationSelectorTokens,
} from '../src/index.js'

describe('locationSelectorTokens', () => {
  const classes = [
    locationSelectorClass,
    locationSelectorControlClass,
    locationSelectorLabelClass,
    locationSelectorSelectClass,
    locationSelectorIconClass,
  ]
    .join(' ')
    // How a class writes a space.
    .replaceAll('_', ' ')

  it.each(Object.entries(locationSelectorTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('reads no property it does not declare', () => {
    const declared = new Set([locationSelectorTokens, nativeSelectTokens].flatMap(({ tokens }) => Object.values(tokens)).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[a-z-]+)/g)].map((match) => match[1])
    expect(read.filter((variable) => !declared.has(variable))).toEqual([])
  })
})

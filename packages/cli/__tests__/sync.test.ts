import { describe, expect, it } from 'vitest'
import accepted from '../src/catalog/accepted-differences.json'
import { compareFrameworks, describe as describeDifferences, settle, type AcceptedDifference } from '../src/catalog/sync.js'
import type { Catalog, Component, Part, Prop, TypeShape } from '../src/catalog/types.js'
import { sampleCatalog } from './support.js'

/** `name: type = default`, where a type that is left out is `string` and a `?` after it is Dart's. */
function option(text: string): Prop {
  const [, name, type = 'string', value] = /^([\w-]+)(?:: (.*?))?(?: = (.*))?$/.exec(text)!
  return { name, type, required: false, ...(value === undefined ? {} : { default: value }) }
}

const part = (name: string, options: string[] = [], extra: Partial<Part> = {}): Part => ({ name, from: '', props: options.map(option), ...extra })
const shape = (name: string, options: string[]): TypeShape => ({ name, members: options.map(option) })
const oneOf = (name: string, ...values: string[]): TypeShape => ({ name, definition: `enum { ${values.join(', ')} }` })

type Sketch = Partial<Component> & { parts: Part[] }

function catalog(components: Record<string, Sketch>): Catalog {
  return sampleCatalog({
    components: Object.entries(components).map(([id, sketch]) => ({ id, title: id, category: 'Inputs', summary: '', types: [], usage: [], examples: [], ...sketch })),
  })
}

/** What differs between two components called `thing`, as `<what> <text>`. */
function differences(web: Sketch, flutter: Sketch): string[] {
  return compareFrameworks(catalog({ thing: web }), catalog({ thing: flutter })).map(({ option: what, text }) => `${what} ${text}`)
}

/** The same for one part on each side, with these options. */
const options = (web: string[], flutter: string[], types: { web?: TypeShape[]; flutter?: TypeShape[]; element?: string } = {}) =>
  differences({ parts: [part('Thing', web, { element: types.element })], types: types.web ?? [] }, { parts: [part('RefractionThing', flutter)], types: types.flutter ?? [] })

describe('compareFrameworks', () => {
  it('reports a component that one side does not have', () => {
    const found = compareFrameworks(catalog({ both: { parts: [part('Both')] }, web: { parts: [part('Web')] } }), catalog({ both: { parts: [part('RefractionBoth')] }, app: { parts: [part('RefractionApp')] } }))
    expect(found).toEqual([
      { component: 'app', text: 'is only in Flutter' },
      { component: 'web', text: 'is only on the web' },
    ])
  })

  it('compares what has a file of its own on one side with the part that it is on the other', () => {
    const web = { radio: { parts: [part('RadioGroup', ['tone']), part('RadioItem', ['value'])], settings: ['--rfr-radio-group-gap', '--rfr-radio-size'] } }
    const flutter = {
      radio: { parts: [part('RefractionRadio', ['value'])], types: [shape('RefractionRadioStyle', ['size: double?'])] },
      'radio-group': { parts: [part('RefractionRadioGroup', ['dense'])], types: [shape('RefractionRadioGroupStyle', ['gap: double?'])] },
    }
    expect(compareFrameworks(catalog(web), catalog(flutter))).toEqual([
      { component: 'radio', option: 'RadioGroup.tone', text: 'is only on the web' },
      { component: 'radio', option: 'RefractionRadioGroup.dense', text: 'is only in Flutter' },
    ])
  })

  it('knows a component and a part that have another name', () => {
    const web = { 'line-chart': { parts: [part('LineChart')], settings: ['--rfr-line-chart-line-width'] } }
    const flutter = { 'series-line-chart': { parts: [part('RefractionSeriesLineChart')], types: [shape('RefractionSeriesLineChartStyle', ['lineWidth: double?'])] } }
    expect(compareFrameworks(catalog(web), catalog(flutter))).toEqual([])
  })

  it('leaves out what is deprecated, what only passes something down, and what shows nothing', () => {
    const web = { parts: [part('Thing', [], { props: [{ ...option('old'), description: 'Deprecated: Use `new`.' }] }), part('ThingContext', ['value'])] }
    const flutter = {
      parts: [part('RefractionThing'), part('RefractionThing.of', ['dark'], { returns: 'RefractionThingData' }), part('RefractionThingScope', ['data']), part('RefractionThingOld', [], { description: 'Deprecated. Gone soon.' })],
    }
    expect(differences(web, flutter)).toEqual([])
  })
})

describe('the options of a component', () => {
  it('are reported on the side that has them', () => {
    expect(options(['tone', 'grow'], ['tone', 'dense'])).toEqual(['Thing.grow is only on the web', 'RefractionThing.dense is only in Flutter'])
  })

  it('may have the names that each platform is used to', () => {
    const web = ['value', 'defaultValue', 'onValueChange', 'onOpenChange', 'onSelect', 'onClick', 'renderItem', 'aria-label', 'closeLabel', 'delayMs', 'maxRows', 'avatarSrc', 'as', 'defaultCollapsed']
    const flutter = ['value', 'initialValue', 'onChanged', 'onOpenChanged', 'onSelected', 'onPressed', 'itemBuilder', 'semanticLabel', 'closeSemanticLabel', 'delay', 'maxLines', 'avatarUrl', 'headingLevel', 'initiallyCollapsed']
    expect(options(web, flutter)).toEqual([])
  })

  it('need the same word for everything else', () => {
    expect(options(['busy'], ['isWaiting'])).toEqual(['Thing.busy is only on the web', 'RefractionThing.isWaiting is only in Flutter'])
  })

  it('need nothing on the other side when they are about the platform', () => {
    expect(options(['className', 'asChild', 'ref', 'children', 'data-state'], ['key', 'focusNode', 'controller', 'child', 'style'])).toEqual([])
  })

  it('count as there when the element of the part has them', () => {
    const flutter = ['placeholder', 'onPressed', 'invalid']
    expect(options([], flutter, { element: 'HTMLInputElement' })).toEqual([])
    expect(options([], flutter, { element: 'HTMLDivElement' })).toEqual(['RefractionThing.placeholder is only in Flutter'])
    expect(options([], flutter)).toHaveLength(3)
  })

  it('are disabled in Flutter without a callback, and with the opposite word', () => {
    expect(options(['disabled', 'onClick'], ['onPressed: void Function()?'])).toEqual([])
    expect(options(['disabled: boolean = false'], ['enabled: bool = true'])).toEqual([])
    expect(options(['disabled: boolean = false'], ['enabled: bool = false'])).toEqual(['Thing.disabled default is false on the web and true in Flutter'])
    expect(options(['disabled'], ['tone', 'onPressed: void Function()'])).toContain('Thing.disabled is only on the web')
  })

  it('may be in one object on one side, such as all the words', () => {
    const web = { parts: [part('Thing', ['closeLabel', 'errorText', 'labels: ThingLabels'])], types: [shape('ThingLabels', ['retry', 'undo'])] }
    const flutter = { parts: [part('RefractionThing', ['messages: RefractionThingMessages', 'retryLabel'])], types: [shape('RefractionThingMessages', ['close', 'error'])] }
    expect(differences(web, flutter)).toEqual(['ThingLabels.undo is only on the web'])
    // Only words are matched like this: `close` is no name for `closeLabel` in the component itself.
    expect(options(['closeLabel'], ['close'])).toHaveLength(2)
  })

  it('may be left to a controller', () => {
    expect(options(['open', 'defaultOpen', 'onOpenChange', 'tone'], ['controller'])).toEqual(['Thing.tone is only on the web'])
  })
})

describe('the parts of a component', () => {
  it('may be named options in Flutter, and one of a list', () => {
    const web = { parts: [part('Thing'), part('ThingTitle'), part('ThingItem', ['value', 'disabled', 'children']), part('ThingTrigger'), part('ThingBadge')] }
    const flutter = { parts: [part('RefractionThing', ['title: Widget', 'items: List<RefractionThingItem>', 'child: Widget'])], types: [shape('RefractionThingItem', ['value', 'label', 'disabled', 'dense'])] }
    expect(differences(web, flutter)).toEqual(['ThingBadge is only on the web', 'RefractionThingItem.dense is only in Flutter'])
  })

  it('take their text between their tags on the web', () => {
    const flutter = { parts: [part('RefractionThing'), part('RefractionThingTitle', ['text'])] }
    expect(differences({ parts: [part('Thing'), part('ThingTitle', [], { element: 'HTMLHeadingElement' })] }, flutter)).toEqual([])
    expect(differences({ parts: [part('Thing'), part('ThingTitle', [], { element: 'HTMLInputElement' })] }, flutter)).toEqual(['RefractionThingTitle.text is only in Flutter'])
  })

  it('are one when a component is called after many and its parts after one', () => {
    const web = { parts: [part('Things'), part('Thing', ['tone']), part('ThingTitle')] }
    const flutter = { parts: [part('RefractionThings', ['things: List<RefractionThingItem>'])], types: [shape('RefractionThingItem', ['tone', 'title: Widget'])] }
    expect(differences(web, flutter)).toEqual([])
  })

  it('that open and close it need nothing in Flutter when it is shown with a call', () => {
    const web = { parts: [part('Thing', ['open', 'onOpenChange', 'tone']), part('ThingTrigger'), part('ThingClose')] }
    expect(differences(web, { parts: [part('RefractionThing', ['tone']), part('RefractionThing.show', ['context'], { returns: 'Future<T?>' })] })).toEqual([])
    expect(differences(web, { parts: [part('RefractionThing', ['tone'])] })).toEqual([
      'Thing.open is only on the web',
      'Thing.onOpenChange is only on the web',
      'ThingTrigger is only on the web',
      'ThingClose is only on the web',
    ])
  })

  it('and the types of its options are compared by what they are for, whatever they are called', () => {
    const web = { parts: [part('Thing', ['columns: Column<T>[]', 'other: Unknown[]'])], types: [shape('Column', ['label', 'align']), shape('Unknown', ['a'])] }
    const flutter = { parts: [part('RefractionThing', ['columns: List<RefractionThingColumn<T>>', 'other: List<String>'])], types: [shape('RefractionThingColumn', ['label', 'numeric'])] }
    expect(differences(web, flutter)).toEqual(['Column.align is only on the web', 'RefractionThingColumn.numeric is only in Flutter'])
  })
})

describe('the values of an option', () => {
  const Size = oneOf('RefractionThingSize', 'defaultSize', 'sm', 'iconSm', 'huge')

  it('are the same words, however each language writes them', () => {
    const web = { web: [{ name: 'ThingSize', definition: "'default' | 'sm' | 'icon-sm' | 'xs'" }], flutter: [Size] }
    expect(options(['size: ThingSize'], ['size: RefractionThingSize?'], web)).toEqual(['Thing.size=xs is only on the web', 'Thing.size=huge is only in Flutter'])
  })

  it('are compared with the enums that Flutter brings', () => {
    expect(options(["orientation: 'horizontal' | 'vertical' = 'vertical'"], ['orientation: Axis = Axis.horizontal'])).toEqual(['Thing.orientation default is "vertical" on the web and "horizontal" in Flutter'])
  })

  it('may be any of a kind on one side only', () => {
    expect(options(["size: 'sm' | 'lg'"], ['size: double?'])).toEqual(['Thing.size values are sm, lg on the web, and any double in Flutter'])
    expect(options(['size: number'], ['size: RefractionThingSize'], { flutter: [Size] })).toEqual(['Thing.size values are defaultSize, sm, iconSm, huge in Flutter, and any number on the web'])
  })

  it('called `default` on the web may be the one that Flutter takes when nothing is given', () => {
    const types = { flutter: [oneOf('Tone', 'primary', 'soft')] }
    expect(options(["tone: 'default' | 'primary' | 'soft' = 'default'"], ['tone: Tone = Tone.primary'], types)).toEqual([])
    expect(options(["tone: 'default' | 'soft' = 'default'"], ['tone: Tone = Tone.primary'], types)).toEqual(['Thing.tone=primary is only in Flutter'])
    expect(options(["tone: 'primary' | 'soft' = 'primary'"], ['tone: Tone = Tone.soft'], types)).toEqual(['Thing.tone default is "primary" on the web and "soft" in Flutter'])
  })

  it('have one default, in whatever unit it is written', () => {
    expect(options(["width: string = '14rem'", 'delayMs: number = 300', 'waitSeconds: number = 2', "gap: string = '8px'"], ['width: double = 224.0', 'delay: Duration = const Duration(milliseconds: 300)', 'wait: Duration = Duration(seconds: 2)', 'gap: double = 8'])).toEqual([])
    expect(options(['rows: number = 3'], ['rows: int = 5'])).toEqual(['Thing.rows default is 3 on the web and 5 in Flutter'])
  })

  it('may be the names of sizes beside a number', () => {
    const types = { flutter: [oneOf('ThingSize', 'sm', 'lg')] }
    expect(options(["size: 'sm' | 'lg'"], ['size: double?', 'sizeName: ThingSize?'], types)).toEqual([])
    expect(options(["size: 'sm' | 'md' | 'lg'"], ['size: double?', 'sizeName: ThingSize?'], types)).toEqual(['Thing.size=md is only on the web'])
  })

  it('are a level in Flutter where the web names the element of a heading', () => {
    expect(options(["as: 'h2' | 'h3' | 'div' = 'h2'"], ['headingLevel: int?'])).toEqual([])
    expect(options(["as: 'ul' | 'ol'"], ['headingLevel: int?'])).toEqual(['Thing.as values are ul, ol on the web, and any int in Flutter'])
  })

  it('are not guessed from what is no plain value', () => {
    expect(options(['today: Date = the current date', "label: ReactNode = 'Loading'"], ['today: DateTime = DateTime.sunday', 'label: bool = false'])).toEqual([])
  })
})

describe('the style settings of a component', () => {
  const settings = (names: string[], fields: string[], more: TypeShape[] = []) =>
    differences({ parts: [part('Thing')], settings: names.map((name) => `--rfr-thing-${name}`) }, { parts: [part('RefractionThing')], types: [shape('RefractionThingStyle', fields), ...more] })

  it('are the same setting under the names of CSS and of Flutter', () => {
    const web = ['bg', 'bg-hover', 'fg', 'border', 'border-width', 'ring', 'radius', 'padding-x', 'padding-y', 'gap', 'shadow', 'title-font-size', 'title-font-weight', 'icon-fg', 'overlay-bg', 'footer-gap', 'disabled-opacity', 'bg-readonly']
    const flutter = ['background: Color?', 'hoverBackground: Color?', 'foreground: Color?', 'borderColor: Color?', 'borderWidth: double?', 'focusRingColor: Color?', 'borderRadius: BorderRadius?', 'padding: EdgeInsets?', 'gap: double?', 'shadow: List<BoxShadow>?', 'titleStyle: TextStyle?', 'iconColor: Color?', 'scrimColor: Color?', 'actionsGap: double?', 'disabledOpacity: double?', 'readOnlyBackground: Color?']
    expect(settings(web, flutter)).toEqual([])
  })

  it('are reported on the side that has them, and each one once', () => {
    expect(settings(['bg', 'bg-hover', 'height-lg'], ['background: Color?', 'height: double?'])).toEqual([
      '--rfr-thing-bg-hover is only on the web: RefractionThingStyle has no such field',
      '--rfr-thing-height-lg is only on the web: RefractionThingStyle has no such field',
      'RefractionThingStyle.height is only in Flutter: the web has no such --rfr-thing-* property',
    ])
  })

  it('go to the nearest name, whichever comes first', () => {
    expect(settings(['item-row-bg', 'row-bg'], ['itemBackground: Color?', 'itemsRowBackground: Color?'])).toEqual([])
    expect(settings(['field-placeholder', 'field-bg'], ['fieldBackground: Color?', 'placeholderColor: Color?'])).toEqual([])
  })

  it('are about the last thing in their name', () => {
    expect(settings(['ring-gap'], ['ringGap: double?'])).toEqual([])
    expect(settings(['ring-gap'], ['ringColor: Color?'])).toHaveLength(2)
  })

  it('are met by a text style and by a colour of the same piece', () => {
    expect(settings(['description-fg'], ['descriptionStyle: TextStyle?', 'descriptionColor: Color?'])).toEqual([])
    expect(settings(['item-description-fg'], ['descriptionStyle: TextStyle?', 'descriptionColor: Color?'])).toEqual([])
  })

  it('may have a name that does not say what they set', () => {
    expect(settings(['gutter', 'gutter-lg'], ['gutter: double?', 'gutterLg: double?'])).toEqual([])
    expect(settings(['line'], ['lineColor: Color?'])).toEqual([])
    expect(settings(['bg', 'border'], ['trackColor: Color?', 'lineColor: Color?'])).toEqual([])
    expect(settings(['fg'], ['trackColor: Color?'])).toHaveLength(2)
    expect(settings(['ring'], ['ring: List<BoxShadow>?'])).toEqual([])
  })

  it('are not taken for one that is only of the same kind', () => {
    expect(settings(['ring'], ['dividerColor: Color?'])).toHaveLength(2)
    expect(settings(['fg'], ['speed: double?'])).toHaveLength(2)
    expect(settings(['ring', 'row-border'], ['dividerColor: Color?', 'focusRingColor: Color?'])).toHaveLength(2)
  })

  it('may be set for each value of an option', () => {
    const variants = oneOf('Tone', 'calm', 'loud')
    expect(settings(['bg', 'calm-bg', 'loud-bg'], ['background: Color?', 'variants: Map<Tone, RefractionThingStyle>?'], [variants])).toEqual([])
    expect(settings(['dot-bg-calm', 'dot-bg-loud'], ['dotColors: Map<Tone, Color>?'], [variants])).toEqual([])
  })

  it('may be set again for each size, beside the one for all', () => {
    const sizes = oneOf('Size', 'sm', 'md', 'lg')
    expect(settings(['height', 'height-sm', 'height-lg'], ['height: double?', 'sizes: Map<Size, RefractionThingStyle>?'], [sizes])).toEqual([])
    expect(settings(['height', 'height-sm'], ['height: double?'], [sizes])).toEqual(['--rfr-thing-height-sm is only on the web: RefractionThingStyle has no such field'])
  })

  it('may be a set of colours that has a name for each', () => {
    const colors = shape('RefractionSyntaxColors', ['keyword: Color?', 'string: Color?'])
    expect(settings(['syntax-keyword', 'syntax-string'], ['syntaxColors: RefractionSyntaxColors?'], [colors])).toEqual([])
    expect(settings(['syntax-keyword', 'syntax-string'], ['syntaxGap: double?'], [colors])).toHaveLength(3)
  })

  it('may be in the style class of a part inside it', () => {
    const steps: Sketch = { parts: [part('RefractionSteps')], types: [shape('RefractionStepsStyle', ['indicatorSize: double?'])] }
    const thing: Sketch = { parts: [part('RefractionThing')], types: [shape('RefractionThingStyle', ['steps: RefractionStepsStyle?'])] }
    const web = { steps: { parts: [part('Steps')], settings: ['--rfr-steps-indicator-size'] }, thing: { parts: [part('Thing')], settings: ['--rfr-thing-indicator-size', '--rfr-thing-menu-width'] } }
    expect(compareFrameworks(catalog(web), catalog({ steps, thing }))).toEqual([{ component: 'thing', option: '--rfr-thing-menu-width', text: 'is only on the web: RefractionThingStyle has no such field' }])
  })

  it('of a part may be the style class of the component that it is', () => {
    const button: Sketch = { parts: [part('RefractionButton')], types: [shape('RefractionButtonStyle', ['height: double?'])] }
    const thing: Sketch = { parts: [part('RefractionThing')], types: [shape('RefractionThingStyle', ['background: Color?', 'closeButton: RefractionButtonStyle?'])] }
    const web = { button: { parts: [part('Button')], settings: ['--rfr-button-height'] }, thing: { parts: [part('Thing')], settings: ['bg', 'close-bg', 'close-bg-hover', 'menu-width'].map((name) => `--rfr-thing-${name}`) } }
    expect(compareFrameworks(catalog(web), catalog({ button, thing }))).toEqual([{ component: 'thing', option: '--rfr-thing-menu-width', text: 'is only on the web: RefractionThingStyle has no such field' }])
  })

  it('may all be missing on one side', () => {
    const web = { parts: [part('Thing')], settings: ['--rfr-thing-bg', '--rfr-thing-fg'] }
    const style = shape('RefractionThingStyle', ['background: Color?'])
    expect(differences(web, { parts: [part('RefractionThing')] })).toEqual(['RefractionThingStyle is missing in Flutter: the web has 2 style settings, such as --rfr-thing-bg'])
    expect(differences({ parts: [part('Thing')] }, { parts: [part('RefractionThing')], types: [style] })).toEqual(['RefractionThingStyle is only in Flutter: the web has no --rfr-thing-* property'])
  })

  it('may be in the style class that another component has', () => {
    const web = catalog({ 'context-menu': { parts: [part('ContextMenu')], settings: ['--rfr-context-menu-bg', '--rfr-context-menu-width'] }, 'dropdown-menu': { parts: [part('DropdownMenu')], settings: ['--rfr-menu-bg'] } })
    const flutter = catalog({
      'context-menu': { parts: [part('RefractionContextMenu', ['style: RefractionMenuStyle?'])] },
      'dropdown-menu': { parts: [part('RefractionDropdownMenu', ['style: RefractionMenuStyle?'])], types: [shape('RefractionMenuStyle', ['background: Color?'])] },
    })
    expect(compareFrameworks(web, flutter)).toEqual([{ component: 'context-menu', option: '--rfr-context-menu-width', text: 'is only on the web: RefractionMenuStyle has no such field' }])
  })
})

describe('the accepted differences', () => {
  const found = [
    { component: 'a', text: 'is only on the web' },
    { component: 'b', option: 'B.x', text: 'is only on the web' },
    { component: 'b', option: 'B.y', text: 'is only on the web' },
  ]

  it('are taken out, one by one or several for one reason', () => {
    expect(settle(found, [{ component: 'a', reason: 'Yes.' }, { component: 'b', option: ['B.x', 'B.y'], reason: 'Yes.' }])).toEqual({ open: [], stale: [] })
    expect(settle(found, [{ component: 'b', option: 'B.x', reason: 'Yes.' }]).open).toEqual([found[0], found[2]])
  })

  it('are reported when they no longer differ', () => {
    const { open, stale } = settle(found.slice(0, 1), [{ component: 'a', reason: 'Yes.' }, { component: 'a', option: 'A.x', reason: 'Yes.' }, { component: 'c', reason: 'Yes.' }])
    expect(open).toEqual([])
    expect(stale).toEqual([{ component: 'a', option: 'A.x' }, { component: 'c' }])
  })

  it('are described in words', () => {
    expect(describeDifferences({ open: found, stale: [{ component: 'c' }] })).toBe(
      ['a\n  The component is only on the web.', 'b\n  B.x is only on the web.\n  B.y is only on the web.', 'Accepted, and not a difference:\n  c: the component', '3 differences in 2 components, and 1 accepted difference to take off the list.'].join('\n\n'),
    )
    expect(describeDifferences({ open: [], stale: [] })).toBe('React and Flutter are in sync.')
  })

  it('each have one sentence that says why, and are listed once', () => {
    const list: AcceptedDifference[] = accepted
    for (const { component, reason } of list) expect(reason, component).toMatch(/^[A-Z][^.]*\.$/)
    const entries = list.flatMap(({ component, option: what }) => [what ?? ''].flat().map((one) => `${component} ${one}`))
    expect(new Set(entries).size).toBe(entries.length)
  })
})

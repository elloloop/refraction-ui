/**
 * How the web and Flutter name the same thing. Each platform keeps its own habits, so
 * `onValueChange` and `onChanged` are one option with two names. A pair of names that is
 * not in these tables is a difference, and the option gets the same word on both sides.
 *
 * Names in one cell are alternatives. `*` stands for the same words on both sides, and for
 * no words at all: `on*Change` is `onOpenChange`, and it is `onChange`.
 */
type Names = readonly [web: string, flutter: string]

export type Side = 'web' | 'flutter'

/** Components that are one thing under two ids. */
const COMPONENTS: Names[] = [
  ['line-chart', 'series-line-chart'],
  // `RefractionMobileNav` was the bar of tabs at the bottom before the web had a menu of that name.
  ['mobile-nav', 'mobile-nav-menu'],
]

/** Parts that are one thing under two names. Every other part has `Refraction` in front of its name in Flutter. */
const PARTS: Names[] = [
  ['Bars', 'RefractionBarChart'],
  ['MessageList', 'RefractionConversation'],
  ['LineChart', 'RefractionSeriesLineChart'],
  ['MobileNav', 'RefractionMobileNavMenu'],
  ['ProgressBar', 'RefractionProgressDisplay'],
  ['RadioItem', 'RefractionRadio'],
  ['StandaloneCommandInput', 'RefractionCommandInput'],
]

const OPTIONS: Names[] = [
  // What is set, what it starts with, and being told that it changed.
  ['on*Change', 'on*Changed'],
  ['onValueChange onCheckedChange onPressedChange', 'onChanged'],
  ['on*Select', 'on*Selected'],
  ['on*Submit', 'on*Submitted'],
  ['on*Remove', 'on*Removed'],
  ['on*Click on*Tap', 'on*Pressed on*Tap'],
  ['default*', 'initial* initially*'],
  ['checked pressed', 'value'],
  ['loading', 'isLoading'],
  ['open', 'isOpen'],
  ['onComplete', 'onCompleted'],
  ['closeOnPressOutside', 'barrierDismissible'],
  ['delayDuration', 'waitDuration'],
  ['labels', 'messages'],
  // Drawing a piece of it yourself.
  ['render*', '*Builder'],
  ['trigger', 'child triggerBuilder'],
  // What a screen reader says.
  ['aria-label ariaLabel label', 'semanticLabel'],
  ['*Label', '*SemanticLabel semantic*Label'],
  // A Dart `Duration` knows its unit.
  ['*Ms *Seconds', '* *Duration'],
  ['minRows rows', 'minLines'],
  ['maxRows', 'maxLines'],
  // A link opens an address by itself, and a widget says that it was pressed.
  ['href', 'url onPressed onTap'],
  ['src', 'image imageUrl url'],
  ['*Src', '*Url'],
  // The level of a heading is its element on the web.
  ['as *As', 'headingLevel'],
  ['autoFocus', 'autofocus'],
  // A word that Dart keeps for itself.
  ['final', 'isFinal'],
]

/** What says the opposite: `disabled` is `enabled: false`. */
const OPPOSITES: Names[] = [['disabled', 'enabled']]

/** In Flutter, a control without its callback is disabled. */
export const CALLBACK = /^on(Changed|Pressed|Tap|Selected|Submitted|\w+(Changed|Selected))$/

/** Options that belong to one platform and need no counterpart. */
const OWN_OPTIONS: Record<Side, string> = {
  // Its place in the page, its content, what the browser does with a link, a form and a label, the language, which Flutter asks the app for,
  // and where the pictures of emoji are loaded from, which a Flutter app brings itself.
  web: 'className *ClassName *ClassNames asChild as ref *Ref id *Id key style *Style children role tabIndex name htmlFor form target rel download renderLink locale dir emojiArtwork twemojiBaseUrl data-* aria-*',
  // Its place in the tree, its content, how it scrolls and is typed in, whether it is a link, which an <a> is by itself, and what a class name sets on the web.
  flutter:
    'key style child children builder context focusNode *FocusNode controller *Controller autofocus restorationId useRootNavigator semanticLabel *SemanticLabel semantic*Label ' +
    'textInputAction keyboardType inputFormatters autofillHints textCapitalization shrinkWrap physics onNavigate isLink emojiRenderer width height padding margin textAlign maxLines overflow ' +
    '*Width *Height *Spacing *Gap spacing gap radius borderRadius color *Color *Style',
}

/** Parts that pass something down to what is inside them: a React context, and an inherited widget. */
const OWN_PARTS: Record<Side, string> = { web: '*Context', flutter: '*Scope' }

/** What an HTML element takes by itself, so the web component does not declare it. */
const ATTRIBUTES: Names[] = [
  ['*', 'onPressed onTap onLongPress onFocusChange onFocusChanged onHover onKeyEvent textDirection invalid'],
  ['HTMLButtonElement', 'disabled enabled'],
  ['HTMLInputElement HTMLTextAreaElement', 'value initialValue placeholder hintText disabled enabled readOnly required maxLength minLines maxLines rows min max step onChanged onSubmitted obscureText autocorrect'],
  ['HTMLSelectElement', 'value initialValue disabled enabled required onChanged'],
  ['HTMLAnchorElement', 'href target'],
  ['HTMLImageElement', 'src image fit width height'],
]

/**
 * A part that is written inside another on the web is a named option in Flutter:
 * `<DialogTitle>` is `title:`, and each `<SelectItem>` is one of `items:`. A part whose own
 * name is an option, or one more of it as `item` and `items`, needs no row here.
 */
const PIECES: Names[] = [
  ['content body panel', 'content child children body builder items rows'],
  ['trigger', 'child trigger builder tabs title items'],
  ['item option', 'items options children entries'],
  ['list', 'items tabs children'],
  ['group', 'groups items entries children'],
  ['label', 'label groups items entries'],
  ['header', 'header title leading'],
  ['footer', 'footer actions'],
  ['head', 'columns'],
  ['row cell', 'rows cells'],
  ['separator', 'items entries children'],
  ['image', 'imageUrl'],
  ['fallback', 'fallbackText'],
  ['empty', 'emptyText emptyLabel emptyMessage emptyBuilder'],
  ['input', 'placeholder searchPlaceholder'],
]

/** What a Flutter part is given as text, and a web part has between its tags. */
const CONTENT = 'text label message content icon leading'
/** The elements that have nothing between their tags. */
const EMPTY_ELEMENTS = 'HTMLInputElement HTMLTextAreaElement HTMLImageElement HTMLHRElement'

/** What a Flutter part with a `controller` leaves to it. */
export const HELD_BY_A_CONTROLLER = /^(value|defaultValue|open|defaultOpen|onOpenChange)$/
/** What opens and closes something. In Flutter it is shown with a call, and that call ends when it closes. */
export const SHOWN_BY_A_CALL = /^(open|defaultOpen|onOpenChange|onClose|modal)$/
/** The pieces that do nothing else than open it, close it, or lie under it. */
export const PIECES_OF_A_CALL = /^(trigger|close|overlay|portal)$/

/** The elements that a heading of the web can be, where Flutter says the level. */
export const HEADING_LEVEL = 'headingLevel'
export const isHeadingElement = (value: string) => /^(h[1-6]|div)$/.test(value)

/** Options that hold the words or the settings of a component as one object, where the other side may have an option for each. */
export const GROUPS_OPTIONS = /^(labels|messages|config|geometry)$/

/** The objects that hold only words, such as `FeedbackDialogLabels`. */
const HOLDS_WORDS = /(Labels|Messages|Strings)$/
const WORDS = /(Label|Text|Message|Announcement)$/

/** Whether the two are one word, which one side has in an object and the other as an option of its own. */
export function isSameWord(web: { owner: string; option: string }, flutter: { owner: string; option: string }): boolean {
  if (!HOLDS_WORDS.test(web.owner) && !HOLDS_WORDS.test(flutter.owner)) return false
  const isWord = ({ owner, option }: { owner: string; option: string }) => HOLDS_WORDS.test(owner) || WORDS.test(option)
  return isWord(web) && isWord(flutter) && web.option.replace(WORDS, '') === flutter.option.replace(WORDS, '')
}

/** What the web calls `default`, which is a word that Dart keeps for itself. */
const DEFAULT_VALUES = 'standard regular normal md medium neutral'
const VALUES: Names[] = [
  ['mac', 'apple'],
  ['windows', 'other'],
]

/** The enums that Flutter brings, with the values as the web writes them. */
export const FLUTTER_ENUMS: Record<string, string[]> = {
  Axis: ['horizontal', 'vertical'],
  Brightness: ['light', 'dark'],
  TextDirection: ['ltr', 'rtl'],
  TextAlign: ['left', 'right', 'center', 'justify', 'start', 'end'],
}

const words = (cell: string) => cell.split(' ')
const lowerFirst = (text: string) => text.charAt(0).toLowerCase() + text.slice(1)
const upperFirst = (text: string) => text.charAt(0).toUpperCase() + text.slice(1)

/** What `*` stands for in `name`, or nothing when the pattern is not that name. */
function wildcard(pattern: string, name: string): string | undefined {
  const [before, after] = pattern.split('*')
  if (after === undefined) return pattern === name ? '' : undefined
  const fits = name.length >= before.length + after.length && name.startsWith(before) && name.endsWith(after)
  return fits ? name.slice(before.length, name.length - after.length) : undefined
}

function fill(pattern: string, text: string): string {
  const [before, after] = pattern.split('*')
  if (after === undefined) return pattern
  return before ? before + upperFirst(text) + after : lowerFirst(text + after)
}

function translate(table: Names[], name: string): string[] {
  return table.flatMap(([web, flutter]) =>
    words(web).flatMap((pattern) => {
      const text = wildcard(pattern, name)
      if (text === undefined) return []
      return words(flutter)
        .filter((other) => other.includes('*') === pattern.includes('*'))
        .map((other) => fill(other, text))
    }),
  )
}

const isListed = (cell: string, name: string) => words(cell).some((pattern) => wildcard(pattern, name) !== undefined)

/** The names an option of the web may have in Flutter, the same name first. */
export function optionNames(web: string): string[] {
  return [web, ...translate(OPTIONS, web)]
}

/** The names of what says the opposite. */
export function oppositeNames(web: string): string[] {
  return translate(OPPOSITES, web)
}

export function needsNoCounterpart(side: Side, option: string): boolean {
  return isListed(OWN_OPTIONS[side], option)
}

export function partNeedsNoCounterpart(side: Side, part: string): boolean {
  return isListed(OWN_PARTS[side], part)
}

/** Whether the element that a part of the web draws has the option by itself. */
export function isAttribute(element: string | undefined, flutterOption: string): boolean {
  return element !== undefined && ATTRIBUTES.some(([elements, options]) => isListed(elements, element) && isListed(options, flutterOption))
}

/** Whether a Flutter option is what a part of the web has between its tags. */
export function isContent(element: string | undefined, flutterOption: string): boolean {
  return isListed(CONTENT, flutterOption) && !(element && isListed(EMPTY_ELEMENTS, element))
}

/** The options that a piece of a component may be in Flutter, in lower case. */
export function pieceNames(piece: string): string[] {
  return [piece, `${piece}s`, ...translate(PIECES, piece)].map((name) => name.toLowerCase())
}

/** The names a value of the web may have in Flutter, as `comparable` writes them. */
export function valueNames(web: string): string[] {
  const own = web === 'default' ? words(DEFAULT_VALUES) : translate(VALUES, web)
  return [web, ...own].map(comparable)
}

/** `icon-sm` and `iconSm` are the same word, and so are `default` and `defaultSize`. */
export function comparable(value: string): string {
  const plain = value.toLowerCase().replace(/[^a-z0-9.]/g, '')
  return plain.replace(/^default(size|variant|tone|style|status)$/, 'default').replace(/^(absolute|static)position$/, '$1')
}

/** The name that a part of one side has on the other. */
export function partName(from: Side, name: string): string {
  const [own, other] = from === 'web' ? [0, 1] : [1, 0]
  const row = PARTS.find((names) => names[own] === name)
  if (row) return row[other]
  // A few names have it on the web as well, where the platform has something of that name.
  const plain = name.replace(/^Refraction/, '')
  return from === 'web' ? `Refraction${plain}` : plain
}

/** The id that a component of the web has in Flutter. */
export function componentId(web: string): string {
  return COMPONENTS.find(([id]) => id === web)?.[1] ?? web
}

/** Custom properties that are named after what several components share, and the component that has their style class. */
const SETTINGS_OF: Record<string, string> = { menu: 'dropdown-menu', nav: 'nav-item', resizable: 'resizable-layout', 'tab-nav': 'adaptive-tab-nav' }

/** Whose setting a custom property is, by the longest id it starts with, and what is left of it. */
export function settingsOwner(property: string, ids: string[]): { owner: string; rest: string } {
  const names = [...ids, ...Object.keys(SETTINGS_OF)].filter((id) => property.startsWith(`${id}-`))
  const [name = ''] = names.sort((a, b) => b.length - a.length)
  return { owner: SETTINGS_OF[name] ?? name, rest: property.slice(name.length + 1) }
}

/** Words in the name of a style setting. */
const STYLE_WORDS: Names[] = [
  ['active', 'pressed highlighted selected'],
  ['current', 'selected active'],
  ['selected', 'current checked'],
  ['checked', 'selected active'],
  ['completed', 'complete done'],
  ['drag dragging', 'dragged dragging'],
  ['invalid', 'error'],
  ['overlay backdrop', 'scrim barrier'],
  ['trigger', 'title tab header'],
  ['item', 'segment tab option'],
  ['footer', 'actions'],
  ['heading', 'title'],
  ['meta', 'details time'],
]

/** Words for a state and a size, which a setting on both sides has to name. */
export const STYLE_STATES = new Set('xs sm md lg xl compact hover active pressed highlighted current selected checked disabled invalid error readonly focus open chosen drag dragging dragged today outside completed'.split(' '))

export function sameStyleWord(web: string, flutter: string): boolean {
  return web === flutter || translate(STYLE_WORDS, web).includes(flutter)
}

/**
 * What native.mjs says about an app on a phone, from its semantics tree as
 * packages/flutter/example/lib/parity_bridge_device.dart gives it. Nothing here needs a device.
 */

/** The smallest a thing to press may be on each platform, in logical pixels. */
export const SMALLEST = { ios: 44, android: 48 }
/** Positions come from fractions of pixels. */
const ROUNDING = 0.5
/** A thing this much of the screen in both directions is what lies behind, not a thing on it. */
const WHOLE = 0.9

const roles = {
  dialog: 'dialog', alertDialog: 'alertdialog', alert: 'alert', status: 'status', tab: 'tab', tabBar: 'tablist', tabPanel: 'tabpanel',
  table: 'table', cell: 'cell', columnHeader: 'columnheader', row: 'row', list: 'list', listItem: 'listitem', menu: 'menu',
  menuBar: 'menubar', menuItem: 'menuitem', menuItemCheckbox: 'menuitemcheckbox', menuItemRadio: 'menuitemradio',
  tooltip: 'tooltip', progressBar: 'progressbar', loadingSpinner: 'progressbar', comboBox: 'combobox', radioGroup: 'radiogroup',
  spinButton: 'spinbutton', navigation: 'navigation', main: 'main', complementary: 'complementary', contentInfo: 'contentinfo',
  region: 'region', form: 'form',
}

export function roleOf(node) {
  if (roles[node.role]) return roles[node.role]
  if (node.textField) return 'textbox'
  if (node.slider) return 'slider'
  if (node.link) return 'link'
  if (node.toggled !== 'none') return 'switch'
  if (node.checked !== 'none') return node.exclusive ? 'radio' : 'checkbox'
  if (node.button) return 'button'
  if (node.header || node.headingLevel > 0) return 'heading'
  return node.image ? 'img' : 'text'
}

export const nameOf = (node) => (node.label || node.hint || node.tooltip || '').replace(/\s+/g, ' ').trim()

function statesOf(node) {
  return [
    (node.checked === 'isTrue' || node.toggled === 'isTrue') && 'checked',
    node.checked === 'mixed' && 'checked=mixed',
    node.enabled === 'isFalse' && 'disabled',
    node.expanded === 'isTrue' && 'expanded',
    node.selected === 'isTrue' && 'selected',
    node.headingLevel > 0 && `level=${node.headingLevel}`,
  ].filter(Boolean)
}

/** The names a screen reader is given, written as Playwright writes those of a web page. */
export function snapshot(nodes) {
  return nodes
    .filter((node) => !node.hidden && (nameOf(node) || roleOf(node) !== 'text'))
    .map((node) => {
      const name = nameOf(node) ? ` ${JSON.stringify(nameOf(node))}` : ''
      return `- ${roleOf(node)}${name}${statesOf(node).map((state) => ` [${state}]`).join('')}`
    })
    .join('\n')
}

const isWhole = (node, screen) => node.w >= screen.width * WHOLE && node.h >= screen.height * WHOLE

/** Something a finger is meant to press. */
export function isTarget(node, screen) {
  if (node.hidden || node.enabled === 'isFalse' || isWhole(node, screen)) return false
  return node.pressable || node.textField || node.slider
}

const at = (node) => `${Math.round(node.w)}×${Math.round(node.h)} at ${Math.round(node.x)},${Math.round(node.y)}`
const called = (node) => (nameOf(node) ? `${roleOf(node)} "${nameOf(node).slice(0, 40)}"` : `${roleOf(node)} ${at(node)}`)

export function smallTargets(nodes, screen, smallest) {
  return nodes
    .filter((node) => isTarget(node, screen) && Math.min(node.w, node.h) < smallest - ROUNDING)
    .map((node) => `touch target smaller than ${smallest}: ${called(node)} is ${at(node)}`)
}

export function unnamedTargets(nodes, screen) {
  return nodes
    .filter((node) => isTarget(node, screen) && !nameOf(node) && !node.value)
    .map((node) => `VoiceOver and TalkBack have no name for the ${roleOf(node)} ${at(node)}`)
}

/** Words and things to press that lie under the status bar, a notch or the home indicator. */
export function unsafe(nodes, screen) {
  const edges = {
    top: (node) => node.y < screen.top - ROUNDING,
    bottom: (node) => node.y + node.h > screen.height - screen.bottom + ROUNDING,
    left: (node) => node.x < screen.left - ROUNDING,
    right: (node) => node.x + node.w > screen.width - screen.right + ROUNDING,
  }
  return nodes
    .filter((node) => !node.hidden && !isWhole(node, screen) && (isTarget(node, screen) || (node.role === 'none' && nameOf(node))))
    .flatMap((node) =>
      Object.entries(edges)
        .filter(([, crosses]) => crosses(node))
        .map(([edge]) => `outside the safe area at the ${edge}: ${called(node)}`),
    )
}

/** What is wrong with the focused field once a finger has asked for it, if anything. */
export function keyboardProblem(name, focused, screen) {
  if (!focused) return `tapping the field "${name}" does not focus it`
  if (!screen.keyboard) return `no on-screen keyboard came for the field "${name}"`
  const top = screen.height - screen.keyboard
  return focused.y + focused.h > top + ROUNDING
    ? `the on-screen keyboard covers the field "${name}": it ends at ${Math.round(focused.y + focused.h)}, the keyboard begins at ${Math.round(top)}`
    : undefined
}

/** The same things are there, whatever state they are in: focus and the like may have moved. */
export function sameThings(one, other) {
  const bare = (lines) => lines.replace(/ \[[^\]]+\]/g, '').split('\n').sort().join('\n')
  return bare(one) === bare(other)
}

/** A phone has no pointer that rests over a thing. */
export const worksByTouch = (steps) => !steps.some(([does]) => does === 'hover')

/** The newest system image with Google's services for this processor. */
export function newestImage(images, abi) {
  const usable = images
    .map((image) => ({ ...image, api: Number(image.platform.replace('android-', '')) }))
    .filter((image) => image.abi === abi && /^(google_apis|default)/.test(image.tag) && Number.isFinite(image.api))
    .sort((a, b) => b.api - a.api || a.tag.localeCompare(b.tag))
  if (!usable.length) throw new Error(`No Android system image for ${abi}. Install one with sdkmanager.`)
  const { platform, tag } = usable[0]
  return `system-images;${platform};${tag};${abi}`
}

/** The newest iOS and, of the phones it runs, the newest plain iPhone. */
export function newestPhone(runtimes) {
  const version = (runtime) => runtime.version.split('.').map(Number)
  const ios = runtimes
    .filter((runtime) => runtime.isAvailable && runtime.platform === 'iOS')
    .sort((a, b) => version(b)[0] - version(a)[0] || (version(b)[1] ?? 0) - (version(a)[1] ?? 0))[0]
  if (!ios) throw new Error('No iOS simulator runtime is installed.')
  const number = (type) => Number(/^iPhone (\d+)$/.exec(type.name)?.[1] ?? 0)
  const type = [...ios.supportedDeviceTypes].sort((a, b) => number(b) - number(a))[0]
  return { runtime: ios.identifier, type: type.identifier }
}

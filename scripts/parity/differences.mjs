/** Compares what React and Flutter painted, as docs-site/parity/measure.ts and its Dart twin give it. */

/** Less than half a pixel cannot be seen; neither can the rounding of a colour. */
const PIXEL = 0.4
const BYTE = 2
const ALPHA = 0.02
/** Two boxes this far apart, all four sides together, are not the same box. */
const APART = 32

const middle = (item) => item.y + item.h / 2
const isNear = (a, b, by = PIXEL) => Math.abs(a - b) <= by + 1e-6
const round = (number) => Math.round(number * 10) / 10

function isSameColour(a, b) {
  if (!a || !b) return !a === !b
  return [0, 1, 2].every((i) => isNear(a[i], b[i], BYTE)) && isNear(a[3], b[3], ALPHA)
}

/** A fill that lets what is below it through does not take its place. */
const isSeeThrough = ({ fill }) => fill && fill[3] < 1

/** A fill and an outline on two elements in the same place are one box to who looks at it. */
function boxes(painted, view) {
  const merged = []
  for (const box of painted.filter(({ kind }) => kind === 'box')) {
    const coversAll = box.w >= view.width - PIXEL && box.h >= view.height - PIXEL
    if (coversAll && (box.fill?.[3] ?? 1) === 1) continue
    const same = merged.find((other) =>
      ['x', 'y', 'w', 'h'].every((side) => isNear(box[side], other[side], 1)) && !(isSeeThrough(box) && other.fill) && !(box.border && other.border),
    )
    if (!same) merged.push({ ...box })
    else {
      same.fill = box.fill ?? same.fill
      if (box.border) Object.assign(same, { border: box.border, borderWidth: box.borderWidth })
      same.radius = Math.max(same.radius, box.radius)
      same.shadow ||= box.shadow
    }
  }
  return merged
}

const icons = (painted) => painted.filter(({ kind }) => kind === 'icon')

const sides = (a, b) => ['x', 'y', 'w', 'h'].reduce((sum, side) => sum + Math.abs(a[side] - b[side]), 0)
/** A ring around a field is close to the field, but only one of them is filled. */
const apart = (a, b) => sides(a, b) + (!a.fill === !b.fill ? 0 : APART / 2)

/** The closest two first, then the closest of the rest. */
function pair(react, flutter, isPossible, distance) {
  const near = react.flatMap((a) => flutter.filter((b) => isPossible(a, b)).map((b) => [a, b, distance(a, b)]))
  const taken = new Set()
  const matched = []
  for (const [a, b] of near.sort((one, two) => one[2] - two[2])) {
    if (taken.has(a) || taken.has(b)) continue
    taken.add(a).add(b)
    matched.push([a, b])
  }
  const left = (item) => !taken.has(item)
  return { matched, onlyReact: react.filter(left), onlyFlutter: flutter.filter(left) }
}

const texts = (painted) => painted.filter(({ kind }) => kind === 'text')
const isSameText = (a, b) => a.text.toLowerCase() === b.text.toLowerCase()
const pairTexts = (react, flutter) => pair(texts(react), texts(flutter), isSameText, sides)
const pairNearest = (react, flutter) => pair(react, flutter, (a, b) => apart(a, b) <= APART, apart)

const place = (item) => `${round(item.w)}×${round(item.h)} at ${round(item.x)},${round(item.y)}`
const name = (item) => (item.kind === 'text' ? `text "${item.text.slice(0, 40)}"` : `${item.kind} ${place(item)}`)
const show = (value) => (Array.isArray(value) ? `rgba(${value.join(', ')})` : typeof value === 'number' ? String(round(value)) : String(value ?? 'none'))

function compared({ matched, onlyReact, onlyFlutter }, checks) {
  const found = []
  for (const item of onlyReact) found.push({ what: name(item), is: 'only in React' })
  for (const item of onlyFlutter) found.push({ what: name(item), is: 'only in Flutter' })
  for (const [react, flutter] of matched)
    for (const [is, read, same] of checks)
      if (!same(read(react), read(flutter)))
        found.push({ what: name(react), is, react: show(read(react)), flutter: show(read(flutter)) })
  return found
}

const equal = (a, b) => a === b
const near = (by) => (a, b) => isNear(a, b, by)
const across = [
  ['left', (item) => item.x, near(PIXEL)],
  ['width', (item) => item.w, near(PIXEL)],
]

/** Parts that only hold others, or that each side cuts up in its own way. */
const unnamed = new Set(['group', 'generic', 'text', 'paragraph', 'rowgroup', 'row', 'list', 'img', 'presentation'])

function said(names) {
  return [...names.matchAll(/^ *- (\w+)((?: "(?:[^"\\]|\\.)*")?)((?: \[[^\]]+\])*)/gm)]
    .filter(([, role]) => !unnamed.has(role))
    .map(([, role, name, state]) => `${role}${name}${state}`)
}

/** What a screen reader says on one side and not on the other. */
export function namesApart(react, flutter) {
  const left = said(flutter)
  const onlyReact = said(react).filter((line) => {
    const at = left.indexOf(line)
    if (at >= 0) left.splice(at, 1)
    return at < 0
  })
  return [
    ...onlyReact.map((what) => ({ what: `screen reader: ${what}`, is: 'only in React' })),
    ...left.map((what) => ({ what: `screen reader: ${what}`, is: 'only in Flutter' })),
  ]
}

export function differences(react, flutter, view) {
  return [
    ...compared(pairTexts(react, flutter), [
      ...across,
      ['middle', middle, near(PIXEL)],
      ['text size', (item) => item.size, near(0.1)],
      ['weight', (item) => item.weight, equal],
      ['colour', (item) => item.color, isSameColour],
    ]),
    ...compared(pairNearest(boxes(react, view), boxes(flutter, view)), [
      ...across,
      ['top', (item) => item.y, near(PIXEL)],
      ['height', (item) => item.h, near(PIXEL)],
      ['corners', (item) => item.radius, near(0.5)],
      ['fill', (item) => item.fill, isSameColour],
      ['outline', (item) => item.border, isSameColour],
      ['outline width', (item) => item.borderWidth, near(0.1)],
      ['shadow', (item) => item.shadow, equal],
    ]),
    ...compared(pairNearest(icons(react), icons(flutter)), [
      ['left', (item) => item.x, near(PIXEL)],
      ['middle', middle, near(PIXEL)],
      ['size', (item) => item.w, near(PIXEL)],
      ['drawn width', (item) => item.ink?.w ?? 0, near(0.5)],
      ['drawn height', (item) => item.ink?.h ?? 0, near(0.5)],
    ]),
  ]
}

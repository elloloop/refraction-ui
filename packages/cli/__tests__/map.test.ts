import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { isSameThing } from '../src/map/names.js'
import { parseMap } from '../src/map/parse.js'
import { judgeMap, type GuideId, type RuleName } from '../src/map/rules.js'
import { assets, folder, refraction, sampleCatalog, sampleGuides } from './support.js'

/** The guide itself, with its example between its own words, as a map stands in a file. */
const EXAMPLE = readFileSync(join(import.meta.dirname, '../guides/product-structure/guide.md'), 'utf8')
const GUIDES: GuideId[] = [...['data-list', 'form-page', 'record', 'settings', 'dashboard'].map((id): GuideId => ({ id, kind: 'layout' })), { id: 'navigation', kind: 'rule' }]

/** The example with some of its lines replaced. A line given `''` is taken out; a line with several takes their place. */
function changed(changes: Record<string, string>): string {
  let text = EXAMPLE
  for (const [from, to] of Object.entries(changes)) {
    const line = text.split('\n').find((candidate) => candidate.startsWith(from))
    if (line === undefined) throw new Error(`The example has no line that starts with ${from}`)
    text = text.replace(`${line}\n`, () => (to ? `${to}\n` : ''))
  }
  return text
}

const found = (text: string) => judgeMap(text, GUIDES).findings
/** What one rule says about the example with these changes. */
const says = (rule: RuleName, changes: Record<string, string>) => found(changed(changes)).filter((finding) => finding.rule === rule).map(({ message }) => message)

describe('the example of the guide', () => {
  it('has nothing wrong with it', () => {
    expect(found(EXAMPLE)).toEqual([])
  })

  it('is read whole', () => {
    const { map } = parseMap(EXAMPLE)
    expect([map.people, map.tasks, map.objects, map.areas, map.screens, map.overlays].map((rows) => rows.length)).toEqual([3, 8, 3, 4, 8, 2])
    expect(map.tasks[1]).toMatchObject({ id: 'T2', who: ['Front desk'], often: 'daily', path: ['Repair 1042', 'Take payment'], steps: 2 })
    expect(map.tasks[2]).toMatchObject({ path: [], steps: 0 })
    expect(map.areas[3]).toMatchObject({ name: 'Shop settings', address: '/settings', who: ['Owner'] })
    expect(map.areas[3].position).toBeUndefined()
    expect(EXAMPLE.split('\n')[map.screens[0].line - 1]).toMatch(/^\/repairs \| Repairs/)
  })
})

describe('the wrong product of the guide', () => {
  const names = ['Dashboard', 'Repairs', 'Bikes', 'Customers', 'Booking Service', 'Payments', 'Reports', 'Notifications', 'AI Assistant', 'Integrations', 'Settings']
  const address = (name: string) => `/${name.toLowerCase().replace(' ', '-')}`
  const wrong = changed({
    '1 | Repairs': names.map((name, index) => `${index + 1} | ${name} | ${address(name)} | everyone`).join('\n'),
    '2 | Customers': '',
    '3 | Sales': '',
    'foot |': '',
    'Sale |': 'Sale | Payments | items, payment, refund | Repairs',
    '/sales |': ['Dashboard', 'Bikes', 'Booking Service', 'Payments', 'Reports', 'Notifications', 'AI Assistant', 'Integrations'].map((name) => `${address(name)} | ${name} | T6 | none | data-list`).join('\n'),
    '/sales/:id | Sale': '/payments/:id | Sale 388 | T7 | Refund | record',
    '/sales/:id | Refund': '/payments/:id | Refund | T7 | dialog',
  })
  const findings = found(wrong)
  const about = (name: string) => {
    const line = wrong.split('\n').findIndex((content) => new RegExp(`^\\d+ \\| ${name} \\|`).test(content)) + 1
    return findings.filter((finding) => finding.line === line).map(({ rule, message }) => `${rule}: ${message}`)
  }

  it('has too many areas', () => {
    expect(findings.find(({ rule }) => rule === 'area-count')?.message).toBe('There are 11 areas and 7 is the most. Join two that the same person uses in one sitting, until there are 7.')
  })

  it.each([
    ['Bikes', /^not-an-area: Bikes is a part of Customer in line \d+\. Show it on the page/],
    ['Booking Service', /^area-name: "Service" in Booking Service says how the product is built/],
    ['Payments', /^not-an-area: Payments is a part of Sale in line \d+/],
    ['Reports', /^area-condition: Reports: .*only when its daily or weekly tasks compare areas/],
    ['Dashboard', /^not-an-area: Dashboard .*top of the area they count/],
    ['Notifications', /bell in the top bar/],
    ['AI Assistant', /button on the object it helps with/],
    ['Integrations', /workspace settings/],
    ['Settings', /workspace settings/],
  ])('says why %s is no area', (name, reason) => {
    expect(about(name)).toContainEqual(expect.stringMatching(reason))
  })

  it('has nothing against the two that are', () => {
    expect([...about('Repairs'), ...about('Customers')]).toEqual([])
  })
})

describe('reading a map', () => {
  const problems = (text: string) => parseMap(text).problems

  it('says which line it cannot read and what belongs there', () => {
    expect(problems(changed({ 'T1 |': 'T1 | Front desk | Take in a bike | daily | 1' }))).toEqual([{ line: expect.any(Number), message: 'This row has 5 values and needs 6: id | who | task | how often | path from the start screen | steps.' }])
    expect(problems(changed({ 'T1 |': 'T1 | Front desk | Take in a bike | often |  | one' })).map(({ message }) => message)).toEqual(['Nothing is written under path from the start screen. Write - when there is nothing.'])
    expect(problems(changed({ 'T1 |': 'T1 | Front desk | Take in a bike | often | - | one' })).map(({ message }) => message)).toEqual(['"often" is not how often. Write daily, weekly, rarely.', '"one" is not a number of steps. Count what is pressed on the way.'])
    expect(problems(changed({ '/repairs | ': 'repairs | Repairs | T1 T3 | New repair | data-list' }))[0].message).toContain('Start it with /.')
  })

  it('wants every block, once, in order and with its columns', () => {
    expect(problems('').map(({ message }) => message)).toEqual(['PEOPLE', 'TASKS', 'OBJECTS', 'AREAS', 'SCREENS', 'OVER A SCREEN'].map((name) => expect.stringContaining(`The block ${name} is missing.`)))
    expect(problems(changed({ 'PEOPLE ': 'PEOPLE   who' }))[0].message).toBe('The first line of this block is always: PEOPLE   who | comes to')
    expect(problems(`${changed({})}\nPEOPLE   who | comes to\n`)[0].message).toContain('PEOPLE is here twice.')
    expect(problems('TASKS   id | who | task | how often | path from the start screen | steps\nPEOPLE   who | comes to')[0]).toMatchObject({ line: 2, message: expect.stringContaining('PEOPLE is out of order.') })
  })

  it('leaves the other rules until it can read every row', () => {
    expect(found(changed({ 'T1 |': 'T1 | Front desk' })).map(({ rule }) => rule)).toEqual(['format'])
  })

  it('takes a ? as a guess and not as a part of the value', () => {
    const text = changed({ 'T3 |': 'T3 | Mechanic? | See what to repair next | daily ? | - | 0' })
    expect(parseMap(text).map.tasks[2]).toMatchObject({ who: ['Mechanic'], often: 'daily' })
    expect(found(text)).toMatchObject([{ rule: 'guess', severity: 'warning' }])
  })
})

describe('the rules', () => {
  it('knows every name that is used', () => {
    expect(says('unknown-name', { 'T8 |': 'T8 | Boss | Change the opening hours | rarely | Shop settings | 1' })).toEqual(['PEOPLE has no Boss. Write one of: Front desk, Mechanic, Owner, everyone.'])
    expect(says('unknown-name', { 'Sale |': 'Sale | Till | items | Repairs' })).toEqual(['AREAS has no Till. Write one of: Repairs, Customers, Sales, Shop settings.'])
    expect(says('unknown-name', { '/repairs/new': '/repairs/new | New repair | T1 T9 | Save repair | form-page' })).toEqual(['TASKS has no T9. Add the task, or take it out here.'])
    expect(says('unknown-name', { '/settings |': '' })).toEqual(['SCREENS has no /settings. Add the screen that Shop settings opens.'])
    expect(says('unknown-name', { '/settings |': '/settings | Shop settings | T8 | Save | settings\n/help | Help | T8 | none | none' })).toEqual([expect.stringContaining('/help is in no area.')])
    expect(says('unknown-name', { '/sales/:id | Refund': '/sales/refund | Refund | T7 | dialog' })).toEqual([expect.stringContaining('SCREENS has no /sales/refund.')])
  })

  it('knows the guides, and which are layouts', () => {
    const guide = (id: string) => says('unknown-name', { '/settings |': `/settings | Shop settings | T8 | Save | ${id}` })
    expect(guide('none')).toEqual([])
    expect(guide('options')[0]).toMatch(/^There is no guide called options\. Write one of: data-list, form-page/)
    expect(guide('navigation')[0]).toMatch(/^navigation is a guide with rules, not a layout\./)
  })

  it('wants each thing once', () => {
    expect(says('listed-twice', { 'Repair |': 'Repair | Repairs | photos | Customers\nRepair | Customers | photos | -' })).toEqual([expect.stringMatching(/^Repair is in line \d+ already\. Keep one home/)])
    expect(says('listed-twice', { '/sales |': '/sales | Repairs | T6 T7 | none | data-list' })).toEqual([expect.stringMatching(/^Repairs is in line \d+ already\. Name each screen/)])
    expect(says('listed-twice', { '3 | Sales': '2 | Sales | /sales | everyone' })).toEqual([expect.stringContaining('Place 2 is in line')])
  })

  it('counts the areas of people who share none apart', () => {
    const areas = (total: number, who: string) => Array.from({ length: total }, (_, index) => `${index + 1} | ${who} ${index} | /${who}/${index} | ${who}`).join('\n')
    const count = (...rows: string[]) => says('area-count', { '1 | Repairs': rows.join('\n'), '2 | Customers': '', '3 | Sales': '' }).length
    expect(count(areas(5, 'Mechanic'), areas(5, 'Owner'))).toBe(0)
    expect(count(areas(5, 'Mechanic'), areas(5, 'Owner'), '6 | Repairs | /repairs | everyone')).toBe(1)
    expect(count(areas(7, 'Owner'))).toBe(0)
  })

  it('lets a name be when it is what people come for', () => {
    expect(says('area-name', { '3 | Sales': '3 | Services | /sales | everyone' })).toHaveLength(1)
    expect(says('area-name', { '3 | Sales': '3 | Services | /sales | everyone', 'Sale |': 'Service | Services | price | -' })).toEqual([])
    expect(says('not-an-area', { '3 | Sales': '3 | Members | /sales | everyone' })).toEqual([expect.stringContaining('workspace settings')])
    const members = { '3 | Sales': '3 | Members | /sales | everyone', 'Sale |': 'Member | Members | card | -' }
    expect(says('not-an-area', members)).toEqual([])
    expect(says('area-condition', members)).toEqual([expect.stringMatching(/^Members: is it what people come for/)])
  })

  it('allows Home when the daily tasks of one person start in two areas', () => {
    const home = { '1 | Repairs': '1 | Home | / | everyone\n4 | Repairs | /repairs | everyone', '/repairs | ': '/ | Home | T3 | none | dashboard\n/repairs | Repairs | T1 T3 | New repair | data-list' }
    expect(says('not-an-area', home)).toEqual([expect.stringContaining('start in two or more areas')])
    expect(says('not-an-area', { ...home, 'T5 |': 'T5 | Front desk | Find what a customer had done before | daily | Customers > Dana Whitlock | 2' })).toEqual([])
  })

  it('wants a screen for every task and a task for every screen, seen by who does it', () => {
    expect(says('task-screen', { '/settings |': '/settings | Shop settings | none | Save | settings' })).toEqual(['No screen in SCREENS has T8. Add it to the screen where the task is done.', expect.stringContaining('Shop settings serves no task.')])
    expect(says('task-screen', { 'foot |': 'foot | Shop settings | /settings | Mechanic' })).toEqual([expect.stringContaining('Owner does T8 and does not see Shop settings.')])
  })

  it('limits the steps by how often a task is done, and counts them', () => {
    expect(says('task-steps', { 'T4 |': 'T4 | Mechanic | Note work and parts on a repair | daily | Repairs > Repair 1042 > Work | 3' })).toEqual([expect.stringContaining('T4 takes 3 steps, and a daily task takes at most 2.')])
    expect(says('task-steps', { 'T7 |': 'T7 | Front desk | Refund a sale | rarely | A > B > C > D > E | 5' })).toEqual([expect.stringContaining('a rare task takes at most 4')])
    expect(says('task-steps', { 'T6 |': 'T6 | Owner | See what came in this week | weekly | Sales > July | 1' })).toEqual([expect.stringContaining('The path of T6 has 2 presses and its last column says 1.')])
  })

  it('wants one page for each object, in its home', () => {
    expect(says('object-home', { '/customers/:id': '' })).toEqual(['No address in SCREENS ends in the :id of a Customer. Add its page, such as /customers/:id.'])
    expect(says('object-home', { '/customers/:id': '/customers/:id | Dana Whitlock | T5 | none | record\n/sales/customers/:id | Buyer | T5 | none | record' })).toEqual([expect.stringMatching(/^Customer has its page at \/customers\/:id in line \d+ already\./)])
    expect(says('object-home', { '/customers/:id': '/sales/customers/:id | Dana Whitlock | T5 | none | record' })).toEqual([expect.stringContaining('The home of Customer is Customers, and its page is at /sales/customers/:id. Put it under /customers.')])
    expect(says('object-home', { 'Sale |': 'Sale | Sales | items | Repairs\nBike | Customers | photos | -' })).toEqual([expect.stringMatching(/^Bike is also a part of Customer/)])
  })

  it('finds the page of an object whose address has another word, and leaves the pages of its parts alone', () => {
    expect(says('object-home', { 'Customer |': 'Client | Customers | contact details, bikes | Repairs', '/customers/:id': '/customers/:id | Dana Whitlock | T5 | none | record\n/customers/:id/:bike | Bike | T5 | none | record' })).toEqual([])
  })

  it('counts the parts of an address after those of the workspace', () => {
    const deep = '/settings | Shop settings | T8 | Save | settings\n/settings/hours/summer/sunday | Sunday | T8 | Save | settings'
    expect(says('address-depth', { '/settings |': deep })).toEqual([expect.stringContaining('/settings/hours/summer/sunday has 4 parts, and 3 is the most')])
    const inWorkspace = EXAMPLE.replace(/(^|\| )\/(?=repairs|customers|sales|settings)/gm, '$1/w/:workspace/')
    expect(found(inWorkspace)).toEqual([])
  })

  it('wants one main action', () => {
    const main = (action: string) => says('main-action', { '/sales/:id | Sale': `/sales/:id | Sale 388 | T7 | ${action} | record` })
    expect(main('Refund, Print')).toEqual([expect.stringContaining('Sale 388 has two main actions: Refund, Print.')])
    expect(main('Refund / Print')).toHaveLength(1)
    expect(main('Refund and close')).toEqual([])
  })

  it('warns about an area that holds too little, is badly named or stands too low', () => {
    const area = { '3 | Sales': '3 | Till | /till | everyone', '/sales |': '/till | Till | T7 | none | data-list\n/repairs/sales | Sales | T6 | none | data-list', 'Sale |': 'Sale | Repairs | items | -', '/sales/:id | Sale': '/repairs/sales/:id | Sale 388 | T7 | Refund | record', '/sales/:id | Refund': '' }
    expect(says('area-use', area)).toEqual([expect.stringContaining('No object has its home in Till.'), expect.stringContaining('No daily or weekly task is done in Till.')])
    expect(says('area-label', area)).toEqual(['No task says Till. Name the area with a word from TASKS.'])
    expect(says('area-label', { '3 | Sales': '3 | Sales and refunds | /sales | everyone' })).toEqual(['Sales and refunds has 3 words and 17 characters. 2 words and 14 characters is the most.'])
    expect(says('area-order', { '1 | Repairs': '3 | Repairs | /repairs | everyone', '3 | Sales': '1 | Sales | /sales | everyone' })).toEqual(['Repairs has 4 daily and 0 weekly tasks, and Customers above it has 0 and 1. Put Repairs first.'])
  })

  it('warns about tasks without a result and people without tasks', () => {
    expect(says('vague-task', { 'T8 |': 'T8 | Owner | Manage users | rarely | Shop settings | 1' })).toEqual(['"Manage users" has no result. Write what the person finds out or gets done.'])
    expect(says('people', { 'Owner |': 'Owner | see what comes in\nAccountant | check the books' })).toEqual([expect.stringContaining('Accountant has no task.')])
    expect(says('people', { 'Owner |': 'Owner | see what comes in\nManager | see what comes in', 'T6 |': 'T6 | Owner, Manager | See what came in this week | weekly | Sales | 1', 'T8 |': 'T8 | Owner, Manager | Change the opening hours | rarely | Shop settings | 1' })).toEqual([expect.stringContaining('Manager has the same tasks as Owner.')])
    const many = Array.from({ length: 11 }, (_, index) => `X${index} | Mechanic | Repair bike ${index} | weekly | - | 0`).join('\n')
    expect(says('people', { 'T8 |': `T8 | Owner | Change the opening hours | rarely | Shop settings | 1\n${many}` })).toEqual([expect.stringContaining('Mechanic has 13 tasks and 10 is the most.')])
  })
})

describe('isSameThing', () => {
  it('sees one thing in one and many of it', () => {
    for (const [one, many] of [['Repair', 'repairs'], ['Purchase', 'purchases'], ['Box', 'boxes'], ['Category', 'categories'], ['Purchase order', 'purchase-orders'], ['Person', 'People']]) {
      expect(isSameThing(one, many)).toBe(true)
      expect(isSameThing(many, one)).toBe(true)
    }
    expect(isSameThing('Sale', 'Sail')).toBe(false)
  })
})

describe('refraction map', () => {
  // Outside a project the CLI answers with its own guides.
  const assetsDir = () => assets(sampleCatalog({ guides: sampleGuides().map((guide) => ({ ...guide, id: guide.kind === 'layout' ? 'data-list' : guide.id })) }))
  const own = EXAMPLE.replace(/\| (form-page|record|settings)$/gm, '| data-list')
  const run = (files: Record<string, string>, ...args: string[]) => refraction(['map', ...args], { cwd: folder(files), assetsDir: assetsDir() })

  it('says that a map is fine', async () => {
    expect(await run({ 'screen-map.md': own })).toMatchObject({ code: 0, out: '4 areas, 8 tasks and 8 screens checked, 0 findings.' })
  })

  it('names the file, the line and the rule, and exits with 1', async () => {
    const text = own.replace('/sales | Sales', '/sales | Repairs')
    const line = text.split('\n').findIndex((content) => content.startsWith('/sales | Repairs')) + 1
    const { code, out } = await run({ 'docs/map.md': text }, 'docs/map.md')
    expect(code).toBe(1)
    expect(out).toContain(`docs/map.md:${line} error listed-twice: Repairs is in line`)
    expect(out).toContain('1 finding.\n\n`refraction guide product-structure` has the reasons.')
    const { json } = await run({ 'screen-map.md': text }, '--json')
    expect(json).toMatchObject({ file: 'screen-map.md', people: 3, tasks: 8, objects: 3, areas: 4, screens: 8, errors: 1, warnings: 0, rules: { 'listed-twice': 1 }, findings: [{ rule: 'listed-twice', severity: 'error', line }] })
  })

  it('exits with 1 for a warning only when it is strict', async () => {
    const files = { 'screen-map.md': own.replace('| Take in a bike |', '| Take in a bike? |') }
    expect((await run(files)).code).toBe(0)
    expect((await run(files, '--strict')).code).toBe(1)
  })

  it('says where the format is when there is no map', async () => {
    expect(await run({})).toMatchObject({ code: 2, err: 'error: There is no file screen-map.md here.\nWrite it as `refraction guide product-structure` shows, or give its path.' })
  })
})

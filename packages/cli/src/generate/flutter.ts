import { join } from 'node:path'
import { markDeprecated } from '../catalog/deprecated.js'
import { CATALOG_SCHEMA, type Catalog, type Component, type Part, type Prop, type Token, type TypeShape } from '../catalog/types.js'
import { API_SCHEMA, type DartApi, type DartDeclaration, type DartParam } from './dart-api.js'
import { categoryOf, pageFolder } from './index.js'

export interface FlutterOptions {
  /** What the Dart tool printed for the package. */
  api: DartApi
  /** Each component's story lives in a folder here and names its category, as for the web packages. */
  docsDir: string
}

const DOCS = 'https://pub.dev/documentation'
/** `src/components/date_picker.dart` and `src/theme/refraction_theme.dart` are `date-picker` and `theme`. */
const COMPONENT_FILE = /(?:^|\/)(?:refraction_)?([a-z0-9_]+)\.dart$/
/** The type whose extension gives app code the palette, as `context.<getter>`. */
const CONTEXT = 'BuildContext'
/** The method that puts something on the screen, by the convention of Flutter's own `showDialog`. */
const SHOWS = 'show'
const LIGHT = 'light'
const DARK = 'dark'

/** A widget is built: `RefractionButton(…)`. */
const isBuilt = (declaration: DartDeclaration) => Boolean(declaration.widget && declaration.constructors?.length)
/**
 * A dialog, a sheet and a toast are called with the place to show them: `RefractionDialog.show(context: …)`.
 * They give back nothing, or what the person chose later, and a `show` may give back what closes
 * the thing again. What is looked up from that place, as `RefractionButtonStyle.resolve(context, …)`
 * does, is given back at once and shows nothing.
 */
const isCalled = ({ widget, statics }: DartDeclaration) =>
  !widget && Boolean(statics?.some(({ name, params, returns }) => (name === SHOWS || /^(void$|Future\b)/.test(returns ?? '')) && params.some(({ type }) => type === CONTEXT)))

/** The catalogue of a Flutter package: a component is a file that exports something to build or to call. */
export function generateFlutterCatalog({ api, docsDir }: FlutterOptions): Catalog {
  if (api.schema !== API_SCHEMA) throw new Error(`The Dart tool printed schema ${api.schema}, and this reads ${API_SCHEMA}.`)
  const own = api.declarations.filter((declaration) => !declaration.file.includes(':'))
  const byId = Map.groupBy(
    own.filter((declaration) => COMPONENT_FILE.test(declaration.file)),
    (declaration) => COMPONENT_FILE.exec(declaration.file)![1].replace(/_/g, '-'),
  )
  const components = [...byId].flatMap(([id, declarations]) => {
    const entries = declarations.filter((declaration) => isBuilt(declaration) || isCalled(declaration))
    return entries.length ? [toComponent(api, id, entries, declarations, docsDir)] : []
  })
  const exports: Catalog['exports'] = {}
  for (const { name, libraries } of api.declarations) exports[name] = [...new Set([...(exports[name] ?? []), ...libraries])]
  return {
    schema: CATALOG_SCHEMA,
    package: api.package,
    version: api.version,
    framework: 'flutter',
    components: components.sort((a, b) => a.id.localeCompare(b.id)),
    exports,
    typeExports: {},
    tokens: readPalettes(api),
  }
}

function toComponent(api: DartApi, id: string, entries: DartDeclaration[], declarations: DartDeclaration[], docsDir: string): Component {
  const plain = id.replace(/-/g, '')
  const isMain = ({ name }: DartDeclaration) => [plain, `refraction${plain}`].includes(name.toLowerCase())
  const ordered = [...entries].sort((a, b) => Number(isMain(b)) - Number(isMain(a)) || a.name.localeCompare(b.name))
  const [main] = ordered
  const library = main.libraries[0].split('/').pop()!.replace(/\.dart$/, '')
  return {
    id,
    title: id.split('-').map((word) => word[0].toUpperCase() + word.slice(1)).join(' '),
    category: categoryOf(join(docsDir, pageFolder(id))),
    summary: firstParagraph(main.doc),
    docsUrl: `${DOCS}/${api.package}/${api.version}/${library}/${main.name}-class.html`,
    parts: ordered.flatMap(toParts),
    types: declarations.filter((declaration) => !entries.includes(declaration)).flatMap(toType).sort((a, b) => a.name.localeCompare(b.name)),
    usage: [...(main.doc ?? '').matchAll(/```dart\n([\s\S]*?)```/g)].map(([, code]) => code.trimEnd()),
    examples: [],
  }
}

/** One part for each way to make the widget, and for each static method: `RefractionButton`, `RefractionButton.icon`, `RefractionDialog.show`. */
function toParts(entry: DartDeclaration): Part[] {
  const from = entry.libraries[0]
  const describe = (deprecated: boolean | undefined, doc: string | undefined) => {
    const description = markDeprecated(entry.deprecated || deprecated, firstParagraph(doc))
    return description ? { description } : {}
  }
  const made = (isBuilt(entry) ? entry.constructors! : []).map((constructor): Part => {
    const name = constructor.name ? `${entry.name}.${constructor.name}` : entry.name
    return { name, from, ...describe(constructor.deprecated, constructor.name ? constructor.doc : entry.doc), props: toProps(constructor) }
  })
  const called = (entry.statics ?? []).map((method): Part => {
    return { name: `${entry.name}.${method.name}`, from, ...describe(method.deprecated, method.doc), returns: method.returns, props: toProps(method) }
  })
  return [...made, ...called]
}

function toProps({ params }: { params: DartParam[] }): Prop[] {
  // What has to be given comes first, as in the web catalogues.
  return [...params].sort((a, b) => Number(b.required) - Number(a.required)).map(toProp)
}

function toProp(param: DartParam): Prop {
  const description = markDeprecated(param.deprecated, plain(param.doc))
  return {
    name: param.name,
    type: param.type,
    required: param.required,
    ...(param.default === undefined ? {} : { default: param.default }),
    ...(description ? { description } : {}),
    ...(param.named ? {} : { positional: true }),
  }
}

/** What a prop of the component may be given: its enums, its plain classes and its typedefs. */
function toType(declaration: DartDeclaration): TypeShape[] {
  const { name, kind, values, constructors, type, widget } = declaration
  if (kind === 'enum') return [{ name, definition: `enum { ${values!.map((value) => value.name).join(', ')} }` }]
  if (kind === 'typedef') return [{ name, definition: type! }]
  if (kind !== 'class' || widget || !constructors?.length) return []
  const constructor = constructors.find((candidate) => !candidate.name) ?? constructors[0]
  return [{ name, members: toProps(constructor) }]
}

/** Dart docs name other things as `[RefractionButton]`; a link keeps its brackets. */
function plain(doc: string | undefined): string {
  return (doc ?? '').replace(/\[([A-Za-z_][\w.]*)\](?![([])/g, '$1')
}

function firstParagraph(doc: string | undefined): string {
  return plain(doc).split(/\n\s*\n|\n```/)[0].replace(/\s+/g, ' ').trim()
}

/** The colours of the default palette, light and dark, and how app code reads each. */
function readPalettes({ palettes, declarations }: DartApi): Token[] {
  const light = palettes?.instances[LIGHT]
  if (!palettes || !light) return []
  const dark = palettes.instances[DARK] ?? {}
  const getter = declarations
    .filter((declaration) => declaration.kind === 'extension' && declaration.on === CONTEXT)
    .flatMap((extension) => extension.members ?? [])
    .find((member) => member.type === palettes.class)
  return palettes.fields.flatMap(({ name, doc }): Token[] => {
    if (light[name] === undefined) return []
    const description = firstParagraph(doc)
    return [
      {
        name,
        light: light[name],
        ...(dark[name] !== undefined && dark[name] !== light[name] ? { dark: dark[name] } : {}),
        ...(getter ? { use: `context.${getter.name}.${name}` } : {}),
        ...(description ? { description } : {}),
      },
    ]
  })
}

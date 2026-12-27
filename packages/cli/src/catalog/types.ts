/**
 * The catalogue: what one release of a Refraction package contains. The package's build
 * generates it from the built types and the docs site, and ships it next to the CLI, so
 * it always describes the version it was installed with.
 */

/** Bump when a reader of an older catalogue would misread a newer one. */
export const CATALOG_SCHEMA = 1

export type Framework = 'react' | 'astro' | 'flutter'

export interface Prop {
  name: string
  type: string
  required: boolean
  default?: string
  description?: string
  /** A Dart argument that is given by its place and not by its name. */
  positional?: true
}

export interface Part {
  /** The export's name, such as `DialogContent`, or a Dart constructor or static method, such as `RefractionButton.icon`. */
  name: string
  /** What it is imported from, such as `@refraction-ui/react/form` or `package:refraction_ui/refraction_ui.dart`. */
  from: string
  description?: string
  /** The DOM element whose attributes it also takes, such as `HTMLButtonElement`. */
  element?: string
  /** What a Dart static method gives back, such as `Future<T?>` for `RefractionDialog.show`. */
  returns?: string
  props: Prop[]
}

/** The shape of a type that a prop refers to, such as `DataTableColumn`. */
export interface TypeShape {
  name: string
  /** The members of an object type; absent for an alias, which has `definition`. */
  members?: Prop[]
  definition?: string
}

export interface Example {
  id: string
  title: string
  description?: string
  /** The docs example module's export and the props it is rendered with. */
  component: string
  props: Record<string, unknown>
}

export interface Component {
  id: string
  title: string
  category: string
  summary: string
  docsUrl?: string
  parts: Part[]
  types: TypeShape[]
  usage: string[]
  examples: Example[]
  /**
   * The tokens its code reads by name with nothing to fall back on, as written, such as
   * `hsl(var(--primary))`. Absent when it styles itself with Tailwind classes alone.
   */
  reads?: string[]
  /**
   * The custom properties it can be styled with, such as `--rfr-button-bg`. Absent when it has
   * none, and in Flutter, where a style class such as `RefractionButtonStyle` is one of its types.
   */
  settings?: string[]
}

export interface Token {
  name: string
  light: string
  /** Absent when dark mode keeps the light value. */
  dark?: string
  /** The Tailwind colour it is, so `primary` is used as `bg-primary`. Absent for a non-colour. */
  color?: string
  /** How Dart code reads it, such as `context.refractionColors.primary`. */
  use?: string
  description?: string
}

/** A `layout` is about one kind of screen and comes with its code. A `rule` is about arranging a product. */
export type GuideKind = 'layout' | 'rule'

/** What the code of a layout is written in. Astro has none of its own and is shown React's. */
export type CodeFramework = Exclude<Framework, 'astro'>

export interface GuideCode {
  framework: CodeFramework
  /** One file with the whole screen, and data to replace. */
  text: string
}

export interface Guide {
  id: string
  title: string
  kind: GuideKind
  summary: string
  synonyms: string[]
  /** The components it names, by id. A package other than React's may not have every one. */
  components: string[]
  /** Other guides, by id. */
  related: string[]
  /** Its sections, in Markdown. */
  text: string
  /** Only a layout has code. */
  code?: GuideCode
}

export interface Catalog {
  schema: number
  package: string
  version: string
  framework: Framework
  components: Component[]
  /** Every runtime export and the specifiers that provide it, components included. */
  exports: Record<string, string[]>
  /** Every type-only export. */
  typeExports: Record<string, string[]>
  tokens: Token[]
  /** Absent in a catalogue from before there were guides. */
  guides?: Guide[]
}

/**
 * What `dart/api` prints for a Dart package: every public name of every library directly
 * in `lib/`. The Dart analyzer reads it, so it is what the release really has.
 */

/** The description this reads. The Dart tool bumps it when a reader of an older one would misread. */
export const API_SCHEMA = 1

export interface DartParam {
  name: string
  type: string
  required: boolean
  named: boolean
  default?: string
  doc?: string
  deprecated?: true
}

export interface DartConstructor {
  /** Empty for the unnamed constructor. */
  name: string
  doc?: string
  deprecated?: true
  params: DartParam[]
}

/** A public static method, such as the `show` of `RefractionDialog.show(context: …)`. */
export interface DartStatic {
  name: string
  returns: string
  doc?: string
  deprecated?: true
  params: DartParam[]
}

export interface DartDeclaration {
  name: string
  kind: 'class' | 'enum' | 'mixin' | 'extension' | 'extension type' | 'typedef' | 'function' | 'variable' | 'other'
  /** Relative to `lib/`, or a URI when another package declares it. */
  file: string
  /** The libraries that export it, such as `package:refraction_ui/refraction_ui.dart`. */
  libraries: string[]
  doc?: string
  deprecated?: true
  /** A class that extends `Widget`. */
  widget?: boolean
  constructors?: DartConstructor[]
  statics?: DartStatic[]
  /** The values of an enum. */
  values?: { name: string; doc?: string }[]
  /** The type an extension is on. */
  on?: string
  /** The getters and methods of an extension. */
  members?: { name: string; type: string }[]
  /** What a typedef stands for, or the type of a function or a variable. */
  type?: string
}

export interface DartPalettes {
  /** The class whose constant instances are palettes, such as `RefractionColors`. */
  class: string
  fields: { name: string; doc?: string }[]
  /** Each constant instance, such as `light`, with each colour as `#rrggbb`. */
  instances: Record<string, Record<string, string>>
}

export interface DartApi {
  schema: number
  package: string
  version: string
  declarations: DartDeclaration[]
  palettes?: DartPalettes
}

import { generateFlutterCatalog } from '../src/generate/flutter.js'
import type { DartApi, DartDeclaration, DartParam } from '../src/generate/dart-api.js'
import type { Catalog } from '../src/catalog/types.js'
import { folder } from './support.js'

export const FLUTTER = 'refraction_ui'
export const MAIN = `package:${FLUTTER}/${FLUTTER}.dart`
export const ANALYTICS = `package:${FLUTTER}/analytics.dart`

export const param = (name: string, type: string, extra: Partial<DartParam> = {}): DartParam => ({ name, type, required: false, named: true, ...extra })

export const widget = (name: string, file: string, params: DartParam[] = [], extra: Partial<DartDeclaration> = {}): DartDeclaration => ({
  name,
  kind: 'class',
  file: `src/components/${file}.dart`,
  libraries: [MAIN],
  widget: true,
  constructors: [{ name: '', params }],
  ...extra,
})

/** What the Dart tool prints for a small library, so a test says what it depends on. */
export function sampleApi(changes: Partial<DartApi> = {}): DartApi {
  const button = 'src/components/button.dart'
  const card = 'src/components/card.dart'
  const theme = 'src/theme/refraction_theme.dart'
  return {
    schema: 1,
    package: FLUTTER,
    version: '1.0.0',
    declarations: [
      widget(
        'RefractionButton',
        'button',
        [
          param('variant', 'RefractionButtonVariant', { default: 'RefractionButtonVariant.primary', doc: 'How it looks.' }),
          param('child', 'Widget', { required: true, doc: 'What it says. See [RefractionCard] and [the guide](https://example.com).' }),
          param('onPressed', 'void Function()?', { required: true }),
          param('loading', 'bool', { default: 'false', deprecated: true, doc: 'Use isLoading.' }),
        ],
        { doc: "A button of [RefractionTheme].\n\nMore words.\n\n```dart\nRefractionButton(child: Text('Save'))\n```" },
      ),
      { name: 'RefractionButtonVariant', kind: 'enum', file: button, libraries: [MAIN], values: [{ name: 'primary' }, { name: 'outline' }] },
      { name: 'showRefractionToast', kind: 'function', file: 'src/components/toast.dart', libraries: [MAIN], type: 'void Function(BuildContext)' },
      widget('RefractionCard', 'card', [param('child', 'Widget', { required: true })], {
        doc: 'A surface.',
        constructors: [
          { name: '', params: [param('child', 'Widget', { required: true })] },
          { name: 'outlined', doc: 'With a line around it.', deprecated: true, params: [] },
        ],
      }),
      widget('RefractionCardTitle', 'card', [param('text', 'String', { required: true, named: false })], { deprecated: true }),
      { name: 'CardStyle', kind: 'class', file: card, libraries: [MAIN], constructors: [{ name: 'of', params: [] }, { name: '', params: [param('radius', 'double')] }] },
      { name: 'CardShape', kind: 'class', file: card, libraries: [MAIN], constructors: [{ name: 'round', params: [param('size', 'double')] }] },
      { name: 'CardBuilder', kind: 'typedef', file: card, libraries: [MAIN], type: 'Widget Function(BuildContext)' },
      { name: 'CardMixin', kind: 'mixin', file: card, libraries: [MAIN] },
      { name: 'CardState', kind: 'class', file: card, libraries: [MAIN], widget: true, constructors: [] },
      widget('RefractionCheckbox', 'checkbox'),
      {
        name: 'RefractionDialog',
        kind: 'class',
        file: 'src/components/dialog.dart',
        libraries: [MAIN],
        doc: 'A window above the page.',
        widget: false,
        constructors: [{ name: '', params: [] }],
        statics: [
          { name: 'show', returns: 'Future<T?>', doc: 'Shows it, and gives what it was closed with.', params: [param('title', 'String'), param('context', 'BuildContext', { required: true })] },
          { name: 'closeAll', returns: 'void', deprecated: true, params: [] },
        ],
      },
      // A class with helpers that show nothing is not a component.
      { name: 'Format', kind: 'class', file: 'src/components/format.dart', libraries: [MAIN], widget: false, constructors: [{ name: '', params: [] }], statics: [{ name: 'date', returns: 'String', params: [param('value', 'DateTime', { required: true, named: false })] }] },
      widget('RefractionInput', 'input', [param('label', 'String?')]),
      widget('RefractionDatePicker', 'date_picker'),
      widget('Sparkline', 'charts'),
      widget('AreaChart', 'charts'),
      { name: 'RefractionTheme', kind: 'class', file: theme, libraries: [MAIN], widget: true, constructors: [{ name: '', params: [param('data', 'RefractionThemeData', { required: true })] }], statics: [{ name: 'of', returns: 'RefractionThemeData', doc: 'The theme above this place.', params: [param('context', 'BuildContext', { required: true, named: false })] }] },
      { name: 'RefractionThemeData', kind: 'class', file: 'src/theme/refraction_theme_data.dart', libraries: [MAIN], constructors: [{ name: 'light', params: [] }] },
      { name: 'RefractionColors', kind: 'class', file: 'src/theme/refraction_colors.dart', libraries: [MAIN], constructors: [{ name: '', params: [] }] },
      { name: 'RefractionThemeExtension', kind: 'extension', file: theme, libraries: [MAIN], on: 'BuildContext', members: [{ name: 'refractionTheme', type: 'RefractionThemeData' }, { name: 'refractionColors', type: 'RefractionColors' }] },
      { name: 'Words', kind: 'extension', file: 'src/words.dart', libraries: [MAIN], on: 'String' },
      { name: 'Tracker', kind: 'class', file: 'src/analytics/tracker.dart', libraries: [ANALYTICS], constructors: [{ name: '', params: [] }] },
      // Two libraries may each export a class of their own under one name.
      { name: 'Shared', kind: 'class', file: 'src/analytics/shared.dart', libraries: [ANALYTICS] },
      { name: 'Shared', kind: 'class', file: 'src/shared.dart', libraries: [MAIN] },
      { name: 'Uint8List', kind: 'class', file: 'dart:typed_data', libraries: [MAIN] },
      { name: 'refractionVersion', kind: 'variable', file: 'refraction_ui.dart', libraries: [MAIN], type: 'String' },
    ],
    palettes: {
      class: 'RefractionColors',
      fields: [{ name: 'primary', doc: 'The main colour.\n\nMore.' }, { name: 'primaryForeground' }, { name: 'border' }, { name: 'unset' }],
      instances: {
        light: { primary: '#000000', primaryForeground: '#ffffff', border: '#e5e5e5' },
        dark: { primary: '#ffffff', primaryForeground: '#000000', border: '#e5e5e5' },
      },
    },
    ...changes,
  }
}

/** The stories that file `button` and `card` under a category. */
export const docs = () => folder({ 'button/button.stories.tsx': `const meta = { title: 'Inputs/Button' }`, 'card/card.stories.tsx': `const meta = { title: 'Data Display/Card' }` })

export function flutterCatalog(changes: Partial<Catalog> = {}): Catalog {
  return { ...generateFlutterCatalog({ api: sampleApi(), docsDir: docs() }), ...changes }
}

export const PUBSPEC = `name: app\nenvironment:\n  sdk: ^3.10.0\ndependencies:\n  flutter:\n    sdk: flutter\n  ${FLUTTER}: ^1.0.0\n`
export const APP = `import 'package:flutter/material.dart';\nimport '${MAIN}';\n\nvoid main() {\n  runApp(RefractionTheme(data: RefractionThemeData.light(), child: const App()));\n}\n`

/** The library as `pub get` leaves it: in a cache outside the app, with the app's package config pointing at it. */
export function resolved(catalog: Catalog | string | null = flutterCatalog()): Record<string, string | object> {
  // Before `pub get` there is nothing resolved at all.
  if (catalog === null) return {}
  const version = typeof catalog === 'string' ? catalog : catalog.version
  const cache = folder({ 'pubspec.yaml': `name: ${FLUTTER}\nversion: ${version}\n`, ...(typeof catalog === 'string' ? {} : { 'cli/catalog.json': catalog }) })
  return {
    '.dart_tool/package_config.json': { configVersion: 2, packages: [{ name: 'flutter', rootUri: 'file:///sdk/flutter' }, { name: FLUTTER, rootUri: `file://${cache}`, packageUri: 'lib/' }], generatorVersion: '3.13.3', flutterVersion: '3.47.4' },
  }
}

/** A Flutter app that is set up, with these files added or changed. A version alone is a copy without a catalogue, and `null` is an app before `pub get`. */
export function flutterApp(files: Record<string, string | object> = {}, catalog: Catalog | string | null = flutterCatalog()): string {
  return folder({ 'pubspec.yaml': PUBSPEC, 'lib/main.dart': APP, ...resolved(catalog), ...files })
}

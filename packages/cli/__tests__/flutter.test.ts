import { existsSync, readdirSync, readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { gzipSync } from 'node:zlib'
import { describe, expect, it } from 'vitest'
import { checkDartFile } from '../src/check/dart.js'
import { generateFlutterCatalog } from '../src/generate/flutter.js'
import { declaredSource, findPackageConfig, findPubInstalled, readPubspec } from '../src/project/pub.js'
import { scanDart } from '../src/source/dart.js'
import { ANALYTICS, APP, docs, FLUTTER, flutterApp, flutterCatalog, MAIN, param, PUBSPEC, resolved, sampleApi } from './flutter-support.js'
import { assets, folder, git, installed, noNetwork, refraction, sampleCatalog, tar, type Ran } from './support.js'

/** The command as the Flutter package has it. */
const flutter = (args: string[], cwd: string, io = {}) => refraction(args, { cwd, assetsDir: assets(flutterCatalog()), io })

describe('scanDart', () => {
  it('reads the imports of a file', () => {
    const { imports } = scanDart(
      [
        `import '${MAIN}';`,
        `import '${MAIN}' show RefractionButton, RefractionCard hide Nope;`,
        `import "package:flutter/material.dart" as m;`,
        `  export 'src/thing.dart'\n    show Thing;`,
        `// import 'package:commented/out.dart';`,
        `const text = "import 'package:in/a_string.dart';";`,
      ].join('\n'),
    )
    expect(imports).toEqual([
      { source: MAIN, name: '*', local: '*', line: 1, typeOnly: false },
      { source: MAIN, name: 'RefractionButton', local: 'RefractionButton', line: 2, typeOnly: false },
      { source: MAIN, name: 'RefractionCard', local: 'RefractionCard', line: 2, typeOnly: false },
      { source: 'package:flutter/material.dart', name: '*', local: 'm', line: 3, typeOnly: false },
      { source: 'src/thing.dart', name: 'Thing', local: 'Thing', line: 4, typeOnly: false },
    ])
  })

  it('finds what is made, and where', () => {
    const { calls, classes } = scanDart(
      [
        'class MyCard extends StatelessWidget {',
        '  const MyCard({super.key});',
        "  Widget build(BuildContext context) => m.ElevatedButton(onPressed: () {}, child: const Text('a'));",
        '}',
        'abstract final class _Hidden<T> {}',
        'final list = List<Widget>.filled(2, const SizedBox());',
        'mixin class Both {}',
      ].join('\n'),
    )
    expect(calls).toEqual([
      { name: 'MyCard', line: 2, column: 9 },
      { name: 'ElevatedButton', line: 3, column: 43 },
      { name: 'Text', line: 3, column: 89 },
      { name: 'List', line: 6, column: 14 },
      { name: 'SizedBox', line: 6, column: 43 },
    ])
    expect(classes).toEqual([
      { name: 'MyCard', line: 1, column: 7, exported: true },
      { name: '_Hidden', line: 5, column: 22, exported: false },
      { name: 'Both', line: 7, column: 13, exported: true },
    ])
  })

  it('reads no code in a comment or in a string', () => {
    const source = [
      '// ElevatedButton( and Color(0xFF000000)',
      '/* outer /* inner */ TextField( */',
      `const a = 'TextField( \${ElevatedButton(child: Text("}"), on: {'x': 1})} Colors.red';`,
      `final raw = r'\${Switch(' + r"Checkbox(";`,
      `final long = '''\nCheckbox(\n''';`,
      `final escaped = 'it\\'s a Slider(';`,
      `final driver = 'not raw: \${Radio()}';`,
      `final open = 'never closed`,
      'Dialog();',
      '/* never closed Tooltip(',
    ].join('\n')
    const { calls, colors, names } = scanDart(source)
    expect(calls.map(({ name }) => name)).toEqual(['Dialog'])
    expect(colors).toEqual([])
    expect(names.has('Checkbox')).toBe(false)
    expect(scanDart(`final a = '''never closed Switch(`).calls).toEqual([])
    expect(scanDart("final a = '${never {closed Switch(").calls).toEqual([])
    expect(scanDart("r'${Switch(' // Slider(").calls).toEqual([])
  })

  it('finds each colour that is written into the code', () => {
    const line = 'final a = const Color(0xFF112233), b = Color.fromARGB(255, 1, 2, 3), c = Colors.grey.shade200, d = Colors.transparent, e = CupertinoColors.systemBlue, f = Colors.grey[200], g = theme.Color(0xFF000000), h = Color.fromRGBO(1, 2,\n 3, 0.5);'
    expect(scanDart(line).colors).toEqual([
      { text: 'Color(0xFF112233)', line: 1, column: 17 },
      { text: 'Color.fromARGB(255, 1, 2, 3)', line: 1, column: 40 },
      { text: 'Colors.grey.shade200', line: 1, column: 74 },
      { text: 'CupertinoColors.systemBlue', line: 1, column: 124 },
      { text: 'Colors.grey[200]', line: 1, column: 156 },
      { text: 'Color.fromRGBO(1, 2, 3, 0.5)', line: 1, column: 207 },
    ])
    // The file that builds a palette is where the fixed colours belong.
    expect(scanDart(`const mine = RefractionColors(primary: Color(0xFF112233));`).colors).toEqual([])
    expect(scanDart(`final mine = RefractionThemeData(colors: x, y: Colors.red);`).colors).toEqual([])
  })
})

describe('generateFlutterCatalog', () => {
  const catalog = flutterCatalog()
  const component = (id: string) => catalog.components.find((candidate) => candidate.id === id)!

  it('makes a component of each file that exports a widget', () => {
    expect(catalog).toMatchObject({ schema: 1, package: FLUTTER, version: '1.0.0', framework: 'flutter', typeExports: {} })
    expect(catalog.components.map(({ id }) => id)).toEqual(['button', 'card', 'charts', 'checkbox', 'date-picker', 'dialog', 'input', 'theme'])
    expect(component('button')).toMatchObject({
      title: 'Button',
      category: 'Inputs',
      summary: 'A button of RefractionTheme.',
      docsUrl: `https://pub.dev/documentation/${FLUTTER}/1.0.0/${FLUTTER}/RefractionButton-class.html`,
      usage: ["RefractionButton(child: Text('Save'))"],
      examples: [],
      types: [{ name: 'RefractionButtonVariant', definition: 'enum { primary, outline }' }],
    })
    expect(component('date-picker')).toMatchObject({ title: 'Date Picker', category: 'Other', summary: '', usage: [] })
    // Without a widget named after the file, the first by name stands for it.
    expect(component('charts').parts.map(({ name }) => name)).toEqual(['AreaChart', 'Sparkline'])
  })

  it('gives every way to make a widget, with what has to be given first', () => {
    expect(component('button').parts).toEqual([
      {
        name: 'RefractionButton',
        from: MAIN,
        description: 'A button of RefractionTheme.',
        props: [
          { name: 'child', type: 'Widget', required: true, description: 'What it says. See RefractionCard and [the guide](https://example.com).' },
          { name: 'onPressed', type: 'void Function()?', required: true },
          { name: 'variant', type: 'RefractionButtonVariant', required: false, default: 'RefractionButtonVariant.primary', description: 'How it looks.' },
          { name: 'loading', type: 'bool', required: false, default: 'false', description: 'Deprecated: Use isLoading.' },
        ],
      },
    ])
    expect(component('card').parts).toEqual([
      { name: 'RefractionCard', from: MAIN, description: 'A surface.', props: [{ name: 'child', type: 'Widget', required: true }] },
      { name: 'RefractionCard.outlined', from: MAIN, description: 'Deprecated: With a line around it.', props: [] },
      { name: 'RefractionCardTitle', from: MAIN, description: 'Deprecated.', props: [{ name: 'text', type: 'String', required: true, positional: true }] },
    ])
    expect(component('card').types).toEqual([
      { name: 'CardBuilder', definition: 'Widget Function(BuildContext)' },
      { name: 'CardShape', members: [{ name: 'size', type: 'double', required: false }] },
      { name: 'CardStyle', members: [{ name: 'radius', type: 'double', required: false }] },
    ])
  })

  it('makes a component of what is called and not built', () => {
    expect(component('dialog')).toMatchObject({ summary: 'A window above the page.', types: [] })
    expect(component('dialog').parts).toEqual([
      {
        name: 'RefractionDialog.show',
        from: MAIN,
        description: 'Shows it, and gives what it was closed with.',
        returns: 'Future<T?>',
        props: [{ name: 'context', type: 'BuildContext', required: true }, { name: 'title', type: 'String', required: false }],
      },
      { name: 'RefractionDialog.closeAll', from: MAIN, description: 'Deprecated.', returns: 'void', props: [] },
    ])
    expect(component('theme').parts.map(({ name, returns }) => [name, returns])).toEqual([['RefractionTheme', undefined], ['RefractionTheme.of', 'RefractionThemeData']])
    expect(catalog.components.some(({ id }) => id === 'format')).toBe(false)
  })

  it('makes a component of what gives back a handle that closes it', () => {
    const show = { name: 'show', returns: 'RefractionToastHandle', params: [param('context', 'BuildContext', { required: true })] }
    const toast = { name: 'RefractionToast', kind: 'class' as const, file: 'src/components/toast.dart', libraries: [MAIN], widget: false, statics: [show] }
    const api = sampleApi()
    const catalog = generateFlutterCatalog({ api: { ...api, declarations: [...api.declarations, toast] }, docsDir: docs() })
    expect(catalog.components.find(({ id }) => id === 'toast')?.parts).toMatchObject([{ name: 'RefractionToast.show', returns: 'RefractionToastHandle' }])
  })

  it('does not take what looks something up for a component', () => {
    const context = param('context', 'BuildContext', { required: true, named: false })
    const statics = [{ name: 'resolve', returns: 'RefractionButtonStyle', params: [context] }]
    const style = { name: 'RefractionButtonStyle', kind: 'class' as const, file: 'src/components/button.dart', libraries: [MAIN], widget: false, constructors: [{ name: '', params: [param('gap', 'double?')] }], statics }
    const { components } = generateFlutterCatalog({ api: { ...sampleApi(), declarations: [...sampleApi().declarations, style] }, docsDir: docs() })
    const { parts, types } = components.find(({ id }) => id === 'button')!
    expect(parts.map(({ name }) => name)).toEqual(['RefractionButton'])
    expect(types).toContainEqual({ name: 'RefractionButtonStyle', members: [{ name: 'gap', type: 'double?', required: false }] })
  })

  it('says which library exports each name', () => {
    expect(catalog.exports).toMatchObject({ RefractionButton: [MAIN], showRefractionToast: [MAIN], Tracker: [ANALYTICS], Shared: [ANALYTICS, MAIN], Uint8List: [MAIN] })
  })

  it('reads the colours of the palette, and how code reads each', () => {
    expect(catalog.tokens).toEqual([
      { name: 'primary', light: '#000000', dark: '#ffffff', use: 'context.refractionColors.primary', description: 'The main colour.' },
      { name: 'primaryForeground', light: '#ffffff', dark: '#000000', use: 'context.refractionColors.primaryForeground' },
      { name: 'border', light: '#e5e5e5', use: 'context.refractionColors.border' },
    ])
    const { palettes, declarations } = sampleApi()
    const make = (changes: object) => generateFlutterCatalog({ api: sampleApi(changes), docsDir: docs() })
    expect(make({ palettes: undefined }).tokens).toEqual([])
    expect(make({ palettes: { ...palettes!, instances: { minimal: {} } } }).tokens).toEqual([])
    expect(make({ palettes: { ...palettes!, instances: { light: { border: '#000000' } } } }).tokens).toEqual([{ name: 'border', light: '#000000', use: 'context.refractionColors.border' }])
    expect(make({ declarations: declarations.filter(({ kind }) => kind !== 'extension') }).tokens[2]).toEqual({ name: 'border', light: '#e5e5e5' })
  })

  it('refuses a description it would misread', () => {
    expect(() => generateFlutterCatalog({ api: sampleApi({ schema: 2 }), docsDir: docs() })).toThrow('The Dart tool printed schema 2, and this reads 1.')
  })
})

describe('checkDartFile', () => {
  const catalog = flutterCatalog()
  const found = (source: string) => checkDartFile(scanDart(source), catalog).map(({ rule, line, message }) => `${line} ${rule}: ${message}`)

  it('accepts what the library exports', () => {
    expect(found(`import '${MAIN}';\nimport '${MAIN}' show RefractionButton;\nimport '${ANALYTICS}' show Tracker;\nimport 'package:flutter/material.dart' show Nope;`)).toEqual([])
  })

  it('names the library to import in place of a file inside the package', () => {
    expect(found(`import 'package:${FLUTTER}/src/components/button.dart';`)).toEqual([`1 private-package: 'package:${FLUTTER}/src/components/button.dart' is a file inside ${FLUTTER}, which may move in any release. Import '${MAIN}'.`])
    expect(found(`import 'package:${FLUTTER}/src/analytics/tracker.dart' show Tracker, Shared;`)).toEqual([`1 private-package: 'package:${FLUTTER}/src/analytics/tracker.dart' is a file inside ${FLUTTER}, which may move in any release. Import '${ANALYTICS}'.`])
    expect(found(`import 'package:${FLUTTER}/src/x.dart' show Unknown;`)[0]).toContain(`Import '${MAIN}'.`)
    // A package whose library is not named after it: the first one it has stands for it.
    const other = checkDartFile(scanDart(`import 'package:${FLUTTER}/src/x.dart';`), { ...catalog, exports: { Tracker: [ANALYTICS] } })
    expect(other[0].message).toContain(`Import '${ANALYTICS}'.`)
  })

  it('reports a library and a name the installed version does not have', () => {
    expect(found(`import 'package:${FLUTTER}/nope.dart';\nimport 'package:${FLUTTER}/gone.dart' show A, B;`)).toEqual([
      `1 unknown-export: ${FLUTTER} 1.0.0 has no library 'package:${FLUTTER}/nope.dart'. Import '${MAIN}'.`,
      `2 unknown-export: ${FLUTTER} 1.0.0 has no library 'package:${FLUTTER}/gone.dart'. Import '${MAIN}'.`,
    ])
    expect(found(`import '${MAIN}' show RefractionButon, Tracker, Zzzzzzzz;`)).toEqual([
      `1 unknown-export: '${MAIN}' 1.0.0 does not export RefractionButon. Did you mean RefractionButton?`,
      `1 unknown-export: '${MAIN}' 1.0.0 does not export Tracker. Import it from '${ANALYTICS}'.`,
      `1 unknown-export: '${MAIN}' 1.0.0 does not export Zzzzzzzz. Look for another with \`refraction search\`.`,
    ])
  })

  it('reports a Material widget only when this version has one for it', () => {
    expect(found('final a = ElevatedButton(onPressed: null, child: b);\nfinal c = TextField();\nfinal d = Slider(value: 1);\nfinal e = AlertDialog();')).toEqual([
      '1 raw-control: ElevatedButton is a plain Flutter widget. Use RefractionButton.',
      '2 raw-control: TextField is a plain Flutter widget. Use RefractionInput.',
      // The library's dialog is a class that is called, and it still stands in for Material's.
      '4 raw-control: AlertDialog is a plain Flutter widget. Use RefractionDialog.',
    ])
    expect(checkDartFile(scanDart('ElevatedButton()'), catalog)[0]).toMatchObject({ severity: 'warning', use: 'RefractionButton', column: 1 })
  })

  it('reports a class that takes a name of the library, and a fixed colour', () => {
    expect(found('class RefractionCard extends StatelessWidget {}\nclass _RefractionCard {}\nclass Mine {}\nfinal a = Colors.red;')).toEqual([
      "1 shadowed-component: RefractionCard has the same name as Refraction's. Use that one, or rename this if it does something else.",
      '4 raw-color: Colors.red is a fixed colour. Use a token, listed by `refraction tokens`.',
    ])
  })

  it('leaves out what a comment says to ignore', () => {
    expect(found('// refraction-ignore-next-line raw-color the brand mark keeps its colour\nfinal a = Colors.red;\nfinal b = Colors.blue;')).toEqual(['3 raw-color: Colors.blue is a fixed colour. Use a token, listed by `refraction tokens`.'])
    expect(found('// refraction-ignore-file raw-color, raw-control\nfinal a = Colors.red;\nfinal b = Switch();\nclass RefractionCard {}')).toHaveLength(1)
  })
})

describe('a Dart project', () => {
  it('is read from its pubspec', () => {
    const dir = folder({ 'pubspec.yaml': `dependencies:\n  a: ^1.0.0\n  b:\n  c:\n    path: ../c\n  d:\n    git: https://example.com/d.git\n  e:\n    version: ^2.0.0\n  f:\n    sdk: flutter\ndev_dependencies:\n  g: any\n  i: ^1.0.0\ndependency_overrides:\n  i:\n    path: ../i\n`, 'empty/pubspec.yaml': '', 'broken/pubspec.yaml': 'a: [' })
    const pubspec = readPubspec(dir)!
    expect(['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i'].map((name) => declaredSource(pubspec, name))).toEqual(['^1.0.0', 'any', 'path ../c', 'git', '^2.0.0', 'any', 'any', undefined, 'path ../i'])
    expect(readPubspec(join(dir, 'empty'))).toEqual({})
    expect(readPubspec(join(dir, 'nowhere'))).toBeUndefined()
    expect(() => readPubspec(join(dir, 'broken'))).toThrow('pubspec.yaml is not valid YAML')
  })

  it('finds the copy of the library that pub resolved', () => {
    const app = flutterApp({ 'lib/pages/a.dart': '' })
    expect(findPubInstalled(join(app, 'lib/pages'), FLUTTER)).toMatchObject({ name: FLUTTER, version: '1.0.0' })
    expect(findPubInstalled(app, 'flutter')).toBeUndefined()
    expect(findPubInstalled(app, 'nope')).toBeUndefined()
    expect(findPubInstalled(folder({ 'pubspec.yaml': PUBSPEC }), FLUTTER)).toBeUndefined()
    expect(findPackageConfig(folder())).toBeUndefined()
    // A path dependency is written relative to the folder of the file.
    const local = folder({ 'app/pubspec.yaml': PUBSPEC, 'ui/pubspec.yaml': `name: ${FLUTTER}\nversion: 3.0.0-dev.1`, 'app/.dart_tool/package_config.json': { packages: [{ name: FLUTTER, rootUri: '../../ui' }] } })
    expect(findPubInstalled(join(local, 'app'), FLUTTER)).toMatchObject({ version: '3.0.0-dev.1', dir: join(local, 'ui') })
  })

  it('is resolved at the root of its workspace', () => {
    const { '.dart_tool/package_config.json': config } = resolved()
    const root = folder({ 'pubspec.yaml': 'name: all\nworkspace:\n  - apps/one', '.dart_tool/package_config.json': config, 'apps/one/pubspec.yaml': `${PUBSPEC}resolution: workspace\n`, 'apps/one/lib/main.dart': APP })
    expect(findPubInstalled(join(root, 'apps/one'), FLUTTER)).toMatchObject({ version: '1.0.0' })
  })
})

describe('the commands in a Flutter app', () => {
  it('look a widget up in the installed version', async () => {
    const app = flutterApp()
    const list = await flutter(['list'], app)
    expect(list.out).toContain(`${FLUTTER} 1.0.0: 8 components`)
    expect(list.out).toContain('Inputs\n  button')
    expect((await flutter(['search', 'surface'], app)).out).toContain('card')
    const { out } = await flutter(['show', 'card'], app)
    expect(out).toContain(`import '${MAIN}';`)
    expect(out).not.toContain('import {')
    expect(out).toContain('RefractionCard.outlined: Deprecated: With a line around it.')
    expect(out).toContain('RefractionCardTitle: Deprecated.\n')
    expect(out).toContain('  text: String  (given by place, without its name)')
    expect(out).toContain('type CardBuilder = Widget Function(BuildContext)')
    expect((await flutter(['show', 'RefractionButton'], app)).out).toContain('  variant?: RefractionButtonVariant = RefractionButtonVariant.primary')
    const dialog = await flutter(['show', 'RefractionDialog'], app)
    expect(dialog.out).toContain('RefractionDialog.show(…) gives Future<T?>: Shows it, and gives what it was closed with.\n  context: BuildContext\n  title?: String')
    expect((await flutter(['show', 'refractiondialog.show'], app)).out).toBe(dialog.out)
    expect(dialog.out).toContain('In React: Dialog\n')
  })

  it('reads the version the app resolved, whichever copy of the command was started', async () => {
    const newer = flutterCatalog({ version: '2.0.0' })
    expect((await flutter(['list'], flutterApp({}, newer))).out).toContain(`${FLUTTER} 2.0.0: 8 components`)
    // The command of a web package, started in a Flutter app.
    expect((await refraction(['list'], { cwd: flutterApp() })).out).toContain(`${FLUTTER} 1.0.0: 8 components`)
    const unresolved = await refraction(['list'], { cwd: flutterApp({}, null) })
    expect(unresolved).toMatchObject({ code: 2, err: `error: ${FLUTTER} is declared here and is not installed.\nRun \`flutter pub get\`.` })
    const old = await refraction(['list'], { cwd: flutterApp({}, '0.9.0') })
    expect(old.err).toContain(`${FLUTTER} 0.9.0 is installed here and came without a catalogue.`)
    // And the Flutter package's command, started in a web app.
    const web = folder({ 'package.json': { name: 'web', dependencies: { '@refraction-ui/react': '^2.0.0' } } })
    expect((await flutter(['list'], web)).err).toBe('error: @refraction-ui/react is declared here and is not installed.\nInstall the packages of this project.')
    expect((await flutter(['list'], folder({ 'package.json': { name: 'web', dependencies: { '@refraction-ui/react': '^2.0.0' } }, ...installed(sampleCatalog()) }))).out).toContain('@refraction-ui/react 2.0.0: 6 components')
    expect((await flutter(['list'], folder({ 'package.json': { name: 'web', dependencies: { '@refraction-ui/react': '^2.0.0' } }, ...installed('1.0.0') }))).err).toContain('came without a catalogue')
    // An older copy of the library with no catalogue: this command's own is the nearest there is.
    expect((await flutter(['list'], flutterApp({}, '0.9.0'))).out).toContain(`${FLUTTER} 0.9.0 is installed here and has no catalogue this CLI can read.`)
  })

  it('print the colours as Dart reads them', async () => {
    const app = flutterApp()
    expect((await flutter(['tokens'], app)).out).toBe('Colours\n  primary, primaryForeground, border\n\nRead a colour as context.refractionColors.<name>. `refraction tokens <word>` shows the values.')
    const { out } = await flutter(['tokens', 'FOREGROUND'], app)
    expect(out).toContain('primaryForeground  #ffffff  #000000  context.refractionColors.primaryForeground')
    expect((await flutter(['tokens', 'border'], app)).out).toContain('border  #e5e5e5  (same)  context.refractionColors.border')
  })

  it('check Dart files, and leave out tests and generated files', async () => {
    const files = {
      'lib/page.dart': `import '${MAIN}';\nfinal a = ElevatedButton(onPressed: null, child: b);\nfinal c = Colors.red;\n`,
      'lib/bad.dart': `import 'package:${FLUTTER}/src/components/button.dart';\n`,
      'lib/model.g.dart': 'final a = Colors.red;',
      'lib/model.freezed.dart': 'final a = Colors.red;',
      'lib/notes.txt': 'Colors.red',
      'test/page_test.dart': 'final a = Colors.red;',
      'integration_test/app.dart': 'final a = Colors.red;',
      'lib/smoke_test.dart': 'final a = Colors.red;',
    }
    const ran = await flutter(['check'], flutterApp(files))
    expect(ran.code).toBe(1)
    expect(ran.out).toContain('lib/bad.dart:1:1 error private-package')
    expect(ran.out).toContain('lib/page.dart:2:11 warning raw-control: ElevatedButton is a plain Flutter widget. Use RefractionButton.')
    expect(ran.out).toContain('lib/page.dart:3:11 warning raw-color: Colors.red is a fixed colour.')
    expect((await flutter(['check', '--json'], flutterApp(files))).json).toMatchObject({ files: 3, errors: 1, warnings: 2 })
  })

  it('take their settings from the pubspec', async () => {
    const settings = `${PUBSPEC}refraction:\n  check:\n    ignore: [lib/old]\n    off: [raw-color]\n`
    const app = flutterApp({ 'pubspec.yaml': settings, 'lib/old/a.dart': 'final a = Switch();', 'lib/a.dart': 'final a = Colors.red;\nfinal b = Checkbox();' })
    expect((await flutter(['check', '--json'], app)).json).toMatchObject({ files: 2, errors: 0, warnings: 1 })
    const broken = flutterApp({ 'pubspec.yaml': `${PUBSPEC}refraction:\n  check:\n    off: raw-color\n` })
    expect((await flutter(['check'], broken)).err).toContain('refraction.check.off in package.json or pubspec.yaml must be a list of names.')
  })

  it('check only the lines a branch changed', async () => {
    const app = flutterApp({ '.gitignore': '.dart_tool/\n', 'lib/a.dart': 'final a = Colors.red;\n' })
    git(app, 'init', '-q', '-b', 'main')
    git(app, 'add', '.')
    git(app, 'commit', '-q', '-m', 'first')
    git(app, 'checkout', '-q', '-b', 'work')
    writeFileSync(join(app, 'lib/a.dart'), 'final a = Colors.red;\nfinal b = Colors.blue;\n')
    git(app, 'commit', '-q', '-am', 'second')
    const { out } = await flutter(['check', '--since', 'main'], app)
    expect(out).toContain('lib/a.dart:2:11 warning raw-color: Colors.blue')
    expect(out).not.toContain('Colors.red')
  })

  it('say what the app uses from the library', async () => {
    const app = flutterApp({
      'lib/a.dart': `import '${MAIN}';\nfinal a = RefractionButton(variant: RefractionButtonVariant.outline, child: x, onPressed: null);`,
      'lib/b.dart': `import 'package:flutter/material.dart';\n// RefractionCard is only named here, and ${FLUTTER} is not imported.\nfinal a = RefractionCard;`,
    })
    const { json } = await flutter(['describe', '--json'], app)
    expect(json.projects[0]).toMatchObject({ name: 'app', library: FLUTTER, version: '1.0.0' })
    expect(json.projects[0].uses).toEqual([
      { name: 'RefractionButton', files: ['lib/a.dart'] },
      { name: 'RefractionButtonVariant', files: ['lib/a.dart'] },
      { name: 'RefractionTheme', files: ['lib/main.dart'] },
      { name: 'RefractionThemeData', files: ['lib/main.dart'] },
    ])
    // Without a catalogue nothing says which names are the library's.
    expect((await refraction(['describe', '--json'], { cwd: flutterApp({}, '0.9.0') })).json.projects[0]).toMatchObject({ version: '0.9.0', uses: [] })
    expect((await flutter(['describe'], folder({ 'pubspec.yaml': 'name: plain' }))).out).toBe('plain (.): does not use Refraction')
  })

  it('do not hide a catalogue that is broken', async () => {
    const app = flutterApp({}, flutterCatalog({ version: '2.0.0' }))
    writeFileSync(join(findPubInstalled(app, FLUTTER)!.dir, 'cli/catalog.json'), '{')
    await expect(flutter(['describe'], app)).rejects.toThrow(SyntaxError)
    await expect(flutter(['doctor', '--offline'], app)).rejects.toThrow(SyntaxError)
  })

  it('print what is installed', async () => {
    const app = flutterApp()
    expect((await flutter(['info', '--json'], app)).json).toMatchObject({ catalogue: `${FLUTTER} 1.0.0`, project: app, 'package-manager': 'pub', [FLUTTER]: '1.0.0', flutter: '3.47.4', dart: '3.13.3' })
    expect((await flutter(['info', 'react'], app)).err).toContain('The fields are cli,')
    expect((await flutter(['info', '--json'], folder({ 'pubspec.yaml': PUBSPEC }))).json).toMatchObject({ [FLUTTER]: 'not installed', flutter: 'unknown', dart: 'unknown' })
    // A folder with both files is a Dart package when its pubspec is the one that asks for Refraction.
    expect((await flutter(['info', 'package-manager'], flutterApp({ 'package.json': { name: 'tools' } }))).out).toBe('pub')
    expect((await flutter(['info', 'package-manager'], folder({ 'pubspec.yaml': 'name: plain', 'package.json': { name: 'web' }, 'yarn.lock': '' }))).out).toBe('yarn')
    expect((await flutter(['info', 'package-manager'], folder({ 'pubspec.yaml': 'name: plain' }))).out).toBe('pub')
  })
})

describe('refraction doctor in a Flutter app', () => {
  type Found = { name: string; status: string; message: string; fix?: string }
  const doctor = (cwd: string, io = {}) => flutter(['doctor', '--json'], cwd, io)
  const checks = ({ json }: Ran): Record<string, Found> => Object.fromEntries(json.projects[0].checks.map((check: Found) => [check.name, check]))
  const pubDev = (version: string) => ({ fetch: (async () => Response.json({ name: FLUTTER, latest: { version, archive_url: '' } })) as unknown as typeof fetch })

  it('finds nothing wrong with an app that is set up', async () => {
    const asked: string[] = []
    const fetch = (async (url: string) => (asked.push(String(url)), Response.json({ latest: { version: '1.0.0', archive_url: '' } }))) as unknown as typeof globalThis.fetch
    const ran = await doctor(flutterApp(), { fetch })
    expect(ran.code).toBe(0)
    expect(asked).toEqual([`https://pub.dev/api/packages/${FLUTTER}`])
    expect(checks(ran)).toMatchObject({
      library: { status: 'ok', message: `${FLUTTER} 1.0.0 is installed.` },
      latest: { status: 'ok' },
      theme: { status: 'ok', message: 'The app is wrapped in RefractionTheme.' },
      imports: { status: 'ok' },
    })
    expect(checks(await doctor(flutterApp(), pubDev('1.2.0'))).latest).toMatchObject({ status: 'info', message: '1.2.0 is out.', fix: 'refraction update' })
    expect((await flutter(['doctor', '--offline'], flutterApp(), { fetch: noNetwork })).out).toContain('No problems found.')
  })

  it('says how to install what is missing', async () => {
    expect(checks(await doctor(folder({ 'pubspec.yaml': 'name: app' }))).library).toMatchObject({ status: 'fail', fix: `flutter pub add ${FLUTTER}` })
    expect(checks(await doctor(flutterApp({}, null))).library).toMatchObject({ status: 'fail', message: `${FLUTTER} is declared but not installed.`, fix: 'flutter pub get' })
  })

  it('says where a copy that is not from pub.dev comes from', async () => {
    const pubspec = PUBSPEC.replace(`${FLUTTER}: ^1.0.0`, `${FLUTTER}:\n    path: ../ui`)
    expect(checks(await doctor(flutterApp({ 'pubspec.yaml': pubspec }), pubDev('1.0.0'))).library.message).toBe(`${FLUTTER} 1.0.0 is installed, from path ../ui.`)
  })

  it('fails an app that starts without the theme', async () => {
    const bare = `import 'package:flutter/material.dart';\nvoid main() => runApp(const App());\n`
    const { theme } = checks(await doctor(flutterApp({ 'lib/main.dart': bare }), pubDev('1.0.0')))
    expect(theme).toMatchObject({ status: 'fail', message: 'Nothing here makes a RefractionTheme, and every Refraction widget looks for one above it.' })
    expect(theme.fix).toContain('runApp(RefractionThemeProvider(light: RefractionThemeData.light(), dark: RefractionThemeData.dark(), child: const MyApp()))')
    const following = bare.replace('const App()', 'RefractionThemeProvider(light: RefractionThemeData.light(), dark: RefractionThemeData.dark(), child: const App())')
    expect(checks(await doctor(flutterApp({ 'lib/main.dart': following }), pubDev('1.0.0'))).theme).toMatchObject({ status: 'ok' })
    // A package of widgets leaves the theme to the app that uses it, and a mention is not a theme.
    const widgets = flutterApp({ 'lib/main.dart': `import '${MAIN}';\n// RefractionTheme is given by the app.\nfinal a = 1;` })
    expect(checks(await doctor(widgets, pubDev('1.0.0'))).theme).toMatchObject({ status: 'info' })
  })

  it('reports an import this version does not have', async () => {
    const app = flutterApp({ 'lib/a.dart': `import 'package:${FLUTTER}/src/components/button.dart';\nimport '${MAIN}' show Nope;`, 'lib/b.dart': 'final a = Colors.red;' })
    const ran = await doctor(app, pubDev('1.0.0'))
    expect(ran.code).toBe(1)
    expect(checks(ran).imports).toMatchObject({ status: 'fail' })
    expect(checks(ran).imports.message).toContain('lib/a.dart:1')
  })

  it('still checks the theme when the installed copy has no catalogue', async () => {
    const found = checks(await refraction(['doctor', '--json'], { cwd: flutterApp({}, '0.9.0') }))
    expect(found.catalogue).toMatchObject({ status: 'warn', message: `${FLUTTER} 0.9.0 is installed here and came without a catalogue.` })
    expect(found.theme).toMatchObject({ status: 'ok' })
    expect(found.imports).toBeUndefined()
    // The Flutter package's own command reads an older copy with its own catalogue, and says so.
    expect(checks(await doctor(flutterApp({}, '0.9.0'), pubDev('1.0.0'))).catalogue).toMatchObject({ status: 'info', fix: 'refraction update' })
  })
})

describe('refraction update in a Flutter app', () => {
  const next = () => {
    const catalog = flutterCatalog({ version: '2.0.0' })
    const button = catalog.components.find(({ id }) => id === 'button')!
    button.parts[0].props = [...button.parts[0].props.filter(({ name }) => name !== 'loading'), { name: 'size', type: 'double', required: false }]
    catalog.components.push({ ...catalog.components[0], id: 'sparkle', parts: [{ name: 'Sparkle', from: MAIN, props: [] }] })
    return catalog
  }
  /** pub.dev's two answers: what the latest version is, and its archive, whose files are at its top. */
  const pubDev = (version: string, files: Record<string, string> = {}, asked: string[] = []) =>
    (async (url: string) => {
      asked.push(String(url))
      if (String(url).endsWith('.tar.gz')) return new Response(gzipSync(tar(files)))
      const found = { version, archive_url: 'https://pub.test/archive.tar.gz' }
      return Response.json(String(url).includes('/versions/') ? found : { name: FLUTTER, latest: found })
    }) as unknown as typeof fetch
  const app = (catalog = flutterCatalog() as Parameters<typeof flutterApp>[1]) =>
    flutterApp({ 'lib/a.dart': `import '${MAIN}';\nfinal a = RefractionButton(loading: true, child: x, onPressed: null);`, 'lib/sparkle.dart': 'class Sparkle extends StatelessWidget {}\nclass _Private {}' }, catalog)

  it('says what breaks and where, and edits nothing', async () => {
    const asked: string[] = []
    const { code, out } = await flutter(['update'], app(), { fetch: pubDev('2.0.0', { 'cli/catalog.json': JSON.stringify(next()) }, asked) })
    expect(code).toBe(0)
    expect(asked).toEqual([`https://pub.dev/api/packages/${FLUTTER}`, 'https://pub.test/archive.tar.gz'])
    expect(out).toContain(`${FLUTTER} 1.0.0 → 2.0.0`)
    expect(out).toContain('Needs a change in your code:\n  RefractionButton (lib/a.dart)\n    loading was removed')
    expect(out).toContain('New on components you use:\n  RefractionButton: size')
    expect(out).toContain('Now in Refraction, and written here too:\n  Sparkle (lib/sparkle.dart)')
    expect(out).toContain('New components:\n  sparkle')
    expect(out).toContain(`To update:\n  flutter pub add ${FLUTTER}:^2.0.0`)
  })

  it('asks pub.dev for the version that is named, on the host the machine uses', async () => {
    const asked: string[] = []
    const cwd = app()
    const ran = await refraction(['update', '--to', '1.5.0-dev.1'], { cwd, assetsDir: assets(flutterCatalog()), io: { fetch: pubDev('1.5.0-dev.1', {}, asked), env: { PUB_HOSTED_URL: 'https://pub.mirror.test/' } } })
    expect(asked[0]).toBe(`https://pub.mirror.test/api/packages/${FLUTTER}/versions/1.5.0-dev.1`)
    expect(ran.out).toContain('1.5.0-dev.1 has no catalogue, so what changed can not be listed.')
    expect(ran.out).toContain(`flutter pub add ${FLUTTER}:^1.5.0-dev.1`)
  })

  it('has nothing to say when the app is on that version, or ahead of the latest release', async () => {
    expect((await flutter(['update'], app(), { fetch: pubDev('1.0.0') })).out).toBe(`${FLUTTER} 1.0.0 is the version you asked for already.`)
    const ahead = await flutter(['update', '--json'], app(flutterCatalog({ version: '1.1.0-dev.1' })), { fetch: pubDev('1.0.0') })
    expect(ahead.json).toEqual({ package: FLUTTER, from: '1.1.0-dev.1', to: '1.1.0-dev.1', latest: '1.0.0' })
    expect((await flutter(['update'], app(flutterCatalog({ version: '1.1.0-dev.1' })), { fetch: pubDev('1.0.0') })).out).toBe(`${FLUTTER} 1.1.0-dev.1 is newer than the latest release, 1.0.0.`)
  })

  it('says so when the installed copy has no catalogue to compare', async () => {
    const { out } = await flutter(['update'], app('0.9.0'), { fetch: pubDev('2.0.0', { 'cli/catalog.json': JSON.stringify(next()) }) })
    expect(out).toContain('0.9.0 has no catalogue and no types to read, so what changed can not be listed.')
    expect((await flutter(['update'], flutterApp({}, null), { fetch: pubDev('2.0.0') })).err).toContain('Refraction is not installed here.')
  })
})

describe('setting up a Flutter app', () => {
  it('leaves to the person what only they can do', async () => {
    const init = (cwd: string) => flutter(['init', '--no-skills'], cwd)
    expect((await init(flutterApp())).out).toBe('Nothing to do: this project is set up.')
    expect(await init(folder({ 'pubspec.yaml': 'name: app' }))).toMatchObject({ code: 1, out: `Left for you\n  - Add the library, then run this again:\n      flutter pub add ${FLUTTER}` })
    expect((await init(flutterApp({}, null))).out).toContain('Get the packages, then run this again:\n      flutter pub get')
    const bare = flutterApp({ 'lib/main.dart': 'void main() => runApp(const App());' })
    expect((await init(bare)).out).toContain('Wrap the app in the theme, where it starts:\n      runApp(RefractionThemeProvider(')
  })

  it('gives coding agents the skill that is about Flutter', async () => {
    const cwd = flutterApp()
    const { out } = await flutter(['init'], cwd)
    expect(out).toContain('added .claude/skills/refraction-ui-flutter/SKILL.md')
    expect(readFileSync(join(cwd, '.claude/skills/refraction-ui-flutter/SKILL.md'), 'utf8')).toContain('dart run refraction_ui:refraction')
    expect(existsSync(join(cwd, '.claude/skills/refraction-ui'))).toBe(false)
  })

  it('writes a Flutter app that has no placeholders left in it', async () => {
    const cwd = folder()
    const { out, code } = await flutter(['create', 'my_app'], cwd)
    expect(code).toBe(0)
    expect(out).toContain('Next:\n  cd my_app\n  flutter create .\n  flutter run')
    const read = (file: string) => readFileSync(join(cwd, 'my_app', file), 'utf8')
    expect(read('pubspec.yaml')).toContain(`name: my_app\n`)
    expect(read('pubspec.yaml')).toContain(`${FLUTTER}: ^1.0.0`)
    expect(read('test/widget_test.dart')).toContain(`import 'package:my_app/main.dart';`)
    expect(existsSync(join(cwd, 'my_app/.gitignore'))).toBe(true)
    const written = readdirSync(join(cwd, 'my_app'), { recursive: true, withFileTypes: true }).filter((file) => file.isFile())
    for (const file of written) expect(readFileSync(join(file.parentPath, file.name), 'utf8')).not.toContain('{{')
    expect(written.map((file) => file.name).sort()).toEqual(['.gitignore', 'analysis_options.yaml', 'main.dart', 'pubspec.yaml', 'widget_test.dart'])
    // What it wrote passes its own checks.
    const made = flutterApp({ 'pubspec.yaml': read('pubspec.yaml'), 'lib/main.dart': read('lib/main.dart'), 'test/widget_test.dart': read('test/widget_test.dart') })
    expect((await flutter(['check', '--json'], made)).json).toMatchObject({ files: 1, errors: 0, warnings: 0 })
    expect((await flutter(['doctor', '--offline'], made)).out).toContain('The app is wrapped in RefractionTheme.')
  })

  it('takes only a name that Dart takes', async () => {
    const cwd = folder()
    expect((await flutter(['create', 'my-app'], cwd)).err).toBe('error: my-app cannot be the name of a Dart package.\nGive one with --name: lower-case letters, digits and underscores.')
    expect((await flutter(['create', 'my-app', '--name', 'my_app', '--dry-run'], cwd)).out).toContain('Would create my_app')
  })

  it('says that it cannot draw a widget', async () => {
    const ran = await flutter(['preview', 'button'], flutterApp())
    expect(ran).toMatchObject({ code: 2, err: 'error: A Flutter widget cannot be drawn by this command yet.\nRun your app for the web and take a picture of it with `refraction screen <url>`.' })
  })
})

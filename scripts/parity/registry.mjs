#!/usr/bin/env node
/** Writes the list of Flutter examples from the files in lib/parity, so no two people edit one list. */
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const folder = path.resolve(process.argv[2] ?? path.join(path.dirname(fileURLToPath(import.meta.url)), '../../packages/flutter/example/lib/parity'))
const shared = new Set(['icons.dart', 'measure.dart', 'registry.g.dart'])
const names = fs.readdirSync(folder).filter((file) => file.endsWith('.dart') && !shared.has(file)).map((file) => file.slice(0, -5)).sort()
fs.writeFileSync(
  path.join(folder, 'registry.g.dart'),
  `// Written by scripts/parity/registry.mjs. Do not edit.
import 'package:flutter/widgets.dart';

${names.map((name) => `import '${name}.dart' as ${name}_;`).join('\n')}

final Map<String, Map<String, WidgetBuilder>> parityExamples = {
${names.map((name) => `  '${name.replaceAll('_', '-')}': ${name}_.examples,`).join('\n')}
};
`,
)
console.log(`${names.length} components`)

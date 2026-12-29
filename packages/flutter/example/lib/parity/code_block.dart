import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _greet = r'''// Say hello to somebody.
function greet(name) {
  const count = 42
  return `Hello, ${name}!`
}

greet('Ada Lovelace')''';

const _long =
    "const message = 'A line of code that is much longer than the room there is for it, so it has to scroll sideways'";

const _sql = '''SELECT city, count(*) AS total
FROM orders
WHERE placed_at > '2027-01-01'
LIMIT 10''';

const _python = '''class Order:
    def total(self) -> float:
        return sum(self.prices)  # in euros''';

final Map<String, WidgetBuilder> examples = {
  'basic': (_) =>
      const RefractionCodeBlock(code: _greet, language: 'JavaScript'),
  'header': (_) => const RefractionCodeBlock(
    code: _greet,
    language: 'JavaScript',
    header: Text('greet.js'),
  ),
  'bare': (_) => const RefractionCodeBlock(
    code: 'npx tsc --noEmit --watch',
    showCopyButton: false,
  ),
  'long': (_) => const RefractionCodeBlock(
    code: _long,
    language: 'TypeScript',
    header: Text(
      'A very long name of a file that does not fit beside the copy button.ts',
    ),
  ),
  'languages': (_) => const Column(
    spacing: 16,
    children: [
      RefractionCodeBlock(code: _sql, language: 'sql'),
      RefractionCodeBlock(code: _python, language: 'python'),
      RefractionCodeBlock(code: 'pnpm install'),
    ],
  ),
  'empty': (_) => const RefractionCodeBlock(code: '', language: 'text'),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionCodeBlock(code: _greet, language: 'JavaScript'),
  ),
};

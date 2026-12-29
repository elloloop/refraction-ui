import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _files = [
  RefractionDiffFile(
    path: 'src/greet.ts',
    status: RefractionDiffFileStatus.modified,
    additions: 2,
    deletions: 1,
    original: '''export function greet(name: string) {
  return 'Hello ' + name
}

export const planet = 'Earth'
''',
    modified: '''export function greet(name: string, mark = '!') {
  return 'Hello ' + name + mark
}

export const planet = 'Earth'
''',
  ),
  RefractionDiffFile(
    path: 'src/util/math.ts',
    status: RefractionDiffFileStatus.added,
    additions: 3,
    modified:
        'export function add(a: number, b: number) {\n  return a + b\n}\n',
  ),
  RefractionDiffFile(
    path: 'notes.md',
    status: RefractionDiffFileStatus.deleted,
    deletions: 2,
    original: '# Notes\nWritten by Grace Hopper\n',
  ),
];

Widget _frame(Widget child) => SizedBox(height: 360, child: child);

final Map<String, WidgetBuilder> examples = {
  'files': (_) => _frame(
    const RefractionDiffViewer(
      files: _files,
      statusBarTitle: 'typed-greeting',
      statusBarStatus: '2 comments',
    ),
  ),
  'inline': (_) => _frame(
    const RefractionDiffViewer(
      files: _files,
      viewMode: RefractionDiffViewMode.inline,
    ),
  ),
  'texts': (_) => _frame(
    const RefractionDiffViewer(
      original: 'one\ntwo\nthree\n',
      modified: 'one\n2\nthree\nfour\n',
      language: 'plaintext',
    ),
  ),
  'bare': (_) => _frame(
    const RefractionDiffViewer(
      files: _files,
      showSidebar: false,
      showTabs: false,
      showStatusBar: false,
    ),
  ),
  'dark': (_) => _frame(
    RefractionDiffViewer(
      theme: RefractionThemeData.dark().copyWith(fontFamily: 'Inter'),
      files: _files,
    ),
  ),
  'statuses': (_) => _frame(
    const RefractionDiffViewer(
      files: [
        RefractionDiffFile(
          path:
              'services/orders/northern_warehouse/inventory_of_every_shelf.ts',
          status: RefractionDiffFileStatus.renamed,
          original: 'const a = 1\n',
          modified: 'const a = 1\n',
        ),
        RefractionDiffFile(
          path: 'b.ts',
          status: RefractionDiffFileStatus.added,
          additions: 1,
          modified: 'const b = 2\n',
        ),
        RefractionDiffFile(
          path: 'c.ts',
          additions: 120,
          deletions: 48,
          original: 'const c = 3\n',
          modified: 'const c = 4\n',
        ),
      ],
      sidebarWidth: 180,
    ),
  ),
  'empty': (_) => _frame(const RefractionDiffViewer()),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _frame(
      const RefractionDiffViewer(
        files: _files,
        statusBarTitle: 'typed-greeting',
      ),
    ),
  ),
};

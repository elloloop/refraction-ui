import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

class DiffViewerPage extends StatefulWidget {
  const DiffViewerPage({super.key});

  @override
  State<DiffViewerPage> createState() => _DiffViewerPageState();
}

class _DiffViewerPageState extends State<DiffViewerPage> {
  RefractionDiffViewMode _viewMode = RefractionDiffViewMode.sideBySide;

  final List<RefractionDiffFile> _files = const [
    RefractionDiffFile(
      path: 'lib/main.dart',
      status: RefractionDiffFileStatus.modified,
      additions: 2,
      deletions: 1,
      original: '''import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Demo',
      home: Scaffold(
        body: Center(child: Text('Hello World')),
      ),
    );
  }
}''',
      modified: '''import 'package:flutter/material.dart';

void main() {
  runApp(const RefractionApp());
}

class RefractionApp extends StatelessWidget {
  const RefractionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Refraction Demo',
      home: Scaffold(
        body: Center(child: Text('Hello Refraction UI')),
      ),
    );
  }
}''',
    ),
    RefractionDiffFile(
      path: 'lib/utils.dart',
      status: RefractionDiffFileStatus.added,
      additions: 5,
      original: '',
      modified: '''String capitalize(String input) {
  if (input.isEmpty) return input;
  return input[0].toUpperCase() + input.substring(1);
}''',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diff Viewer'),
        actions: [
          Row(
            spacing: 8,
            children: [
              const Text('Two columns'),
              RefractionSwitch(
                value: _viewMode == RefractionDiffViewMode.sideBySide,
                onChanged: (twoColumns) => setState(
                  () => _viewMode = twoColumns
                      ? RefractionDiffViewMode.sideBySide
                      : RefractionDiffViewMode.inline,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        // The viewer fills its parent, which gives it corners and an outline.
        child: Container(
          clipBehavior: Clip.antiAlias,
          foregroundDecoration: BoxDecoration(
            border: Border.all(color: theme.colors.border),
            borderRadius: BorderRadius.circular(theme.radiusLg),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(theme.radiusLg),
          ),
          // J and K go through the files, B hides the list, V turns two
          // columns into one.
          child: RefractionDiffViewer(
            files: _files,
            viewMode: _viewMode,
            onViewModeChanged: (mode) => setState(() => _viewMode = mode),
            statusBarTitle: 'new-name',
          ),
        ),
      ),
    );
  }
}

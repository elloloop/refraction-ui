import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionEditorTabs)
Widget defaultEditorTabsUseCase(BuildContext context) {
  return const _EditorTabsDemo();
}

/// The line of the open file along the bottom, and round tabs without lines.
@widgetbook.UseCase(name: 'Its own look', type: RefractionEditorTabs)
Widget ownLookEditorTabsUseCase(BuildContext context) {
  final colors = context.refractionTheme.colors;
  return SingleChildScrollView(
    child: Column(
      children: [
        _EditorTabsDemo(
          style: RefractionEditorTabsStyle(
            height: 30,
            background: colors.background,
            hoverBackground: colors.muted,
            selectedLineWidth: -2,
          ),
        ),
        _EditorTabsDemo(
          style: RefractionEditorTabsStyle(
            height: 44,
            borderWidth: 0,
            selectedLineWidth: 0,
            tabPadding: 16,
            tabBorderRadius: const BorderRadius.vertical(
              top: Radius.circular(12),
            ),
            closeBorderRadius: BorderRadius.circular(10),
            dotColor: colors.primary,
          ),
        ),
      ],
    ),
  );
}

class _EditorTabsDemo extends StatefulWidget {
  const _EditorTabsDemo({this.style});

  final RefractionEditorTabsStyle? style;

  @override
  State<_EditorTabsDemo> createState() => _EditorTabsDemoState();
}

class _EditorTabsDemoState extends State<_EditorTabsDemo> {
  final List<EditorTabData> _allTabs = [
    const EditorTabData(
      id: 'main',
      label: 'main.dart',
      icon: Text('💙', style: TextStyle(fontSize: 12)),
    ),
    const EditorTabData(
      id: 'readme',
      label: 'README.md',
      icon: Text('📝', style: TextStyle(fontSize: 12)),
      dirty: true,
      closable: true,
    ),
    const EditorTabData(
      id: 'config',
      label: 'pubspec.yaml',
      icon: Text('⚙️', style: TextStyle(fontSize: 12)),
      closable: true,
    ),
  ];

  late List<EditorTabData> _tabs;
  late String _activeId;

  @override
  void initState() {
    super.initState();
    _tabs = List.from(_allTabs);
    _activeId = 'main';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RefractionEditorTabs(
            semanticLabel: 'Open files',
            style: widget.style,
            tabs: _tabs,
            activeId: _activeId,
            onSelect: (id) {
              setState(() {
                _activeId = id;
              });
            },
            onClose: (id) {
              setState(() {
                _tabs.removeWhere((t) => t.id == id);
                if (_activeId == id && _tabs.isNotEmpty) {
                  _activeId = _tabs.first.id;
                }
              });
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Active tab content for: $_activeId',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

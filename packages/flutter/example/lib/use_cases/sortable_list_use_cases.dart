import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionSortableList)
Widget defaultSortableListUseCase(BuildContext context) {
  return const _SortableListDemo();
}

@widgetbook.UseCase(name: 'Disabled', type: RefractionSortableList)
Widget disabledSortableListUseCase(BuildContext context) {
  return const _SortableListDemo(disabled: true);
}

@widgetbook.UseCase(name: 'Branded', type: RefractionSortableList)
Widget brandedSortableListUseCase(BuildContext context) {
  final colors = context.refractionTheme.colors;
  return _SortableListDemo(
    style: RefractionSortableListStyle(
      spacing: 10,
      background: colors.muted,
      borderWidth: 0,
      borderRadius: BorderRadius.circular(20),
      minHeight: 56,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      gripColor: colors.foreground,
      gripHoverBackground: colors.background,
    ),
  );
}

class _SortableListDemo extends StatefulWidget {
  final bool disabled;
  final RefractionSortableListStyle? style;
  const _SortableListDemo({this.disabled = false, this.style});

  @override
  State<_SortableListDemo> createState() => _SortableListDemoState();
}

class _SortableListDemoState extends State<_SortableListDemo> {
  List<String> _items = ['Item 1', 'Item 2', 'Item 3', 'Item 4', 'Item 5'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: RefractionSortableList<String>(
        items: _items,
        disabled: widget.disabled,
        style: widget.style,
        getKey: (item, index) => item,
        renderItem: (item, {required index, required dragHandle}) {
          return Text(
            item,
            style: const TextStyle(fontWeight: FontWeight.w500),
          );
        },
        onReorder: (newItems) {
          setState(() {
            _items = newItems;
          });
        },
      ),
    );
  }
}

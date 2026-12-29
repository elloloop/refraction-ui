import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _files = [
  EditorTabData(id: 'cart', label: 'cart.py', closable: true),
  EditorTabData(id: 'test', label: 'test_cart.py', closable: true, dirty: true),
  EditorTabData(id: 'notes', label: 'notes.md', closable: true),
];

const _plain = [
  EditorTabData(id: 'cart', label: 'cart.py'),
  EditorTabData(id: 'test', label: 'test_cart.py', dirty: true),
  EditorTabData(id: 'notes', label: 'notes.md'),
];

final _many = [
  for (final label in const [
    'cart.py',
    'test_cart.py',
    'inventory_of_the_northern_warehouse.py',
    'orders.py',
    'notes.md',
    'README.md',
  ])
    EditorTabData(id: label, label: label, closable: true),
];

class _Bar extends StatefulWidget {
  const _Bar(this.tabs, this.open, {this.closable = true});

  final List<EditorTabData> tabs;
  final String open;
  final bool closable;

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> {
  late var _list = widget.tabs;
  late var _active = widget.open;

  void _close(String id) {
    final at = _list.indexWhere((tab) => tab.id == id);
    final next = _list.where((tab) => tab.id != id).toList();
    setState(() {
      _list = next;
      if (id == _active) {
        _active = next.isEmpty ? '' : next[math.min(at, next.length - 1)].id;
      }
    });
  }

  @override
  Widget build(BuildContext context) => RefractionEditorTabs(
    tabs: _list,
    activeId: _active,
    onSelect: (id) => setState(() => _active = id),
    onClose: widget.closable ? _close : null,
  );
}

final Map<String, WidgetBuilder> examples = {
  'files': (_) => const _Bar(_files, 'cart'),
  'plain': (_) => const _Bar(_plain, 'test', closable: false),
  'icons': (_) => const _Bar([
    EditorTabData(
      id: 'cart',
      label: 'cart.py',
      icon: MailIcon(),
      closable: true,
    ),
    EditorTabData(
      id: 'test',
      label: 'test_cart.py',
      icon: PlusIcon(),
      closable: true,
      dirty: true,
    ),
  ], 'cart'),
  'many': (_) => _Bar(_many, 'cart.py'),
  'one': (_) => const _Bar([
    EditorTabData(id: 'a', label: 'a.py', closable: true, dirty: true),
  ], 'a'),
  'empty': (_) => const _Bar([], ''),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: _Bar(_files, 'cart'),
  ),
};

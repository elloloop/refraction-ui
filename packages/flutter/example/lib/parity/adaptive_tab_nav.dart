import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _items = [
  RefractionAdaptiveTabItem(value: 'home', label: 'Home', icon: PlusIcon()),
  RefractionAdaptiveTabItem(value: 'search', label: 'Search', icon: PlusIcon()),
  RefractionAdaptiveTabItem(
    value: 'inbox',
    label: 'Inbox',
    icon: MailIcon(),
    count: 3,
  ),
];
const _text = [
  RefractionAdaptiveTabItem(value: 'chats', label: 'Chats', count: 120),
  RefractionAdaptiveTabItem(value: 'calls', label: 'Calls'),
  RefractionAdaptiveTabItem(value: 'people', label: 'People'),
];
const _long = [
  RefractionAdaptiveTabItem(
    value: 'papers',
    label: 'Correspondence and collected papers',
    icon: MailIcon(),
    count: 12,
  ),
  RefractionAdaptiveTabItem(
    value: 'minutes',
    label: 'Minutes of the general meeting',
    icon: PlusIcon(),
  ),
  RefractionAdaptiveTabItem(
    value: 'members',
    label: 'Members and their families',
    icon: PlusIcon(),
  ),
  RefractionAdaptiveTabItem(
    value: 'events',
    label: 'Events of the coming year',
    icon: PlusIcon(),
  ),
];

/// The navigation where an app puts it: in the page, or along the bottom of the
/// window when it is docked.
class _Nav extends StatefulWidget {
  const _Nav(this.items, this.first, {this.docked});

  final List<RefractionAdaptiveTabItem<String>> items;
  final String first;
  final bool? docked;

  @override
  State<_Nav> createState() => _NavState();
}

class _NavState extends State<_Nav> {
  late String _active = widget.first;

  @override
  Widget build(BuildContext context) {
    final docked = widget.docked ?? RefractionAdaptiveTabNav.isDocked(context);
    final nav = RefractionAdaptiveTabNav<String>(
      items: widget.items,
      active: _active,
      onSelected: (value) => setState(() => _active = value),
      docked: docked,
    );
    if (!docked) {
      return Align(alignment: AlignmentDirectional.topStart, child: nav);
    }
    // The window without the 24 around the page: the bar is at its very end.
    final window = MediaQuery.sizeOf(context);
    return SizedBox(
      height: window.height - 24,
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        minHeight: 0,
        minWidth: window.width,
        maxWidth: window.width,
        child: nav,
      ),
    );
  }
}

final Map<String, WidgetBuilder> examples = {
  'auto': (_) => const _Nav(_items, 'home'),
  'pills': (_) => const _Nav(_items, 'inbox', docked: false),
  'docked': (_) => const _Nav(_items, 'inbox', docked: true),
  'text': (_) => const _Nav(_text, 'chats'),
  'long': (_) => const _Nav(_long, 'papers'),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: _Nav(_items, 'home'),
  ),
};

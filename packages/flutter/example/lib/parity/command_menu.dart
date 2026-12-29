import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

class _Menu extends StatefulWidget {
  const _Menu();

  @override
  State<_Menu> createState() => _MenuState();
}

class _MenuState extends State<_Menu> {
  final _popover = RefractionPopoverController();
  String _last = 'Nothing chosen';

  @override
  void dispose() {
    _popover.dispose();
    super.dispose();
  }

  RefractionCommandItem _item(
    String label, {
    Widget? icon,
    String? shortcut,
    bool disabled = false,
  }) => RefractionCommandItem(
    label: label,
    icon: icon,
    shortcut: shortcut,
    disabled: disabled,
    onSelected: () {
      setState(() => _last = 'Chose $label');
      _popover.close();
    },
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 320,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Text(_last),
        RefractionPopover(
          controller: _popover,
          semanticLabel: 'Commands',
          align: RefractionPlacementAlign.start,
          style: const RefractionPopoverStyle(
            width: 320,
            padding: EdgeInsets.zero,
          ),
          trigger: RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () {},
            child: const Text('Open menu'),
          ),
          content: RefractionCommandMenu(
            groups: [
              RefractionCommandGroup(
                heading: 'Suggestions',
                items: [
                  _item('Calendar', icon: const PlusIcon()),
                  _item('Search people', icon: const MailIcon()),
                ],
              ),
              RefractionCommandGroup(
                heading: 'Settings',
                items: [
                  _item('Profile', shortcut: '⌘P'),
                  _item('Billing', shortcut: '⌘B', disabled: true),
                  _item('Settings', shortcut: '⌘S'),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  'popover': (context) => const _Menu(),
  'rtl': (context) =>
      const Directionality(textDirection: TextDirection.rtl, child: _Menu()),
};

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _places = ['Dashboard', 'Projects', 'Members', 'Billing'];
const _text = TextStyle(fontSize: 14, height: 1.5);
const _bold = TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w600);

Widget _column(List<Widget> children) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 12,
  children: children,
);

Widget _sidebar() => Padding(
  padding: const EdgeInsets.all(16),
  child: _column([
    const Text('Analytical Engine', style: _bold),
    for (final place in _places) Text(place, style: _text),
  ]),
);

Widget _lines(int count, String word) => _column([
  for (var i = 0; i < count; i++) Text('$word ${i + 1}', style: _text),
]);

Widget _frame(Widget shell) => SizedBox(height: 600, child: shell);

Widget _basic() => _frame(
  RefractionAppShell(
    headerBesideSidebar: true,
    leftSidebar: _sidebar(),
    header: const RefractionAppShellHeader(child: Text('Orders', style: _bold)),
    content: RefractionAppShellContent(
      child: _column(const [
        Text('Three orders wait for an answer.', style: _text),
        Text('The next delivery is due on Friday.', style: _text),
      ]),
    ),
  ),
);

Widget _narrow(BuildContext context) {
  final layout = RefractionAppShell.layoutOf(context)!;
  final small = layout.leftSidebarCollapsed;
  Widget row(Widget icon, String words) => Row(
    spacing: 12,
    children: [
      IconTheme.merge(data: const IconThemeData(size: 20), child: icon),
      if (!small) Text(words, style: _text),
    ],
  );
  return Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        row(const MailIcon(), 'Inbox'),
        row(const PlusIcon(), 'New message'),
      ],
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  'basic': (context) => _basic(),
  'header-above': (context) => _frame(
    RefractionAppShell(
      leftSidebar: _sidebar(),
      header: const RefractionAppShellHeader(
        child: Text('Orders', style: _bold),
      ),
      content: const RefractionAppShellContent(
        child: Text('Plain words with no size of their own.'),
      ),
    ),
  ),
  'both-sidebars': (context) => _frame(
    RefractionAppShell(
      headerBesideSidebar: true,
      footerBesideSidebar: true,
      leftSidebar: _sidebar(),
      header: const RefractionAppShellHeader(
        child: Text('Quarterly report', style: _bold),
      ),
      content: RefractionAppShellContent(
        child: _column([
          const Text('Quarterly report', style: _text),
          _lines(30, 'Paragraph'),
        ]),
      ),
      rightSidebar: Padding(
        padding: const EdgeInsets.all(16),
        child: _column(const [
          Text('Details', style: _bold),
          Text('Owner: Ada Lovelace', style: _text),
          Text('Changed on 3 March', style: _text),
        ]),
      ),
      footer: Builder(
        builder: (context) => Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: context.refractionTheme.colors.border),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: const Text('All changes saved', style: _text),
        ),
      ),
    ),
  ),
  'collapsible': (context) => _frame(
    RefractionAppShell(
      headerBesideSidebar: true,
      leftSidebar: const Builder(builder: _narrow),
      header: RefractionAppShellHeader(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Builder(
            builder: (context) => RefractionButton(
              variant: RefractionButtonVariant.outline,
              size: RefractionButtonSize.sm,
              onPressed: () =>
                  RefractionAppShell.of(context)!.toggleLeftSidebar(),
              child: const Text('Collapse'),
            ),
          ),
        ),
      ),
      content: const RefractionAppShellContent(
        child: Text('The sidebar narrows to its icons.', style: _text),
      ),
    ),
  ),
  'bottom-bar': (context) => _frame(
    RefractionAppShell(
      header: const RefractionAppShellHeader(
        child: Text('Messages', style: _bold),
      ),
      content: RefractionAppShellContent(child: _lines(30, 'Message')),
      mobileNav: RefractionAppShellMobileNav(
        children: [
          for (final place in const ['Home', 'Search', 'Profile'])
            RefractionButton(
              variant: RefractionButtonVariant.ghost,
              size: RefractionButtonSize.sm,
              onPressed: () {},
              child: Text(place),
            ),
        ],
      ),
    ),
  ),
  'narrow-content': (context) => _frame(
    const RefractionAppShell(
      header: RefractionAppShellHeader(
        child: Text(
          'A very long name of a workspace that goes on well past the end of the bar on a phone',
          style: _bold,
        ),
      ),
      content: RefractionAppShellContent(
        maxWidth: 448,
        child: Text(
          'This page keeps its lines short so that they are easy to read, also in a wide window, with the same room on both sides of the column.',
          style: _text,
        ),
      ),
    ),
  ),
  'rtl': (context) =>
      Directionality(textDirection: TextDirection.rtl, child: _basic()),
};

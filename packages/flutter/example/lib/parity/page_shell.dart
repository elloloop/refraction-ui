import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _text = TextStyle(fontSize: 14, height: 1.5);
const _bold = TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w600);

Widget _frame(Widget shell) => SizedBox(height: 752, child: shell);

const _bar = RefractionPageShellNav(
  child: Row(
    children: [
      Text('Analytical Engine', style: _bold),
      Spacer(),
      Text('Pricing', style: _text),
    ],
  ),
);

Widget _words(String title) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 12,
  children: [
    Text(title, style: _bold),
    const Text(
      'Write a lesson once and let every learner play it at their own pace, on a phone or at a desk.',
      style: _text,
    ),
  ],
);

Widget _foot(int columns) => RefractionPageShellFooter(
  columns: columns,
  children: [
    for (var i = 0; i < columns; i++)
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text('Column ${i + 1}', style: _bold),
          const Text('About us', style: _text),
          const Text('Contact', style: _text),
        ],
      ),
  ],
);

List<Widget> _long() => [
  RefractionPageShellSection(child: _words('Lessons that play')),
  RefractionPageShellSection(
    background: RefractionPageSectionBackground.muted,
    child: _words('For teachers'),
  ),
  for (var n = 1; n <= 5; n++)
    RefractionPageShellSection(child: _words('Chapter $n')),
];

Widget _site({
  double maxWidth = 1280,
  double navHeight = 64,
  bool navSticky = true,
  bool navTransparent = false,
}) => _frame(
  RefractionPageShell(
    maxWidth: maxWidth,
    navHeight: navHeight,
    navSticky: navSticky,
    navTransparent: navTransparent,
    nav: _bar,
    footer: _foot(4),
    children: _long(),
  ),
);

final Map<String, WidgetBuilder> examples = {
  'site': (context) => _site(),
  'backgrounds': (context) => _frame(
    RefractionPageShell(
      children: [
        for (final (name, background) in const [
          ('default', RefractionPageSectionBackground.normal),
          ('muted', RefractionPageSectionBackground.muted),
          ('primary', RefractionPageSectionBackground.primary),
          ('none', RefractionPageSectionBackground.none),
        ])
          RefractionPageShellSection(
            background: background,
            child: Text('Background $name', style: _text),
          ),
        const RefractionPageShellSection(
          child: Text('Words with no size of their own.'),
        ),
        const RefractionPageShellSection(
          padding: false,
          child: Text('No padding', style: _text),
        ),
      ],
    ),
  ),
  'narrow-width': (context) => _site(maxWidth: 512, navHeight: 96),
  'full-width': (context) => _frame(
    RefractionPageShell(
      maxWidth: 512,
      nav: _bar,
      children: [
        RefractionPageShellSection(
          fullWidth: true,
          background: RefractionPageSectionBackground.muted,
          child: _words('As wide as the window'),
        ),
        RefractionPageShellSection(
          maxWidth: 320,
          background: RefractionPageSectionBackground.muted,
          child: _words('A narrow section of its own'),
        ),
      ],
    ),
  ),
  'nav-not-sticky': (context) => _site(navSticky: false),
  'transparent-nav': (context) => _site(navTransparent: true),
  'two-columns': (context) =>
      _frame(RefractionPageShell(footer: _foot(2), children: const [])),
  'rtl': (context) =>
      Directionality(textDirection: TextDirection.rtl, child: _site()),
};

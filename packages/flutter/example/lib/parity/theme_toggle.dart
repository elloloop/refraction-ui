import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// The provider starts in the theme that the page is already in.
Widget _themed(BuildContext context, Widget child) => RefractionThemeProvider(
  light: RefractionThemeData.light().copyWith(fontFamily: 'Inter'),
  dark: RefractionThemeData.dark().copyWith(fontFamily: 'Inter'),
  initialMode: Theme.of(context).brightness == Brightness.dark
      ? ThemeMode.dark
      : ThemeMode.light,
  child: Builder(
    builder: (context) => ColoredBox(
      color: RefractionTheme.of(context).data.colors.background,
      child: child,
    ),
  ),
);

Widget _end(Widget child) => SizedBox(
  width: 240,
  child: Align(
    alignment: AlignmentDirectional.centerEnd,
    heightFactor: 1,
    child: child,
  ),
);

const _words = RefractionThemeToggleLabels(
  theme: 'Appearance',
  toggle: 'Change appearance',
  light: 'Day',
  dark: 'Night',
  system: 'Like the device',
);

final Map<String, WidgetBuilder> examples = {
  'segmented': (context) => _themed(context, const RefractionThemeToggle()),
  'dropdown': (context) => _themed(
    context,
    _end(
      const RefractionThemeToggle(
        variant: RefractionThemeToggleVariant.dropdown,
      ),
    ),
  ),
  'words': (context) =>
      _themed(context, const RefractionThemeToggle(labels: _words)),
  'words-menu': (context) => _themed(
    context,
    _end(
      const RefractionThemeToggle(
        variant: RefractionThemeToggleVariant.dropdown,
        labels: _words,
      ),
    ),
  ),
  'rtl': (context) => _themed(
    context,
    const Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox(
        width: 240,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            RefractionThemeToggle(),
            RefractionThemeToggle(
              variant: RefractionThemeToggleVariant.dropdown,
            ),
          ],
        ),
      ),
    ),
  ),
};

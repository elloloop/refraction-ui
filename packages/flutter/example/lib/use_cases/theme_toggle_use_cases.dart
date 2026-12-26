import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Segmented', type: RefractionThemeToggle)
Widget segmentedThemeToggle(BuildContext context) =>
    const _Page(RefractionThemeToggle());

@widgetbook.UseCase(name: 'Dropdown', type: RefractionThemeToggle)
Widget dropdownThemeToggle(BuildContext context) => const _Page(
  RefractionThemeToggle(variant: RefractionThemeToggleVariant.dropdown),
);

@widgetbook.UseCase(name: 'Translated', type: RefractionThemeToggle)
Widget translatedThemeToggle(BuildContext context) => const _Page(
  RefractionThemeToggle(
    variant: RefractionThemeToggleVariant.dropdown,
    labels: RefractionThemeToggleLabels(
      theme: 'Thème',
      toggle: 'Changer de thème',
      light: 'Clair',
      dark: 'Sombre',
      system: 'Système',
    ),
  ),
);

@widgetbook.UseCase(name: 'With a brand', type: RefractionThemeToggle)
Widget brandedThemeToggle(BuildContext context) =>
    const _Page(Builder(builder: _branded));

Widget _branded(BuildContext context) {
  final colors = context.refractionColors;
  return RefractionThemeToggle(
    style: RefractionThemeToggleStyle(
      itemWidth: 44,
      iconSize: 18,
      segmentedControl: RefractionSegmentedControlStyle(
        borderRadius: BorderRadius.circular(999),
        selectedBackground: colors.primary,
        selectedForeground: colors.primaryForeground,
      ),
    ),
  );
}

/// A page of its own for a toggle to change.
class _Page extends StatelessWidget {
  final Widget toggle;

  const _Page(this.toggle);

  @override
  Widget build(BuildContext context) => RefractionThemeProvider(
    light: RefractionThemeData.refractionLight(),
    dark: RefractionThemeData.refractionDark(),
    child: Builder(
      builder: (context) => ColoredBox(
        color: context.refractionColors.background,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 24,
            children: [
              Text('Theme', style: context.refractionTheme.textStyle),
              toggle,
            ],
          ),
        ),
      ),
    ),
  );
}

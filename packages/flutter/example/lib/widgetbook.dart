import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

import 'widgetbook.directories.g.dart';

void main() {
  runApp(const WidgetbookApp());
}

@widgetbook.App()
class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      directories: directories,
      initialRoute: '/?path=components/refractioncomposer/full-featured',
      addons: [
        ThemeAddon(
          themes: [
            WidgetbookTheme(
              name: 'Refraction Light',
              data: RefractionThemeData.refractionLight(),
            ),
            WidgetbookTheme(
              name: 'Refraction Dark',
              data: RefractionThemeData.refractionDark(),
            ),
            WidgetbookTheme(
              name: 'Luxe Light',
              data: RefractionThemeData.luxeLight(),
            ),
            WidgetbookTheme(
              name: 'Luxe Dark',
              data: RefractionThemeData.luxeDark(),
            ),
            WidgetbookTheme(
              name: 'Warm Light',
              data: RefractionThemeData.warmLight(),
            ),
            WidgetbookTheme(
              name: 'Warm Dark',
              data: RefractionThemeData.warmDark(),
            ),
            WidgetbookTheme(
              name: 'Signal Light',
              data: RefractionThemeData.signalLight(),
            ),
            WidgetbookTheme(
              name: 'Signal Dark',
              data: RefractionThemeData.signalDark(),
            ),
            WidgetbookTheme(
              name: 'Pulse Light',
              data: RefractionThemeData.pulseLight(),
            ),
            WidgetbookTheme(
              name: 'Pulse Dark',
              data: RefractionThemeData.pulseDark(),
            ),
            WidgetbookTheme(
              name: 'Mono Light',
              data: RefractionThemeData.monoLight(),
            ),
            WidgetbookTheme(
              name: 'Mono Dark',
              data: RefractionThemeData.monoDark(),
            ),
            WidgetbookTheme(
              name: 'Minimal Light',
              data: RefractionThemeData.minimalLight(),
            ),
            WidgetbookTheme(
              name: 'Minimal Dark',
              data: RefractionThemeData.minimalDark(),
            ),
            WidgetbookTheme(
              name: 'Fintech Light',
              data: RefractionThemeData.fintechLight(),
            ),
            WidgetbookTheme(
              name: 'Fintech Dark',
              data: RefractionThemeData.fintechDark(),
            ),
            WidgetbookTheme(
              name: 'Wellness Light',
              data: RefractionThemeData.wellnessLight(),
            ),
            WidgetbookTheme(
              name: 'Wellness Dark',
              data: RefractionThemeData.wellnessDark(),
            ),
            WidgetbookTheme(
              name: 'Creative Light',
              data: RefractionThemeData.creativeLight(),
            ),
            WidgetbookTheme(
              name: 'Creative Dark',
              data: RefractionThemeData.creativeDark(),
            ),
            WidgetbookTheme(
              name: 'Productivity Light',
              data: RefractionThemeData.productivityLight(),
            ),
            WidgetbookTheme(
              name: 'Productivity Dark',
              data: RefractionThemeData.productivityDark(),
            ),
          ],
          themeBuilder: (context, theme, child) {
            return RefractionTheme(
              data: theme,
              child: Scaffold(
                backgroundColor: theme.colors.background,
                body: Center(
                  child: DefaultTextStyle(
                    style: TextStyle(
                      color: theme.colors.foreground,
                      fontFamily: 'Inter',
                    ),
                    child: child,
                  ),
                ),
              ),
            );
          },
        ),
        ViewportAddon([
          IosViewports.iPhone13,
          MacosViewports.macbookPro,
          WindowsViewports.desktop,
        ]),
      ],
    );
  }
}

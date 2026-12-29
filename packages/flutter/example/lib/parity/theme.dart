import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _nothing() {}

final _themes =
    <String, (RefractionThemeData Function(), RefractionThemeData Function())>{
      'refraction': (
        RefractionThemeData.refractionLight,
        RefractionThemeData.refractionDark,
      ),
      'luxe': (RefractionThemeData.luxeLight, RefractionThemeData.luxeDark),
      'warm': (RefractionThemeData.warmLight, RefractionThemeData.warmDark),
      'signal': (
        RefractionThemeData.signalLight,
        RefractionThemeData.signalDark,
      ),
      'pulse': (RefractionThemeData.pulseLight, RefractionThemeData.pulseDark),
      'mono': (RefractionThemeData.monoLight, RefractionThemeData.monoDark),
      'minimal': (
        RefractionThemeData.minimalLight,
        RefractionThemeData.minimalDark,
      ),
      'fintech': (
        RefractionThemeData.fintechLight,
        RefractionThemeData.fintechDark,
      ),
      'wellness': (
        RefractionThemeData.wellnessLight,
        RefractionThemeData.wellnessDark,
      ),
      'creative': (
        RefractionThemeData.creativeLight,
        RefractionThemeData.creativeDark,
      ),
      'productivity': (
        RefractionThemeData.productivityLight,
        RefractionThemeData.productivityDark,
      ),
    };

Widget _sample(BuildContext context, String name) {
  final (light, dark) = _themes[name]!;
  final data =
      (Theme.of(context).brightness == Brightness.dark ? dark() : light())
          .copyWith(fontFamily: 'Inter');
  return RefractionTheme(
    data: data,
    child: Container(
      width: 320,
      color: data.colors.background,
      padding: const EdgeInsets.all(16),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: data.colors.foreground),
        child: RefractionCard(
          children: [
            RefractionCardHeader(
              children: [
                RefractionCardTitle('The $name theme'),
                const RefractionCardDescription('Colors, corners and shadows.'),
              ],
            ),
            RefractionCardContent(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Semantics(
                    label: 'Name',
                    child: RefractionInput(placeholder: 'Your name'),
                  ),
                  Row(
                    spacing: 8,
                    children: [
                      RefractionButton(
                        onPressed: _nothing,
                        child: Text('Save'),
                      ),
                      RefractionButton(
                        variant: RefractionButtonVariant.secondary,
                        onPressed: _nothing,
                        child: Text('Later'),
                      ),
                      RefractionButton(
                        variant: RefractionButtonVariant.outline,
                        onPressed: _nothing,
                        child: Text('Cancel'),
                      ),
                    ],
                  ),
                  Row(
                    spacing: 8,
                    children: [
                      RefractionBadge(child: Text('New')),
                      RefractionBadge(
                        variant: RefractionBadgeVariant.secondary,
                        child: Text('Draft'),
                      ),
                      RefractionBadge(
                        variant: RefractionBadgeVariant.destructive,
                        child: Text('Failed'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  for (final name in _themes.keys) name: (context) => _sample(context, name),
};

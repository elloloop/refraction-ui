import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _row(List<Widget> children) => Wrap(
  spacing: 12,
  runSpacing: 12,
  crossAxisAlignment: WrapCrossAlignment.end,
  children: children,
);

final Map<String, WidgetBuilder> examples = {
  'moods': (_) => _row(const [
    RefractionMascot(mood: MascotMood.happy, animate: false),
    RefractionMascot(mood: MascotMood.wave, animate: false),
    RefractionMascot(mood: MascotMood.think, animate: false),
  ]),
  'sizes': (_) => _row([
    for (final size in RefractionMascotSize.values)
      RefractionMascot(sizeName: size, animate: false),
  ]),
  'named': (_) => _row(const [
    RefractionMascot(
      sizeName: RefractionMascotSize.md,
      mood: MascotMood.think,
      animate: false,
    ),
    RefractionMascot(
      sizeName: RefractionMascotSize.md,
      mood: MascotMood.wave,
      animate: false,
    ),
  ]),
  'plain': (_) => const RefractionMascot(),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: 340,
      child: _row(const [
        RefractionMascot(mood: MascotMood.wave, animate: false),
      ]),
    ),
  ),
};

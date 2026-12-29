import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _pages = ['First page', 'Second page', 'Third page'];

Widget _carousel({
  List<String> pages = _pages,
  bool showArrows = true,
  bool showIndicators = true,
  bool autoPlay = false,
  int initialPage = 0,
  AlignmentGeometry indicatorAlignment = Alignment.bottomCenter,
}) => SizedBox(
  width: 340,
  child: RefractionCarousel(
    height: 200,
    semanticLabel: 'Tour',
    showArrows: showArrows,
    showIndicators: showIndicators,
    autoPlay: autoPlay,
    initialPage: initialPage,
    indicatorAlignment: indicatorAlignment,
    children: [
      for (final name in pages)
        Builder(
          builder: (context) => ColoredBox(
            color: context.refractionTheme.colors.muted,
            child: Center(child: Text(name)),
          ),
        ),
    ],
  ),
);

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => _carousel(),
  'bare': (_) => _carousel(showArrows: false, showIndicators: false),
  'second': (_) => _carousel(
    initialPage: 1,
    indicatorAlignment: AlignmentDirectional.topEnd,
  ),
  'single': (_) => _carousel(pages: const ['Only page']),
  'auto': (_) => _carousel(autoPlay: true),
  'rtl': (_) =>
      Directionality(textDirection: TextDirection.rtl, child: _carousel()),
};

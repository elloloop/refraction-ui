import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _deck = [
  SlideData(
    id: 'intro',
    type: SlideType.intro,
    content:
        'How a leaf turns light, water and air into sugar. Five slides, about four minutes.',
  ),
  SlideData(
    id: 'light',
    type: SlideType.lesson,
    content:
        'The first step catches light and splits water. The second builds sugar.',
  ),
  SlideData(
    id: 'quiz',
    type: SlideType.quiz,
    content: 'Which gas does the leaf give off?',
  ),
  SlideData(
    id: 'exercise',
    type: SlideType.exercise,
    content:
        'Put one leaf under water in the sun and one in the shade. Count the bubbles.',
  ),
  SlideData(
    id: 'summary',
    type: SlideType.summary,
    content: 'Light and water go in first, carbon dioxide after.',
  ),
];

final _long = [
  SlideData(
    id: 'long',
    type: SlideType.lesson,
    content: ('A leaf turns light into sugar, one step after another. ' * 24)
        .trim(),
  ),
];

Widget _viewer(
  double height,
  List<SlideData> slides, {
  int initialSlide = 0,
  RefractionSlideViewerSize size = RefractionSlideViewerSize.defaultSize,
}) => SizedBox(
  height: height,
  child: RefractionSlideViewer(
    slides: slides,
    initialSlide: initialSlide,
    size: size,
  ),
);

final Map<String, WidgetBuilder> examples = {
  'deck': (_) => _viewer(320, _deck),
  'last': (_) => _viewer(256, _deck, initialSlide: 4),
  'long': (_) => _viewer(256, _long),
  'empty': (_) => _viewer(256, const []),
  'compact': (_) => _viewer(
    256,
    _deck,
    initialSlide: 2,
    size: RefractionSlideViewerSize.compact,
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _viewer(256, _deck, initialSlide: 1),
  ),
};

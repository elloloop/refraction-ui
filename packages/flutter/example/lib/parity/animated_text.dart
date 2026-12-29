import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 16,
  children: children,
);

final Map<String, WidgetBuilder> examples = {
  'entering': (_) => _column(const [
    RefractionAnimatedText(text: 'This text fades in once'),
    RefractionAnimatedText(
      text: 'This text slides up once',
      type: RefractionTextAnimationType.slideUp,
    ),
  ]),
  'words': (_) => const Text.rich(
    TextSpan(
      text: 'Interfaces that are ',
      children: [
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: RefractionAnimatedText.words(
            words: ['calm.', 'accessible.', 'fast.'],
            interval: Duration(milliseconds: 2000),
            transitionDuration: Duration(milliseconds: 200),
          ),
        ),
      ],
    ),
  ),
  'typewriter': (_) => const SizedBox(
    width: 288,
    child: RefractionTypewriterText(
      text:
          'Good morning. Three people replied overnight, and one of them has a question.',
      speed: Duration(milliseconds: 10),
    ),
  ),
  'waiting': (_) => const RefractionTypewriterText(
    text: 'Not typed yet',
    startDelay: Duration(seconds: 60),
  ),
  'sizes': (_) => _column(const [
    RefractionAnimatedText(
      text: 'Ada Lovelace wrote the first program',
      style: TextStyle(fontSize: 12, height: 16 / 12),
    ),
    RefractionAnimatedText(
      text: 'Ada Lovelace wrote the first program',
      style: TextStyle(fontSize: 14, height: 20 / 14),
    ),
    RefractionAnimatedText(
      text: 'Ada Lovelace wrote the first program',
      style: TextStyle(fontSize: 24, height: 32 / 24),
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: _column(const [
        RefractionAnimatedText(text: 'This text fades in once'),
        RefractionTypewriterText(
          text: 'This one is typed.',
          speed: Duration(milliseconds: 10),
        ),
      ]),
    ),
  ),
};

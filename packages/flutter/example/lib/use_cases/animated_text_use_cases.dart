import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _headline = TextStyle(fontSize: 28, fontWeight: FontWeight.w700);

@widgetbook.UseCase(name: 'Words', type: RefractionAnimatedText)
Widget animatedWords(BuildContext context) {
  return const Padding(
    padding: EdgeInsets.all(24),
    child: Text.rich(
      TextSpan(
        text: 'Interfaces that are ',
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: RefractionAnimatedText.words(
              words: ['calm.', 'accessible.', 'fast.', 'yours.'],
              style: _headline,
            ),
          ),
        ],
      ),
      style: _headline,
    ),
  );
}

@widgetbook.UseCase(name: 'A text that comes in', type: RefractionAnimatedText)
Widget enteringText(BuildContext context) => const _AgainAndAgain(
  children: [
    RefractionAnimatedText(
      text: 'Your trip is booked',
      type: RefractionTextAnimationType.slideUp,
      style: _headline,
    ),
    RefractionAnimatedText(
      text: 'Three nights in Lisbon, from 12 to 15 May.',
      duration: Duration(milliseconds: 900),
    ),
  ],
);

@widgetbook.UseCase(name: 'Typewriter', type: RefractionTypewriterText)
Widget typewriterText(BuildContext context) => const _AgainAndAgain(
  children: [
    SizedBox(
      width: 280,
      child: RefractionTypewriterText(
        text: 'Good morning. Three people replied overnight.',
        startDelay: Duration(milliseconds: 400),
        style: _headline,
      ),
    ),
  ],
);

@widgetbook.UseCase(name: 'Branded', type: RefractionTypewriterText)
Widget brandedTypewriterText(BuildContext context) => const _AgainAndAgain(
  children: [
    RefractionTypewriterText(
      text: 'A block for a cursor.',
      look: RefractionAnimatedTextStyle(
        textStyle: TextStyle(fontSize: 24),
        cursorColor: Color(0xFFEA580C),
        cursorWidth: 12,
        cursorGap: 3,
        cursorDuration: Duration(milliseconds: 600),
      ),
    ),
    RefractionAnimatedText(
      text: 'A spring in its step.',
      type: RefractionTextAnimationType.slideUp,
      duration: Duration(milliseconds: 700),
      look: RefractionAnimatedTextStyle(
        textStyle: TextStyle(fontSize: 24),
        slideDistance: 1,
        curve: Curves.easeOutBack,
      ),
    ),
  ],
);

/// Texts that move once, with a button to see them again.
class _AgainAndAgain extends StatefulWidget {
  final List<Widget> children;

  const _AgainAndAgain({required this.children});

  @override
  State<_AgainAndAgain> createState() => _AgainAndAgainState();
}

class _AgainAndAgainState extends State<_AgainAndAgain> {
  int _run = 0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          KeyedSubtree(
            key: ValueKey(_run),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: widget.children,
            ),
          ),
          RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () => setState(() => _run++),
            child: const Text('Play it again'),
          ),
        ],
      ),
    );
  }
}

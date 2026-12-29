import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => SizedBox(
  width: 320,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: children,
  ),
);

const _steps = [
  'Open **System Settings**.',
  'Choose **Privacy & Security**, then **Microphone**.',
  'Turn the switch on for your browser.',
];

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => _column(const [
    RefractionInstructionList(title: 'On your computer', steps: _steps),
    RefractionInstructionList(
      steps: ['Reload the page.', 'Press `Allow` when the browser asks.'],
    ),
  ]),
  'long': (_) => _column(const [
    RefractionInstructionList(
      title:
          'A title that is long enough that it has to go on to a second line',
      steps: [
        'This step says a great deal more than there is room for on one line, so it wraps under its own first word.',
        'Supercalifragilisticexpialidocious-and-a-very-long-unbroken-address-that-cannot-wrap-anywhere-at-all',
      ],
    ),
  ]),
  'many': (_) => _column([
    RefractionInstructionList(
      steps: [for (var i = 1; i <= 11; i++) 'Do the thing number $i.'],
    ),
  ]),
  'inline': (context) => _column([
    RefractionInstructionList(
      title: 'Save the file',
      steps: const ['Press {keys} to save.', 'Close the window.'],
      inline: {
        'keys': Text(
          'Control S',
          style: RefractionTheme.of(context).data.resolvedTypography.body
              .copyWith(
                fontWeight: FontWeight.w700,
                color: RefractionTheme.of(context).data.colors.foreground,
              ),
        ),
      },
    ),
  ]),
  'blank': (_) => _column(const [
    RefractionInstructionList(
      title: 'Blank steps are left out',
      steps: ['', 'Only this step shows.', '   '],
    ),
    RefractionInstructionList(title: 'No steps at all', steps: []),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [
      RefractionInstructionList(title: 'On your computer', steps: _steps),
    ]),
  ),
};

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

RefractionNumberedStepItem _step(String title, String body) =>
    RefractionNumberedStepItem(title: Text(title), body: Text(body));

final _steps = [
  _step('Create a project', 'Give it a name and choose who may see it.'),
  _step('Invite the team', 'Send a link to the people you work with.'),
  _step('Ship it', 'Publish when the checks have passed.'),
];

Widget _wide(Widget child) => SizedBox(width: double.infinity, child: child);

final Map<String, WidgetBuilder> examples = {
  'three': (_) => _wide(RefractionNumberedSteps(items: _steps)),
  'two': (_) => _wide(RefractionNumberedSteps(items: _steps.sublist(0, 2))),
  'five': (_) => _wide(
    RefractionNumberedSteps(
      items: [
        ..._steps,
        _step('Watch', 'Read the reports.'),
        _step('Improve', 'Change what did not work and begin again.'),
      ],
    ),
  ),
  'long': (_) => _wide(
    RefractionNumberedSteps(
      items: [
        _step(
          'A very long title of a step that has to wrap over more than one line of its card',
          'A long description that goes on and on, so that the card grows tall and its neighbours have to decide how tall they are going to be beside it.',
        ),
        _step('Short', 'One line.'),
        _step(
          'Supercalifragilisticexpialidocioussupercalifragilisticexpialidocious',
          'A word without a break.',
        ),
      ],
    ),
  ),
  'columns': (_) => _wide(
    RefractionNumberedSteps(
      columns: 2,
      items: [..._steps, _step('Watch', 'Read the reports.')],
    ),
  ),
  'empty': (_) => _wide(const RefractionNumberedSteps(items: [])),
  'rtl': (_) => _wide(
    Directionality(
      textDirection: TextDirection.rtl,
      child: RefractionNumberedSteps(items: _steps),
    ),
  ),
};

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

QuestionFlowDefinition _flow(
  String id,
  List<Map<String, Object?>> questions, [
  Map<String, Object?>? welcome,
]) => QuestionFlowDefinition.fromJson({
  'version': 1,
  'id': id,
  'welcome': ?welcome,
  'questions': questions,
});

final _welcome = _flow(
  'welcome',
  [
    {'id': 'name', 'type': 'short-text', 'title': 'What is your name?'},
  ],
  {
    'title': 'Tell us about your garden',
    'description': 'Three short questions, about a minute.',
  },
);

final _text = _flow('text', [
  {
    'id': 'name',
    'type': 'short-text',
    'title': 'What is your name?',
    'description': 'As you want us to say it.',
    'required': true,
    'placeholder': 'Ada Lovelace',
  },
  {'id': 'more', 'type': 'long-text', 'title': 'What do you want to grow?'},
]);

final _choice = _flow('choice', [
  {
    'id': 'intro',
    'type': 'statement',
    'title': 'Before we start',
    'description': 'Nothing is kept until you send it.',
  },
  {
    'id': 'light',
    'type': 'single-choice',
    'title': 'How much sun does the spot get over a long summer day?',
    'required': true,
    'options': [
      {
        'value': 'full',
        'label': 'Full sun',
        'description': 'Six hours or more',
      },
      {'value': 'part', 'label': 'Part sun'},
      {'value': 'shade', 'label': 'Shade'},
    ],
  },
  {'id': 'end', 'type': 'short-text', 'title': 'Anything else?'},
]);

final _many = _flow('many', [
  {
    'id': 'grow',
    'type': 'multiple-choice',
    'title': 'What will you grow?',
    'description': 'Choose any.',
    'allowOther': true,
    'options': [
      {'value': 'herbs', 'label': 'Herbs'},
      {'value': 'fruit', 'label': 'Fruit'},
    ],
  },
]);

final _yesNo = _flow('yes-no', [
  {'id': 'water', 'type': 'yes-no', 'title': 'Is there a tap nearby?'},
]);

final _rating = _flow('rating', [
  {
    'id': 'sure',
    'type': 'rating',
    'title': 'How sure are you?',
    'minLabel': 'Not at all',
    'maxLabel': 'Very',
  },
]);

final _page = _flow('page', [
  {
    'id': 'email',
    'type': 'email',
    'title': 'Your email',
    'required': true,
    'placeholder': 'name@example.com',
  },
  {'id': 'plants', 'type': 'number', 'title': 'How many plants?'},
  {
    'id': 'soil',
    'type': 'single-choice',
    'title': 'Soil',
    'settings': {'display': 'dropdown'},
    'placeholder': 'Choose one',
    'options': [
      {'value': 'clay', 'label': 'Clay'},
      {'value': 'sand', 'label': 'Sand'},
    ],
  },
  {
    'id': 'from',
    'type': 'date',
    'title': 'Start date',
    'placeholder': 'YYYY-MM-DD',
  },
]);

final _file = _flow('file', [
  {
    'id': 'photo',
    'type': 'file',
    'title': 'Add a photo of the spot',
    'accept': 'image/*',
    'maxSizeBytes': 2000000,
  },
]);

Widget _box(Widget flow) => SizedBox(width: double.infinity, child: flow);

Widget _chosen() => RefractionQuestionFlow(
  definition: _choice,
  defaultCurrentId: 'light',
  autoAdvance: false,
);

/// The whole window, as on the web, over the padding of the page around it.
Widget _full(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return Transform.translate(
    offset: const Offset(-24, -24),
    child: SizedBox(
      height: size.height,
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: size.width,
        maxWidth: size.width,
        child: RefractionQuestionFlow(
          definition: _choice,
          defaultCurrentId: 'light',
          autoAdvance: false,
          fullScreen: true,
          onClose: () {},
        ),
      ),
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  'welcome': (context) => _box(RefractionQuestionFlow(definition: _welcome)),
  'text': (context) => _box(RefractionQuestionFlow(definition: _text)),
  'choice': (context) => _box(_chosen()),
  'many': (context) => _box(RefractionQuestionFlow(definition: _many)),
  'yes-no': (context) => _box(RefractionQuestionFlow(definition: _yesNo)),
  'rating': (context) => _box(
    RefractionQuestionFlow(
      definition: _rating,
      progress: RefractionQuestionFlowProgress.count,
    ),
  ),
  'page': (context) => _box(
    RefractionQuestionFlow(
      definition: _page,
      mode: RefractionQuestionFlowMode.page,
    ),
  ),
  'file': (context) => _box(
    RefractionQuestionFlow(
      definition: _file,
      pickFiles: (_) async => const [],
      uploadFile: (_, _) async => 'x',
    ),
  ),
  'loading': (context) => _box(const RefractionQuestionFlow(loading: true)),
  'failed': (context) =>
      _box(RefractionQuestionFlow(loadError: true, onRetryLoad: () {})),
  'full': _full,
  'rtl': (context) =>
      _box(Directionality(textDirection: TextDirection.rtl, child: _chosen())),
};

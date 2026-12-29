import 'dart:async';
import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

final survey = QuestionFlowDefinition.fromJson({
  'version': 1,
  'id': 'survey',
  'welcome': {'title': 'Hello'},
  'questions': [
    {
      'id': 'name',
      'type': 'short-text',
      'title': 'Your name?',
      'required': true,
      'checkKey': 'name',
    },
    {
      'id': 'role',
      'type': 'single-choice',
      'title': 'Your role, {{name|friend}}?',
      'required': true,
      'options': [
        {'value': 'dev', 'label': 'Developer'},
        {'value': 'design', 'label': 'Designer'},
      ],
    },
    {'id': 'news', 'type': 'yes-no', 'title': 'News?'},
    {'id': 'score', 'type': 'rating', 'title': 'Score?'},
    {'id': 'notes', 'type': 'long-text', 'title': 'Notes?'},
  ],
  'endings': [
    {'id': 'end', 'title': 'Thanks, {{name}}'},
  ],
});

QuestionFlowDefinition one(Map<String, Object?> question) =>
    QuestionFlowDefinition.fromJson({
      'version': 1,
      'id': 'd',
      'questions': [question],
    });

Future<void> key(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  LogicalKeyboardKey? held,
  String? character,
}) async {
  if (held != null) await tester.sendKeyDownEvent(held);
  await tester.sendKeyEvent(key, character: character);
  if (held != null) await tester.sendKeyUpEvent(held);
  await tester.pumpAndSettle();
}

Future<void> press(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

QuestionFlowDefinition _pickOne({bool other = false}) => one({
  'id': 'role',
  'type': 'single-choice',
  'title': 'Your role?',
  'allowOther': other,
  'options': [
    {'value': 'dev', 'label': 'Developer'},
    {'value': 'design', 'label': 'Designer'},
  ],
});

void webLikeTests() {
  testWidgets('the choices are one group of radios, named by the question', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(RefractionQuestionFlow(definition: _pickOne())),
    );
    expect(find.byType(RefractionRadio<String>), findsNWidgets(2));
    expect(
      tester
          .widget<RefractionRadioSet>(find.byType(RefractionRadioSet))
          .semanticLabel,
      'Your role?',
    );
  });

  testWidgets('the letter after the last option picks Other', (tester) async {
    await tester.pumpWidget(
      themed(RefractionQuestionFlow(definition: _pickOne(other: true))),
    );
    // The group names its Tab stop after the first frame.
    await tester.pump();
    // Into the choices; the flow hears a letter only with the focus in it.
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.keyC, character: 'c');
    expect(find.byType(EditableText), findsOneWidget);
  });

  testWidgets('the title is a heading, and a mistake is an alert', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: one({
            'id': 'name',
            'type': 'short-text',
            'title': 'Your name?',
            'required': true,
          }),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.textContaining('Your name?').first),
      isSemantics(isHeader: true),
    );
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.enter);
    expect(
      tester.getSemantics(find.text('Answer this question to continue.')).role,
      SemanticsRole.alert,
    );
    handle.dispose();
  });

  testWidgets('a picked file that is not accepted is refused', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: one({
            'id': 'cv',
            'type': 'file',
            'title': 'Your CV?',
            'accept': '.pdf',
          }),
          pickFiles: (_) async => [
            QuestionFlowPickedFile(
              name: 'photo.png',
              size: 3,
              type: 'image/png',
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(RefractionFileUpload));
    await tester.pumpAndSettle();
    expect(find.textContaining('photo.png:'), findsOneWidget);
  });
}

void main() {
  webLikeTests();
  styleTests();
  fullScreenTests();
  testWidgets('is answered from start to end with the keyboard', (
    tester,
  ) async {
    final sent = <QuestionFlowResponse>[];
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: survey,
          responseId: 'r1',
          onSubmit: (result) async => sent.add(result),
        ),
      ),
    );
    await press(tester, 'Start');
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Answer this question to continue.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Sam');
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.textContaining('Your role, Sam?'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.keyA, character: 'a');
    expect(find.textContaining('News?'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.keyY, character: 'y');
    expect(find.textContaining('Score?'), findsOneWidget);
    await key(
      tester,
      LogicalKeyboardKey.arrowUp,
      held: LogicalKeyboardKey.altLeft,
    );
    expect(find.textContaining('News?'), findsOneWidget);
    await key(
      tester,
      LogicalKeyboardKey.arrowDown,
      held: LogicalKeyboardKey.altLeft,
    );
    await key(tester, LogicalKeyboardKey.digit4, character: '4');
    expect(find.textContaining('Notes?'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Hello');
    await key(tester, LogicalKeyboardKey.enter);
    expect(sent, isEmpty);
    await key(
      tester,
      LogicalKeyboardKey.enter,
      held: LogicalKeyboardKey.controlLeft,
    );
    expect(sent.single.toJson(), {
      'definitionId': 'survey',
      'responseId': 'r1',
      'endingId': 'end',
      'answers': [
        {'questionId': 'name', 'type': 'short-text', 'value': 'Sam'},
        {'questionId': 'role', 'type': 'single-choice', 'value': 'dev'},
        {'questionId': 'news', 'type': 'yes-no', 'value': true},
        {'questionId': 'score', 'type': 'rating', 'value': 4},
        {'questionId': 'notes', 'type': 'long-text', 'value': 'Hello'},
      ],
    });
    expect(find.text('Thanks, Sam'), findsOneWidget);
  });

  testWidgets('system Back goes one question back', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(definition: survey, defaultCurrentId: 'role'),
      ),
    );
    await press(tester, 'Designer');
    expect(find.textContaining('News?'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('Your role'), findsOneWidget);
  });

  testWidgets('keeps the answers when sending fails, and never sends twice', (
    tester,
  ) async {
    final ids = <String>[];
    var gate = Completer<void>();
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: survey,
          defaultCurrentId: 'notes',
          defaultAnswers: const {'name': 'Sam', 'role': 'dev'},
          onSubmit: (result) {
            ids.add(result.responseId);
            return gate.future;
          },
        ),
      ),
    );
    await tester.tap(find.text('Submit'));
    await tester.pump();
    await tester.tap(find.byType(RefractionButton).last);
    await tester.pump();
    expect(ids, hasLength(1));
    gate.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    expect(find.textContaining('still here'), findsOneWidget);
    gate = Completer<void>()..complete();
    await press(tester, 'Try again');
    expect(ids[1], ids[0]);
    expect(find.text('Thanks, Sam'), findsOneWidget);
  });

  testWidgets('checks with the app, and saves the latest draft only', (
    tester,
  ) async {
    final drafts = <QuestionFlowResponse>[];
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: survey,
          defaultCurrentId: 'name',
          checkAnswer: (_, value, _) async =>
              value == 'Sam' ? 'That name is taken.' : null,
          saveProgress: (draft) async {
            drafts.add(draft);
            throw Exception('no');
          },
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'Sam');
    await press(tester, 'Continue');
    expect(find.text('That name is taken.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'An');
    await tester.enterText(find.byType(EditableText), 'Ana');
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(drafts.single.toAnswers(), {'name': 'Ana'});
    expect(find.text('Your progress is not saved yet.'), findsOneWidget);
    await press(tester, 'Continue');
    expect(find.textContaining('Your role, Ana?'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
  });

  testWidgets('goes on while a dropped check is still under way', (
    tester,
  ) async {
    final answered = <Completer<String?>>[];
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: survey,
          defaultCurrentId: 'name',
          checkAnswer: (_, _, _) {
            answered.add(Completer());
            return answered.last.future;
          },
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'Sam');
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'Ada');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(answered, hasLength(2));
    // The dropped check says something at last: nothing happens.
    answered[0].complete('That name is taken.');
    await tester.pump();
    expect(find.text('That name is taken.'), findsNothing);
    await tester.tap(find.byType(RefractionButton).last);
    await tester.pump();
    expect(answered, hasLength(2));
    answered[1].complete(null);
    await tester.pumpAndSettle();
    expect(find.textContaining('Your role, Ada?'), findsOneWidget);
  });

  testWidgets('saves the draft again after a failed submit', (tester) async {
    final drafts = <QuestionFlowResponse>[];
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: survey,
          defaultCurrentId: 'notes',
          defaultAnswers: const {'name': 'Sam', 'role': 'dev'},
          saveProgress: (draft) async => drafts.add(draft),
          onSubmit: (_) async => throw Exception('offline'),
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'Last words');
    await press(tester, 'Submit');
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(drafts.single.currentId, 'notes');
    expect(drafts.single.toAnswers()['notes'], 'Last words');
  });

  testWidgets('does not keep a file that there is nowhere to send', (
    tester,
  ) async {
    final changes = <Map<String, Object?>>[];
    final sent = <QuestionFlowResponse>[];
    final said = <String>[];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) => said.add(message ?? '');
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: one({'id': 'cv', 'type': 'file', 'title': 'CV?'}),
          pickFiles: (_) async => const [
            QuestionFlowPickedFile(name: 'cv.pdf', size: 3),
          ],
          onAnswersChange: changes.add,
          onSubmit: (result) async => sent.add(result),
        ),
      ),
    );
    await press(tester, 'Drop files here or click to upload');
    debugPrint = print;
    expect(find.text('The upload failed.'), findsWidgets);
    expect(changes.every((a) => (a['cv']! as List).isEmpty), isTrue);
    expect(said.single, contains('uploadFile'));
    await press(tester, 'Submit');
    expect(sent, isEmpty);
  });

  testWidgets('one at a time has a large title and rows with a tick', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: survey,
          defaultCurrentId: 'role',
          autoAdvance: false,
          style: const RefractionQuestionFlowStyle(
            choiceChosenBorderColor: Color(0xFF008000),
          ),
        ),
      ),
    );
    double size(String text) => tester
        .widget<Text>(find.textContaining(text))
        .textSpan!
        .style!
        .fontSize!;
    final large = size('Your role');
    expect(findLineIcon(RefractionIcons.checkBold), findsNothing);
    final rows = find.byType(RefractionRadio<String>);
    final first = tester.getRect(find.text('Developer'));
    final second = tester.getRect(find.text('Designer'));
    expect(second.center.dy - first.center.dy, greaterThanOrEqualTo(52));
    expect(rows, findsNWidgets(2));
    // The whole row is pressable, far from its words.
    await tester.tapAt(Offset(first.left + 400, first.center.dy));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<RefractionIcon>(findLineIcon(RefractionIcons.checkBold))
          .color,
      const Color(0xFF008000),
    );

    tester.view
      ..physicalSize = const Size(390, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    expect(size('Your role'), lessThan(large));
  });

  testWidgets('on a page keeps plain controls, with room for their ring', (
    tester,
  ) async {
    // Narrower than the flow's own width, so nothing centres it away from the
    // edge.
    tester.view
      ..physicalSize = const Size(390, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: survey,
          mode: RefractionQuestionFlowMode.page,
        ),
      ),
    );
    expect(findLineIcon(RefractionIcons.checkBold), findsNothing);
    final flow = tester.getRect(
      find
          .descendant(
            of: find.byType(RefractionQuestionFlow),
            matching: find.byType(SingleChildScrollView),
          )
          .first,
    );
    final radio = tester.getRect(find.byType(RefractionRadio<bool>).first);
    expect(radio.left - flow.left, greaterThanOrEqualTo(4));
  });

  testWidgets('loads options, drops stale results, and tries again', (
    tester,
  ) async {
    final calls = <Completer<List<QuestionFlowOption>>>[];
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: one({
            'id': 'city',
            'type': 'single-choice',
            'title': 'City?',
            'optionsKey': 'c',
          }),
          loadOptions: (_, {required query, required answers}) {
            calls.add(Completer());
            return calls.last.future;
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('Loading the choices'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'pa');
    await tester.pump(const Duration(milliseconds: 300));
    calls[1].complete(const [QuestionFlowOption(value: 'par', label: 'Paris')]);
    calls[0].complete(const [QuestionFlowOption(value: 'old', label: 'Old')]);
    await tester.pumpAndSettle();
    expect(find.text('Paris'), findsOneWidget);
    expect(find.text('Old'), findsNothing);
    await tester.enterText(find.byType(EditableText), 'zz');
    await tester.pump(const Duration(milliseconds: 300));
    calls[2].completeError(Exception('x'));
    await tester.pumpAndSettle();
    expect(find.text('The choices could not be loaded.'), findsOneWidget);
    await press(tester, 'Try again');
    await tester.pump(const Duration(milliseconds: 1));
    calls[3].complete(const []);
    await tester.pumpAndSettle();
    expect(find.text('Nothing found.'), findsOneWidget);
  });

  testWidgets('stores what the upload returned, after a second try', (
    tester,
  ) async {
    var tries = 0;
    final sent = <QuestionFlowResponse>[];
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: one({
            'id': 'cv',
            'type': 'file',
            'title': 'CV?',
            'required': true,
          }),
          pickFiles: (_) async => const [
            QuestionFlowPickedFile(name: 'cv.pdf', size: 3),
          ],
          uploadFile: (file, _) async {
            if (++tries == 1) throw Exception('x');
            return {'url': '/f/1', 'name': file.name};
          },
          onSubmit: (result) async => sent.add(result),
        ),
      ),
    );
    await press(tester, 'Drop files here or click to upload');
    await press(tester, 'Submit');
    expect(find.text('The upload failed.'), findsWidgets);
    await tester.tap(find.bySemanticsLabel(RegExp('Retry cv.pdf')).first);
    await tester.pumpAndSettle();
    await press(tester, 'Submit');
    expect(sent.single.answers.single.value, [
      {'url': '/f/1', 'name': 'cv.pdf'},
    ]);
  });

  testWidgets('asks all that apply on one page, and names every error', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: survey,
          mode: RefractionQuestionFlowMode.page,
        ),
      ),
    );
    await press(tester, 'Submit');
    expect(find.text('Answer this question to continue.'), findsNWidgets(2));
  });

  testWidgets('takes several choices, words of their own and a number', (
    tester,
  ) async {
    final sent = <QuestionFlowResponse>[];
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          definition: QuestionFlowDefinition.fromJson({
            'version': 1,
            'id': 'd',
            'questions': [
              {
                'id': 'tools',
                'type': 'multiple-choice',
                'title': 'Tools?',
                'allowOther': true,
                'options': [
                  {'value': 'a', 'label': 'Alpha'},
                  {'value': 'b', 'label': 'Beta'},
                ],
              },
              {'id': 'years', 'type': 'number', 'title': 'Years?', 'max': 50},
            ],
          }),
          onSubmit: (result) async => sent.add(result),
        ),
      ),
    );
    await press(tester, 'Beta');
    await press(tester, 'Other');
    await tester.enterText(find.byType(EditableText), 'Gamma');
    await press(tester, 'Continue');
    await tester.enterText(find.byType(EditableText), '99');
    await press(tester, 'Submit');
    expect(sent, isEmpty);
    await tester.enterText(find.byType(EditableText), '7');
    await press(tester, 'Submit');
    expect(sent.single.toAnswers(), {
      'tools': ['b', 'Gamma'],
      'years': 7,
    });
  });

  testWidgets('shows loading, a failed load and a custom type', (tester) async {
    var retried = false;
    await tester.pumpWidget(themed(const RefractionQuestionFlow()));
    expect(find.text('Loading the questions'), findsOneWidget);
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          loadError: true,
          onRetryLoad: () => retried = true,
        ),
      ),
    );
    await press(tester, 'Try again');
    expect(retried, isTrue);
    await tester.pumpWidget(
      themed(
        RefractionQuestionFlow(
          key: const ValueKey('custom'),
          definition: one({'id': 'c', 'type': 'colour', 'title': 'Colour?'}),
          questionTypes: {
            'colour': (flow) => TextButton(
              onPressed: () => flow.setValue('red'),
              child: Text('${flow.value ?? 'none'}'),
            ),
          },
        ),
      ),
    );
    await press(tester, 'none');
    expect(find.text('red'), findsOneWidget);
  });

  testWidgets('fits a phone at twice the text size, above the keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: RefractionQuestionFlow(
                definition: survey,
                defaultCurrentId: 'role',
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      themed(
        Scaffold(
          body: RefractionQuestionFlow(
            definition: survey,
            defaultCurrentId: 'name',
          ),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    tester.view.viewInsets = const FakeViewPadding(bottom: 420);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.text('Continue')).dy, lessThan(640 - 420));
  });

  for (final (name, id) in [
    ('a choice', 'role'),
    ('a text', 'name'),
    ('a rating', 'score'),
  ]) {
    expectReadableInEveryTheme(
      'question flow at $name',
      () => RefractionQuestionFlow(definition: survey, defaultCurrentId: id),
    );
  }
}

// The style wins over the theme's style, which wins over the tokens.
void styleTests() {
  testWidgets('takes its look from the style, then the theme, then tokens', (
    tester,
  ) async {
    Future<double?> size(
      RefractionQuestionFlowStyle? own, {
      bool themed_ = false,
    }) async {
      var data = RefractionThemeData.minimalLight();
      if (themed_) {
        data = data.copyWith(
          componentStyles: const [
            RefractionQuestionFlowStyle(titleStyle: TextStyle(fontSize: 30)),
          ],
        );
      }
      await tester.pumpWidget(
        themed(
          RefractionQuestionFlow(
            definition: survey,
            defaultCurrentId: 'name',
            style: own,
          ),
          theme: data,
        ),
      );
      await tester.pumpAndSettle();
      return tester
          .widget<Text>(find.textContaining('Your name?'))
          .textSpan!
          .style!
          .fontSize;
    }

    final token = await size(null);
    expect(await size(null, themed_: true), 30);
    expect(
      await size(
        const RefractionQuestionFlowStyle(titleStyle: TextStyle(fontSize: 40)),
        themed_: true,
      ),
      40,
    );
    expect(token, isNot(30));
  });
}

void fullScreenTests() {
  Widget app(Widget flow) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight(),
      child: flow,
    ),
  );
  double bottomOf(WidgetTester tester, String text) =>
      tester.getBottomLeft(find.widgetWithText(RefractionButton, text)).dy;

  testWidgets('full screen keeps progress and buttons in place, above the '
      'keyboard too', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var closed = 0;
    await tester.pumpWidget(
      app(
        RefractionQuestionFlow(
          fullScreen: true,
          definition: survey,
          logo: const Text('Brand'),
          onClose: () => closed++,
        ),
      ),
    );
    expect(tester.getSize(find.byType(RefractionQuestionFlow)).height, 700);
    // The welcome is in the middle of what is between the top and the button.
    expect(tester.getCenter(find.text('Hello')).dy, closeTo(345, 40));
    expect(bottomOf(tester, 'Start'), greaterThan(640));
    await press(tester, 'Start');
    expect(
      tester.getTopLeft(find.byType(RefractionProgressDisplay)).dy,
      lessThan(100),
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(bottomOf(tester, 'Continue'), lessThanOrEqualTo(400));
    await tester.enterText(find.byType(EditableText), 'Sam');
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.textContaining('Your role, Sam?'), findsOneWidget);
    await tester.tap(findLineIcon(RefractionIcons.close));
    expect(closed, 1);
    expect(find.bySemanticsLabel('Close'), findsOneWidget);
  });

  testWidgets('full screen scrolls a long question from its top', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 500)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Map<String, Object?> long(String id) => {
      'id': id,
      'type': 'multiple-choice',
      'title': 'Question $id',
      'options': [
        for (var i = 0; i < 20; i++) {'value': '$i', 'label': '$id $i'},
      ],
    };
    await tester.pumpWidget(
      app(
        RefractionQuestionFlow(
          fullScreen: true,
          definition: QuestionFlowDefinition.fromJson({
            'version': 1,
            'id': 'd',
            'questions': [long('a'), long('b')],
          }),
          style: const RefractionQuestionFlowStyle(
            background: BoxDecoration(color: Color(0xFF123456)),
          ),
        ),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration == const BoxDecoration(color: Color(0xFF123456)),
      ),
      findsOneWidget,
    );
    final before = bottomOf(tester, 'Continue');
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(bottomOf(tester, 'Continue'), before);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.textContaining('Question b')).dy,
      inInclusiveRange(0, 200),
    );
  });
}

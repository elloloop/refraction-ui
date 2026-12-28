import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// The same file that the TypeScript tests run, so the two cannot drift.
final Map<String, Object?> fixture =
    jsonDecode(
          File(
            '../question-flow/__tests__/fixtures/question-flow.json',
          ).readAsStringSync(),
        )
        as Map<String, Object?>;

QuestionFlowDefinition definition(Object? name) =>
    QuestionFlowDefinition.fromJson(
      ((fixture['definitions'] as Map)[name] as Map).cast<String, Object?>(),
    );

void main() {
  group('the shared fixture', () {
    test('has definitions that are sound, and they survive JSON', () {
      for (final entry in (fixture['definitions'] as Map).entries) {
        expect(validateDefinition(entry.value), isEmpty);
        expect(definition(entry.key).toJson(), entry.value);
      }
    });

    for (final one in (fixture['cases'] as List).cast<Map<String, Object?>>()) {
      test('${one['name']}', () {
        final flow = definition(one['definition']);
        final answers = (one['answers'] as Map).cast<String, Object?>();
        expect([
          for (final q in questionPath(flow, answers)) q.id,
        ], one['path']);
        final checked = validateResponse(flow, answers);
        expect({
          for (final entry in checked.problems.entries)
            entry.key: entry.value.code,
        }, one['problems']);
        expect(checked.valid, (one['problems'] as Map).isEmpty);
        if (one['kept'] != null) expect(checked.answers, one['kept']);
        expect(questionFlowEnding(flow, answers)?.id, one['ending']);
        for (final step in (one['progress'] as List? ?? const [])) {
          final [id, current, total] = step as List;
          expect(questionProgress(flow, answers, id as String), (
            current: current,
            total: total,
          ));
        }
      });
    }

    for (final one
        in (fixture['invalid'] as List).cast<Map<String, Object?>>()) {
      test('refuses ${one['name']}', () {
        expect([
          for (final problem in validateDefinition(one['definition']))
            problem.path,
        ], one['errors']);
      });
    }
  });

  test('builds a result that can be stored, and a draft', () {
    final flow = definition('signup');
    final answers = <String, Object?>{
      'name': 'Sam',
      'role': 'other',
      'years': 4,
      'news': false,
    };
    expect(buildQuestionFlowResult(flow, answers, 'r1').toJson(), {
      'definitionId': 'signup',
      'definitionRevision': '3',
      'responseId': 'r1',
      'endingId': 'quiet',
      'answers': [
        {'questionId': 'name', 'type': 'short-text', 'value': 'Sam'},
        {'questionId': 'role', 'type': 'single-choice', 'value': 'other'},
        {'questionId': 'news', 'type': 'yes-no', 'value': false},
      ],
    });
    final draft = buildQuestionFlowDraft(flow, answers, 'r1', 'news');
    expect(QuestionFlowResponse.fromJson(draft.toJson()).toAnswers(), answers);
    expect(createQuestionFlowResponseId(), matches(r'^[0-9a-f]{32}$'));
  });

  test('puts answers into words as plain text', () {
    final flow = definition('signup');
    expect(
      recallAnswers('Hi {{name|friend}}{{gone}}', flow, const {}),
      'Hi friend',
    );
    expect(
      recallAnswers('{{role}}: {{languages}}', flow, const {
        'role': 'developer',
        'languages': ['go', 'rust'],
      }),
      'Developer: Go, Rust',
    );
  });

  group('text made to be slow', () {
    const email = QuestionFlowQuestion(id: 'mail', type: 'email', title: 'M');
    const flow = QuestionFlowDefinition(id: 'slow', questions: [email]);

    test('takes real addresses and refuses broken ones', () {
      for (final good in ['a@b.co', 'first.last+tag@mail.example.co.uk']) {
        expect(validateAnswer(email, good), isNull, reason: good);
      }
      for (final bad in ['a@b', 'a@b.', 'a@.co', 'a@b..co', 'a@b@c.co']) {
        expect(validateAnswer(email, bad), isNotNull, reason: bad);
      }
    });

    test('answers at once', () {
      final watch = Stopwatch()..start();
      expect(validateAnswer(email, '!@!.${'!.' * 100000}'), isNotNull);
      final text = '{{{{z${' ' * 200000}';
      expect(recallAnswers(text, flow, const {}), text);
      expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    });

    test('still reads a name with spaces around it', () {
      expect(
        recallAnswers('To {{ mail }}{{ gone | nobody }}', flow, const {
          'mail': 'a@b.co',
        }),
        'To a@b.conobody',
      );
    });
  });
}

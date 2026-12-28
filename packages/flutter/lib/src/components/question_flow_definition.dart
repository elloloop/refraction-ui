/// The questions of a question flow as data, and what decides the way through
/// them. Plain Dart, so a server can use it too. The same JSON and the same
/// rules as `@refraction-ui/question-flow`.
library;

import 'dart:convert';
import 'dart:math' as math;

/// The answers by question id: text, a number, a bool, a list of choices, a
/// date as `YYYY-MM-DD`, or what an upload returned. All of it is plain JSON.
typedef QuestionFlowAnswers = Map<String, Object?>;

/// The target of a `next` rule that ends the flow.
const String questionFlowEnd = 'end';

/// The longest `pattern` a definition may carry.
const int questionFlowMaxPatternLength = 200;

const List<String> _operators = [
  'equals',
  'not-equals',
  'includes',
  'greater',
  'less',
  'answered',
  'not-answered',
];

Map<String, Object?> _object(Object? value) =>
    (value as Map).cast<String, Object?>();

/// Leaves out what is not there.
Map<String, Object?> _json(Map<String, Object?> from) => {
  for (final entry in from.entries)
    if (entry.value != null) entry.key: entry.value,
};

List<T>? _list<T>(Object? value, T Function(Map<String, Object?>) read) =>
    value == null
    ? null
    : [for (final one in value as List) read(_object(one))];

/// One thing to choose.
class QuestionFlowOption {
  const QuestionFlowOption({
    required this.value,
    required this.label,
    this.description,
  });

  factory QuestionFlowOption.fromJson(Map<String, Object?> json) =>
      QuestionFlowOption(
        value: json['value'] as String,
        label: json['label'] as String,
        description: json['description'] as String?,
      );

  final String value;
  final String label;
  final String? description;

  Map<String, Object?> toJson() =>
      _json({'value': value, 'label': label, 'description': description});
}

/// Where to go from a question, when [when] holds.
class QuestionFlowRule {
  const QuestionFlowRule({required this.to, this.when});

  factory QuestionFlowRule.fromJson(Map<String, Object?> json) =>
      QuestionFlowRule(
        to: json['to'] as String,
        when: json['when'] == null ? null : _object(json['when']),
      );

  /// A question id, or `end`.
  final String to;

  /// A condition, as in the JSON.
  final Map<String, Object?>? when;

  Map<String, Object?> toJson() => _json({'when': when, 'to': to});
}

/// One question.
class QuestionFlowQuestion {
  const QuestionFlowQuestion({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    this.required = false,
    this.showWhen,
    this.next,
    this.defaultValue,
    this.buttonLabel,
    this.checkKey,
    this.optionsKey,
    this.settings,
    this.options,
    this.allowOther = false,
    this.min,
    this.max,
    this.minLength,
    this.maxLength,
    this.pattern,
    this.patternMessage,
    this.placeholder,
    this.minLabel,
    this.maxLabel,
    this.accept,
    this.maxSizeBytes,
    this.maxFiles,
  });

  factory QuestionFlowQuestion.fromJson(Map<String, Object?> json) =>
      QuestionFlowQuestion(
        id: json['id'] as String,
        type: json['type'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        required: json['required'] == true,
        showWhen: json['showWhen'] == null ? null : _object(json['showWhen']),
        next: _list(json['next'], QuestionFlowRule.fromJson),
        defaultValue: json['defaultValue'],
        buttonLabel: json['buttonLabel'] as String?,
        checkKey: json['checkKey'] as String?,
        optionsKey: json['optionsKey'] as String?,
        settings: json['settings'] == null ? null : _object(json['settings']),
        options: _list(json['options'], QuestionFlowOption.fromJson),
        allowOther: json['allowOther'] == true,
        min: json['min'],
        max: json['max'],
        minLength: (json['minLength'] as num?)?.toInt(),
        maxLength: (json['maxLength'] as num?)?.toInt(),
        pattern: json['pattern'] as String?,
        patternMessage: json['patternMessage'] as String?,
        placeholder: json['placeholder'] as String?,
        minLabel: json['minLabel'] as String?,
        maxLabel: json['maxLabel'] as String?,
        accept: json['accept'] as String?,
        maxSizeBytes: (json['maxSizeBytes'] as num?)?.toInt(),
        maxFiles: (json['maxFiles'] as num?)?.toInt(),
      );

  final String id;

  /// A built-in type, such as `short-text`, or a type the app draws.
  final String type;
  final String title;
  final String? description;
  final bool required;

  /// A condition, as in the JSON.
  final Map<String, Object?>? showWhen;
  final List<QuestionFlowRule>? next;
  final Object? defaultValue;
  final String? buttonLabel;
  final String? checkKey;
  final String? optionsKey;

  /// Anything a custom type needs.
  final Map<String, Object?>? settings;
  final List<QuestionFlowOption>? options;
  final bool allowOther;

  /// A number, or a date as `YYYY-MM-DD`.
  final Object? min;
  final Object? max;
  final int? minLength;
  final int? maxLength;
  final String? pattern;
  final String? patternMessage;
  final String? placeholder;
  final String? minLabel;
  final String? maxLabel;
  final String? accept;
  final int? maxSizeBytes;
  final int? maxFiles;

  Map<String, Object?> toJson() => _json({
    'id': id,
    'type': type,
    'title': title,
    'description': description,
    'required': required ? true : null,
    'showWhen': showWhen,
    'next': next?.map((rule) => rule.toJson()).toList(),
    'defaultValue': defaultValue,
    'buttonLabel': buttonLabel,
    'checkKey': checkKey,
    'optionsKey': optionsKey,
    'settings': settings,
    'options': options?.map((option) => option.toJson()).toList(),
    'allowOther': allowOther ? true : null,
    'min': min,
    'max': max,
    'minLength': minLength,
    'maxLength': maxLength,
    'pattern': pattern,
    'patternMessage': patternMessage,
    'placeholder': placeholder,
    'minLabel': minLabel,
    'maxLabel': maxLabel,
    'accept': accept,
    'maxSizeBytes': maxSizeBytes,
    'maxFiles': maxFiles,
  });
}

/// What is said at the end.
class QuestionFlowEnding {
  const QuestionFlowEnding({
    required this.id,
    required this.title,
    this.description,
    this.when,
  });

  factory QuestionFlowEnding.fromJson(Map<String, Object?> json) =>
      QuestionFlowEnding(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        when: json['when'] == null ? null : _object(json['when']),
      );

  final String id;
  final String title;
  final String? description;
  final Map<String, Object?>? when;

  Map<String, Object?> toJson() => _json({
    'id': id,
    'title': title,
    'description': description,
    'when': when,
  });
}

/// What is said before the first question.
class QuestionFlowWelcome {
  const QuestionFlowWelcome({
    required this.title,
    this.description,
    this.buttonLabel,
  });

  factory QuestionFlowWelcome.fromJson(Map<String, Object?> json) =>
      QuestionFlowWelcome(
        title: json['title'] as String,
        description: json['description'] as String?,
        buttonLabel: json['buttonLabel'] as String?,
      );

  final String title;
  final String? description;
  final String? buttonLabel;

  Map<String, Object?> toJson() => _json({
    'title': title,
    'description': description,
    'buttonLabel': buttonLabel,
  });
}

/// The questions of a flow. Check JSON from outside with [validateDefinition]
/// before [QuestionFlowDefinition.fromJson].
class QuestionFlowDefinition {
  const QuestionFlowDefinition({
    required this.id,
    required this.questions,
    this.version = 1,
    this.revision,
    this.welcome,
    this.endings,
  });

  factory QuestionFlowDefinition.fromJson(Map<String, Object?> json) =>
      QuestionFlowDefinition(
        version: (json['version'] as num).toInt(),
        id: json['id'] as String,
        revision: json['revision'] as String?,
        welcome: json['welcome'] == null
            ? null
            : QuestionFlowWelcome.fromJson(_object(json['welcome'])),
        questions: _list(json['questions'], QuestionFlowQuestion.fromJson)!,
        endings: _list(json['endings'], QuestionFlowEnding.fromJson),
      );

  final int version;
  final String id;

  /// Stored with every answer, so it can be matched to the questions as asked.
  final String? revision;
  final QuestionFlowWelcome? welcome;
  final List<QuestionFlowQuestion> questions;
  final List<QuestionFlowEnding>? endings;

  Map<String, Object?> toJson() => _json({
    'version': version,
    'id': id,
    'revision': revision,
    'welcome': welcome?.toJson(),
    'questions': [for (final question in questions) question.toJson()],
    'endings': endings?.map((ending) => ending.toJson()).toList(),
  });

  int _indexOf(String id) =>
      questions.indexWhere((question) => question.id == id);

  String _after(int index) =>
      index + 1 < questions.length ? questions[index + 1].id : questionFlowEnd;
}

/// One answer as it is stored.
class QuestionFlowStoredAnswer {
  const QuestionFlowStoredAnswer({
    required this.questionId,
    required this.type,
    required this.value,
  });

  factory QuestionFlowStoredAnswer.fromJson(Map<String, Object?> json) =>
      QuestionFlowStoredAnswer(
        questionId: json['questionId'] as String,
        type: json['type'] as String,
        value: json['value'],
      );

  final String questionId;
  final String type;
  final Object? value;

  Map<String, Object?> toJson() => {
    'questionId': questionId,
    'type': type,
    'value': value,
  };
}

/// What `onSubmit` and `saveProgress` get.
class QuestionFlowResponse {
  const QuestionFlowResponse({
    required this.definitionId,
    required this.responseId,
    required this.answers,
    this.definitionRevision,
    this.endingId,
    this.currentId,
  });

  factory QuestionFlowResponse.fromJson(Map<String, Object?> json) =>
      QuestionFlowResponse(
        definitionId: json['definitionId'] as String,
        definitionRevision: json['definitionRevision'] as String?,
        responseId: json['responseId'] as String,
        answers: _list(json['answers'], QuestionFlowStoredAnswer.fromJson)!,
        endingId: json['endingId'] as String?,
        currentId: json['currentId'] as String?,
      );

  final String definitionId;
  final String? definitionRevision;

  /// The same for every draft and every retry of one response.
  final String responseId;
  final List<QuestionFlowStoredAnswer> answers;
  final String? endingId;
  final String? currentId;

  /// The answers by question id, as `defaultAnswers` takes them.
  QuestionFlowAnswers toAnswers() => {
    for (final answer in answers) answer.questionId: answer.value,
  };

  Map<String, Object?> toJson() => _json({
    'definitionId': definitionId,
    'definitionRevision': definitionRevision,
    'responseId': responseId,
    'answers': [for (final answer in answers) answer.toJson()],
    'endingId': endingId,
    'currentId': currentId,
  });
}

/// Every word the flow says, for translation. `{limit}`, `{current}` and
/// `{total}` are filled in.
class QuestionFlowLabels {
  const QuestionFlowLabels({
    this.start = 'Start',
    this.continueLabel = 'Continue',
    this.submit = 'Submit',
    this.back = 'Back',
    this.close = 'Close',
    this.retry = 'Try again',
    this.yes = 'Yes',
    this.no = 'No',
    this.other = 'Other',
    this.otherPlaceholder = 'Write your answer',
    this.optional = 'Optional',
    this.progress = 'Question {current} of {total}',
    this.search = 'Search',
    this.loading = 'Loading the choices',
    this.noOptions = 'Nothing found.',
    this.optionsFailed = 'The choices could not be loaded.',
    this.loadingFlow = 'Loading the questions',
    this.flowFailed = 'The questions could not be loaded.',
    this.submitting = 'Sending',
    this.submitFailed =
        'Your answers could not be sent. They are all still here.',
    this.saveFailed = 'Your progress is not saved yet.',
    this.checkFailed = 'The answer could not be checked. Try again.',
    this.uploading = 'Wait for the upload to finish.',
    this.uploadFailed = 'The upload failed.',
    this.file = 'File {current}',
    this.done = 'Thank you. Your answers are sent.',
    this.hintEnter = 'Press Enter to continue',
    this.required = 'Answer this question to continue.',
    this.invalid = 'This answer is not valid.',
    this.email = 'Enter an email address, such as name@example.com.',
    this.number = 'Enter a number.',
    this.date = 'Enter a date.',
    this.min = 'Enter {limit} or more.',
    this.max = 'Enter {limit} or less.',
    this.minChoices = 'Choose at least {limit}.',
    this.maxChoices = 'Choose {limit} at most.',
    this.minDate = 'Enter {limit} or later.',
    this.maxDate = 'Enter {limit} or earlier.',
    this.minLength = 'Write at least {limit} characters.',
    this.maxLength = 'Write {limit} characters at most.',
    this.pattern = 'This is not in the right form.',
    this.option = 'Choose one of the choices.',
    this.maxFiles = 'Add {limit} files at most.',
  });

  final String start;
  final String continueLabel;
  final String submit;
  final String back;
  final String close;
  final String retry;
  final String yes;
  final String no;
  final String other;
  final String otherPlaceholder;
  final String optional;
  final String progress;
  final String search;
  final String loading;
  final String noOptions;
  final String optionsFailed;
  final String loadingFlow;
  final String flowFailed;
  final String submitting;
  final String submitFailed;
  final String saveFailed;
  final String checkFailed;
  final String uploading;
  final String uploadFailed;
  final String file;
  final String done;
  final String hintEnter;
  final String required;
  final String invalid;
  final String email;
  final String number;
  final String date;
  final String min;
  final String max;
  final String minChoices;
  final String maxChoices;
  final String minDate;
  final String maxDate;
  final String minLength;
  final String maxLength;
  final String pattern;
  final String option;
  final String maxFiles;
}

/// A label with its `{words}` filled in.
String fillQuestionFlowLabel(String label, Map<String, Object> words) =>
    label.replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
      (match) => words.containsKey(match[1]) ? '${words[match[1]]}' : match[0]!,
    );

/// Whether there is no answer. `false` and `0` are answers.
bool isEmptyAnswer(Object? value) =>
    value == null ||
    (value is String && value.trim().isEmpty) ||
    (value is List && value.isEmpty);

bool _same(Object? a, Object? b) {
  if (a is List && b is List) {
    return a.length == b.length &&
        Iterable<int>.generate(a.length).every((i) => _same(a[i], b[i]));
  }
  if (a is Map && b is Map) {
    return a.length == b.length &&
        a.keys.every((key) => b.containsKey(key) && _same(a[key], b[key]));
  }
  return a == b;
}

/// Numbers compare as numbers, dates (`YYYY-MM-DD`) as text.
int _compare(Object? a, Object? b) {
  if (a is num && b is num) return a.compareTo(b);
  if (a is String && b is String) return a.compareTo(b);
  return 0;
}

bool evaluateQuestionCondition(
  Map<String, Object?> condition,
  QuestionFlowAnswers answers,
) {
  List<Map<String, Object?>> parts(Object? value) => [
    for (final part in value as List) _object(part),
  ];
  if (condition.containsKey('all')) {
    return parts(
      condition['all'],
    ).every((part) => evaluateQuestionCondition(part, answers));
  }
  if (condition.containsKey('any')) {
    return parts(
      condition['any'],
    ).any((part) => evaluateQuestionCondition(part, answers));
  }
  if (condition.containsKey('not')) {
    return !evaluateQuestionCondition(_object(condition['not']), answers);
  }
  final answer = answers[condition['question']];
  final answered = !isEmptyAnswer(answer);
  final value = condition['value'];
  return switch (condition['is']) {
    'answered' => answered,
    'not-answered' => !answered,
    'not-equals' => !answered || !_same(answer, value),
    'equals' => answered && _same(answer, value),
    'includes' =>
      answered &&
          (answer is List
              ? answer.any((part) => _same(part, value))
              : answer is String && value is String && answer.contains(value)),
    'greater' => answered && _compare(answer, value) > 0,
    'less' => answered && _compare(answer, value) < 0,
    _ => false,
  };
}

/// The questions that apply, in order. A condition sees only the answers on
/// the path before it.
List<QuestionFlowQuestion> questionPath(
  QuestionFlowDefinition definition,
  QuestionFlowAnswers answers,
) {
  final path = <QuestionFlowQuestion>[];
  final seen = <String, Object?>{};
  final visited = <int>{};
  var index = 0;
  while (index >= 0 &&
      index < definition.questions.length &&
      visited.add(index)) {
    final question = definition.questions[index];
    final String target;
    final showWhen = question.showWhen;
    if (showWhen != null && !evaluateQuestionCondition(showWhen, seen)) {
      target = definition._after(index);
    } else {
      path.add(question);
      if (answers[question.id] != null) {
        seen[question.id] = answers[question.id];
      }
      target =
          question.next
              ?.where(
                (rule) =>
                    rule.when == null ||
                    evaluateQuestionCondition(rule.when!, seen),
              )
              .firstOrNull
              ?.to ??
          definition._after(index);
    }
    index = definition._indexOf(target);
  }
  return path;
}

bool _stored(QuestionFlowQuestion question, QuestionFlowAnswers answers) =>
    question.type != 'statement' && !isEmptyAnswer(answers[question.id]);

/// The answers of the questions that apply.
QuestionFlowAnswers answersOnPath(
  QuestionFlowDefinition definition,
  QuestionFlowAnswers answers,
) => {
  for (final question in questionPath(definition, answers))
    if (_stored(question, answers)) question.id: answers[question.id],
};

Iterable<Object?> _questionsOf(Map<String, Object?> condition) {
  final many = condition['all'] ?? condition['any'];
  if (many is List) {
    return many.expand((part) => _questionsOf(_object(part)));
  }
  if (condition['not'] != null) return _questionsOf(_object(condition['not']));
  return [condition['question']];
}

List<String> _possibleTargets(QuestionFlowDefinition definition, int index) {
  final rules = definition.questions[index].next ?? const [];
  return [
    for (final rule in rules) rule.to,
    if (!rules.any((rule) => rule.when == null)) definition._after(index),
  ];
}

/// The number of the question a person is at, and of the longest way that
/// remains.
({int current, int total}) questionProgress(
  QuestionFlowDefinition definition,
  QuestionFlowAnswers answers,
  String currentId,
) {
  final path = questionPath(definition, answers);
  final at = math.max(0, path.indexWhere((q) => q.id == currentId));
  final known = {for (final question in path.take(at)) question.id};
  final seen = <String, Object?>{
    for (final id in known)
      if (answers[id] != null) id: answers[id],
  };
  final lengths = <int, int>{};

  int longest(int index) {
    if (index < 0) return 0;
    final stored = lengths[index];
    if (stored != null) return stored;
    lengths[index] = 0;
    final showWhen = definition.questions[index].showWhen;
    final hidden =
        showWhen != null &&
        _questionsOf(showWhen).every(known.contains) &&
        !evaluateQuestionCondition(showWhen, seen);
    final targets = hidden
        ? [definition._after(index)]
        : _possibleTargets(definition, index);
    final rest = targets
        .map((target) => longest(definition._indexOf(target)))
        .fold(0, math.max);
    return lengths[index] = rest + (hidden ? 0 : 1);
  }

  final rest = path.isEmpty ? 0 : longest(definition._indexOf(path[at].id));
  return (current: at + 1, total: at + rest);
}

/// The ending that the answers lead to.
QuestionFlowEnding? questionFlowEnding(
  QuestionFlowDefinition definition,
  QuestionFlowAnswers answers,
) {
  final path = answersOnPath(definition, answers);
  final endings = definition.endings ?? const [];
  return endings
          .where(
            (e) => e.when != null && evaluateQuestionCondition(e.when!, path),
          )
          .firstOrNull ??
      endings.where((e) => e.when == null).firstOrNull;
}

/// The words for an answer: the labels of choices, names of files.
String questionAnswerLabel(
  QuestionFlowQuestion question,
  Object? value, {
  List<QuestionFlowOption> options = const [],
  QuestionFlowLabels labels = const QuestionFlowLabels(),
}) {
  if (isEmptyAnswer(value)) return '';
  if (value is bool) return value ? labels.yes : labels.no;
  final all = [...?question.options, ...options];
  final parts = value is List ? value : [value];
  return [
    for (final (index, part) in parts.indexed)
      if (part is Map)
        part['name'] is String
            ? part['name'] as String
            : fillQuestionFlowLabel(labels.file, {'current': index + 1})
      else
        all.where((o) => o.value == part).firstOrNull?.label ?? '$part',
  ].join(', ');
}

/// A title with `{{questionId}}` and `{{questionId|fallback}}` replaced by the
/// words of the answer. The result is plain text.
String recallAnswers(
  String text,
  QuestionFlowDefinition definition,
  QuestionFlowAnswers answers, {
  Map<String, List<QuestionFlowOption>> options = const {},
  QuestionFlowLabels labels = const QuestionFlowLabels(),
}) => text.replaceAllMapped(RegExp(r'\{\{([^{}|]+)(?:\|([^{}]*))?\}\}'), (
  match,
) {
  final id = match[1]!.trim();
  final question = definition.questions.where((q) => q.id == id).firstOrNull;
  final words = question == null
      ? ''
      : questionAnswerLabel(
          question,
          answers[id],
          options: options[id] ?? const [],
          labels: labels,
        );
  return words.isEmpty ? (match[2] ?? '').trim() : words;
});

List<QuestionFlowStoredAnswer> _storedAnswers(
  QuestionFlowAnswers answers,
  Iterable<QuestionFlowQuestion> questions,
) => [
  for (final question in questions)
    if (_stored(question, answers))
      QuestionFlowStoredAnswer(
        questionId: question.id,
        type: question.type,
        value: answers[question.id],
      ),
];

/// The response to submit: only the answers on the path.
QuestionFlowResponse buildQuestionFlowResult(
  QuestionFlowDefinition definition,
  QuestionFlowAnswers answers,
  String responseId,
) => QuestionFlowResponse(
  definitionId: definition.id,
  definitionRevision: definition.revision,
  responseId: responseId,
  answers: _storedAnswers(answers, questionPath(definition, answers)),
  endingId: questionFlowEnding(definition, answers)?.id,
);

/// The draft to save: every answer, and where the person is.
QuestionFlowResponse buildQuestionFlowDraft(
  QuestionFlowDefinition definition,
  QuestionFlowAnswers answers,
  String responseId, [
  String? currentId,
]) => QuestionFlowResponse(
  definitionId: definition.id,
  definitionRevision: definition.revision,
  responseId: responseId,
  answers: _storedAnswers(answers, definition.questions),
  currentId: currentId,
);

/// An id for a response the app gives none.
String createQuestionFlowResponseId() {
  final random = math.Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// What is wrong with one answer.
class QuestionFlowAnswerProblem {
  const QuestionFlowAnswerProblem(this.code, this.message);

  /// The name of the label, such as `required`.
  final String code;
  final String message;
}

// No part can match what the next one matches, so a long wrong address is
// refused as fast as a short one.
final RegExp _email = RegExp(r'^[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+$');

/// An id is a key of the answers, so it may not be a name every object of the
/// web already has: a definition is read by both.
final RegExp _idPattern = RegExp(r'^[A-Za-z][A-Za-z0-9_-]*$');
const List<String> _takenIds = [
  'constructor',
  'hasOwnProperty',
  'isPrototypeOf',
  'propertyIsEnumerable',
  'toLocaleString',
  'toString',
  'valueOf',
];

bool _isDate(String value) {
  final parts = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
  if (parts == null) return false;
  final month = int.parse(parts[2]!);
  final day = int.parse(parts[3]!);
  final date = DateTime.utc(int.parse(parts[1]!), month, day);
  return date.month == month && date.day == day;
}

/// What is wrong with the answer to one question, or null.
QuestionFlowAnswerProblem? validateAnswer(
  QuestionFlowQuestion question,
  Object? value, [
  QuestionFlowLabels labels = const QuestionFlowLabels(),
]) {
  QuestionFlowAnswerProblem problem(
    String code,
    String label, [
    Object limit = '',
  ]) => QuestionFlowAnswerProblem(
    code,
    code == 'pattern' && (question.patternMessage?.isNotEmpty ?? false)
        ? question.patternMessage!
        : fillQuestionFlowLabel(label, {'limit': limit}),
  );
  final type = question.type;
  final min = question.min;
  final max = question.max;
  if (type == 'statement') return null;
  if (isEmptyAnswer(value)) {
    return question.required ? problem('required', labels.required) : null;
  }

  bool known(Object? choice) =>
      choice is String &&
      (question.allowOther ||
          question.optionsKey != null ||
          (question.options?.any((o) => o.value == choice) ?? false));

  switch (type) {
    case 'short-text' || 'long-text' || 'email':
      if (value is! String) return problem('invalid', labels.invalid);
      final length = value.runes.length;
      final least = question.minLength;
      final most = question.maxLength;
      if (least != null && length < least) {
        return problem('minLength', labels.minLength, least);
      }
      if (most != null && length > most) {
        return problem('maxLength', labels.maxLength, most);
      }
      if (type == 'email' && !_email.hasMatch(value)) {
        return problem('email', labels.email);
      }
      final pattern = question.pattern;
      if (pattern != null &&
          pattern.isNotEmpty &&
          pattern.length <= questionFlowMaxPatternLength &&
          !RegExp('^(?:$pattern)\$').hasMatch(value)) {
        return problem('pattern', labels.pattern);
      }
    case 'number' || 'rating':
      if (value is! num || !value.isFinite) {
        return problem('number', labels.number);
      }
      final rating = type == 'rating';
      final least = rating ? 1 : min;
      final most = rating ? (max is num ? max : 5) : max;
      if (least is num && value < least) {
        return problem('min', labels.min, least);
      }
      if (most is num && value > most) return problem('max', labels.max, most);
    case 'date':
      if (value is! String || !_isDate(value)) {
        return problem('date', labels.date);
      }
      if (min is String && value.compareTo(min) < 0) {
        return problem('minDate', labels.minDate, min);
      }
      if (max is String && value.compareTo(max) > 0) {
        return problem('maxDate', labels.maxDate, max);
      }
    case 'single-choice':
      if (!known(value)) return problem('option', labels.option);
    case 'multiple-choice':
      if (value is! List || !value.every(known)) {
        return problem('option', labels.option);
      }
      if (min is num && value.length < min) {
        return problem('minChoices', labels.minChoices, min);
      }
      if (max is num && value.length > max) {
        return problem('maxChoices', labels.maxChoices, max);
      }
    case 'yes-no':
      if (value is! bool) return problem('invalid', labels.invalid);
    case 'file':
      if (value is! List) return problem('invalid', labels.invalid);
      final most = question.maxFiles ?? 1;
      if (value.length > most) {
        return problem('maxFiles', labels.maxFiles, most);
      }
  }
  return null;
}

/// Checks a response again, as a server does.
///
/// The options of a question with `optionsKey` are not known here, so the
/// backend checks that value itself. A `pattern` runs as written: let only
/// people you trust write definitions.
({
  bool valid,
  Map<String, QuestionFlowAnswerProblem> problems,
  QuestionFlowAnswers answers,
})
validateResponse(
  QuestionFlowDefinition definition,
  QuestionFlowAnswers answers, [
  QuestionFlowLabels labels = const QuestionFlowLabels(),
]) {
  final problems = <String, QuestionFlowAnswerProblem>{};
  for (final question in questionPath(definition, answers)) {
    final problem = validateAnswer(question, answers[question.id], labels);
    if (problem != null) problems[question.id] = problem;
  }
  return (
    valid: problems.isEmpty,
    problems: problems,
    answers: answersOnPath(definition, answers),
  );
}

/// One thing wrong with a definition, and where.
class QuestionFlowDefinitionProblem {
  const QuestionFlowDefinitionProblem(this.path, this.message);

  /// Such as `questions[2].next[0].to`.
  final String path;
  final String message;

  @override
  String toString() => '$path: $message';
}

bool _words(Object? value) => value is String && value.isNotEmpty;

/// Every problem with a definition read from JSON. Empty means it can be used.
List<QuestionFlowDefinitionProblem> validateDefinition(Object? json) {
  final problems = <QuestionFlowDefinitionProblem>[];
  void add(String path, String message) =>
      problems.add(QuestionFlowDefinitionProblem(path, message));
  if (json is! Map) {
    add('', 'The definition is not an object.');
    return problems;
  }
  if (json['version'] != 1) add('version', 'The version must be 1.');
  if (!_words(json['id'])) add('id', 'An id is needed.');
  if (json['revision'] != null && json['revision'] is! String) {
    add('revision', 'The revision must be text.');
  }
  final welcome = json['welcome'];
  if (welcome != null && !(welcome is Map && _words(welcome['title']))) {
    add('welcome.title', 'A title is needed.');
  }
  final questions = json['questions'] is List
      ? json['questions'] as List
      : const [];
  if (questions.isEmpty) add('questions', 'At least one question is needed.');
  final ids = {
    for (final question in questions)
      if (question is Map && _words(question['id'])) question['id'],
  };

  List<Object?> list(Object? value, String path) {
    if (value == null) return const [];
    if (value is List) return value;
    add(path, 'This must be a list.');
    return const [];
  }

  void condition(Object? value, String path) {
    if (value == null) return;
    if (value is! Map) return add(path, 'A condition is an object.');
    for (final key in const ['all', 'any']) {
      if (value.containsKey(key)) {
        for (final (i, part) in list(value[key], '$path.$key').indexed) {
          condition(part, '$path.$key[$i]');
        }
        return;
      }
    }
    if (value.containsKey('not')) return condition(value['not'], '$path.not');
    if (!ids.contains(value['question'])) {
      add('$path.question', 'Unknown question.');
    }
    if (!_operators.contains(value['is'])) {
      add('$path.is', 'Unknown comparison.');
    } else if (value['is'] != 'answered' &&
        value['is'] != 'not-answered' &&
        !value.containsKey('value')) {
      add('$path.value', 'A value to compare with is needed.');
    }
  }

  final seen = <Object?>{};
  for (final (i, question) in questions.indexed) {
    final at = 'questions[$i]';
    if (question is! Map) {
      add(at, 'A question is an object.');
      continue;
    }
    final id = question['id'];
    if (!_words(id)) {
      add('$at.id', 'An id is needed.');
    } else if (!_idPattern.hasMatch(id as String)) {
      add('$at.id', 'An id is a letter, then letters, digits, `_` or `-`.');
    } else if (id == questionFlowEnd || _takenIds.contains(id)) {
      add('$at.id', 'The id `$id` is taken.');
    } else if (!seen.add(id)) {
      add('$at.id', 'Another question has this id.');
    }
    final type = question['type'];
    if (!_words(type)) add('$at.type', 'A type is needed.');
    if (!_words(question['title'])) add('$at.title', 'A title is needed.');

    if (type == 'single-choice' || type == 'multiple-choice') {
      final options = list(question['options'], '$at.options');
      if (options.isEmpty && !_words(question['optionsKey'])) {
        add('$at.options', 'Options or an optionsKey are needed.');
      }
      final values = <Object?>{};
      for (final (j, option) in options.indexed) {
        if (option is! Map ||
            !_words(option['value']) ||
            !_words(option['label'])) {
          add('$at.options[$j]', 'An option has a value and a label.');
        } else if (!values.add(option['value'])) {
          add('$at.options[$j].value', 'Another option has this value.');
        }
      }
    }

    final pattern = question['pattern'];
    if (pattern != null) {
      if (pattern is! String) {
        add('$at.pattern', 'The pattern must be text.');
      } else if (pattern.length > questionFlowMaxPatternLength) {
        add('$at.pattern', 'The pattern is longer than 200 characters.');
      } else {
        try {
          RegExp(pattern);
        } on FormatException {
          add('$at.pattern', 'The pattern is not a regular expression.');
        }
      }
    }

    for (final key in ['min', 'max']) {
      final limit = question[key];
      if (limit == null) continue;
      final type = question['type'];
      if (type == 'date') {
        if (limit is! String || !_isDate(limit)) {
          add('$at.$key', 'This is a date, as YYYY-MM-DD.');
        }
      } else if (type == 'rating' && key == 'max') {
        if (limit is! num || limit % 1 != 0 || limit < 2 || limit > 10) {
          add('$at.max', 'A rating goes up to a whole number from 2 to 10.');
        }
      } else if (type == 'number' ||
          type == 'rating' ||
          type == 'multiple-choice') {
        if (limit is! num || !limit.isFinite) {
          add('$at.$key', 'This is a number.');
        }
      }
    }

    condition(question['showWhen'], '$at.showWhen');
    for (final (j, rule) in list(question['next'], '$at.next').indexed) {
      if (rule is! Map) {
        add('$at.next[$j]', 'A rule is an object.');
        continue;
      }
      condition(rule['when'], '$at.next[$j].when');
      if (rule['to'] != questionFlowEnd && !ids.contains(rule['to'])) {
        add('$at.next[$j].to', 'Unknown target.');
      }
    }
  }

  final endings = <Object?>{};
  for (final (i, ending) in list(json['endings'], 'endings').indexed) {
    final at = 'endings[$i]';
    if (ending is! Map) {
      add(at, 'An ending is an object.');
      continue;
    }
    if (!_words(ending['id'])) {
      add('$at.id', 'An id is needed.');
    } else if (!endings.add(ending['id'])) {
      add('$at.id', 'Another ending has this id.');
    }
    if (!_words(ending['title'])) add('$at.title', 'A title is needed.');
    condition(ending['when'], '$at.when');
  }

  // Loops are looked for only where the rest can be read.
  if (problems.isEmpty) {
    final definition = QuestionFlowDefinition.fromJson(
      (jsonDecode(jsonEncode(json)) as Map).cast<String, Object?>(),
    );
    final open = <int>{};
    final done = <int>{};
    void visit(int index) {
      open.add(index);
      for (final target in _possibleTargets(definition, index)) {
        final next = definition._indexOf(target);
        if (next == -1 || done.contains(next)) continue;
        if (open.contains(next)) {
          add(
            'questions[$index].next',
            'This leads into a loop that cannot end.',
          );
        } else {
          visit(next);
        }
      }
      open.remove(index);
      done.add(index);
    }

    for (var i = 0; i < definition.questions.length; i++) {
      if (!done.contains(i)) visit(i);
    }
  }
  return problems;
}

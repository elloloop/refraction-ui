import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/refraction_theme.dart';
import '../components/button.dart';
import '../components/checkbox.dart';
import '../components/date_picker.dart';
import '../components/file_upload.dart';
import '../components/input.dart';
import '../components/keyboard_shortcut.dart';
import '../components/question_flow_definition.dart';
import '../components/radio.dart';
import '../components/rating_scale.dart';
import '../components/select.dart';
import '../components/textarea.dart';
import 'line_icons.dart';

/// A file the app's own picker gave, to hand to the app's upload.
class QuestionFlowPickedFile {
  const QuestionFlowPickedFile({
    required this.name,
    required this.size,
    this.type = '',
    this.file,
  });

  final String name;
  final int size;
  final String type;

  /// Whatever the picker returned, for the upload to read.
  final Object? file;
}

/// Asks the app for the options of a question with `optionsKey`.
typedef QuestionFlowLoadOptions =
    Future<List<QuestionFlowOption>> Function(
      String key, {
      required String query,
      required QuestionFlowAnswers answers,
    });

/// What `renderQuestion` and a custom type get.
class QuestionFlowContext {
  const QuestionFlowContext({
    required this.question,
    required this.value,
    required this.answers,
    required this.setValue,
    required this.focusNode,
    this.error,
  });

  final QuestionFlowQuestion question;
  final Object? value;
  final QuestionFlowAnswers answers;
  final ValueChanged<Object?> setValue;

  /// Gets the focus when the question comes up.
  final FocusNode focusNode;
  final String? error;
}

/// What a field needs from the flow.
class QuestionFlowFieldHost {
  const QuestionFlowFieldHost({
    required this.labels,
    required this.keys,
    required this.choose,
    required this.files,
    required this.pick,
    required this.removeFile,
    required this.retryFile,
    required this.submitted,
    this.loadOptions,
    required this.known,
    required this.letters,
    this.rows = false,
    this.choiceStyle,
    this.choiceBorderColor,
    this.choiceChosenBorderColor,
    this.choiceRadius,
    this.choiceBorderWidth,
    this.choiceChosenBackground,
  });

  final QuestionFlowLabels labels;

  /// Whether letters and digits choose, so their keys are shown.
  final bool keys;

  /// One question at a time: choices are bordered rows.
  final bool rows;
  final TextStyle? choiceStyle;
  final Color? choiceBorderColor;

  /// The outline and the tick of a chosen row.
  final Color? choiceChosenBorderColor;
  final double? choiceRadius;
  final double? choiceBorderWidth;
  final Color? choiceChosenBackground;

  /// A choice that may be the whole answer: by a press, never by arrows.
  final void Function(Object? value) choose;
  final List<RefractionFileEntry> files;
  final VoidCallback? pick;
  final ValueChanged<String> removeFile;
  final ValueChanged<String> retryFile;

  /// The keyboard's action key in a one-line field.
  final VoidCallback submitted;
  final QuestionFlowLoadOptions? loadOptions;

  /// The options seen of each question, for their words.
  final Map<String, List<QuestionFlowOption>> known;

  /// What the letter keys do at each question, in the order on screen.
  final Map<String, List<VoidCallback>> letters;
}

/// Size of the words of a choice: the web's base size.
const _choiceSize = 16.0;

/// Width of the line around a row that holds the focus, and its distance.
const _ringWidth = 2.0;
const _ringOffset = 1.0;

/// The value of the "Other" choice, which no option has.
const _otherValue = '\u0000other';

/// Whether an arrow, Home or End is down: what it chooses does not continue.
bool get _arrowed {
  final down = HardwareKeyboard.instance.logicalKeysPressed;
  return const [
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.home,
    LogicalKeyboardKey.end,
  ].any(down.contains);
}

String _day(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

DateTime? _fromDay(Object? value) =>
    value is String && value.length == 10 ? DateTime.tryParse(value) : null;

/// The letter that chooses the option at [at].
String questionFlowLetter(int at) =>
    at < 26 ? String.fromCharCode(65 + at) : '';

/// The field of a built-in type: Refraction's own.
class QuestionFlowField extends StatefulWidget {
  const QuestionFlowField({super.key, required this.data, required this.host});

  final QuestionFlowContext data;
  final QuestionFlowFieldHost host;

  @override
  State<QuestionFlowField> createState() => _QuestionFlowFieldState();
}

class _QuestionFlowFieldState extends State<QuestionFlowField> {
  late final TextEditingController _text = TextEditingController(
    text: _asText(widget.data.value),
  );
  final TextEditingController _other = TextEditingController();
  bool _otherOpen = false;

  // Options the app loads.
  String _query = '';
  Timer? _timer;
  int _asked = 0;
  List<QuestionFlowOption> _loaded = const [];
  String _status = 'loading';
  String _others = '';

  QuestionFlowQuestion get _question => widget.data.question;
  bool get _remote =>
      _question.optionsKey != null && widget.host.loadOptions != null;

  static String _asText(Object? value) =>
      value is String || value is num ? '$value' : '';

  /// The other answers, which may change what there is to choose.
  String get _around => [
    for (final entry in widget.data.answers.entries)
      if (entry.key != _question.id) '${entry.key}=${entry.value}',
  ].join('&');

  @override
  void initState() {
    super.initState();
    if (_remote) {
      _others = _around;
      _load(Duration.zero);
    }
  }

  @override
  void didUpdateWidget(QuestionFlowField old) {
    super.didUpdateWidget(old);
    final value = widget.data.value;
    // An answer set from outside wins; `1.` while typing stays as typed.
    if (_question.type == 'number') {
      if (value is num && num.tryParse(_text.text) != value) {
        _text.text = '$value';
      }
    } else if (value is String && value != _text.text) {
      _text.text = value;
    }
    if (_remote && _around != _others) {
      _others = _around;
      _load(Duration.zero);
    }
  }

  @override
  void dispose() {
    _asked++;
    _timer?.cancel();
    _text.dispose();
    _other.dispose();
    super.dispose();
  }

  void _load(Duration after) {
    _timer?.cancel();
    final asked = ++_asked;
    _status = 'loading';
    _timer = Timer(after, () async {
      try {
        final options = await widget.host.loadOptions!(
          _question.optionsKey!,
          query: _query,
          answers: widget.data.answers,
        );
        if (!mounted || asked != _asked) return;
        final all = {
          for (final option
              in widget.host.known[_question.id] ?? <QuestionFlowOption>[])
            option.value: option,
          for (final option in options) option.value: option,
        };
        widget.host.known[_question.id] = all.values.toList();
        setState(() {
          _loaded = options;
          _status = 'ready';
        });
      } catch (_) {
        if (!mounted || asked != _asked) return;
        setState(() => _status = 'error');
      }
    });
  }

  /// One choice. In a row the radio or checkbox is there but unseen, so it
  /// keeps its role and its keys, and the row shows its state and focus.
  Widget _row({
    required Widget control,
    required String label,
    required bool chosen,
    required VoidCallback onTap,
    String? description,
    String? letter,
    bool radio = false,
  }) {
    final data = RefractionTheme.of(context).data;
    final host = widget.host;
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: data.resolvedTypography.body
              .copyWith(
                color: data.colors.foreground,
                fontSize: _choiceSize,
                height: 1.5,
              )
              .merge(host.choiceStyle),
        ),
        if (description != null)
          Text(
            description,
            style: data.resolvedTypography.label.copyWith(
              color: data.colors.mutedForeground,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
      ],
    );
    Widget press(Widget child) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      // Enter on a circle that is not chosen chooses it, as a button does.
      // On the chosen one it goes to the flow, which continues.
      onKeyEvent: (_, event) {
        if (!radio ||
            chosen ||
            event is! KeyDownEvent ||
            HardwareKeyboard.instance.isShiftPressed ||
            (event.logicalKey != LogicalKeyboardKey.enter &&
                event.logicalKey != LogicalKeyboardKey.numpadEnter)) {
          return KeyEventResult.ignored;
        }
        onTap();
        return KeyEventResult.handled;
      },
      child: MergeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: child,
          ),
        ),
      ),
    );
    if (!host.rows) {
      return press(
        Row(
          children: [
            control,
            const SizedBox(width: 12),
            Expanded(child: words),
          ],
        ),
      );
    }
    final accent = host.choiceChosenBorderColor ?? data.colors.primary;
    return _ChoiceRow(
      builder: (context, hovered, focused) {
        final radius = BorderRadius.circular(
          host.choiceRadius ?? data.borderRadius,
        );
        return press(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: chosen
                  ? host.choiceChosenBackground ?? accent.withValues(alpha: 0.1)
                  : null,
              borderRadius: radius,
              border: Border.all(
                width: host.choiceBorderWidth ?? 1,
                color: widget.data.error != null
                    ? data.colors.destructiveText
                    : chosen || hovered
                    ? accent
                    : host.choiceBorderColor ??
                          data.colors.mutedForeground.withValues(alpha: 0.35),
              ),
            ),
            // Around the row, in the room the flow leaves at its sides. Never
            // null: the row would be built anew, and lose the focus.
            foregroundDecoration: focused
                ? BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      color: data.colors.ring,
                      width: _ringWidth,
                      strokeAlign: 1 + 2 * _ringOffset / _ringWidth,
                    ),
                  )
                : const BoxDecoration(),
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                Positioned.directional(
                  textDirection: Directionality.of(context),
                  start: 0,
                  child: Opacity(
                    opacity: 0,
                    alwaysIncludeSemantics: true,
                    child: control,
                  ),
                ),
                Row(
                  children: [
                    if (host.keys &&
                        letter != null &&
                        letter.isNotEmpty &&
                        _hovers) ...[
                      ExcludeSemantics(
                        child: RefractionShortcutBadge(keys: [letter]),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(child: words),
                    const SizedBox(width: 12),
                    SizedBox.square(
                      dimension: 16,
                      child: chosen
                          ? RefractionIcon(
                              RefractionIcons.checkBold,
                              size: 16,
                              color: accent,
                            )
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Key hints are for a machine with a keyboard.
  bool get _hovers => switch (Theme.of(context).platform) {
    TargetPlatform.android || TargetPlatform.iOS => false,
    _ => true,
  };

  Widget _choices() {
    final host = widget.host;
    final labels = host.labels;
    final value = widget.data.value;
    final setValue = widget.data.setValue;
    final many = _question.type == 'multiple-choice';
    final chosen = value is List
        ? value.cast<String>()
        : [if (value is String && value.isNotEmpty) value];
    final all = [...?_question.options, ...?host.known[_question.id]];
    bool offered(String one) => all.any((option) => option.value == one);
    final written = _question.allowOther
        ? chosen.where((one) => !offered(one)).firstOrNull
        : null;
    final other = _otherOpen || written != null;
    if (written != null && _other.text != written) _other.text = written;
    // A chosen option that the search has left out stays in the list.
    final shown = _remote
        ? [
            for (final option in all)
              if (chosen.contains(option.value) &&
                  !_loaded.any((o) => o.value == option.value))
                option,
            ..._loaded,
          ]
        : _question.options ?? const <QuestionFlowOption>[];

    void toggle(String one) => setValue([
      for (final each in chosen)
        if (each != one) each,
      if (!chosen.contains(one)) one,
    ]);

    void single(String one) {
      setState(() => _otherOpen = false);
      _arrowed ? setValue(one) : host.choose(one);
    }

    void openOther(bool open) {
      setState(() => _otherOpen = open);
      if (!open) {
        _other.clear();
        setValue(many ? chosen.where(offered).toList() : '');
      } else if (!many) {
        setValue(_other.text);
      }
    }

    Widget list;
    if (!many && _question.settings?['display'] == 'dropdown') {
      host.letters[_question.id] = const [];
      list = RefractionSelect<String>(
        focusNode: widget.data.focusNode,
        semanticLabel: _question.title,
        placeholder: _question.placeholder,
        value: other ? _otherValue : chosen.firstOrNull,
        items: [
          for (final option in shown)
            DropdownMenuItem(value: option.value, child: Text(option.label)),
          if (_question.allowOther)
            DropdownMenuItem(value: _otherValue, child: Text(labels.other)),
        ],
        onChanged: (next) {
          if (next == null) return;
          if (next == _otherValue) return openOther(true);
          setState(() => _otherOpen = false);
          setValue(next);
        },
      );
    } else {
      final rows = [
        for (final option in shown)
          (
            value: option.value,
            label: option.label,
            description: option.description,
            on: chosen.contains(option.value),
            press: () => many ? toggle(option.value) : single(option.value),
          ),
        if (_question.allowOther)
          (
            value: _otherValue,
            label: labels.other,
            description: null,
            on: other,
            press: () => openOther(many ? !other : true),
          ),
      ];
      host.letters[_question.id] = [for (final row in rows) row.press];
      final picked = other ? _otherValue : chosen.firstOrNull;
      list = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          for (final (at, row) in rows.indexed)
            _row(
              label: row.label,
              description: row.description,
              letter: questionFlowLetter(at),
              onTap: row.press,
              chosen: row.on,
              radio: !many,
              control: many
                  ? RefractionCheckbox(
                      value: row.on,
                      onChanged: (_) => row.press(),
                    )
                  : RefractionRadio<String>(
                      value: row.value,
                      groupValue: picked,
                      onChanged: (_) => row.press(),
                    ),
            ),
        ],
      );
      // One Tab stop and the arrows for circles; a named group for boxes.
      list = _enters(
        many
            ? Semantics(
                container: true,
                explicitChildNodes: true,
                label: _question.title,
                child: list,
              )
            : RefractionRadioSet(semanticLabel: _question.title, child: list),
      );
    }

    final data = RefractionTheme.of(context).data;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (_remote)
          Semantics(
            label: labels.search,
            child: RefractionInput(
              placeholder: labels.search,
              onChanged: (query) {
                _query = query;
                setState(() => _load(const Duration(milliseconds: 250)));
              },
            ),
          ),
        list,
        if (other)
          Semantics(
            label: labels.other,
            child: RefractionInput(
              controller: _other,
              placeholder: labels.otherPlaceholder,
              onChanged: (text) {
                _otherOpen = true;
                final rest = chosen.where(offered).toList();
                setValue(many ? [...rest, if (text.isNotEmpty) text] : text);
              },
              onSubmitted: (_) => host.submitted(),
            ),
          ),
        if (_remote && _status != 'error')
          Semantics(
            liveRegion: true,
            child: Text(
              _status == 'loading'
                  ? labels.loading
                  : _loaded.isEmpty
                  ? labels.noOptions
                  : '',
              style: data.resolvedTypography.label.copyWith(
                color: data.colors.mutedForeground,
              ),
            ),
          ),
        if (_remote && _status == 'error')
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  labels.optionsFailed,
                  style: data.resolvedTypography.label.copyWith(
                    color: data.colors.destructiveText,
                  ),
                ),
              ),
              RefractionButton(
                variant: RefractionButtonVariant.outline,
                size: RefractionButtonSize.sm,
                touchTarget: true,
                onPressed: () => setState(() => _load(Duration.zero)),
                child: Text(labels.retry),
              ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final host = widget.host;
    final value = widget.data.value;
    final setValue = widget.data.setValue;
    final error = widget.data.error;
    final invalid = error != null;
    final type = _question.type;

    switch (type) {
      case 'short-text' || 'email' || 'number':
        return Semantics(
          label: _question.title,
          hint: error,
          child: RefractionInput(
            controller: _text,
            focusNode: widget.data.focusNode,
            placeholder: _question.placeholder,
            required: _question.required,
            validationState: invalid
                ? RefractionInputValidationState.invalid
                : null,
            keyboardType: switch (type) {
              'email' => TextInputType.emailAddress,
              'number' => const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              _ => null,
            },
            autofillHints: type == 'email'
                ? const [AutofillHints.email]
                : const [],
            textInputAction: TextInputAction.done,
            onChanged: (text) => setValue(
              type == 'number' &&
                      RegExp(r'^\s*-?(\d+\.?\d*|\.\d+)\s*$').hasMatch(text)
                  ? num.parse(text.trim().replaceFirst(RegExp(r'\.$'), ''))
                  : text,
            ),
            onSubmitted: (_) => host.submitted(),
          ),
        );
      case 'long-text':
        return Semantics(
          label: _question.title,
          hint: error,
          child: RefractionTextarea(
            controller: _text,
            focusNode: widget.data.focusNode,
            placeholder: _question.placeholder,
            invalid: invalid,
            required: _question.required,
            onChanged: setValue,
          ),
        );
      case 'single-choice' || 'multiple-choice':
        return _choices();
      case 'yes-no':
        void pick(bool answer) =>
            _arrowed ? setValue(answer) : host.choose(answer);
        return _enters(
          RefractionRadioSet(
            semanticLabel: _question.title,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (final (label, answer) in [
                  (host.labels.yes, true),
                  (host.labels.no, false),
                ])
                  _row(
                    label: label,
                    letter: label.characters.first.toUpperCase(),
                    chosen: value == answer,
                    onTap: () => pick(answer),
                    radio: true,
                    control: RefractionRadio<bool>(
                      value: answer,
                      groupValue: value is bool ? value : null,
                      onChanged: (_) => pick(answer),
                    ),
                  ),
              ],
            ),
          ),
        );
      case 'rating':
        return _enters(
          RefractionRatingScale(
            count: _question.max is num ? (_question.max! as num).toInt() : 5,
            value: value is num ? value.toInt() : null,
            minLabel: _question.minLabel == null
                ? null
                : Text(_question.minLabel!),
            maxLabel: _question.maxLabel == null
                ? null
                : Text(_question.maxLabel!),
            semanticLabel: _question.title,
            // Arrows choose without continuing.
            onChanged: (next) => _arrowed ? setValue(next) : host.choose(next),
          ),
        );
      case 'date':
        // As narrow as the date field is, not as wide as the question.
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: RefractionDatePicker(
            focusNode: widget.data.focusNode,
            value: _fromDay(value),
            minDate: _fromDay(_question.min),
            maxDate: _fromDay(_question.max),
            placeholder: _question.placeholder,
            semanticLabel: _question.title,
            invalid: invalid,
            onChanged: (date) => setValue(_day(date)),
            onClear: () => setValue(null),
            // Words that are no date stay an answer that does not pass.
            onInvalidChanged: (reason) {
              if (reason != null) setValue('invalid');
            },
          ),
        );
      case 'file':
        return RefractionFileUpload(
          files: host.files,
          accept: _question.accept,
          maxSize: _question.maxSizeBytes,
          onTapDropZone: host.pick,
          disabled: host.pick == null,
          onRemoveFile: host.removeFile,
          onRetryFile: host.retryFile,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  /// The question's focus goes on to the Tab stop inside: the chosen choice,
  /// or the first.
  Widget _enters(Widget child) {
    final node = widget.data.focusNode;
    return Focus(
      focusNode: node,
      skipTraversal: true,
      onFocusChange: (_) {
        if (!node.hasPrimaryFocus) return;
        // The set names its Tab stop after a frame.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && node.hasPrimaryFocus) {
            node.traversalDescendants.firstOrNull?.requestFocus();
          }
        });
        WidgetsBinding.instance.scheduleFrame();
      },
      child: child,
    );
  }
}

/// Knows whether a choice row is under the pointer, or holds the focus that the
/// keyboard moved there.
class _ChoiceRow extends StatefulWidget {
  const _ChoiceRow({required this.builder});

  final Widget Function(BuildContext context, bool hovered, bool focused)
  builder;

  @override
  State<_ChoiceRow> createState() => _ChoiceRowState();
}

class _ChoiceRowState extends State<_ChoiceRow> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: (focused) => setState(() => _focused = focused),
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: widget.builder(
        context,
        _hovered,
        _focused &&
            FocusManager.instance.highlightMode ==
                FocusHighlightMode.traditional,
      ),
    ),
  );
}

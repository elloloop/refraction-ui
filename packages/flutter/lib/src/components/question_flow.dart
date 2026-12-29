import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import 'file_upload.dart';
import 'keyboard_shortcut.dart';
import 'progress_display.dart';
import 'question_flow_definition.dart';
import '../internal/question_flow_field.dart';
import '../internal/overlay_surface.dart';
import '../internal/line_icons.dart';

export '../internal/question_flow_field.dart'
    show QuestionFlowContext, QuestionFlowLoadOptions, QuestionFlowPickedFile;

/// One question per step, or all of them on one page.
enum RefractionQuestionFlowMode { oneAtATime, page }

enum RefractionQuestionFlowProgress { bar, count, none }

enum RefractionQuestionFlowMotion { slide, fade, none }

enum RefractionQuestionFlowAlign { start, center }

/// Room between progress, question and buttons.
const _gap = 24.0;

/// The look of a question flow. What is left out comes from the tokens.
class RefractionQuestionFlowStyle
    extends RefractionComponentStyle<RefractionQuestionFlowStyle> {
  const RefractionQuestionFlowStyle({
    this.background,
    this.width,
    this.gap,
    this.questionGap,
    this.titleStyle,
    this.descriptionStyle,
    this.errorStyle,
    this.choiceStyle,
    this.choiceBorderColor,
    this.choiceChosenBorderColor,
    this.choiceRadius,
    this.choiceBorderWidth,
    this.choiceChosenBackground,
  });

  /// Behind a flow that fills the screen: a color, a gradient or a picture.
  final Decoration? background;

  /// Widest that the flow gets.
  final double? width;

  /// Room between progress, question and buttons.
  final double? gap;

  /// Room between title, description, field and error.
  final double? questionGap;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;
  final TextStyle? errorStyle;

  /// Words of a choice, and of yes and no.
  final TextStyle? choiceStyle;

  /// Outline of a choice that is not chosen.
  final Color? choiceBorderColor;

  /// Outline and tick of a chosen one, and its tint if no background is set.
  final Color? choiceChosenBorderColor;
  final double? choiceRadius;
  final double? choiceBorderWidth;
  final Color? choiceChosenBackground;

  @override
  RefractionQuestionFlowStyle merge(RefractionQuestionFlowStyle? other) {
    if (other == null) return this;
    return RefractionQuestionFlowStyle(
      background: background ?? other.background,
      width: width ?? other.width,
      gap: gap ?? other.gap,
      questionGap: questionGap ?? other.questionGap,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      errorStyle: other.errorStyle?.merge(errorStyle) ?? errorStyle,
      choiceStyle: other.choiceStyle?.merge(choiceStyle) ?? choiceStyle,
      choiceBorderColor: choiceBorderColor ?? other.choiceBorderColor,
      choiceChosenBorderColor:
          choiceChosenBorderColor ?? other.choiceChosenBorderColor,
      choiceRadius: choiceRadius ?? other.choiceRadius,
      choiceBorderWidth: choiceBorderWidth ?? other.choiceBorderWidth,
      choiceChosenBackground:
          choiceChosenBackground ?? other.choiceChosenBackground,
    );
  }
}

class _Upload {
  _Upload(this.entry, {this.file, this.value});

  RefractionFileEntry entry;
  final QuestionFlowPickedFile? file;
  Object? value;
}

/// A form that asks one question at a time, or all of them on a page, from a
/// [QuestionFlowDefinition]. It stores and sends nothing by itself.
class RefractionQuestionFlow extends StatefulWidget {
  const RefractionQuestionFlow({
    super.key,
    this.definition,
    this.loading = false,
    this.loadError = false,
    this.onRetryLoad,
    this.answers,
    this.defaultAnswers = const {},
    this.onAnswersChange,
    this.currentId,
    this.defaultCurrentId,
    this.onCurrentIdChange,
    this.responseId,
    this.mode = RefractionQuestionFlowMode.oneAtATime,
    this.fullScreen = false,
    this.logo,
    this.onClose,
    this.labels = const QuestionFlowLabels(),
    this.progress = RefractionQuestionFlowProgress.bar,
    this.motion = RefractionQuestionFlowMotion.slide,
    this.align = RefractionQuestionFlowAlign.start,
    this.autoAdvance = true,
    this.shortcuts = true,
    this.renderQuestion,
    this.questionTypes = const {},
    this.welcomeBuilder,
    this.headerBuilder,
    this.footerBuilder,
    this.endingBuilder,
    this.loadingBuilder,
    this.loadErrorBuilder,
    this.loadOptions,
    this.checkAnswer,
    this.saveProgress,
    this.pickFiles,
    this.uploadFile,
    this.onSubmit,
    this.style,
  });

  final QuestionFlowDefinition? definition;
  final bool loading;
  final bool loadError;
  final VoidCallback? onRetryLoad;
  final QuestionFlowAnswers? answers;
  final QuestionFlowAnswers defaultAnswers;
  final ValueChanged<QuestionFlowAnswers>? onAnswersChange;
  final String? currentId;
  final String? defaultCurrentId;
  final ValueChanged<String>? onCurrentIdChange;

  /// The id of this response. Made once per flow when not given.
  final String? responseId;
  final RefractionQuestionFlowMode mode;

  /// Fills the screen: the progress stays at the top, the question is in the
  /// middle and scrolls when it is long, and the buttons stay in reach, above
  /// the keyboard of a phone too. Give it a route of its own, or the whole body
  /// of a [Scaffold].
  final bool fullScreen;

  /// In full screen, at the start of the top.
  final Widget? logo;

  /// In full screen, shows a close button that calls this.
  final VoidCallback? onClose;
  final QuestionFlowLabels labels;
  final RefractionQuestionFlowProgress progress;
  final RefractionQuestionFlowMotion motion;
  final RefractionQuestionFlowAlign align;

  /// Continue by itself when one choice, yes or no, or a rating is chosen.
  final bool autoAdvance;

  /// Letters, digits and Alt with the arrows, and the hints for them.
  final bool shortcuts;
  final Widget Function(QuestionFlowContext context, Widget field)?
  renderQuestion;
  final Map<String, Widget Function(QuestionFlowContext context)> questionTypes;
  final Widget Function(BuildContext context, VoidCallback start)?
  welcomeBuilder;
  final Widget Function(BuildContext context, int current, int total)?
  headerBuilder;
  final Widget Function(BuildContext context, QuestionFlowAnswers answers)?
  footerBuilder;
  final Widget Function(
    BuildContext context,
    QuestionFlowEnding? ending,
    QuestionFlowResponse result,
  )?
  endingBuilder;
  final WidgetBuilder? loadingBuilder;
  final Widget Function(BuildContext context, VoidCallback? retry)?
  loadErrorBuilder;
  final QuestionFlowLoadOptions? loadOptions;

  /// Null, or what is wrong with the answer.
  final Future<String?> Function(
    String key,
    Object value,
    QuestionFlowAnswers answers,
  )?
  checkAnswer;
  final Future<void> Function(QuestionFlowResponse draft)? saveProgress;

  /// The app's own file picker. A file question takes no files without it.
  final Future<List<QuestionFlowPickedFile>> Function(
    QuestionFlowQuestion question,
  )?
  pickFiles;

  /// What it returns is the answer, so it must be plain JSON.
  final Future<Object?> Function(
    QuestionFlowPickedFile file,
    ValueChanged<double> onProgress,
  )?
  uploadFile;
  final Future<void> Function(QuestionFlowResponse result)? onSubmit;
  final RefractionQuestionFlowStyle? style;

  @override
  State<RefractionQuestionFlow> createState() => _RefractionQuestionFlowState();
}

class _RefractionQuestionFlowState extends State<RefractionQuestionFlow>
    with WidgetsBindingObserver {
  late QuestionFlowAnswers _own = {...widget.defaultAnswers};
  late String? _ownId = widget.defaultCurrentId;
  late bool _started = widget.defaultCurrentId != null;
  late final String _ownResponseId = createQuestionFlowResponseId();
  final Map<String, String> _errors = {};
  final Map<String, List<QuestionFlowOption>> _known = {};

  /// What the letter keys do at each question, in the order on screen.
  final Map<String, List<VoidCallback>> _letters = {};
  final Map<String, List<_Upload>> _uploads = {};
  final Map<String, FocusNode> _fields = {};
  final FocusNode _node = FocusNode(debugLabel: 'question flow');
  final GlobalKey _actions = GlobalKey();
  final ScrollController _scroll = ScrollController();
  bool _checking = false;
  bool _sending = false;
  bool _sendFailed = false;
  bool _saveFailed = false;

  /// The Continue under way, so that a second press waits for it.
  Object? _busy;
  QuestionFlowResponse? _done;
  int _direction = 1;
  int _check = 0;

  // Drafts: the latest only, one save at a time.
  Timer? _timer;
  QuestionFlowResponse? _waiting;
  Future<void>? _saving;

  QuestionFlowLabels get _labels => widget.labels;
  bool get _page => widget.mode == RefractionQuestionFlowMode.page;
  String get _responseId => widget.responseId ?? _ownResponseId;

  QuestionFlowAnswers get _answers => {
    for (final q
        in widget.definition?.questions ?? const <QuestionFlowQuestion>[])
      if (q.defaultValue != null) q.id: q.defaultValue,
    ...widget.answers ?? _own,
  };

  List<QuestionFlowQuestion> get _path => widget.definition == null
      ? const []
      : questionPath(widget.definition!, _answers);

  QuestionFlowQuestion? get _current {
    final path = _path;
    final id = widget.currentId ?? _ownId;
    return path.where((q) => q.id == id).firstOrNull ?? path.firstOrNull;
  }

  FocusNode _field(String id) =>
      _fields.putIfAbsent(id, () => FocusNode(debugLabel: 'question $id'));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _send();
    _node.dispose();
    _scroll.dispose();
    for (final node in _fields.values) {
      node.dispose();
    }
    super.dispose();
  }

  // The keyboard that comes up must not cover the button.
  @override
  void didChangeMetrics() {
    if (_node.hasFocus) _showActions();
  }

  void _showActions() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final at = _actions.currentContext;
      if (at == null || !at.mounted) return;
      Scrollable.ensureVisible(
        at,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  // ── Drafts ──────────────────────────────────────────────────
  void _save() {
    final definition = widget.definition;
    if (definition == null ||
        widget.saveProgress == null ||
        _sending ||
        _done != null) {
      return;
    }
    _waiting = buildQuestionFlowDraft(
      definition,
      _answers,
      _responseId,
      _current?.id,
    );
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 600), () {
      _timer = null;
      _send();
    });
  }

  void _send() {
    final draft = _waiting;
    final save = widget.saveProgress;
    if (draft == null || save == null || _saving != null) return;
    _waiting = null;
    _saving = Future.sync(() => save(draft))
        .then((_) => _saved(true), onError: (Object _) => _saved(false))
        .whenComplete(() {
          _saving = null;
          if (_timer == null) _send();
        });
  }

  void _saved(bool ok) {
    if (mounted && _saveFailed == ok) setState(() => _saveFailed = !ok);
  }

  /// Drops what waits and waits for the save under way.
  Future<void> _stopSaving() async {
    _waiting = null;
    _timer?.cancel();
    _timer = null;
    await _saving;
  }

  // ── Answers and steps ───────────────────────────────────────
  /// A check that is dropped no longer holds Continue back, however long it
  /// takes.
  void _dropCheck() {
    if (_checking) _busy = null;
    _check++;
    _checking = false;
  }

  void _setAnswer(String id, Object? value) {
    final next = {...widget.answers ?? _own, id: value};
    setState(() {
      _own = next;
      _errors.remove(id);
      _sendFailed = false;
      _dropCheck();
    });
    widget.onAnswersChange?.call(next);
    _save();
  }

  void _goTo(String id, [int way = 1]) {
    setState(() {
      _direction = way;
      _dropCheck();
      _sendFailed = false;
      _started = true;
      _ownId = id;
    });
    // Each question begins at its top.
    if (_scroll.hasClients) _scroll.jumpTo(0);
    widget.onCurrentIdChange?.call(id);
    _focusOn(id);
    _save();
  }

  void _focusOn(String id) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final field = _field(id);
      field.context != null ? field.requestFocus() : _node.requestFocus();
      _showActions();
    });
  }

  bool _fail(String id, String message) {
    setState(() => _errors[id] = message);
    _focusOn(id);
    return false;
  }

  bool _uploading(String id) =>
      _uploads[id]?.any(
        (u) => u.entry.status == RefractionFileStatus.uploading,
      ) ??
      false;

  /// Whether this answer passes, here and with the app.
  Future<bool> _passes(QuestionFlowQuestion question) async {
    if (_uploading(question.id)) return _fail(question.id, _labels.uploading);
    if (_uploads[question.id]?.any(
          (u) => u.entry.status == RefractionFileStatus.error,
        ) ??
        false) {
      return _fail(question.id, _labels.uploadFailed);
    }
    final value = _answers[question.id];
    final problem = validateAnswer(question, value, _labels);
    if (problem != null) return _fail(question.id, problem.message);
    final key = question.checkKey;
    final check = widget.checkAnswer;
    if (key == null || check == null || isEmptyAnswer(value)) return true;
    final asked = ++_check;
    setState(() => _checking = true);
    String? message;
    try {
      message = await check(key, value!, _answers);
    } catch (_) {
      message = _labels.checkFailed;
    }
    // The person changed the answer or moved on meanwhile.
    if (!mounted || asked != _check) return false;
    setState(() => _checking = false);
    return message == null || _fail(question.id, message);
  }

  Future<void> _advance() async {
    final current = _current;
    if (widget.definition == null ||
        current == null ||
        _busy != null ||
        _sending) {
      return;
    }
    final turn = Object();
    _busy = turn;
    try {
      final now = _path;
      final at = now.indexWhere((q) => q.id == current.id);
      if (!_page) {
        if (!await _passes(current)) return;
        if (at < now.length - 1) return _goTo(now[at + 1].id);
      }
      String? problem(QuestionFlowQuestion q) =>
          validateAnswer(q, _answers[q.id], _labels)?.message ??
          (_uploading(q.id) ? _labels.uploading : null);
      // Everything again, as a resumed draft may hold what no longer passes.
      final wrong = now.where((q) => problem(q) != null).toList();
      if (_page) {
        if (wrong.isNotEmpty) {
          setState(() {
            _errors
              ..clear()
              ..addAll({for (final q in wrong) q.id: problem(q)!});
          });
          return _focusOn(wrong.first.id);
        }
        for (final question in now) {
          if (!await _passes(question)) return;
        }
      } else if (wrong.isNotEmpty) {
        _goTo(wrong.first.id, -1);
        await _passes(wrong.first);
        return;
      }
      await _submit();
    } finally {
      if (identical(_busy, turn)) _busy = null;
    }
  }

  Future<void> _submit() async {
    final result = buildQuestionFlowResult(
      widget.definition!,
      _answers,
      _responseId,
    );
    setState(() {
      _sending = true;
      _sendFailed = false;
    });
    try {
      await _stopSaving();
      await widget.onSubmit?.call(result);
      if (mounted) setState(() => _done = result);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _node.requestFocus();
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _sending = false;
          _sendFailed = true;
        });
        // The draft that waited was dropped for the submit, so it is saved again.
        _save();
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _back() {
    final path = _path;
    final at = path.indexWhere((q) => q.id == _current?.id);
    if (at > 0 && _done == null) _goTo(path[at - 1].id, -1);
  }

  static bool _continues(QuestionFlowQuestion q) =>
      q.type == 'yes-no' ||
      q.type == 'rating' ||
      (q.type == 'single-choice' && q.settings?['display'] != 'dropdown');

  void _choose(QuestionFlowQuestion question, Object? value) {
    _setAnswer(question.id, value);
    if (_page || !widget.autoAdvance || !_continues(question)) return;
    if (_path.lastOrNull?.id == question.id) return;
    unawaited(_advance());
  }

  // ── Files ───────────────────────────────────────────────────
  List<_Upload> _filesOf(QuestionFlowQuestion question) =>
      _uploads.putIfAbsent(question.id, () {
        final answer = _answers[question.id];
        return [
          for (final (i, value) in (answer is List ? answer : const []).indexed)
            _Upload(
              RefractionFileEntry(
                id: '${question.id}-stored-$i',
                name: value is Map && value['name'] is String
                    ? value['name'] as String
                    : fillQuestionFlowLabel(_labels.file, {'current': i + 1}),
                size: value is Map && value['size'] is num
                    ? (value['size'] as num).toInt()
                    : 0,
                type: '',
                progress: 100,
                status: RefractionFileStatus.complete,
              ),
              value: value,
            ),
        ];
      });

  void _publish(String id) => _setAnswer(id, [
    for (final upload in _uploads[id]!)
      if (upload.value != null) upload.value,
  ]);

  Future<void> _pick(QuestionFlowQuestion question) async {
    final picked = await widget.pickFiles!(question);
    if (!mounted || picked.isEmpty) return;
    final list = _filesOf(question);
    final most = question.maxFiles ?? 1;
    final room = most == 1 ? 1 : math.max(0, most - list.length);
    for (final file in picked.take(room)) {
      final limit = question.maxSizeBytes;
      if (!_accepts(question.accept, file) ||
          (limit != null && file.size > limit)) {
        _fail(question.id, '${file.name}: ${_labels.invalid}');
        continue;
      }
      final upload = _Upload(
        RefractionFileEntry(
          id: createQuestionFlowResponseId(),
          name: file.name,
          size: file.size,
          type: file.type,
        ),
        file: file,
      );
      // One file: the new one takes its place.
      if (most == 1) list.clear();
      list.add(upload);
      unawaited(_upload(question.id, upload));
    }
  }

  /// As the web's file field reads `accept`: endings, `type/*` and types.
  static bool _accepts(String? accept, QuestionFlowPickedFile file) {
    if (accept == null || accept.isEmpty) return true;
    return accept
        .split(',')
        .map((type) => type.trim())
        .any(
          (type) => type.startsWith('.')
              ? file.name.toLowerCase().endsWith(type.toLowerCase())
              : type.endsWith('/*')
              ? file.type.startsWith(type.substring(0, type.length - 2))
              : file.type == type,
        );
  }

  Future<void> _upload(String id, _Upload upload) async {
    final file = upload.file!;
    final send = widget.uploadFile;
    // Removed files, and a flow that is gone, take no more news.
    bool there() => mounted && (_uploads[id]?.contains(upload) ?? false);
    if (send == null) {
      debugPrint(
        'refraction_ui: a file question needs `uploadFile`; without it the '
        'file is not kept.',
      );
      setState(() {
        upload.entry = upload.entry.copyWith(
          status: RefractionFileStatus.error,
          error: _labels.uploadFailed,
        );
      });
      return;
    }
    setState(() {
      upload.entry = upload.entry.copyWith(
        status: RefractionFileStatus.uploading,
        progress: 0,
      );
    });
    try {
      final value = await send(file, (percent) {
        if (there()) {
          setState(
            () => upload.entry = upload.entry.copyWith(progress: percent),
          );
        }
      });
      if (!there()) return;
      upload.value = value;
      upload.entry = upload.entry.copyWith(
        status: RefractionFileStatus.complete,
        progress: 100,
      );
      _publish(id);
    } catch (_) {
      if (!there()) return;
      setState(() {
        upload.entry = upload.entry.copyWith(
          status: RefractionFileStatus.error,
          error: _labels.uploadFailed,
        );
      });
    }
  }

  // ── Keys ────────────────────────────────────────────────────
  EditableTextState? get _editing => FocusManager.instance.primaryFocus?.context
      ?.findAncestorStateOfType<EditableTextState>();

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _done != null) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    final editing = _editing;
    if (editing != null && !editing.textEditingValue.composing.isCollapsed) {
      return KeyEventResult.ignored;
    }
    final multiline = editing != null && editing.widget.maxLines != 1;
    final key = event.logicalKey;
    final command = keys.isControlPressed || keys.isMetaPressed;
    KeyEventResult done(VoidCallback act) {
      act();
      return KeyEventResult.handled;
    }

    if (keys.isAltPressed) {
      if (command || !widget.shortcuts || _page || multiline) {
        return KeyEventResult.ignored;
      }
      if (key == LogicalKeyboardKey.arrowUp) return done(_back);
      if (key == LogicalKeyboardKey.arrowDown) return done(_advance);
      return KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      if (keys.isShiftPressed || multiline != command) {
        return KeyEventResult.ignored;
      }
      if (!_started &&
          widget.definition?.welcome != null &&
          !_page &&
          _path.isNotEmpty) {
        return done(() => _goTo(_path.first.id));
      }
      return done(_advance);
    }

    final question = _current;
    if (command ||
        editing != null ||
        !widget.shortcuts ||
        _page ||
        // Without a welcome the first question shows at once.
        (!_started && widget.definition?.welcome != null) ||
        question == null) {
      return KeyEventResult.ignored;
    }
    final char = (event.character ?? key.keyLabel).toLowerCase();
    if (char.length != 1) return KeyEventResult.ignored;
    if (question.type == 'yes-no') {
      if (char == _labels.yes.characters.first.toLowerCase()) {
        return done(() => _choose(question, true));
      }
      if (char == _labels.no.characters.first.toLowerCase()) {
        return done(() => _choose(question, false));
      }
    } else if (question.type == 'rating') {
      var score = int.tryParse(char);
      if (score == 0) score = 10;
      final most = question.max is num ? (question.max! as num).toInt() : 5;
      if (score != null && score <= most) {
        return done(() => _choose(question, score));
      }
    } else if (question.type == 'single-choice' ||
        question.type == 'multiple-choice') {
      // The list as it is on screen, the "Other" row too.
      final shown = _letters[question.id] ?? const [];
      final at = char.codeUnitAt(0) - 97;
      if (at >= 0 && at < shown.length) return done(shown[at]);
    }
    return KeyEventResult.ignored;
  }

  // ── What is drawn ───────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final type = data.resolvedTypography;
    final gap = style?.gap ?? _gap;
    // One question at a time, the question is the screen: larger where there
    // is room.
    final large = !_page && MediaQuery.sizeOf(context).width >= 640;
    final titleStyle = type.title
        .copyWith(
          color: data.colors.foreground,
          fontSize: large ? (type.title.fontSize ?? 20) * 1.2 : null,
          letterSpacing: 0,
        )
        .merge(style?.titleStyle);
    final muted = type.label
        .copyWith(
          color: data.colors.mutedForeground,
          fontWeight: FontWeight.w400,
          height: 1.5,
        )
        .merge(style?.descriptionStyle);
    final wrong = type.label
        .copyWith(
          color: data.colors.destructiveText,
          fontWeight: FontWeight.w400,
          height: 1.5,
        )
        .merge(style?.errorStyle);
    final centre = widget.align == RefractionQuestionFlowAlign.center;
    final textAlign = centre ? TextAlign.center : TextAlign.start;

    Widget words(String text, TextStyle look) =>
        Text(text, style: look, textAlign: textAlign);
    Widget alert(String text) =>
        Semantics(role: SemanticsRole.alert, child: words(text, wrong));
    Widget titled(Widget child, {int? level}) => Semantics(
      header: true,
      headingLevel: level ?? 2,
      child: BalancedLines(child: child),
    );
    Widget column(List<Widget> children, double spacing) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing,
      children: children,
    );
    Widget actions(List<Widget> children) => Wrap(
      key: _actions,
      alignment: centre ? WrapAlignment.center : WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: children,
    );

    final definition = widget.definition;
    final full = widget.fullScreen;
    // In full screen these two stay in place, and only the body scrolls.
    Widget? top;
    Widget? bottom;
    Widget body;
    if (widget.loadError) {
      body =
          widget.loadErrorBuilder?.call(context, widget.onRetryLoad) ??
          column([
            alert(_labels.flowFailed),
            if (widget.onRetryLoad != null)
              actions([
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  touchTarget: true,
                  onPressed: widget.onRetryLoad,
                  child: Text(_labels.retry),
                ),
              ]),
          ], 12);
    } else if (widget.loading || definition == null) {
      body =
          widget.loadingBuilder?.call(context) ??
          Semantics(liveRegion: true, child: words(_labels.loadingFlow, muted));
    } else {
      final answers = _answers;
      String recall(String text) => recallAnswers(
        text,
        definition,
        answers,
        options: _known,
        labels: _labels,
      );
      final welcome = definition.welcome;
      final current = _current;
      final heading = welcome == null
          ? const <Widget>[]
          : [
              titled(words(welcome.title, titleStyle)),
              if (welcome.description != null)
                words(welcome.description!, muted),
            ];
      final done = _done;

      if (done != null) {
        final ending = questionFlowEnding(definition, answers);
        body =
            widget.endingBuilder?.call(context, ending, done) ??
            Semantics(
              liveRegion: true,
              child: column([
                titled(
                  words(
                    ending == null ? _labels.done : recall(ending.title),
                    titleStyle,
                  ),
                ),
                if (ending?.description != null)
                  words(recall(ending!.description!), muted),
              ], style?.questionGap ?? 12),
            );
      } else if (!_page &&
          welcome != null &&
          !_started &&
          widget.currentId == null) {
        void start() {
          if (_path.isNotEmpty) _goTo(_path.first.id);
        }

        final own = widget.welcomeBuilder?.call(context, start);
        final buttons = actions([
          RefractionButton(
            touchTarget: true,
            onPressed: start,
            child: Text(welcome.buttonLabel ?? _labels.start),
          ),
        ]);
        if (own == null && full) bottom = buttons;
        body = own ?? column([...heading, if (!full) buttons], 12);
      } else if (current == null) {
        body = const SizedBox.shrink();
      } else {
        Widget step(QuestionFlowQuestion question) {
          final error = _errors[question.id];
          final flowContext = QuestionFlowContext(
            question: question,
            value: answers[question.id],
            answers: answers,
            setValue: (value) => _setAnswer(question.id, value),
            focusNode: _field(question.id),
            error: error,
          );
          final custom = widget.questionTypes[question.type];
          Widget field = custom != null
              ? custom(flowContext)
              : QuestionFlowField(
                  key: ValueKey(question.id),
                  data: flowContext,
                  host: QuestionFlowFieldHost(
                    labels: _labels,
                    keys: widget.shortcuts && !_page,
                    choose: (value) => _choose(question, value),
                    files: question.type == 'file'
                        ? [for (final u in _filesOf(question)) u.entry]
                        : const [],
                    pick: widget.pickFiles == null
                        ? null
                        : () => unawaited(_pick(question)),
                    removeFile: (id) {
                      _filesOf(question).removeWhere((u) => u.entry.id == id);
                      _publish(question.id);
                    },
                    retryFile: (id) {
                      final upload = _filesOf(
                        question,
                      ).firstWhere((u) => u.entry.id == id);
                      unawaited(_upload(question.id, upload));
                    },
                    submitted: () => unawaited(_advance()),
                    loadOptions: widget.loadOptions,
                    known: _known,
                    letters: _letters,
                    rows: !_page,
                    choiceStyle: style?.choiceStyle,
                    choiceBorderColor: style?.choiceBorderColor,
                    choiceChosenBorderColor: style?.choiceChosenBorderColor,
                    choiceRadius: style?.choiceRadius,
                    choiceBorderWidth: style?.choiceBorderWidth,
                    choiceChosenBackground: style?.choiceChosenBackground,
                  ),
                );
          if (widget.renderQuestion != null) {
            field = widget.renderQuestion!(flowContext, field);
          }
          return column([
            titled(
              Text.rich(
                TextSpan(
                  text: recall(question.title),
                  style: titleStyle,
                  children: [
                    if (!question.required && question.type != 'statement')
                      TextSpan(text: '  ${_labels.optional}', style: muted),
                  ],
                ),
                textAlign: textAlign,
              ),
              level: _page ? 3 : 2,
            ),
            if (question.description != null)
              words(recall(question.description!), muted),
            if (question.type != 'statement') field,
            if (error != null) alert(error),
          ], style?.questionGap ?? 12);
        }

        final path = _path;
        final position = questionProgress(definition, answers, current.id);
        final where = fillQuestionFlowLabel(_labels.progress, {
          'current': position.current,
          'total': position.total,
        });
        final last = _page || path.last.id == current.id;
        final hint =
            widget.shortcuts &&
            !_page &&
            switch (Theme.of(context).platform) {
              TargetPlatform.android || TargetPlatform.iOS => false,
              _ => true,
            };
        final still =
            MediaQuery.disableAnimationsOf(context) ||
            widget.motion == RefractionQuestionFlowMotion.none ||
            _page;

        if (!_page) {
          final bar =
              widget.headerBuilder == null &&
              widget.progress == RefractionQuestionFlowProgress.bar;
          top = Semantics(
            container: true,
            explicitChildNodes: true,
            liveRegion: true,
            label: where,
            child: bar
                ? RefractionProgressDisplay(
                    value: (position.current - 1).toDouble(),
                    max: position.total.toDouble(),
                    size: ProgressDisplaySize.sm,
                    semanticLabel: where,
                  )
                : ExcludeSemantics(
                    child:
                        widget.headerBuilder?.call(
                          context,
                          position.current,
                          position.total,
                        ) ??
                        (widget.progress == RefractionQuestionFlowProgress.count
                            ? words(where, muted)
                            : const SizedBox.shrink()),
                  ),
          );
        }
        final questions = <Widget>[
          if (_page) ...[
            if (heading.isNotEmpty) column(heading, 8),
            for (final question in path) step(question),
          ] else
            AnimatedSwitcher(
              duration: still ? Duration.zero : data.motionDuration,
              switchInCurve: data.motionCurve,
              // Only the new step is there, so it can be read and pressed.
              layoutBuilder: (child, _) => child ?? const SizedBox.shrink(),
              transitionBuilder: (child, animation) {
                final faded = FadeTransition(opacity: animation, child: child);
                if (widget.motion != RefractionQuestionFlowMotion.slide) {
                  return faded;
                }
                return SlideTransition(
                  position: Tween(
                    begin: Offset(0, 0.06 * _direction),
                    end: Offset.zero,
                  ).animate(animation),
                  child: faded,
                );
              },
              child: KeyedSubtree(
                key: ValueKey(current.id),
                child: step(current),
              ),
            ),
        ];
        final below = <Widget>[
          if (_sendFailed) alert(_labels.submitFailed),
          actions([
            if (!_page && path.first.id != current.id)
              RefractionButton(
                variant: RefractionButtonVariant.outline,
                touchTarget: true,
                onPressed: _sending ? null : _back,
                child: Text(_labels.back),
              ),
            RefractionButton(
              touchTarget: true,
              isLoading: _checking || _sending,
              loadingLabel: _sending ? _labels.submitting : null,
              onPressed: () => unawaited(_advance()),
              child: Text(
                _sendFailed
                    ? _labels.retry
                    : last
                    ? _labels.submit
                    : (_page ? null : current.buttonLabel) ??
                          _labels.continueLabel,
              ),
            ),
            if (hint)
              ExcludeSemantics(
                child: RefractionShortcutBadge(
                  keys: current.type == 'long-text'
                      ? const ['Mod', 'Enter']
                      : const ['Enter'],
                ),
              ),
          ]),
          if (_saveFailed)
            Semantics(
              liveRegion: true,
              child: words(_labels.saveFailed, muted),
            ),
          ?widget.footerBuilder?.call(context, answers),
        ];
        if (full) {
          body = column(questions, gap);
          bottom = column(below, 12);
        } else {
          body = column([?top, ...questions, ...below], gap);
        }
      }
    }

    final first = _path.firstOrNull?.id;
    return PopScope(
      // The system's Back goes one question back.
      canPop:
          _page ||
          _done != null ||
          !_started ||
          first == null ||
          _current?.id == first,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Focus(
        focusNode: _node,
        // Takes the focus where there is no field, but is no Tab stop.
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: full
            ? _screen(data, style, top: top, body: body, bottom: bottom)
            : SingleChildScrollView(child: _column(style, body)),
      ),
    );
  }

  /// [child] in the middle, as wide as the flow gets.
  Widget _column(RefractionQuestionFlowStyle? style, Widget child) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: style?.width ?? 576),
      // Room at each side for a focus ring, which a scroll view would cut off.
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );

  Widget _screen(
    RefractionThemeData data,
    RefractionQuestionFlowStyle? style, {
    required Widget? top,
    required Widget body,
    required Widget? bottom,
  }) {
    final side = MediaQuery.sizeOf(context).width >= 640 ? 24.0 : 16.0;
    final onClose = widget.onClose;
    final bar = widget.logo != null || onClose != null;
    return DecoratedBox(
      decoration:
          style?.background ?? BoxDecoration(color: data.colors.background),
      child: Material(
        type: MaterialType.transparency,
        // A Scaffold that makes room for the keyboard leaves no inset here.
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (bar || top != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(side, 16, side, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        if (bar)
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 44),
                            child: Row(
                              spacing: 16,
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: widget.logo,
                                  ),
                                ),
                                if (onClose != null)
                                  RefractionButton(
                                    variant: RefractionButtonVariant.ghost,
                                    size: RefractionButtonSize.icon,
                                    touchTarget: true,
                                    semanticLabel: _labels.close,
                                    onPressed: onClose,
                                    child: const RefractionIcon(
                                      RefractionIcons.close,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ?top,
                      ],
                    ),
                  ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, size) => SingleChildScrollView(
                      controller: _scroll,
                      padding: EdgeInsets.symmetric(
                        horizontal: side,
                        vertical: 24,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: math.max(0, size.maxHeight - 48),
                        ),
                        // In the middle when it is short, from its top when it
                        // is long.
                        child: Center(
                          heightFactor: 1,
                          child: _column(style, body),
                        ),
                      ),
                    ),
                  ),
                ),
                if (bottom != null)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: data.colors.border),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: side,
                        vertical: 16,
                      ),
                      child: _column(style, bottom),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

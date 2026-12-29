import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/code_text.dart';
import '../internal/field_frame.dart';
import '../internal/field_size.dart';
import '../internal/field_status.dart';
import '../internal/field_text.dart';
import '../internal/selectable_words.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'field.dart';
import 'input.dart' show RefractionInputSize;

/// What a [RefractionOtpInput] takes.
enum RefractionOtpInputType {
  /// Digits only.
  number,

  /// Letters and digits.
  text,
}

/// The look of a [RefractionOtpInput], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionOtpInputStyle
    extends RefractionComponentStyle<RefractionOtpInputStyle> {
  /// The fill of a box.
  final Color? background;

  /// The characters.
  final Color? foreground;

  /// The outline of an empty box.
  final Color? borderColor;

  /// The outline of an empty box under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The outline of a box that holds a character. Defaults to [borderColor].
  final Color? filledBorderColor;

  /// The ring around the box that has the focus.
  final Color? focusRingColor;

  /// The outline and focus ring of the boxes while the code is invalid.
  final Color? invalidColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners of a box.
  final BorderRadius? borderRadius;

  /// The width of a box, by default its [height]. Text that is scaled up may
  /// need more.
  final double? width;

  /// The least height of a box. Text that is scaled up may need more.
  final double? height;

  /// The space between two boxes.
  final double? gap;

  /// The characters, on top of the theme's font for code.
  final TextStyle? textStyle;

  /// The shadows under a box. Defaults to the soft one of the other fields.
  final List<BoxShadow>? shadow;

  /// How visible the boxes are while they are disabled.
  final double? disabledOpacity;

  /// Corrections for single sizes. They win over the fields beside them.
  final Map<RefractionInputSize, RefractionOtpInputStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionOtpInputStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.hoverBorderColor,
    this.filledBorderColor,
    this.focusRingColor,
    this.invalidColor,
    this.borderWidth,
    this.borderRadius,
    this.width,
    this.height,
    this.gap,
    this.textStyle,
    this.shadow,
    this.disabledOpacity,
    this.sizes = const {},
  });

  @override
  RefractionOtpInputStyle merge(RefractionOtpInputStyle? other) {
    if (other == null) return this;
    return RefractionOtpInputStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      filledBorderColor:
          filledBorderColor ?? borderColor ?? other.filledBorderColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      invalidColor: invalidColor ?? other.invalidColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      width: width ?? other.width,
      height: height ?? other.height,
      gap: gap ?? other.gap,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of a code field in one size: the corrections for it, then the fields
  /// that hold for every size.
  RefractionOtpInputStyle of(RefractionInputSize size) =>
      sizes[size]?.merge(this) ?? this;

  /// The style of a code field in [context], with [own] before the theme's.
  static RefractionOtpInputStyle? resolve(
    BuildContext context,
    RefractionOtpInputStyle? own,
    RefractionInputSize size,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionOtpInputStyle>()?.of(size);
    return own?.of(size).merge(themed) ?? themed;
  }
}

/// A one-time password (OTP): a row of [length] boxes with one character in
/// each. It takes digits, or letters too with [RefractionOtpInputType.text].
///
/// Typing moves on to the next box, and a character is typed over in its own
/// box. Backspace empties the box, and then the one before it. On a touch
/// keyboard, emptying a box goes back to the one before it. The arrow keys and
/// Tab move from box to box. Where the boxes do not fit side by side they shrink
/// together.
///
/// One text input lies behind all the boxes, in the one that is typed in, and
/// the boxes draw the characters and the caret. So keys typed one after another
/// faster than the screen is drawn all land.
///
/// A whole code may be pasted into any of the boxes, also with spaces in it, or
/// with dashes between digits, and the system offers the code of a text
/// message. It fills the boxes from the first on. A text that holds
/// nothing the boxes can take changes nothing.
///
/// [onChanged] says what is in the boxes after every change, once for a pasted
/// code, and [onCompleted] when all of them are filled. The keyboard of a phone
/// goes away with that. Elsewhere the last box keeps the focus.
///
/// ```dart
/// RefractionOtpInput(
///   length: 6,
///   autofocus: true,
///   onChanged: (value) => debugPrint('partial: $value'),
///   onCompleted: (value) => verifyOtp(value),
/// );
/// ```
///
/// A box that holds a character has a firmer outline than an empty one, and the
/// one that has the focus wears [RefractionColors.ring]. While the code is
/// [invalid] both are [RefractionColors.destructiveText]. [style] changes the
/// look of this one, a [RefractionOtpInputStyle] in the theme that of all of
/// them.
///
/// In a [RefractionField] a screen reader calls the row by the field's label.
class RefractionOtpInput extends StatefulWidget {
  /// The number of boxes.
  final int length;

  /// Whether the boxes take digits only, or letters and digits. It also chooses
  /// the keyboard of a phone.
  final RefractionOtpInputType type;

  /// How large the boxes are: as high as the other fields in that size.
  final RefractionInputSize size;

  /// Called with the code when every box is filled.
  final ValueChanged<String>? onCompleted;

  /// Called on every change with what is in the boxes.
  final ValueChanged<String>? onChanged;

  /// Holds the whole code, to read it, fill it in or clear it from outside, such
  /// as after a wrong one. Only what the boxes take counts. A change from
  /// outside calls neither [onChanged] nor [onCompleted].
  final TextEditingController? controller;

  /// When `true`, the first box is focused on mount.
  final bool autofocus;

  /// Asked for the focus, it gives it to the box to type in next: the first
  /// empty one, or the last.
  final FocusNode? focusNode;

  /// Whether a code can be typed. The boxes are dimmed when it cannot.
  final bool enabled;

  /// Whether the code was refused: its boxes are outlined as an error, and
  /// screen readers say so. Say what is wrong in a text beside them.
  final bool invalid;

  /// What a screen reader calls the row of boxes, when no field around it has a
  /// label.
  final String semanticLabel;

  /// The look of this one, before the theme's.
  final RefractionOtpInputStyle? style;

  /// Creates an OTP input with [length] boxes.
  const RefractionOtpInput({
    super.key,
    this.length = 6,
    this.type = RefractionOtpInputType.number,
    this.size = RefractionInputSize.defaultSize,
    this.onCompleted,
    this.onChanged,
    this.controller,
    this.autofocus = false,
    this.focusNode,
    this.enabled = true,
    this.invalid = false,
    this.semanticLabel = 'One-time password input',
    this.style,
  });

  @override
  State<RefractionOtpInput> createState() => _RefractionOtpInputState();
}

class _RefractionOtpInputState extends State<RefractionOtpInput> {
  /// What is in each box, empty where there is nothing.
  final List<String> _boxes = [];

  /// The one text input behind all the boxes, so that no key is lost on the way
  /// from one box to the next. It holds the whole code, see [_value].
  final TextEditingController _input = TextEditingController();
  late final FocusNode _inputFocus = FocusNode(onKeyEvent: _onKey);

  /// Moves the text input into the box that is typed in.
  final GlobalKey _inputKey = GlobalKey();

  /// The box that is typed in.
  int _active = 0;

  /// What the last edit of the text input did, until it is reported.
  bool _unreported = false;
  bool _filledLast = false;

  @override
  void initState() {
    super.initState();
    _fitLength();
    _inputFocus.addListener(_onFocus);
    widget.controller?.addListener(_onCode);
    if (_codeOutside.isNotEmpty) _fill(_codeOutside);
    _sync();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _select(0);
      });
    }
  }

  @override
  void didUpdateWidget(RefractionOtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    _fitLength();
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onCode);
      widget.controller?.addListener(_onCode);
      if (widget.controller != null) _fill(_codeOutside);
    }
    _sync();
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onCode);
    _input.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  /// What is in the boxes.
  String get _code => _boxes.join();

  /// What the controller of the app holds, as far as the boxes can take it.
  String get _codeOutside {
    final given = widget.controller?.text ?? '';
    final code = given.replaceAll(_refused(widget.type), '');
    return code.substring(0, math.min(code.length, widget.length));
  }

  /// The app has changed the code.
  void _onCode() {
    if (_codeOutside == _code) return;
    setState(() {
      _fill(_codeOutside);
      // On to the first box that is empty, if a person is in one of them.
      if (_inputFocus.hasFocus && _code.length < widget.length) {
        _active = _code.length;
      }
      _sync();
    });
  }

  /// As many boxes as [RefractionOtpInput.length] says.
  void _fitLength() {
    if (_boxes.length > widget.length) {
      _boxes.removeRange(widget.length, _boxes.length);
    }
    while (_boxes.length < widget.length) {
      _boxes.add('');
    }
    _active = math.max(0, math.min(_active, widget.length - 1));
  }

  /// What the text input holds: the code up to the last character or the box
  /// that is typed in, with a space for each empty box before that. The
  /// character of that box is selected, so the next one takes its place.
  TextEditingValue _value() {
    final last = _boxes.lastIndexWhere((box) => box.isNotEmpty);
    final text = [
      for (var i = 0; i < math.max(last + 1, _active); i++)
        _boxes[i].isEmpty ? ' ' : _boxes[i],
    ].join();
    return TextEditingValue(
      text: text,
      selection: TextSelection(
        baseOffset: _active,
        extentOffset: math.min(_active + 1, text.length),
      ),
    );
  }

  void _sync() => _input.value = _value();

  /// Types in the box at [index].
  void _select(int index) {
    setState(() => _active = index);
    _sync();
    _inputFocus.requestFocus();
  }

  void _onFocus() {
    if (!mounted) return;
    if (_inputFocus.hasFocus) {
      // Tab comes in at the first box, and backwards at the last.
      final keyboard = HardwareKeyboard.instance;
      if (keyboard.logicalKeysPressed.contains(LogicalKeyboardKey.tab)) {
        _active = keyboard.isShiftPressed ? widget.length - 1 : 0;
      }
      // After the text field, which may select all of its text.
      scheduleMicrotask(() {
        if (mounted) _sync();
      });
    }
    setState(() {});
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final text = _boxes[_active];
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace) {
      _empty(text.isEmpty ? _active - 1 : _active);
      return KeyEventResult.handled;
    }
    // Delete empties the box and stays in it.
    if (key == LogicalKeyboardKey.delete) {
      _empty(_active);
      return KeyEventResult.handled;
    }
    final keyboard = HardwareKeyboard.instance;
    if (key == LogicalKeyboardKey.tab) {
      final to = _active + (keyboard.isShiftPressed ? -1 : 1);
      // Past the ends, Tab leaves the boxes.
      if (to < 0 || to >= widget.length) return KeyEventResult.ignored;
      _select(to);
      return KeyEventResult.handled;
    }
    final to = switch (key) {
      LogicalKeyboardKey.arrowLeft => _active - 1,
      LogicalKeyboardKey.arrowRight => _active + 1,
      // The same character typed over itself changes nothing, but moves on too.
      _
          when text.isNotEmpty &&
              event.character == text &&
              !keyboard.isControlPressed &&
              !keyboard.isAltPressed &&
              !keyboard.isMetaPressed =>
        _active + 1,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    if (to >= 0 && to < widget.length) _select(to);
    return KeyEventResult.handled;
  }

  /// Goes to the first box that is empty, or else to the last.
  void _focusNext() {
    final empty = _boxes.indexWhere((box) => box.isEmpty);
    _select(empty < 0 ? widget.length - 1 : empty);
  }

  /// Backspace: empties the box at [index] and goes to it, if it is not there.
  void _empty(int index) {
    if (index < 0) return;
    final filled = _boxes[index].isNotEmpty;
    _boxes[index] = '';
    _select(index);
    if (filled) _report();
  }

  /// Puts a whole code into the boxes, from the first on, whichever box got it.
  void _fill(String code) {
    for (var i = 0; i < _boxes.length; i++) {
      _boxes[i] = i < code.length ? code[i] : '';
    }
  }

  /// Takes an edit of the text input, whether from a keyboard, a paste or the
  /// system filling in a code, into the boxes, and says what it then holds.
  TextEditingValue _edit(TextEditingValue old, TextEditingValue typed) {
    if (typed.text == old.text) return typed;
    // What has been put in, and in place of which part.
    var start = math.max(0, old.selection.start);
    var end = math.max(start, old.selection.end);
    final before = old.text.substring(0, start);
    final after = old.text.substring(end);
    if (typed.text.length < before.length + after.length ||
        !typed.text.startsWith(before) ||
        !typed.text.endsWith(after)) {
      final shorter = math.min(old.text.length, typed.text.length);
      start = 0;
      while (start < shorter && old.text[start] == typed.text[start]) {
        start++;
      }
      var same = 0;
      while (same < shorter - start &&
          old.text[old.text.length - 1 - same] ==
              typed.text[typed.text.length - 1 - same]) {
        same++;
      }
      end = old.text.length - same;
    }
    var put = typed.text.substring(
      start,
      typed.text.length - (old.text.length - end),
    );
    if (put.isEmpty) return _cut(start, end);

    // What is typed beside the character of the box takes its place.
    final there = _boxes[_active];
    if (put.length == 2 && there.isNotEmpty) {
      if (put.startsWith(there)) {
        put = put.substring(1);
      } else if (put.endsWith(there)) {
        put = put.substring(0, 1);
      }
    }
    final refused = _refused(widget.type);
    // The system may replace all of it with a code that starts the same.
    if (put.length > 1 &&
        typed.text.length == widget.length &&
        !typed.text.contains(refused)) {
      put = typed.text;
    }
    put = put.replaceAll(refused, '');
    // A letter typed over a digit is refused, and the digit stays.
    if (put.isEmpty) return old;

    final int last;
    if (put.length == 1) {
      last = _active;
      _boxes[last] = put;
    } else {
      // Several characters at once carry on from the end of the code, when
      // they are no whole code and fit there. Else they are a pasted code.
      final code = _code;
      final carriesOn =
          _active == code.length &&
          _boxes.take(_active).every((box) => box.isNotEmpty) &&
          put.length < widget.length &&
          _active + put.length <= widget.length;
      final all = carriesOn ? '$code$put' : put;
      _fill(all);
      last = math.min(all.length, widget.length) - 1;
    }
    setState(() {
      _unreported = true;
      _filledLast = last == widget.length - 1;
      _active = math.min(last + 1, widget.length - 1);
    });
    return _value();
  }

  /// A deletion that no key has said: a touch keyboard, or "Cut".
  TextEditingValue _cut(int start, int end) {
    for (var i = start; i < math.min(end, widget.length); i++) {
      _boxes[i] = '';
    }
    setState(() {
      _unreported = true;
      _filledLast = false;
      // Emptying the box that is typed in goes back to the one before it.
      _active = math.max(
        0,
        math.min(start == _active ? start - 1 : start, widget.length - 1),
      );
    });
    return _value();
  }

  /// The text input has taken an edit.
  void _onEdited(String _) {
    if (!_unreported) return;
    _unreported = false;
    if (_filledLast) _finish();
    _report();
  }

  /// The last box is filled. The keyboard of a phone has no more to do there.
  void _finish() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android || TargetPlatform.iOS:
        _inputFocus.unfocus();
      case _:
        _inputFocus.requestFocus();
    }
  }

  void _report() {
    // The outline of a box says whether it is filled.
    setState(() {});
    final code = _code;
    widget.controller?.text = code;
    widget.onChanged?.call(code);
    if (code.length == widget.length) widget.onCompleted?.call(code);
  }

  /// The space between two boxes.
  double _gapIn(RefractionThemeData data) => switch (widget.size) {
    RefractionInputSize.sm => data.spacingSm * 0.75,
    RefractionInputSize.defaultSize => data.spacingSm,
    RefractionInputSize.lg => data.spacingMd,
  };

  TextStyle _textIn(RefractionThemeData data) {
    final body = data.resolvedTypography.body;
    return codeText(data, body)
        .apply(
          fontSizeDelta: switch (widget.size) {
            RefractionInputSize.sm => 0,
            RefractionInputSize.defaultSize => 2,
            RefractionInputSize.lg => 4,
          },
        )
        .copyWith(fontWeight: FontWeight.w500);
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionOtpInputStyle.resolve(
      context,
      widget.style,
      widget.size,
    );
    final text = fieldText(
      _textIn(data)
          .copyWith(color: style?.foreground ?? colors.foreground)
          .merge(style?.textStyle),
    );
    final scaled = MediaQuery.textScalerOf(context).scale(text.fontSize!);
    final height = style?.height ?? widget.size.heightIn(data);
    final invalid = widget.invalid || FieldStatus.invalidOf(context);
    final digits = widget.type == RefractionOtpInputType.number;
    final gap = style?.gap ?? _gapIn(data);

    // It is only typed into: the boxes draw the characters and the caret.
    final input = TextField(
      key: _inputKey,
      controller: _input,
      focusNode: _inputFocus,
      enabled: widget.enabled,
      mouseCursor: widget.enabled ? null : SystemMouseCursors.forbidden,
      keyboardType: digits ? TextInputType.number : TextInputType.text,
      // A code is no word.
      autocorrect: digits,
      enableSuggestions: digits,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [TextInputFormatter.withFunction(_edit)],
      textAlign: TextAlign.center,
      style: text.copyWith(color: text.color!.withValues(alpha: 0)),
      showCursor: false,
      selectionControls: _NoHandles(),
      magnifierConfiguration: TextMagnifierConfiguration.disabled,
      decoration: const InputDecoration.collapsed(
        hintText: null,
      ).copyWith(isDense: true),
      onTap: _sync,
      onChanged: _onEdited,
    );

    final validation = invalid
        ? SemanticsValidationResult.invalid
        : SemanticsValidationResult.none;
    String nameOf(int index) =>
        '${digits ? 'Digit' : 'Character'} ${index + 1} of ${widget.length}';

    Widget box(int index) {
      final character = _boxes[index];
      final filled = character.isNotEmpty;
      final active = index == _active;
      final focused = active && _inputFocus.hasFocus;
      final outline = filled
          ? style?.filledBorderColor ??
                style?.borderColor ??
                colors.foreground.withValues(alpha: 0.4)
          : style?.borderColor;
      // A line of text also where there is none, so that all are as high.
      final drawn = Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          UnselectableWords(
            child: Text(
              character,
              style: text,
              strutStyle: StrutStyle.fromTextStyle(
                text,
                forceStrutHeight: true,
              ),
              softWrap: false,
            ),
          ),
          if (focused && !filled && widget.enabled)
            Positioned(top: 0, bottom: 0, child: _Caret(color: text.color!)),
        ],
      );
      return SizedBox(
        width: math.max(style?.width ?? height, scaled * 1.5),
        child: FieldFrame(
          focused: focused,
          disabled: !widget.enabled,
          disabledOpacity: style?.disabledOpacity,
          stateColor: invalid
              ? style?.invalidColor ?? colors.destructiveText
              : null,
          onTap: () => _select(index),
          background: style?.background,
          borderColor: outline,
          hoverBorderColor: filled ? outline : style?.hoverBorderColor,
          focusRingColor: style?.focusRingColor,
          borderWidth: style?.borderWidth,
          borderRadius: style?.borderRadius,
          minHeight: height,
          shadow: style?.shadow ?? fieldShadow(data),
          child: Center(
            heightFactor: 1,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ExcludeSemantics(child: drawn),
                if (!active)
                  // The other boxes, for a screen reader.
                  Positioned.fill(
                    child: Semantics(
                      container: true,
                      textField: true,
                      enabled: widget.enabled,
                      label: nameOf(index),
                      value: character,
                      validationResult: validation,
                      onTap: widget.enabled ? () => _select(index) : null,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return RefractionFieldControl.group(
      label: widget.semanticLabel,
      child: Align(
        // Under the label of a field, as the other controls are.
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: TextSelectionTheme(
          // The ring says which character is about to be typed over.
          data: TextSelectionThemeData(
            cursorColor: text.color,
            selectionColor: colors.primary.withValues(alpha: 0),
            selectionHandleColor: colors.primary,
          ),
          // A code runs from left to right on every page, and so does the
          // way Tab goes through its boxes.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Focus(
              focusNode: widget.focusNode,
              skipTraversal: true,
              includeSemantics: false,
              onFocusChange: (_) {
                if (widget.focusNode?.hasPrimaryFocus ?? false) _focusNext();
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: gap,
                    // Where there is no room they all grow narrower.
                    children: [
                      for (var i = 0; i < widget.length; i++)
                        Flexible(child: box(i)),
                    ],
                  ),
                  // Over the boxes and not in one of them: a web page would
                  // get a new, empty input with each box, and lose the code.
                  Positioned.fill(
                    child: CustomSingleChildLayout(
                      delegate: _InBox(_active, widget.length, gap),
                      child: Padding(
                        // Within the outline of the box.
                        padding: EdgeInsets.symmetric(
                          horizontal: style?.borderWidth ?? data.lineWidth,
                        ),
                        child: Center(
                          child: Semantics(
                            label: nameOf(_active),
                            validationResult: validation,
                            child: input,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The caret of an empty box, blinking as that of a text field does.
class _Caret extends StatefulWidget {
  final Color color;

  const _Caret({required this.color});

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> {
  static const _halfBlink = Duration(milliseconds: 500);
  static const _width = 2.0;

  Timer? _timer;
  bool _shown = true;

  @override
  void initState() {
    super.initState();
    if (EditableText.debugDeterministicCursor) return;
    _timer = Timer.periodic(
      _halfBlink,
      (_) => setState(() => _shown = !_shown),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _width,
    child: _shown ? ColoredBox(color: widget.color) : null,
  );
}

/// No handles under the text input: its text is not what is seen.
class _NoHandles extends TextSelectionControls
    with TextSelectionHandleControls {
  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) => const SizedBox.shrink();

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      Offset.zero;

  @override
  Size getHandleSize(double textLineHeight) => Size.zero;
}

/// What the boxes do not take.
RegExp _refused(RefractionOtpInputType type) => switch (type) {
  RefractionOtpInputType.number => RegExp('[^0-9]'),
  RefractionOtpInputType.text => RegExp(r'\s'),
};

/// Lays its child over one of [count] boxes of one width, [gap] apart.
class _InBox extends SingleChildLayoutDelegate {
  const _InBox(this.index, this.count, this.gap);

  final int index;
  final int count;
  final double gap;

  double _width(double room) => math.max(0, (room - gap * (count - 1)) / count);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tightFor(
        width: _width(constraints.maxWidth),
        height: constraints.maxHeight,
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      Offset(index * (_width(size.width) + gap), 0);

  @override
  bool shouldRelayout(_InBox old) =>
      old.index != index || old.count != count || old.gap != gap;
}

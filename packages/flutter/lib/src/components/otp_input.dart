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
    final themed = RefractionTheme.of(context).data
        .componentStyle<RefractionOtpInputStyle>()
        ?.of(size);
    return own?.of(size).merge(themed) ?? themed;
  }
}

/// A one-time password (OTP): a row of [length] boxes with one character in
/// each. It takes digits, or letters too with [RefractionOtpInputType.text].
///
/// Typing moves on to the next box, and a character is typed over in its own
/// box. Backspace empties the box, and then the one before it. On a touch
/// keyboard, which says nothing when it deletes in an empty box, emptying a box
/// goes back to the one before it. The arrow keys move from box to box. Where
/// the boxes do not fit side by side they shrink together.
///
/// A whole code may be pasted into any of the boxes, also with spaces in it, or
/// with dashes between digits, and the system offers the code of a text message
/// to the first one. It fills the boxes from the first on. A text that holds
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
    this.enabled = true,
    this.invalid = false,
    this.semanticLabel = 'One-time password input',
    this.style,
  });

  @override
  State<RefractionOtpInput> createState() => _RefractionOtpInputState();
}

class _RefractionOtpInputState extends State<RefractionOtpInput> {
  final List<TextEditingController> _controllers = [];
  final List<FocusNode> _focusNodes = [];

  @override
  void initState() {
    super.initState();
    _fitLength();
    widget.controller?.addListener(_onCode);
    if (_codeOutside.isNotEmpty) _fill(_codeOutside);
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNodes.firstOrNull?.requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(RefractionOtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    _fitLength();
    if (widget.controller == oldWidget.controller) return;
    oldWidget.controller?.removeListener(_onCode);
    widget.controller?.addListener(_onCode);
    if (widget.controller != null) _fill(_codeOutside);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onCode);
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// What is in the boxes.
  String get _code => _controllers.map((box) => box.text).join();

  /// What the controller of the app holds, as far as the boxes can take it.
  String get _codeOutside {
    final given = widget.controller?.text ?? '';
    final code = given.replaceAll(_refused(widget.type), '');
    return code.substring(0, math.min(code.length, widget.length));
  }

  /// The app has changed the code.
  void _onCode() {
    if (_codeOutside == _code) return;
    final typing = _focusNodes.any((node) => node.hasFocus);
    setState(() => _fill(_codeOutside));
    // On to the first box that is empty, if a person is in one of them.
    if (typing && _codeOutside.length < widget.length) {
      _focusNodes[_codeOutside.length].requestFocus();
    }
  }

  /// As many controllers and focus nodes as there are boxes.
  void _fitLength() {
    while (_controllers.length > widget.length) {
      _controllers.removeLast().dispose();
      _focusNodes.removeLast().dispose();
    }
    for (var index = _controllers.length; index < widget.length; index++) {
      _controllers.add(TextEditingController());
      final node = FocusNode(onKeyEvent: (_, event) => _onKey(index, event));
      node.addListener(() {
        if (!mounted) return;
        if (node.hasFocus) _selectCharacter(index);
        setState(() {});
      });
      _focusNodes.add(node);
    }
  }

  /// So that the next character takes its place: a box holds only one.
  void _selectCharacter(int index) {
    final controller = _controllers[index];
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
  }

  KeyEventResult _onKey(int index, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final text = _controllers[index].text;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace) {
      return _empty(text.isEmpty ? index - 1 : index);
    }
    final keyboard = HardwareKeyboard.instance;
    final to = switch (key) {
      LogicalKeyboardKey.arrowLeft => index - 1,
      LogicalKeyboardKey.arrowRight => index + 1,
      // The same character typed over itself changes nothing, but moves on too.
      _
          when text.isNotEmpty &&
              event.character == text &&
              !keyboard.isControlPressed &&
              !keyboard.isAltPressed &&
              !keyboard.isMetaPressed =>
        index + 1,
      _ => null,
    };
    if (to == null || to < 0 || to >= widget.length) {
      return KeyEventResult.ignored;
    }
    _focusNodes[to].requestFocus();
    return KeyEventResult.handled;
  }

  /// Backspace: empties the box at [index] and goes to it, if it is not there.
  KeyEventResult _empty(int index) {
    if (index < 0) return KeyEventResult.ignored;
    _focusNodes[index].requestFocus();
    if (_controllers[index].text.isNotEmpty) {
      _controllers[index].clear();
      _report();
    }
    return KeyEventResult.handled;
  }

  /// Puts a whole code into the boxes, from the first on, whichever box got it.
  void _fill(String code) {
    for (final (i, controller) in _controllers.indexed) {
      controller.text = i < code.length ? code[i] : '';
      _selectCharacter(i);
    }
  }

  /// The last box is filled. The keyboard of a phone has no more to do there.
  void _finish(int index) {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android || TargetPlatform.iOS:
        _focusNodes[index].unfocus();
      case _:
        _focusNodes.last.requestFocus();
    }
  }

  void _onChanged(String value, int index) {
    if (value.length > 1) {
      _fill(value);
      if (value.length < widget.length) {
        _focusNodes[value.length].requestFocus();
      } else {
        _finish(index);
      }
    } else if (value.isNotEmpty) {
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _finish(index);
      }
    } else if (index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    _report();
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
    final character = MediaQuery.textScalerOf(context).scale(text.fontSize!);
    final height = style?.height ?? widget.size.heightIn(data);
    final invalid = widget.invalid || FieldStatus.invalidOf(context);
    final digits = widget.type == RefractionOtpInputType.number;

    Widget box(int index) {
      final controller = _controllers[index];
      final node = _focusNodes[index];
      final filled = controller.text.isNotEmpty;
      final outline = filled
          ? style?.filledBorderColor ??
                style?.borderColor ??
                colors.foreground.withValues(alpha: 0.4)
          : style?.borderColor;
      return SizedBox(
        width: math.max(style?.width ?? height, character * 1.5),
        child: FieldFrame(
          focused: node.hasFocus,
          disabled: !widget.enabled,
          disabledOpacity: style?.disabledOpacity,
          stateColor: invalid
              ? style?.invalidColor ?? colors.destructiveText
              : null,
          onTap: node.requestFocus,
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
            child: Semantics(
              label:
                  '${digits ? 'Digit' : 'Character'} ${index + 1} '
                  'of ${widget.length}',
              validationResult: invalid
                  ? SemanticsValidationResult.invalid
                  : SemanticsValidationResult.none,
              child: TextField(
                controller: controller,
                focusNode: node,
                enabled: widget.enabled,
                keyboardType: digits
                    ? TextInputType.number
                    : TextInputType.text,
                // A code is no word.
                autocorrect: digits,
                enableSuggestions: digits,
                // Only the first, or the system would fill in every box.
                autofillHints: index == 0
                    ? const [AutofillHints.oneTimeCode]
                    : null,
                inputFormatters: [_OtpFormatter(widget.length, widget.type)],
                textAlign: TextAlign.center,
                style: text,
                cursorColor: colors.primary,
                decoration: const InputDecoration.collapsed(hintText: null)
                    .copyWith(
                      isDense: true,
                      // As much as the field keeps free for its cursor on the
                      // right, so that the character stands in the middle.
                      contentPadding: const EdgeInsets.only(left: 3),
                    ),
                onTap: () => _selectCharacter(index),
                onChanged: (value) => _onChanged(value, index),
              ),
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
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: TextSelectionTheme(
            // The ring says which character is about to be typed over.
            data: TextSelectionThemeData(
              cursorColor: colors.primary,
              selectionColor: colors.primary.withValues(alpha: 0),
              selectionHandleColor: colors.primary,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              // A code runs from left to right on every page.
              textDirection: TextDirection.ltr,
              spacing: style?.gap ?? _gapIn(data),
              children: [for (var i = 0; i < widget.length; i++) box(i)],
            ),
          ),
        ),
      ),
    );
  }
}

/// What the boxes do not take.
RegExp _refused(RefractionOtpInputType type) => switch (type) {
  RefractionOtpInputType.number => RegExp('[^0-9]'),
  RefractionOtpInputType.text => RegExp(r'\s'),
};

/// Lets a code of up to [length] characters through, for all of the boxes. A
/// character typed beside another one is no code: it replaces it.
class _OtpFormatter extends TextInputFormatter {
  final int length;
  final RefractionOtpInputType type;

  const _OtpFormatter(this.length, this.type);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue typed,
  ) {
    final newValue = FilteringTextInputFormatter.deny(_refused(type))
        .formatEditUpdate(oldValue, typed);
    var text = newValue.text;
    // A letter typed over a digit is refused, and the digit stays.
    if (text.isEmpty && typed.text.isNotEmpty) return oldValue;
    if (text.length <= 1) return newValue;
    // What is put beside the character that was there takes its place. The system
    // fills in a whole code instead of the character, not beside it.
    if (oldValue.text.length == 1 &&
        oldValue.selection.isCollapsed &&
        (text.length == 2 || text.length != length)) {
      text = oldValue.selection.baseOffset == 0
          ? text.substring(0, text.length - 1)
          : text.substring(1);
    }
    final kept = text.substring(0, math.min(length, text.length));
    return TextEditingValue(
      text: kept,
      selection: TextSelection.collapsed(offset: kept.length),
    );
  }
}

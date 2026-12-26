import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import '../internal/field_frame.dart';
import '../internal/field_status.dart';
import '../internal/field_text.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionOtpInput], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionOtpInputStyle
    extends RefractionComponentStyle<RefractionOtpInputStyle> {
  /// The fill of a box.
  final Color? background;

  /// The outline of an empty box.
  final Color? borderColor;

  /// The outline of an empty box under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The outline of a box that holds a digit. Defaults to [borderColor].
  final Color? filledBorderColor;

  /// The ring around the box that has the focus.
  final Color? focusRingColor;

  /// The outline and focus ring of the boxes while the code is invalid.
  final Color? invalidColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners of a box.
  final BorderRadius? borderRadius;

  /// The width of a box. Text that is scaled up may need more.
  final double? width;

  /// The least height of a box. Text that is scaled up may need more.
  final double? height;

  /// The space between two boxes.
  final double? gap;

  /// The digits, on top of the theme's title text.
  final TextStyle? textStyle;

  /// The shadows under a box.
  final List<BoxShadow>? shadow;

  /// Creates a style. Everything is optional.
  const RefractionOtpInputStyle({
    this.background,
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
  });

  @override
  RefractionOtpInputStyle merge(RefractionOtpInputStyle? other) {
    if (other == null) return this;
    return RefractionOtpInputStyle(
      background: background ?? other.background,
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
    );
  }
}

/// A segmented one-time-password (OTP) input rendered as a row of single
/// digit fields.
///
/// `RefractionOtpInput` is the Flutter counterpart of the `RefractionOtpInput`
/// component shipped with the React and Astro versions of Refraction
/// UI (a shadcn-equivalent pattern). It exposes [length] independent boxes,
/// only accepts digits, and automatically advances focus as the user types.
/// Pressing backspace inside an empty box jumps focus to the previous box
/// for fast correction, and a digit is typed over in its own box. Where the
/// boxes do not fit side by side they shrink together.
///
/// A whole code may be pasted into any of the boxes, also with spaces or dashes
/// in it, and the system offers the code of a text message to the first one. It
/// fills the boxes from the first on.
///
/// Two callbacks are provided:
///
///  * [onChanged] fires on every keystroke, and once for a pasted code, with the
///    partial value.
///  * [onCompleted] fires once when the user has filled every box.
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
/// A box that holds a digit has a firmer outline than an empty one, and the one
/// that has the focus wears [RefractionColors.ring]. While the code is [invalid]
/// both are [RefractionColors.destructiveText]. [style] changes the look of
/// this one, a [RefractionOtpInputStyle] in the theme that of all of them.
class RefractionOtpInput extends StatefulWidget {
  /// Number of digit boxes rendered. Defaults to `6`.
  final int length;

  /// Called once when every box has been filled with a digit.
  final ValueChanged<String>? onCompleted;

  /// Called on every change with the concatenated partial value.
  final ValueChanged<String>? onChanged;

  /// Holds the whole code, to read it, fill it in or clear it from outside, such
  /// as after a wrong one. Only its digits count. A change from outside calls
  /// neither [onChanged] nor [onCompleted].
  final TextEditingController? controller;

  /// When `true`, the first box is focused on mount.
  final bool autofocus;

  /// Whether digits can be typed. The boxes are dimmed when they cannot.
  final bool enabled;

  /// Whether the code was refused: its boxes are outlined as an error, and
  /// screen readers say so. Say what is wrong in a text beside them.
  final bool invalid;

  /// The look of this one, before the theme's.
  final RefractionOtpInputStyle? style;

  /// Creates an OTP input with [length] boxes.
  const RefractionOtpInput({
    super.key,
    this.length = 6,
    this.onCompleted,
    this.onChanged,
    this.controller,
    this.autofocus = false,
    this.enabled = true,
    this.invalid = false,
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
    final digits = widget.controller?.text.replaceAll(RegExp(r'\D'), '') ?? '';
    return digits.substring(0, math.min(digits.length, widget.length));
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
        if (node.hasFocus) _selectDigit(index);
        setState(() {});
      });
      _focusNodes.add(node);
    }
  }

  /// So that the next digit takes its place: a box holds only one.
  void _selectDigit(int index) {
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
    final keyboard = HardwareKeyboard.instance;
    final to = switch (key) {
      LogicalKeyboardKey.backspace when text.isEmpty => index - 1,
      LogicalKeyboardKey.arrowLeft => index - 1,
      LogicalKeyboardKey.arrowRight => index + 1,
      // The same digit typed over itself changes nothing, but moves on too.
      _
          when text.isNotEmpty &&
              event.character == text &&
              !keyboard.isControlPressed &&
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

  /// Puts a whole code into the boxes, from the first on, whichever box got it.
  void _fill(String code) {
    for (final (i, controller) in _controllers.indexed) {
      controller.text = i < code.length ? code[i] : '';
      _selectDigit(i);
    }
  }

  void _onChanged(String value, int index) {
    if (value.length > 1) {
      _fill(value);
      if (value.length < widget.length) {
        _focusNodes[value.length].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else if (value.isNotEmpty) {
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else if (index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    // The outline of a box says whether it is filled.
    setState(() {});

    final fullOtp = _code;
    widget.controller?.text = fullOtp;
    widget.onChanged?.call(fullOtp);
    if (fullOtp.length == widget.length) widget.onCompleted?.call(fullOtp);
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final text = fieldText(
      data.resolvedTypography.title
          .copyWith(color: colors.foreground, letterSpacing: 0)
          .merge(style?.textStyle),
    );
    final digit = MediaQuery.textScalerOf(context).scale(text.fontSize!);
    final invalid = widget.invalid || FieldStatus.invalidOf(context);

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
        width: math.max(style?.width ?? data.controlHeightLg, digit * 1.5),
        child: FieldFrame(
          focused: node.hasFocus,
          disabled: !widget.enabled,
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
          minHeight: style?.height ?? data.controlHeightLg,
          shadow: style?.shadow,
          child: Center(
            heightFactor: 1,
            child: Semantics(
              label: 'Digit ${index + 1} of ${widget.length}',
              validationResult: invalid
                  ? SemanticsValidationResult.invalid
                  : SemanticsValidationResult.none,
              child: TextField(
                controller: controller,
                focusNode: node,
                enabled: widget.enabled,
                keyboardType: TextInputType.number,
                // Only the first, or the system would fill in every box.
                autofillHints: index == 0
                    ? const [AutofillHints.oneTimeCode]
                    : null,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  _OtpFormatter(widget.length),
                ],
                textAlign: TextAlign.center,
                style: text,
                cursorColor: colors.primary,
                decoration: const InputDecoration.collapsed(hintText: null)
                    .copyWith(
                      isDense: true,
                      // As much as the field keeps free for its cursor on the
                      // right, so that the digit stands in the middle.
                      contentPadding: const EdgeInsets.only(left: 3),
                    ),
                onTap: () => _selectDigit(index),
                onChanged: (value) => _onChanged(value, index),
              ),
            ),
          ),
        ),
      );
    }

    return Center(
      heightFactor: 1,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: TextSelectionTheme(
          // The ring says which digit is about to be typed over.
          data: TextSelectionThemeData(
            cursorColor: colors.primary,
            selectionColor: colors.primary.withValues(alpha: 0),
            selectionHandleColor: colors.primary,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            // A code runs from left to right on every page.
            textDirection: TextDirection.ltr,
            spacing: style?.gap ?? data.spacingSm,
            children: [for (var i = 0; i < widget.length; i++) box(i)],
          ),
        ),
      ),
    );
  }
}

/// Lets a code of up to [length] digits through, for all of the boxes. A digit
/// typed beside another one is no code: it replaces it.
class _OtpFormatter extends TextInputFormatter {
  final int length;

  const _OtpFormatter(this.length);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text;
    if (text.length <= 1) return newValue;
    // What is put beside the digit that was there takes its place. The system
    // fills in a whole code instead of the digit, not beside it.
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

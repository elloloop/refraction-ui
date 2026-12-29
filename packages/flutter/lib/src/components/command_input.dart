import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/anchored_panel.dart';
import '../internal/field_size.dart';
import '../internal/field_text_state.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'input.dart';
import 'textarea.dart';

/// A pattern used to match a command trigger in a [RefractionCommandInput].
class CommandTrigger {
  /// The character that triggers the command sequence, e.g., `/` or `@`.
  final String char;

  /// An optional regex pattern the sequence text must match to remain valid.
  final RegExp? pattern;

  /// Creates a [CommandTrigger].
  const CommandTrigger({required this.char, this.pattern});
}

/// The look of a [RefractionCommandInput], down to the pixel. What a field
/// leaves out comes from the theme's [RefractionInputStyle], and then from its
/// tokens. What the popover shows is yours.
class RefractionCommandInputStyle
    extends RefractionComponentStyle<RefractionCommandInputStyle> {
  /// The fill.
  final Color? background;

  /// The text.
  final Color? foreground;

  /// The hint while the field is empty.
  final Color? placeholderColor;

  /// The outline.
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The outline and focus ring of an invalid field.
  final Color? invalidColor;

  /// The ring around the field that has the focus.
  final Color? focusRingColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The least height. The field grows with its text.
  final double? height;

  /// The room around the text. By default a single line is in the middle of
  /// [height].
  final EdgeInsetsGeometry? padding;

  /// The text and the hint, on top of the theme's. Their colors are
  /// [foreground] and [placeholderColor].
  final TextStyle? textStyle;

  /// The shadows under the fill.
  final List<BoxShadow>? shadow;

  /// How visible a disabled field is, from 0 to 1.
  final double? disabledOpacity;

  /// Creates a style. Everything is optional.
  const RefractionCommandInputStyle({
    this.background,
    this.foreground,
    this.placeholderColor,
    this.borderColor,
    this.hoverBorderColor,
    this.invalidColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.height,
    this.padding,
    this.textStyle,
    this.shadow,
    this.disabledOpacity,
  });

  @override
  RefractionCommandInputStyle merge(RefractionCommandInputStyle? other) {
    if (other == null) return this;
    return RefractionCommandInputStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      invalidColor: invalidColor ?? other.invalidColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
    );
  }

  /// The style of a field in [context], with [own] before the theme's, and what
  /// the theme says of every input after both.
  static RefractionCommandInputStyle? _of(
    BuildContext context,
    RefractionCommandInputStyle? own,
  ) {
    final style = RefractionComponentStyle.resolve(context, own);
    final input = RefractionInputStyle.resolve(context, null, _size);
    if (input == null) return style;
    final inputs = RefractionCommandInputStyle(
      background: input.background,
      foreground: input.foreground,
      placeholderColor: input.placeholderColor,
      borderColor: input.borderColor,
      hoverBorderColor: input.hoverBorderColor,
      invalidColor: input.invalidColor,
      focusRingColor: input.focusRingColor,
      borderWidth: input.borderWidth,
      borderRadius: input.borderRadius,
      height: input.height,
      padding: input.padding,
      textStyle: input.textStyle,
      shadow: input.shadow,
      disabledOpacity: input.disabledOpacity,
    );
    return style?.merge(inputs) ?? inputs;
  }
}

/// A text field for comments and tasks that notices when somebody writes a word
/// such as `@ada` or `/assign`, and opens a popover of yours to finish it.
///
/// Typing opens the popover, and it goes with the caret. It closes when the
/// caret leaves the word, with Escape, and by a press or the focus going
/// elsewhere. The field grows with its text, and Enter makes a line break in it
/// while no such word is being typed.
///
/// ```dart
/// RefractionCommandInput(
///   triggers: const [CommandTrigger(char: '@')],
///   popoverBuilder: (context, trigger, search, close) => PeopleList(
///     search: search,
///     onPicked: (name) =>
///         RefractionCommandInput.replace(context, '@$name '),
///   ),
/// )
/// ```
///
/// The focus stays in the text, so a list in the popover takes its keys with
/// [FocusManager.addEarlyKeyEventHandler].
class RefractionCommandInput extends StatefulWidget {
  /// The controller for the text input.
  final TextEditingController? controller;

  /// Optional externally-managed focus node.
  final FocusNode? focusNode;

  /// The hint text shown when empty.
  final String? placeholder;

  /// What a screen reader calls the field. A placeholder is gone as soon as
  /// somebody types.
  final String? semanticLabel;

  /// When true, the field is dimmed and takes neither the focus nor text.
  final bool disabled;

  /// Whether the text is wrong: the outline and the ring say so, and so does a
  /// screen reader. It is also while a `RefractionField` around it has an error.
  final bool invalid;

  /// The list of triggers to detect.
  final List<CommandTrigger> triggers;

  /// A builder for the popover shown when a command is active.
  ///
  /// It is told the trigger, what stands between it and the caret, and how to
  /// close. [replace] puts something in place of both.
  final Widget Function(
    BuildContext context,
    String trigger,
    String search,
    VoidCallback close,
  )?
  popoverBuilder;

  /// How wide the popover is. With a width it opens at the caret, just below its
  /// line. Null is as wide as the field, and below that.
  final double? popoverWidth;

  /// Called with the text when somebody changes it, not when you set it on the
  /// [controller].
  final ValueChanged<String>? onChanged;

  /// Called when Enter is pressed while a word that starts with a trigger is
  /// being typed. The word stays in the text.
  final void Function(String trigger, String search)? onCommandCommit;

  /// Called when such a word is given up: with Escape, or by a press or the
  /// focus going elsewhere.
  final VoidCallback? onCommandCancel;

  /// Which letters a phone's keyboard starts in capitals.
  /// [TextCapitalization.sentences] suits a message.
  final TextCapitalization textCapitalization;

  /// The look of this one field, before the theme's own command input style.
  final RefractionCommandInputStyle? style;

  /// Creates a [RefractionCommandInput].
  const RefractionCommandInput({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.semanticLabel,
    this.disabled = false,
    this.invalid = false,
    this.triggers = const [],
    this.popoverBuilder,
    this.popoverWidth,
    this.onChanged,
    this.onCommandCommit,
    this.onCommandCancel,
    this.textCapitalization = TextCapitalization.none,
    this.style,
  });

  /// Puts [text] in place of the trigger and the word after it, with the caret
  /// behind it, and closes the popover.
  ///
  /// For what the [popoverBuilder] shows: [context] is the one it is given, or
  /// one below it.
  static void replace(BuildContext context, String text) {
    final state = context
        .findAncestorStateOfType<_RefractionCommandInputState>();
    assert(
      state != null,
      'RefractionCommandInput.replace needs the context of what its '
      'popoverBuilder shows.',
    );
    state?._replace(text);
  }

  @override
  State<RefractionCommandInput> createState() => _RefractionCommandInputState();
}

const _size = RefractionInputSize.defaultSize;

/// The height of a line of the text, as a share of the text size.
const _lineHeight = 20 / 14;

/// More lines than anyone writes here: the field grows with all of its text.
const _growsTo = 1000;

/// A word that starts with a trigger, from there to the caret.
typedef _Word = ({String trigger, String search, int start, int end});

class _RefractionCommandInputState extends State<RefractionCommandInput>
    with FieldTextState {
  static final _space = RegExp(r'\s');

  final _panel = OverlayPortalController();

  /// The text the field knows of, to tell typing from a caret that moves.
  late String _text;

  /// Set while a change that somebody typed is on its way to the controller.
  bool _typing = false;

  /// The word that is being typed, until it is chosen or given up.
  _Word? _word;

  @override
  FocusNode? givenFocusNode(RefractionCommandInput widget) => widget.focusNode;

  @override
  TextEditingController? givenController(RefractionCommandInput widget) =>
      widget.controller;

  @override
  void initState() {
    super.initState();
    _text = controller.text;
  }

  @override
  void didUpdateWidget(RefractionCommandInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == oldWidget.controller) return;
    _text = controller.text;
    // The panel stays, empty: it cannot be taken away during a build.
    _word = null;
  }

  @override
  void textChanged() {
    super.textChanged();
    final changed = controller.text != _text;
    final typed = changed && _typing;
    _typing = false;
    if (changed) _text = controller.text;
    if (typed) widget.onChanged?.call(_text);
    // A caret that moves changes the word or leaves it, but opens nothing.
    // Text that the app puts there opens nothing either.
    if (typed || _word != null) _show(_wordAtCaret());
  }

  _Word? _wordAtCaret() {
    final TextEditingValue(:text, :selection) = controller.value;
    if (!focusNode.hasFocus || !selection.isValid || !selection.isCollapsed) {
      return null;
    }
    final caret = selection.baseOffset;
    for (var i = caret - 1; i >= 0 && !_space.hasMatch(text[i]); i--) {
      final trigger = widget.triggers
          .where((trigger) => trigger.char == text[i])
          .firstOrNull;
      if (trigger == null) continue;
      final search = text.substring(i + 1, caret);
      final starts = i == 0 || _space.hasMatch(text[i - 1]);
      return starts && (trigger.pattern?.hasMatch(search) ?? true)
          ? (trigger: trigger.char, search: search, start: i, end: caret)
          : null;
    }
    return null;
  }

  void _show(_Word? word) {
    if (_word == word || !mounted) return;
    setState(() => _word = word);
    if (word == null) {
      _panel.hide();
    } else if (!_panel.isShowing) {
      _panel.show();
    }
  }

  void _close() => _show(null);

  void _cancel() {
    if (_word == null) return;
    _close();
    widget.onCommandCancel?.call();
  }

  void _commit() {
    final word = _word;
    if (word == null) return;
    _close();
    widget.onCommandCommit?.call(word.trigger, word.search);
  }

  void _replace(String text) {
    final word = _word;
    if (word == null) return;
    _close();
    final before = _text.substring(0, word.start) + text;
    // Known already, so it is not taken for typing.
    _text = before + _text.substring(word.end);
    controller.value = TextEditingValue(
      text: _text,
      selection: TextSelection.collapsed(offset: before.length),
    );
    focusNode.requestFocus();
    widget.onChanged?.call(_text);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    // While an input method is composing, the keys are its own.
    if (_word == null ||
        event is KeyUpEvent ||
        !focusNode.hasFocus ||
        controller.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.escape:
        _cancel();
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        _commit();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// The keyboard of a phone has no Enter: it types a line break.
  TextEditingValue _onTyped(TextEditingValue old, TextEditingValue typed) {
    final word = _word;
    if (word == null ||
        typed.text != old.text.replaceRange(word.end, word.end, '\n')) {
      _typing = typed.text != old.text;
      return typed;
    }
    _commit();
    // Which may have changed the text itself.
    return controller.value;
  }

  /// The line of the caret within the field, or all of the field while it
  /// cannot be told.
  Rect _caret(Size field) {
    final text = focusNode.context
        ?.findAncestorStateOfType<EditableTextState>()
        ?.renderEditable;
    final word = _word;
    if (text == null || word == null) return Offset.zero & field;
    return MatrixUtils.transformRect(
      text.getTransformTo(context.findRenderObject()),
      text.getLocalRectForCaret(TextPosition(offset: word.end)),
    );
  }

  Widget _buildPopover(BuildContext context, OverlayChildLayoutInfo info) {
    final word = _word;
    final builder = widget.popoverBuilder;
    if (word == null || builder == null) return const SizedBox.shrink();
    final width = widget.popoverWidth;
    final anchor = MatrixUtils.transformRect(
      info.childPaintTransform,
      width == null ? Offset.zero & info.childSize : _caret(info.childSize),
    );
    return CustomSingleChildLayout(
      delegate: PanelLayout(
        anchor: anchor,
        window: panelWindow(context, info.overlaySize),
        width: width ?? anchor.width,
        direction: Directionality.of(context),
      ),
      // A press in it is not one elsewhere.
      child: TextFieldTapRegion(
        child: TapRegion(
          groupId: this,
          child: Material(
            type: MaterialType.transparency,
            child: Builder(
              builder: (context) =>
                  builder(context, word.trigger, word.search, _close),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionCommandInputStyle._of(context, widget.style);
    final textStyle = const TextStyle(
      height: _lineHeight,
    ).merge(style?.textStyle);
    final text = _size.textIn(data).merge(textStyle);
    final height = style?.height ?? _size.heightIn(data);
    final line =
        MediaQuery.textScalerOf(context).scale(text.fontSize!) * text.height!;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKey,
      onFocusChange: (focused) {
        if (!focused) _cancel();
      },
      child: TapRegion(
        groupId: this,
        onTapOutside: (_) => _cancel(),
        child: OverlayPortal.overlayChildLayoutBuilder(
          controller: _panel,
          overlayChildBuilder: _buildPopover,
          child: Semantics(
            label: widget.semanticLabel,
            child: RefractionTextarea(
              maxLines: _growsTo,
              controller: controller,
              focusNode: focusNode,
              placeholder: widget.placeholder,
              disabled: widget.disabled,
              invalid: widget.invalid,
              minLines: 1,
              textCapitalization: widget.textCapitalization,
              inputFormatters: [TextInputFormatter.withFunction(_onTyped)],
              style: RefractionTextareaStyle(
                background: style?.background,
                foreground: style?.foreground,
                placeholderColor: style?.placeholderColor,
                borderColor: style?.borderColor,
                hoverBorderColor: style?.hoverBorderColor,
                invalidColor: style?.invalidColor,
                focusRingColor: style?.focusRingColor,
                borderWidth: style?.borderWidth,
                borderRadius: style?.borderRadius,
                minHeight: height,
                padding:
                    style?.padding ??
                    EdgeInsets.symmetric(
                      horizontal: data.spacingMd,
                      // A single line is in the middle.
                      vertical: math.max(
                        data.spacingXs,
                        (height - line) / 2 -
                            (style?.borderWidth ?? data.lineWidth),
                      ),
                    ),
                textStyle: textStyle,
                shadow: style?.shadow,
                disabledOpacity: style?.disabledOpacity,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

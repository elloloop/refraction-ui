import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/field_frame.dart';
import '../internal/field_text.dart';
import '../internal/message_bubble.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// The look of a [RefractionRichChatInput].
///
/// What a field leaves out comes from the theme's tokens.
@Deprecated('Use RefractionComposerStyle with a RefractionComposer')
class RefractionRichChatInputStyle
    extends RefractionComponentStyle<RefractionRichChatInputStyle> {
  /// The fill.
  final Color? background;

  /// The text.
  final Color? foreground;

  /// The words of the empty field.
  final Color? placeholderColor;

  /// The icons beside the text, unless they have a color of their own.
  final Color? iconColor;

  /// The outline.
  final Color? borderColor;

  /// The outline under the pointer.
  final Color? hoverBorderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The focus ring.
  final Color? focusRingColor;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadow.
  final List<BoxShadow>? shadow;

  /// The room between the outline and the text or icons.
  final EdgeInsetsGeometry? padding;

  /// The text, on top of the theme's. Its color is [foreground].
  final TextStyle? textStyle;

  /// Creates a style. Everything is optional.
  const RefractionRichChatInputStyle({
    this.background,
    this.foreground,
    this.placeholderColor,
    this.iconColor,
    this.borderColor,
    this.hoverBorderColor,
    this.borderWidth,
    this.focusRingColor,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.textStyle,
  });

  @override
  RefractionRichChatInputStyle merge(RefractionRichChatInputStyle? other) {
    if (other == null) return this;
    return RefractionRichChatInputStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      iconColor: iconColor ?? other.iconColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor: hoverBorderColor ?? other.hoverBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
    );
  }
}

/// A multi-line text input tailored for chat composition.
///
/// Pressing `Enter` submits the message via [onSubmitted] and clears the
/// field; `Shift+Enter` inserts a newline. The field grows from [minLines] up
/// to [maxLines] before scrolling. Optional [prefixIcon] and [suffixIcon]
/// slots host attachment buttons, send buttons, etc.
///
/// The controller may be provided externally; if omitted, an internal
/// controller is created and disposed automatically.
///
/// `RefractionComposer` does the same and more: files, mentions, replies, a
/// send button that turns into stop.
///
/// ```dart
/// RefractionRichChatInput(
///   placeholder: 'Send a message...',
///   onSubmitted: (text) => sendMessage(text),
///   suffixIcon: const Icon(Icons.send),
/// )
/// ```
@Deprecated('Use RefractionComposer')
class RefractionRichChatInput extends StatefulWidget {
  /// Optional externally-managed controller. If null, an internal one is
  /// created and disposed with the widget.
  final TextEditingController? controller;

  /// Hint text shown when the field is empty. Defaults to `'Message...'`.
  final String placeholder;

  /// Optional widget rendered to the left of the text field.
  final Widget? prefixIcon;

  /// Optional widget rendered to the right of the text field, typically a
  /// send button.
  final Widget? suffixIcon;

  /// Called with the trimmed text content when the user presses `Enter`.
  ///
  /// The field is cleared after a successful submission. Empty (whitespace
  /// only) submissions are ignored.
  final ValueChanged<String>? onSubmitted;

  /// Called on every keystroke with the current text content.
  final ValueChanged<String>? onChanged;

  /// Minimum number of lines the field renders at. Defaults to `1`.
  final int minLines;

  /// Maximum number of lines before the field starts scrolling internally.
  /// Defaults to `5`.
  final int maxLines;

  /// When true, the field is read-only and dimmed.
  final bool disabled;

  /// The look of this one field. What it leaves out comes from the
  /// [RefractionRichChatInputStyle] of the theme, and then from its tokens.
  final RefractionRichChatInputStyle? style;

  /// Creates a [RefractionRichChatInput].
  const RefractionRichChatInput({
    super.key,
    this.controller,
    this.placeholder = "Message...",
    this.prefixIcon,
    this.suffixIcon,
    this.onSubmitted,
    this.onChanged,
    this.minLines = 1,
    this.maxLines = 5,
    this.disabled = false,
    this.style,
  });

  @override
  State<RefractionRichChatInput> createState() =>
      _RefractionRichChatInputState();
}

class _RefractionRichChatInputState extends State<RefractionRichChatInput> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  /// The text last told to `onChanged`: a caret that moves changes none.
  late String _text;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _text = _controller.text;
    _controller.addListener(_handleTextChange);
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(RefractionRichChatInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == oldWidget.controller) return;
    _controller.removeListener(_handleTextChange);
    // Only the field's own controller is the field's to dispose of.
    if (oldWidget.controller == null) _controller.dispose();
    _controller = widget.controller ?? TextEditingController();
    _text = _controller.text;
    _controller.addListener(_handleTextChange);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    } else {
      _controller.removeListener(_handleTextChange);
    }
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() => setState(() {});

  void _handleTextChange() {
    if (_controller.text != _text) {
      _text = _controller.text;
      widget.onChanged?.call(_text);
    }
    setState(
      () {},
    ); // Rebuild for suffix icon state (e.g., enable/disable submit button based on text)
  }

  void _submit() {
    if (_controller.text.trim().isNotEmpty && widget.onSubmitted != null) {
      widget.onSubmitted!(_controller.text);
      _controller.clear();
    }
  }

  /// An icon or button beside the text. It lies level with the last line, as
  /// high as that line when it is smaller.
  Widget _slot(Widget child, double lineHeight) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: lineHeight),
    child: Center(widthFactor: 1, heightFactor: 1, child: child),
  );

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final RefractionThemeData(:colors) = theme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final text = fieldText(
      theme.resolvedTypography.body.merge(style?.textStyle),
    );
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(text.fontSize!) *
            (text.height ?? 1.5) +
        2 * theme.spacingSm;

    return Focus(
      onKeyEvent: (node, event) {
        // Enter chooses a word while one is being composed, as in Japanese.
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.enter &&
            !_controller.value.composing.isValid &&
            !HardwareKeyboard.instance.isShiftPressed) {
          // With Control or Command it is kept free, as in the composer.
          if (!HardwareKeyboard.instance.isControlPressed &&
              !HardwareKeyboard.instance.isMetaPressed) {
            _submit();
          }
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: FieldFrame(
        focused: _focusNode.hasFocus,
        disabled: widget.disabled,
        onTap: _focusNode.requestFocus,
        background: style?.background,
        borderColor: style?.borderColor,
        hoverBorderColor: style?.hoverBorderColor,
        focusRingColor: style?.focusRingColor,
        borderWidth: style?.borderWidth,
        borderRadius:
            style?.borderRadius ?? BorderRadius.circular(bubbleRadius(theme)),
        padding:
            style?.padding ??
            EdgeInsets.symmetric(
              horizontal: theme.spacingMd,
              vertical: theme.spacingXs,
            ),
        shadow: style?.shadow ?? theme.elevationSm,
        child: IconTheme.merge(
          data: IconThemeData(
            size: 20,
            color: style?.iconColor ?? colors.mutedForeground,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: theme.spacingSm,
            children: [
              if (widget.prefixIcon case final icon?) _slot(icon, lineHeight),
              Expanded(
                child: TextSelectionTheme(
                  data: TextSelectionThemeData(
                    cursorColor: colors.primary,
                    selectionColor: colors.primary.withValues(alpha: 0.2),
                    selectionHandleColor: colors.primary,
                  ),
                  // The placeholder names the field until there is text in
                  // it; then this does.
                  child: Semantics(
                    label: _controller.text.isEmpty ? null : widget.placeholder,
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      minLines: widget.minLines,
                      maxLines: widget.maxLines,
                      enabled: !widget.disabled,
                      textInputAction: TextInputAction.newline,
                      cursorColor: colors.primary,
                      style: text.copyWith(
                        color: style?.foreground ?? colors.foreground,
                      ),
                      decoration: InputDecoration(
                        hintText: widget.placeholder,
                        hintStyle: text.copyWith(
                          color: style?.placeholderColor ?? colors.placeholder,
                        ),
                        isDense: true,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: theme.spacingSm,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.suffixIcon case final icon?) _slot(icon, lineHeight),
            ],
          ),
        ),
      ),
    );
  }
}

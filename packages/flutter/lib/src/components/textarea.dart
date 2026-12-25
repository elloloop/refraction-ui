import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/field_frame.dart';
import '../internal/field_status.dart';
import '../internal/field_text.dart';
import '../internal/field_text_state.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';

/// The look of a [RefractionTextarea], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionTextareaStyle
    extends RefractionComponentStyle<RefractionTextareaStyle> {
  /// The fill.
  final Color? background;

  /// The fill while the text can only be read.
  final Color? readOnlyBackground;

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

  /// The least height, however few lines there are.
  final double? minHeight;

  /// The room around the text.
  final EdgeInsetsGeometry? padding;

  /// The text and the hint, on top of the theme's. Their colors are
  /// [foreground] and [placeholderColor].
  final TextStyle? textStyle;

  /// The shadows under the fill.
  final List<BoxShadow>? shadow;

  /// Creates a style. Everything is optional.
  const RefractionTextareaStyle({
    this.background,
    this.readOnlyBackground,
    this.foreground,
    this.placeholderColor,
    this.borderColor,
    this.hoverBorderColor,
    this.invalidColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.minHeight,
    this.padding,
    this.textStyle,
    this.shadow,
  });

  @override
  RefractionTextareaStyle merge(RefractionTextareaStyle? other) {
    if (other == null) return this;
    return RefractionTextareaStyle(
      background: background ?? other.background,
      readOnlyBackground: readOnlyBackground ?? other.readOnlyBackground,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      invalidColor: invalidColor ?? other.invalidColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      minHeight: minHeight ?? other.minHeight,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
    );
  }
}

/// A multi-line text area for longer free-form input.
///
/// The outline is [RefractionColors.input], and a ring in
/// [RefractionColors.ring] lies over it while the field has the focus; setting
/// [disabled] dims the field and renders it read-only.
///
/// Mirrors the shadcn-ui `Textarea` primitive shipped in the React and
/// Astro Refraction UI packages.
///
/// ```dart
/// RefractionTextarea(
///   placeholder: 'Type your message here.',
///   minLines: 3,
///   maxLines: null,
///   onChanged: (value) => setState(() => message = value),
/// )
/// ```
class RefractionTextarea extends StatefulWidget {
  /// Optional externally-managed controller. If null, an empty one is
  /// created for the lifetime of the widget.
  final TextEditingController? controller;

  /// Hint text shown when the field is empty.
  final String? placeholder;

  /// When true, the field is rendered with the muted palette and is
  /// read-only.
  final bool disabled;

  /// When true, the text can be read, selected and copied, but not changed. The
  /// field is filled, and not dimmed as a [disabled] one is.
  final bool readOnly;

  /// Whether the text is wrong: the outline and the ring say so, and so does a
  /// screen reader. It is also while the [RefractionField] around it has an error.
  final bool invalid;

  /// Called on every keystroke with the current text.
  final ValueChanged<String>? onChanged;

  /// Minimum number of lines. Default is 3.
  final int? minLines;

  /// Maximum number of lines. Default is null (allows infinite vertical expansion).
  final int? maxLines;

  /// Optional externally-managed focus node.
  final FocusNode? focusNode;

  /// Called when the user indicates that they are done editing the text in the field.
  ///
  /// The action key of a phone starts a new line, unless [textInputAction] says
  /// otherwise.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard a phone shows. Null is the one for text of several lines.
  final TextInputType? keyboardType;

  /// The action key of a phone's keyboard, such as "next" or "search".
  final TextInputAction? textInputAction;

  /// Which letters a phone's keyboard starts in capitals.
  /// [TextCapitalization.sentences] suits a message.
  final TextCapitalization textCapitalization;

  /// What the text is, for a password manager and the system to fill in, such as
  /// [AutofillHints.email]. Null keeps them out. Put the fields of one form in an
  /// [AutofillGroup].
  final Iterable<String>? autofillHints;

  /// Change or refuse what is typed, one after the other.
  final List<TextInputFormatter>? inputFormatters;

  /// The look of this one field, before the theme's own text area style.
  final RefractionTextareaStyle? style;

  /// Creates a [RefractionTextarea].
  const RefractionTextarea({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.disabled = false,
    this.readOnly = false,
    this.invalid = false,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints = const <String>[],
    this.inputFormatters,
    this.minLines = 3,
    this.maxLines,
    this.style,
  });

  @override
  State<RefractionTextarea> createState() => _RefractionTextareaState();
}

class _RefractionTextareaState extends State<RefractionTextarea>
    with FieldTextState {
  @override
  FocusNode? givenFocusNode(RefractionTextarea widget) => widget.focusNode;

  @override
  TextEditingController? givenController(RefractionTextarea widget) =>
      widget.controller;

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final text = fieldText(
      data.resolvedTypography.body.merge(style?.textStyle),
    );

    final invalid = widget.invalid || FieldStatus.invalidOf(context);

    return FieldFrame(
      focused: focusNode.hasFocus,
      disabled: widget.disabled,
      readOnly: widget.readOnly,
      onTap: focusNode.requestFocus,
      stateColor: invalid
          ? style?.invalidColor ?? colors.destructiveText
          : null,
      background: widget.readOnly
          ? style?.readOnlyBackground ?? style?.background
          : style?.background,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      focusRingColor: style?.focusRingColor,
      borderWidth: style?.borderWidth,
      borderRadius: style?.borderRadius,
      minHeight: style?.minHeight ?? data.controlHeightMd,
      padding:
          style?.padding ??
          EdgeInsets.symmetric(
            horizontal: data.spacingMd,
            vertical: data.spacingSm,
          ),
      shadow: style?.shadow,
      child: TextSelectionTheme(
        data: TextSelectionThemeData(
          cursorColor: colors.primary,
          selectionColor: colors.primary.withValues(alpha: 0.2),
          selectionHandleColor: colors.primary,
        ),
        child: RefractionFieldControl(
          invalid: invalid,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            style: text.copyWith(color: style?.foreground ?? colors.foreground),
            cursorColor: colors.primary,
            enabled: !widget.disabled,
            readOnly: widget.disabled || widget.readOnly,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            minLines: widget.minLines,
            maxLines: widget.maxLines,
            keyboardType: widget.keyboardType ?? TextInputType.multiline,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            autofillHints: widget.autofillHints,
            inputFormatters: widget.inputFormatters,
            decoration: InputDecoration.collapsed(
              hintText: widget.placeholder,
              hintStyle: text.copyWith(
                color: style?.placeholderColor ?? colors.placeholder,
              ),
              // Or it says it is 48 high to who asks before the layout.
            ).copyWith(isDense: true),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/field_frame.dart';
import '../internal/field_status.dart';
import '../internal/field_text.dart';
import '../internal/field_text_state.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';

/// High-level validation affordance for a [RefractionInput].
///
/// Mirrors the React/Astro `Input` `validationState` prop:
/// - [valid] tints the border green and appends a trailing check icon.
/// - [invalid] tints the border with the destructive color.
enum RefractionInputValidationState {
  /// Green border plus a trailing check affordance.
  valid,

  /// Destructive (error) border.
  invalid,
}

/// The look of a [RefractionInput], and of the fields built on it, down to the
/// pixel. What a field leaves out comes from the theme's tokens.
class RefractionInputStyle
    extends RefractionComponentStyle<RefractionInputStyle> {
  /// The fill.
  final Color? background;

  /// The fill while the text can only be read.
  final Color? readOnlyBackground;

  /// The text.
  final Color? foreground;

  /// The hint while the field is empty.
  final Color? placeholderColor;

  /// The icons before and after the text.
  final Color? iconColor;

  /// The outline.
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The outline, focus ring and check of a valid field.
  final Color? validColor;

  /// The outline and focus ring of an invalid field.
  final Color? invalidColor;

  /// The ring around the field that has the focus.
  final Color? focusRingColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The least height. Text that is scaled up may need more.
  final double? height;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The text and the hint, on top of the theme's. Their colors are
  /// [foreground] and [placeholderColor].
  final TextStyle? textStyle;

  /// The shadows under the fill.
  final List<BoxShadow>? shadow;

  /// Creates a style. Everything is optional.
  const RefractionInputStyle({
    this.background,
    this.readOnlyBackground,
    this.foreground,
    this.placeholderColor,
    this.iconColor,
    this.borderColor,
    this.hoverBorderColor,
    this.validColor,
    this.invalidColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.height,
    this.padding,
    this.textStyle,
    this.shadow,
  });

  @override
  RefractionInputStyle merge(RefractionInputStyle? other) {
    if (other == null) return this;
    return RefractionInputStyle(
      background: background ?? other.background,
      readOnlyBackground: readOnlyBackground ?? other.readOnlyBackground,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      iconColor: iconColor ?? other.iconColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      validColor: validColor ?? other.validColor,
      invalidColor: invalidColor ?? other.invalidColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
    );
  }
}

/// A single-line (or, with [maxLines] > 1, multi-line) text input field.
///
/// The outline is [RefractionColors.input], and a ring in
/// [RefractionColors.ring] lies over it while the field has the focus; setting
/// [disabled] dims the field and renders it read-only. Use [prefix] and [suffix] to embed icons
/// or affordances on either side of the text.
///
/// Say what the text is, so that a phone shows the right keyboard and a password
/// manager can fill it in: [keyboardType], [autofillHints], [textInputAction].
///
/// Mirrors the shadcn-ui `Input` primitive shipped in the React and
/// Astro Refraction UI packages. For a multi-line text area with a sensible
/// default height see [RefractionTextarea].
///
/// ```dart
/// RefractionInput(
///   placeholder: 'Search...',
///   prefix: const Icon(Icons.search, size: 16),
///   onChanged: (value) => setState(() => query = value),
/// )
///
/// RefractionInput(
///   keyboardType: TextInputType.emailAddress,
///   autofillHints: const [AutofillHints.email],
///   autocorrect: false,
///   textInputAction: TextInputAction.next,
/// )
/// ```
class RefractionInput extends StatefulWidget {
  /// Optional externally-managed controller. If null, an empty one is
  /// created for the lifetime of the widget.
  final TextEditingController? controller;

  /// Hint text shown when the field is empty.
  final String? placeholder;

  /// When true, the entered text is masked (e.g. for passwords).
  final bool obscureText;

  /// When true, the field is rendered with the muted palette and is
  /// read-only.
  final bool disabled;

  /// When true, the text can be read, selected and copied, but not changed. The
  /// field is filled, and not dimmed as a [disabled] one is.
  final bool readOnly;

  /// Optional widget placed before the text — typically a small icon.
  final Widget? prefix;

  /// Optional leading icon rendered before [prefix] and the text, tinted with
  /// the muted foreground color. Mirrors the React/Astro `Input.leadingIcon`.
  final Widget? leadingIcon;

  /// Optional validation affordance that tints the border (and, when
  /// [RefractionInputValidationState.valid], appends a trailing check icon).
  /// Without one, the field is invalid while the [RefractionField] around it has
  /// an error.
  final RefractionInputValidationState? validationState;

  /// Optional widget placed after the text — typically a clear button or
  /// status indicator.
  final Widget? suffix;

  /// Called on every keystroke with the current text.
  final ValueChanged<String>? onChanged;

  /// Maximum number of lines. `1` (the default) creates a single-line
  /// field; higher values allow line wrapping.
  final int maxLines;

  /// Optional externally-managed focus node.
  final FocusNode? focusNode;

  /// Called when the user indicates that they are done editing the text in the field.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard a phone shows, such as the one for an email address. Null fits
  /// [maxLines].
  final TextInputType? keyboardType;

  /// The action key of a phone's keyboard, such as "next" or "search".
  final TextInputAction? textInputAction;

  /// Which letters a phone's keyboard starts in capitals. None by default.
  final TextCapitalization textCapitalization;

  /// What the text is, for a password manager and the system to fill in, such as
  /// [AutofillHints.email]. Null keeps them out. Put the fields of one form in an
  /// [AutofillGroup].
  final Iterable<String>? autofillHints;

  /// Change or refuse what is typed, one after the other.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the keyboard corrects the text and suggests words. Turn it off for a
  /// name, an address or a code. Null leaves it to the platform.
  final bool? autocorrect;

  /// The look of this one field, before the theme's own input style.
  final RefractionInputStyle? style;

  /// Creates a [RefractionInput].
  const RefractionInput({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.obscureText = false,
    this.disabled = false,
    this.readOnly = false,
    this.prefix,
    this.leadingIcon,
    this.validationState,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints = const <String>[],
    this.inputFormatters,
    this.autocorrect,
    this.maxLines = 1,
    this.style,
  });

  @override
  State<RefractionInput> createState() => _RefractionInputState();
}

class _RefractionInputState extends State<RefractionInput> with FieldTextState {
  @override
  FocusNode? givenFocusNode(RefractionInput widget) => widget.focusNode;

  @override
  TextEditingController? givenController(RefractionInput widget) =>
      widget.controller;

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final multiline = widget.maxLines > 1;
    final text = fieldText(
      data.resolvedTypography.body.merge(style?.textStyle),
    );
    final iconColor = style?.iconColor ?? colors.mutedForeground;
    final validationState =
        widget.validationState ??
        (FieldStatus.invalidOf(context)
            ? RefractionInputValidationState.invalid
            : null);
    final valid = validationState == RefractionInputValidationState.valid;
    final validColor = style?.validColor ?? colors.successText;
    final gap = SizedBox(width: data.spacingSm);

    // An icon or a few words beside the text.
    Widget affix(Widget child) => DefaultTextStyle.merge(
      style: text.copyWith(color: iconColor),
      child: IconTheme.merge(
        data: IconThemeData(color: iconColor, size: _iconSize),
        child: child,
      ),
    );

    return FieldFrame(
      focused: focusNode.hasFocus,
      disabled: widget.disabled,
      readOnly: widget.readOnly,
      onTap: focusNode.requestFocus,
      stateColor: switch (validationState) {
        RefractionInputValidationState.invalid =>
          style?.invalidColor ?? colors.destructiveText,
        RefractionInputValidationState.valid => validColor,
        null => null,
      },
      background: widget.readOnly
          ? style?.readOnlyBackground ?? style?.background
          : style?.background,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      focusRingColor: style?.focusRingColor,
      borderWidth: style?.borderWidth,
      borderRadius: style?.borderRadius,
      minHeight: style?.height ?? data.controlHeightMd,
      padding:
          style?.padding ??
          EdgeInsets.symmetric(
            horizontal: data.spacingMd,
            vertical: multiline ? data.spacingSm : data.spacingXs,
          ),
      shadow: style?.shadow,
      child: Row(
        crossAxisAlignment: multiline
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          if (widget.leadingIcon != null) ...[affix(widget.leadingIcon!), gap],
          if (widget.prefix != null) ...[affix(widget.prefix!), gap],
          Expanded(
            child: TextSelectionTheme(
              data: TextSelectionThemeData(
                cursorColor: colors.primary,
                selectionColor: colors.primary.withValues(alpha: 0.2),
                selectionHandleColor: colors.primary,
              ),
              child: RefractionFieldControl(
                invalid:
                    validationState == RefractionInputValidationState.invalid,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  style: text.copyWith(
                    color: style?.foreground ?? colors.foreground,
                  ),
                  cursorColor: colors.primary,
                  obscureText: widget.obscureText,
                  enabled: !widget.disabled,
                  readOnly: widget.disabled || widget.readOnly,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  textCapitalization: widget.textCapitalization,
                  autofillHints: widget.autofillHints,
                  inputFormatters: widget.inputFormatters,
                  autocorrect: widget.autocorrect,
                  enableSuggestions: widget.autocorrect ?? true,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  maxLines: widget.maxLines,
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
          ),
          if (valid) ...[
            gap,
            Icon(Icons.check, size: _iconSize, color: validColor),
          ],
          if (widget.suffix != null) ...[gap, affix(widget.suffix!)],
        ],
      ),
    );
  }
}

const double _iconSize = 16;

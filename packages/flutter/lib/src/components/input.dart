import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/field_frame.dart';
import '../internal/field_size.dart';
import '../internal/field_status.dart';
import '../internal/field_text.dart';
import '../internal/field_text_state.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';
import 'form.dart';
import '../internal/line_icons.dart';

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

/// How large a [RefractionInput] is, and every other field that is typed into.
/// Give it the size of the buttons beside it.
enum RefractionInputSize {
  /// 32 high, with small text, for filter bars.
  sm,

  /// 40 high.
  defaultSize,

  /// 44 high, with larger text.
  lg,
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

  /// The hint while the field is empty and can only be read. Defaults to
  /// [placeholderColor].
  final Color? readOnlyPlaceholderColor;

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

  /// The least height, in place of the one of the size. Text that is scaled up
  /// may need more.
  final double? height;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The text and the hint, on top of the theme's. Their colors are
  /// [foreground] and [placeholderColor].
  final TextStyle? textStyle;

  /// The shadows under the fill. One whose text can only be read has none by
  /// default.
  final List<BoxShadow>? shadow;

  /// How visible a disabled field is, from 0 to 1.
  final double? disabledOpacity;

  /// Corrections for single sizes. They win over the fields beside them.
  final Map<RefractionInputSize, RefractionInputStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionInputStyle({
    this.background,
    this.readOnlyBackground,
    this.foreground,
    this.placeholderColor,
    this.readOnlyPlaceholderColor,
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
    this.disabledOpacity,
    this.sizes = const {},
  });

  @override
  RefractionInputStyle merge(RefractionInputStyle? other) {
    if (other == null) return this;
    return RefractionInputStyle(
      background: background ?? other.background,
      readOnlyBackground: readOnlyBackground ?? other.readOnlyBackground,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      readOnlyPlaceholderColor:
          readOnlyPlaceholderColor ??
          placeholderColor ??
          other.readOnlyPlaceholderColor,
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
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of a field in one size: the corrections for it, then the fields
  /// that hold for every size.
  RefractionInputStyle of(RefractionInputSize size) =>
      sizes[size]?.merge(this) ?? this;

  /// The style of a field in [context], with [own] before the theme's.
  static RefractionInputStyle? resolve(
    BuildContext context,
    RefractionInputStyle? own,
    RefractionInputSize size,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionInputStyle>()?.of(size);
    return own?.of(size).merge(themed) ?? themed;
  }
}

/// A single-line (or, with [maxLines] > 1, multi-line) text input field.
///
/// The outline is [RefractionColors.input], and a ring in
/// [RefractionColors.ring] lies over it while the field has the focus. One that is
/// [disabled] is dimmed, and one that is [readOnly] is filled. [leadingIcon] and
/// [trailingIcon] put an icon on either side of the text; [prefix] and [suffix] are
/// for words and buttons there.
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

  /// When true, the field is dimmed and takes neither the focus nor text.
  final bool disabled;

  /// When true, the text can be read, selected and copied, but not changed. The
  /// field is filled, and not dimmed as a [disabled] one is.
  final bool readOnly;

  /// Whether the field must have a value: a screen reader says so. A
  /// [RefractionField] around it says it by itself, with an asterisk too.
  final bool required;

  /// The height and the text size.
  final RefractionInputSize size;

  /// Optional widget placed before the text, such as a unit.
  final Widget? prefix;

  /// Optional leading icon rendered before [prefix] and the text, tinted with
  /// the muted foreground color. Mirrors the React/Astro `Input.leadingIcon`.
  final Widget? leadingIcon;

  /// Optional icon at the end of the field, after the text and before [suffix],
  /// tinted as [leadingIcon] is. Mirrors the React/Astro `Input.trailingIcon`.
  final Widget? trailingIcon;

  /// Optional validation affordance that tints the border (and, when
  /// [RefractionInputValidationState.valid], appends a trailing check icon).
  /// The field is invalid anyway while the [RefractionField] around it has an
  /// error.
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

  /// Whether the field takes the focus as it appears.
  final bool autofocus;

  /// Called when the user indicates that they are done editing the text in the
  /// field. Enter in a field of one line then submits the [RefractionForm]
  /// around it, unless [textInputAction] goes to another field. Without a [textInputAction] the field keeps the focus after Enter in
  /// a browser and on a computer, and closes the keyboard on a phone.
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

  /// The name a screen reader says, in place of the [placeholder], as
  /// `aria-label` is on the web. A [RefractionField] around it names it instead.
  final String? semanticLabel;

  /// The look of this one field, before the theme's own input style.
  final RefractionInputStyle? style;

  /// Creates a [RefractionInput].
  const RefractionInput({
    super.key,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.placeholder,
    this.semanticLabel,
    this.obscureText = false,
    this.disabled = false,
    this.readOnly = false,
    this.required = false,
    this.size = RefractionInputSize.defaultSize,
    this.prefix,
    this.leadingIcon,
    this.trailingIcon,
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
    final style = RefractionInputStyle.resolve(
      context,
      widget.style,
      widget.size,
    );
    final multiline = widget.maxLines > 1;
    final text = fieldText(widget.size.textIn(data).merge(style?.textStyle));
    final iconColor = style?.iconColor ?? colors.mutedForeground;
    final validationState = FieldStatus.invalidOf(context)
        ? RefractionInputValidationState.invalid
        : widget.validationState;
    final valid = validationState == RefractionInputValidationState.valid;
    final validColor = style?.validColor ?? colors.successText;
    final gap = SizedBox(width: data.spacingSm);
    final borderWidth = style?.borderWidth ?? data.lineWidth;

    // An icon or a few words beside the text.
    Widget affix(Widget child) => DefaultTextStyle.merge(
      style: text.copyWith(color: iconColor),
      child: IconTheme.merge(
        data: IconThemeData(color: iconColor, size: _iconSize),
        child: child,
      ),
    );

    // As a form in a browser is sent off by Enter in one of its inputs.
    final submitsForm =
        !multiline &&
        widget.textInputAction != TextInputAction.next &&
        widget.textInputAction != TextInputAction.previous;

    // As an input in a browser does, where no key moves on to another field.
    final keepsFocus =
        widget.textInputAction == null &&
        (kIsWeb ||
            switch (defaultTargetPlatform) {
              TargetPlatform.macOS ||
              TargetPlatform.windows ||
              TargetPlatform.linux => true,
              TargetPlatform.android ||
              TargetPlatform.iOS ||
              TargetPlatform.fuchsia => false,
            });

    return FieldFrame(
      focused: focusNode.hasFocus,
      disabled: widget.disabled,
      disabledOpacity: style?.disabledOpacity,
      readOnly: widget.readOnly,
      onTap: focusNode.requestFocus,
      stateColor: switch (validationState) {
        RefractionInputValidationState.invalid =>
          style?.invalidColor ?? colors.destructiveText,
        RefractionInputValidationState.valid => validColor,
        null => null,
      },
      valid: valid,
      background: widget.readOnly
          ? style?.readOnlyBackground ?? style?.background
          : style?.background,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      focusRingColor: style?.focusRingColor,
      borderWidth: borderWidth,
      borderRadius: style?.borderRadius,
      minHeight: style?.height ?? widget.size.heightIn(data),
      padding:
          style?.padding ??
          EdgeInsets.symmetric(
            horizontal: data.spacingMd,
            // The outline is part of it on one line, so that a button at the end
            // fits into the smallest field.
            vertical: multiline
                ? data.spacingSm
                : math.max(0, data.spacingXs - borderWidth),
          ),
      shadow: style?.shadow ?? fieldShadow(data, readOnly: widget.readOnly),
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
                cursorColor: style?.foreground ?? colors.foreground,
                selectionColor: colors.primary.withValues(alpha: 0.2),
                selectionHandleColor: colors.primary,
              ),
              child: RefractionFieldControl(
                label: widget.semanticLabel,
                invalid:
                    validationState == RefractionInputValidationState.invalid,
                required: widget.required,
                child: Semantics(
                  hint: widget.semanticLabel == null && controller.text.isEmpty
                      ? widget.placeholder
                      : null,
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    autofocus: widget.autofocus,
                    onEditingComplete: keepsFocus
                        ? controller.clearComposing
                        : null,
                    style: text.copyWith(
                      color: style?.foreground ?? colors.foreground,
                    ),
                    // The caret of a browser has the colour of the text.
                    cursorColor: style?.foreground ?? colors.foreground,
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
                    onSubmitted: (text) {
                      widget.onSubmitted?.call(text);
                      if (!submitsForm) return;
                      context
                          .getInheritedWidgetOfExactType<RefractionFormScope>()
                          ?.formState
                          .submit();
                    },
                    maxLines: widget.maxLines,
                    decoration: fieldPlaceholder(
                      widget.placeholder,
                      text.copyWith(
                        color: widget.readOnly
                            ? style?.readOnlyPlaceholderColor ??
                                  style?.placeholderColor ??
                                  colors.mutedForeground
                            : style?.placeholderColor ?? colors.placeholder,
                      ),
                      maxLines: widget.maxLines,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (valid) ...[
            gap,
            RefractionIcon(
              RefractionIcons.check,
              size: _iconSize,
              color: validColor,
            ),
          ],
          if (widget.trailingIcon != null) ...[
            gap,
            affix(widget.trailingIcon!),
          ],
          if (widget.suffix != null) ...[gap, affix(widget.suffix!)],
        ],
      ),
    );
  }
}

const double _iconSize = 16;

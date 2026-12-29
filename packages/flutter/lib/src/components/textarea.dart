import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/field_frame.dart';
import '../internal/field_group.dart';
import '../internal/field_size.dart';
import '../internal/field_status.dart';
import '../internal/field_text.dart';
import '../internal/field_text_state.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'field.dart';
import 'input.dart' show RefractionInputSize;
import 'textarea/resize_grip.dart';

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

  /// The hint while the field is empty and can only be read. Defaults to
  /// [placeholderColor].
  final Color? readOnlyPlaceholderColor;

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

  /// The least height, however few lines there are, in place of the one of the
  /// size.
  final double? minHeight;

  /// The room around the text.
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
  final Map<RefractionInputSize, RefractionTextareaStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionTextareaStyle({
    this.background,
    this.readOnlyBackground,
    this.foreground,
    this.placeholderColor,
    this.readOnlyPlaceholderColor,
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
    this.disabledOpacity,
    this.sizes = const {},
  });

  @override
  RefractionTextareaStyle merge(RefractionTextareaStyle? other) {
    if (other == null) return this;
    return RefractionTextareaStyle(
      background: background ?? other.background,
      readOnlyBackground: readOnlyBackground ?? other.readOnlyBackground,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      readOnlyPlaceholderColor:
          readOnlyPlaceholderColor ??
          placeholderColor ??
          other.readOnlyPlaceholderColor,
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
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of a text area in one size: the corrections for it, then the fields
  /// that hold for every size.
  RefractionTextareaStyle of(RefractionInputSize size) =>
      sizes[size]?.merge(this) ?? this;

  /// The style of a text area in [context], with [own] before the theme's.
  static RefractionTextareaStyle? resolve(
    BuildContext context,
    RefractionTextareaStyle? own,
    RefractionInputSize size,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionTextareaStyle>()?.of(size);
    return own?.of(size).merge(themed) ?? themed;
  }
}

/// A field for text of several lines. It shows [minLines] of them, two by
/// default, and scrolls from there. With [maxLines] it grows with the text up to
/// that many instead. On a computer its bottom corner can be dragged to make it
/// higher or lower, as in a browser.
///
/// The outline is [RefractionColors.input], and a ring in
/// [RefractionColors.ring] lies over it while the field has the focus. One that is
/// [disabled] is dimmed, and one that is [readOnly] is filled.
///
/// ```dart
/// RefractionTextarea(
///   placeholder: 'Type your message here.',
///   minLines: 3,
///   maxLines: 8,
///   onChanged: (value) => setState(() => message = value),
/// )
/// ```
class RefractionTextarea extends StatefulWidget {
  /// Optional externally-managed controller. If null, an empty one is
  /// created for the lifetime of the widget.
  final TextEditingController? controller;

  /// Hint text shown when the field is empty.
  final String? placeholder;

  /// When true, the field is dimmed and takes neither the focus nor text.
  final bool disabled;

  /// When true, the text can be read, selected and copied, but not changed. The
  /// field is filled, and not dimmed as a [disabled] one is.
  final bool readOnly;

  /// Whether the text is wrong: the outline and the ring say so, and so does a
  /// screen reader. It is also while the [RefractionField] around it has an error.
  final bool invalid;

  /// Whether the field must have a value: a screen reader says so. A
  /// [RefractionField] around it says it by itself, with an asterisk too.
  final bool required;

  /// The text size, and the least height unless [minLines] and [maxLines] are
  /// both given.
  final RefractionInputSize size;

  /// Called on every keystroke with the current text.
  final ValueChanged<String>? onChanged;

  /// The lines it shows at least. Null is two while it does not grow.
  final int? minLines;

  /// The lines it grows to before it scrolls. Null keeps it as high as
  /// [minLines], however much text there is.
  final int? maxLines;

  /// Whether it takes the focus as it appears.
  final bool autofocus;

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

  /// The name a screen reader says, in place of the [placeholder], as
  /// `aria-label` is on the web. A [RefractionField] around it names it instead.
  final String? semanticLabel;

  /// The look of this one field, before the theme's own text area style.
  final RefractionTextareaStyle? style;

  /// Creates a [RefractionTextarea].
  const RefractionTextarea({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.semanticLabel,
    this.disabled = false,
    this.readOnly = false,
    this.invalid = false,
    this.required = false,
    this.size = RefractionInputSize.defaultSize,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints = const <String>[],
    this.inputFormatters,
    this.minLines,
    this.maxLines,
    this.autofocus = false,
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

  /// The height inside the outline that a drag of the corner has given it.
  double? _draggedHeight;

  /// That height as the drag began.
  double _heightAtDrag = 0;

  final _inside = GlobalKey();

  /// The least height with its outline: that of its size, unless the lines it
  /// is told to show say it alone.
  double _minHeightIn(RefractionThemeData data) =>
      widget.minLines != null && widget.maxLines != null
      ? 0
      : data.controlHeightMd *
            switch (widget.size) {
              RefractionInputSize.sm => 1,
              RefractionInputSize.defaultSize => 1.5,
              RefractionInputSize.lg => 2,
            };

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionTextareaStyle.resolve(
      context,
      widget.style,
      widget.size,
    );
    var text = fieldText(widget.size.textIn(data).merge(style?.textStyle));
    text = text.copyWith(height: text.height ?? _lineHeight);
    final foreground = style?.foreground ?? colors.foreground;

    final invalid = widget.invalid || FieldStatus.invalidOf(context);

    final direction = Directionality.of(context);
    final room =
        style?.padding ??
        EdgeInsets.symmetric(
          horizontal: data.spacingMd,
          vertical: data.spacingSm,
        );
    final group = FieldGroupScope.maybeOf(context);
    final around = (group?.roomIn(room, direction) ?? room).resolve(direction);
    // Flutter keeps room for the caret at the right of the text, whichever way
    // it reads, and takes it out of the line. The room around gives it back, so
    // that the lines break where they do in a browser.
    final padding = around.copyWith(
      right: math.max(0, around.right - _caretRoom),
    );
    // In a group the outline is the group's.
    final borderWidth = group == null
        ? style?.borderWidth ?? data.lineWidth
        : 0.0;
    final outline = 2 * borderWidth;
    final line =
        MediaQuery.textScalerOf(context).scale(text.fontSize!) * text.height!;

    final maxLines = widget.maxLines;
    var minLines = widget.minLines;
    if (maxLines != null && minLines != null) {
      minLines = math.min(minLines, maxLines);
    }
    final least = math.max(
      (style?.minHeight ?? _minHeightIn(data)) - outline,
      0.0,
    );
    // Without a height of its own it grows with the text; with one it scrolls.
    final double? height =
        _draggedHeight ??
        (maxLines == null
            ? math.max(least, (minLines ?? _lines) * line + padding.vertical)
            : null);

    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: widget.autofocus,
      style: text.copyWith(color: foreground),
      cursorColor: foreground,
      cursorWidth: _caretWidth,
      enabled: !widget.disabled,
      readOnly: widget.disabled || widget.readOnly,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      expands: height != null,
      minLines: height != null ? null : minLines ?? 1,
      maxLines: height != null ? null : maxLines,
      textAlignVertical: TextAlignVertical.top,
      // Text that is scrolled runs through the room around it, as in a browser.
      clipBehavior: Clip.none,
      keyboardType: widget.keyboardType ?? TextInputType.multiline,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      decoration: fieldPlaceholder(
        widget.placeholder,
        text.copyWith(
          color: widget.readOnly
              ? style?.readOnlyPlaceholderColor ??
                    style?.placeholderColor ??
                    colors.mutedForeground
              : style?.placeholderColor ?? colors.placeholder,
        ),
        maxLines: null,
      ),
    );

    return FieldFrame(
      focused: focusNode.hasFocus,
      disabled: widget.disabled,
      disabledOpacity: style?.disabledOpacity,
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
      borderWidth: borderWidth,
      borderRadius: style?.borderRadius,
      shadow: style?.shadow ?? fieldShadow(data, readOnly: widget.readOnly),
      child: TextSelectionTheme(
        data: TextSelectionThemeData(
          cursorColor: foreground,
          selectionColor: colors.primary.withValues(alpha: 0.2),
          selectionHandleColor: colors.primary,
        ),
        child: Stack(
          key: _inside,
          fit: StackFit.passthrough,
          children: [
            ClipRect(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: least),
                child: SizedBox(
                  height: height,
                  child: Padding(
                    padding: padding,
                    child: RefractionFieldControl(
                      label: widget.semanticLabel,
                      invalid: invalid,
                      required: widget.required,
                      child: Semantics(
                        hint:
                            widget.semanticLabel == null &&
                                controller.text.isEmpty
                            ? widget.placeholder
                            : null,
                        child: field,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (hasResizeGrip)
              PositionedDirectional(
                end: 0,
                bottom: 0,
                child: ResizeGrip(
                  color: colors.mutedForeground,
                  onStart: () =>
                      _heightAtDrag = _inside.currentContext!.size!.height,
                  onDrag: (by) {
                    final most = maxLines == null
                        ? double.infinity
                        : math.max(least, maxLines * line + padding.vertical);
                    setState(
                      () => _draggedHeight = (_heightAtDrag + by).clamp(
                        least,
                        most,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The caret, as thin as a browser's.
const double _caretWidth = 1;

/// What Flutter's editable text keeps free beside it: the caret and a gap of 1.
const double _caretRoom = _caretWidth + 1;

/// The lines a text area shows when nobody says how many, as in a browser.
const int _lines = 2;

/// The height of a line of its text, as a share of the text size, when the text
/// style names none.
const double _lineHeight = 1.5;

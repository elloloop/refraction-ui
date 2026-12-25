import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/button_colors.dart';
import '../internal/button_look.dart';
import '../internal/press_actions.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Visual style of a [RefractionButton].
///
/// Each variant has a distinct emphasis level. Pick the lowest-emphasis
/// variant that still communicates the action's importance — this keeps
/// pages legible when many buttons are visible at once.
enum RefractionButtonVariant {
  /// Highest emphasis. Painted with [RefractionColors.primary].
  ///
  /// Use for the primary call-to-action on a screen — for example
  /// `Save`, `Submit`, or `Continue`. Avoid having more than one primary
  /// button per region.
  primary,

  /// Indicates a destructive or irreversible action, painted with
  /// [RefractionColors.destructive].
  ///
  /// Use for `Delete`, `Remove`, `Discard`, etc. Pair with a confirmation
  /// dialog when the action cannot be undone.
  destructive,

  /// Medium emphasis: transparent fill with a visible border.
  ///
  /// Use for secondary actions sitting next to a [primary] button, such
  /// as `Cancel` next to `Save`.
  outline,

  /// Lower emphasis than [primary], painted with
  /// [RefractionColors.secondary].
  ///
  /// Use for alternative actions that should still feel like buttons but
  /// not dominate the layout.
  secondary,

  /// Lowest emphasis. Transparent in the resting state and only highlights
  /// on hover.
  ///
  /// Use for tertiary actions or icon-only buttons inside dense toolbars.
  ghost,

  /// A fill tinted with the brand, painted with
  /// [RefractionColors.primarySoft]: a primary action that speaks softer.
  soft,

  /// The brand's second accent, painted with [RefractionColors.tertiary].
  tertiary,

  /// Renders as inline text in [RefractionColors.primary] that underlines on
  /// hover. Use to embed an action inside a sentence or for navigation that
  /// behaves like a hyperlink.
  link,
}

/// Sizing presets for [RefractionButton].
enum RefractionButtonSize {
  /// Standard 36 logical pixel tall button suitable for most forms.
  defaultSize,

  /// Compact 32 logical pixel tall button for dense UI such as toolbars.
  sm,

  /// Large 44 logical pixel tall button for hero call-to-actions.
  lg,

  /// Square button (36×36) sized for a single icon child.
  icon,
}

/// The look of a [RefractionButton], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. [variants] and
/// [sizes] correct single variants and sizes; a size wins over a variant, and
/// both win over the fields beside them.
class RefractionButtonStyle
    extends RefractionComponentStyle<RefractionButtonStyle> {
  /// The fill.
  final Color? background;

  /// The fill under the pointer. Defaults to [background].
  final Color? hoverBackground;

  /// The text and icons.
  final Color? foreground;

  /// The text and icons under the pointer. Defaults to [foreground].
  final Color? hoverForeground;

  /// The outline. A variant without one gets it when this is set.
  final Color? borderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The ring around the button that has the keyboard's focus.
  final Color? focusRingColor;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The least height. Text that is scaled up may need more.
  final double? height;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The text, on top of the theme's. Its color is [foreground].
  final TextStyle? textStyle;

  /// The size of an icon that has none of its own.
  final double? iconSize;

  /// The shadows around the button.
  final List<BoxShadow>? shadow;

  /// Corrections for single variants.
  final Map<RefractionButtonVariant, RefractionButtonStyle> variants;

  /// Corrections for single sizes.
  final Map<RefractionButtonSize, RefractionButtonStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionButtonStyle({
    this.background,
    this.hoverBackground,
    this.foreground,
    this.hoverForeground,
    this.borderColor,
    this.borderWidth,
    this.focusRingColor,
    this.borderRadius,
    this.height,
    this.padding,
    this.textStyle,
    this.iconSize,
    this.shadow,
    this.variants = const {},
    this.sizes = const {},
  });

  @override
  RefractionButtonStyle merge(RefractionButtonStyle? other) {
    if (other == null) return this;
    return RefractionButtonStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? background ?? other.hoverBackground,
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? foreground ?? other.hoverForeground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      iconSize: iconSize ?? other.iconSize,
      shadow: shadow ?? other.shadow,
      variants: variants.isEmpty ? other.variants : variants,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of one button: its size's and variant's corrections, then the
  /// fields that hold for every button.
  RefractionButtonStyle of(
    RefractionButtonVariant variant,
    RefractionButtonSize size,
  ) {
    final base = variants[variant]?.merge(this) ?? this;
    return sizes[size]?.merge(base) ?? base;
  }

  /// The style of one button in [context], with [own] before the theme's.
  static RefractionButtonStyle? resolve(
    BuildContext context,
    RefractionButtonStyle? own,
    RefractionButtonVariant variant,
    RefractionButtonSize size,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionButtonStyle>()?.of(variant, size);
    return own?.of(variant, size).merge(themed) ?? themed;
  }
}

/// A pressable button with the Refraction visual language.
///
/// Use [variant] to pick the emphasis level (see [RefractionButtonVariant]
/// for guidance) and [size] to pick the height. Set [isLoading] to show a
/// spinner in place of the child: the button keeps its width, its name and the
/// keyboard's focus, and ignores every press. Passing `null` for [onPressed]
/// disables the button: the surface dims and the cursor turns into
/// [SystemMouseCursors.forbidden].
///
/// Mirrors the shadcn-ui `Button` primitive shipped in the React
/// and Astro Refraction UI packages.
///
/// ```dart
/// RefractionButton(
///   variant: RefractionButtonVariant.primary,
///   onPressed: _save,
///   child: const Text('Save'),
/// )
///
/// RefractionButton(
///   variant: RefractionButtonVariant.destructive,
///   onPressed: _delete,
///   child: const Text('Delete'),
/// )
///
/// RefractionButton(
///   variant: RefractionButtonVariant.ghost,
///   size: RefractionButtonSize.icon,
///   onPressed: _close,
///   child: const Icon(Icons.close, size: 16),
/// )
/// ```
class RefractionButton extends StatefulWidget {
  /// Called when the button is tapped. Pass `null` to render the button in
  /// a disabled state.
  final VoidCallback? onPressed;

  /// Content of the button. Usually a [Text], an [Icon], or a [Row] of both.
  final Widget child;

  /// Selects the color treatment. Defaults to [RefractionButtonVariant.primary].
  final RefractionButtonVariant variant;

  /// Selects the height and padding. Defaults to
  /// [RefractionButtonSize.defaultSize].
  final RefractionButtonSize size;

  /// When true, a spinner is in the place of the [child] and presses are ignored.
  /// The focus stays on the button.
  final bool isLoading;

  /// The words beside the spinner while [isLoading], such as "Saving…". The
  /// button is never narrower than its [child]. One with an icon only shows no
  /// words; a screen reader says them.
  final String? loadingLabel;

  /// Accessible name for an icon-only action. Visible child text remains intact.
  final String? semanticLabel;

  /// The look of this one button, before the theme's own button style.
  final RefractionButtonStyle? style;

  /// Creates a [RefractionButton].
  const RefractionButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = RefractionButtonVariant.primary,
    this.size = RefractionButtonSize.defaultSize,
    this.isLoading = false,
    this.loadingLabel,
    this.semanticLabel,
    this.style,
  });

  @override
  State<RefractionButton> createState() => _RefractionButtonState();
}

class _RefractionButtonState extends State<RefractionButton> {
  bool _isHovered = false;
  bool _showFocusHighlight = false;

  /// The spinner in the room of the child, which is still there: it holds the
  /// width, and without a loading label it is what a screen reader says.
  Widget _whileLoading(Widget spinner, double gap) {
    final label = widget.loadingLabel;
    final words = widget.size == RefractionButtonSize.icon ? null : label;
    return Stack(
      alignment: Alignment.center,
      children: [
        Opacity(
          opacity: 0,
          alwaysIncludeSemantics: label == null,
          child: widget.child,
        ),
        ExcludeSemantics(
          child: words == null
              ? spinner
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: gap,
                  children: [
                    spinner,
                    Flexible(child: Text(words)),
                  ],
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionButtonStyle.resolve(
      context,
      widget.style,
      widget.variant,
      widget.size,
    );
    final colors = buttonColors(
      widget.variant,
      data,
      hovered: _isHovered,
      enabled: widget.onPressed != null,
      style: style,
    );
    final type = data.resolvedTypography;
    final iconOnly = widget.size == RefractionButtonSize.icon;
    final height =
        style?.height ??
        switch (widget.size) {
          RefractionButtonSize.sm => data.controlHeightSm,
          RefractionButtonSize.lg => data.controlHeightLg,
          _ => data.controlHeightMd,
        };
    final padding =
        style?.padding ??
        switch (widget.size) {
          RefractionButtonSize.sm => EdgeInsets.symmetric(
            horizontal: data.spacingMd,
            vertical: data.spacingXs,
          ),
          RefractionButtonSize.lg => EdgeInsets.symmetric(
            horizontal: data.spacingLg * 2,
            vertical: data.spacingSm,
          ),
          RefractionButtonSize.icon => EdgeInsets.zero,
          RefractionButtonSize.defaultSize => EdgeInsets.symmetric(
            horizontal: data.spacingLg,
            vertical: data.spacingXs,
          ),
        };
    final textStyle =
        switch (widget.size) {
              RefractionButtonSize.sm => type.caption,
              RefractionButtonSize.lg => type.body.apply(fontSizeFactor: 8 / 7),
              _ => type.body,
            }
            .copyWith(
              fontWeight: type.label.fontWeight,
              decoration:
                  widget.variant == RefractionButtonVariant.link && _isHovered
                  ? TextDecoration.underline
                  : TextDecoration.none,
            )
            .merge(style?.textStyle)
            .copyWith(color: colors.foreground);
    final spinner = textStyle.fontSize ?? type.body.fontSize!;

    final content = DefaultTextStyle.merge(
      style: textStyle,
      child: IconTheme.merge(
        data: IconThemeData(
          size: style?.iconSize ?? 16,
          color: colors.foreground,
        ),
        child: widget.isLoading
            ? _whileLoading(
                SizedBox.square(
                  dimension: spinner,
                  child: CircularProgressIndicator(
                    strokeWidth: data.focusRingWidth,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colors.foreground,
                    ),
                  ),
                ),
                data.spacingSm,
              )
            : widget.child,
      ),
    );

    final enabled = widget.onPressed != null && !widget.isLoading;
    // A person who pressed it with the keyboard is still there afterwards, also
    // where the app takes onPressed away for as long as it is busy.
    final focusable = widget.onPressed != null || widget.isLoading;
    return Semantics(
      // Or a screen reader takes the text beside the button for its name. It is
      // around the focus, so that name and focus are said of one thing.
      container: true,
      child: FocusableActionDetector(
        enabled: focusable,
        onShowFocusHighlight: (value) =>
            setState(() => _showFocusHighlight = value),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: pressActions(enabled ? widget.onPressed : null),
        child: Semantics(
          label: widget.isLoading
              ? widget.loadingLabel ?? widget.semanticLabel
              : widget.semanticLabel,
          button: true,
          enabled: enabled,
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            cursor: enabled
                ? SystemMouseCursors.click
                : widget.isLoading
                ? SystemMouseCursors.basic
                : SystemMouseCursors.forbidden,
            child: GestureDetector(
              onTap: widget.isLoading ? null : widget.onPressed,
              behavior: HitTestBehavior.opaque,
              child: ButtonBox(
                constraints: BoxConstraints(
                  minWidth: iconOnly ? height : 0,
                  maxWidth: iconOnly ? height : double.infinity,
                  minHeight: height,
                ),
                padding: padding,
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius:
                      style?.borderRadius ??
                      BorderRadius.circular(data.radiusMd),
                  boxShadow: style?.shadow,
                  border: colors.border == null
                      ? null
                      : Border.all(
                          color: colors.border!,
                          width: style?.borderWidth ?? data.borderWidth,
                        ),
                ),
                focusRing: _showFocusHighlight && focusable
                    ? style?.focusRingColor ?? data.colors.ring
                    : null,
                // As large as its content, however large the space around it is.
                child: Center(widthFactor: 1, heightFactor: 1, child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/button_colors.dart';
import '../internal/button_look.dart';
import '../internal/button_parts.dart';
import '../internal/press_actions.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'shortcut_listener.dart';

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

  /// Medium emphasis: a visible border around the fill of the page.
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
  /// Standard 40 logical pixel tall button suitable for most forms.
  defaultSize,

  /// Compact 32 logical pixel tall button for dense UI such as toolbars.
  sm,

  /// Large 44 logical pixel tall button for hero call-to-actions.
  lg,

  /// Square button (40×40) sized for a single icon child.
  icon,

  /// A 28 logical pixel tall button for a list or a card that is full of them.
  xs,

  /// Square button (32×32) sized for a single icon child.
  iconSm,

  /// Square button (28×28) sized for a single icon child.
  iconXs,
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

  /// The size of an icon that has none of its own, and of the spinner.
  final double? iconSize;

  /// The room between the spinner and the words beside it.
  final double? gap;

  /// The shadows around the button.
  final List<BoxShadow>? shadow;

  /// The opacity while the button is disabled or loading.
  final double? disabledOpacity;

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
    this.gap,
    this.shadow,
    this.disabledOpacity,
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
      gap: gap ?? other.gap,
      shadow: shadow ?? other.shadow,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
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
    final themed = RefractionTheme.of(context).data
        .componentStyle<RefractionButtonStyle>()
        ?.of(variant, size);
    return own?.of(variant, size).merge(themed) ?? themed;
  }
}

/// A pressable button with the Refraction visual language.
///
/// Use [variant] to pick the emphasis level (see [RefractionButtonVariant]
/// for guidance) and [size] to pick the height. Set [isLoading] to show a
/// spinner in place of the child: the button dims, keeps its width, its name
/// and the keyboard's focus, and ignores every press. Passing `null` for
/// [onPressed] disables the button: the surface dims and the cursor turns into
/// [SystemMouseCursors.forbidden].
///
/// Give [shortcut] or [action] for keys that press the button from anywhere on
/// the page. Inside a [RefractionShortcutProvider] they show on it while Alt is
/// held down.
///
/// Mirrors the shadcn-ui `Button` primitive shipped in the React
/// and Astro Refraction UI packages.
///
/// ```dart
/// RefractionButton(
///   onPressed: _save,
///   isLoading: _saving,
///   loadingLabel: 'Saving…',
///   action: RefractionShortcutAction.save,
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
///   semanticLabel: 'Close',
///   child: const Icon(Icons.close),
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

  /// Takes the press of a finger within at least 44×44 logical pixels, without
  /// a change to how the button looks or the room it takes. A press nearer to a
  /// sibling is the sibling's, and one outside of the parent reaches nobody. For
  /// phones and tablets; a mouse needs none of it.
  final bool touchTarget;

  /// The keys that press the button, as in `Alt+N`: any of `Mod`, `Ctrl`, `Alt`,
  /// `Shift` and `Meta`, and one key. `Mod` is Command on an Apple keyboard and
  /// Ctrl on any other. They do nothing while the button is disabled or loading.
  final String? shortcut;

  /// In place of [shortcut]: a common action with its usual keys. A
  /// `RefractionShortcutsDialog` can list it with its words.
  final RefractionShortcutAction? action;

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
    this.touchTarget = false,
    this.shortcut,
    this.action,
    this.style,
  });

  @override
  State<RefractionButton> createState() => _RefractionButtonState();
}

class _RefractionButtonState extends State<RefractionButton> {
  bool _isHovered = false;
  bool _showFocusHighlight = false;

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionButtonStyle.resolve(
      context,
      widget.style,
      widget.variant,
      widget.size,
    );
    final enabled = widget.onPressed != null && !widget.isLoading;
    final colors = buttonColors(
      widget.variant,
      data,
      hovered: _isHovered && enabled,
      enabled: enabled,
      style: style,
    );
    final iconOnly = widget.size.isSquare;
    final height = style?.height ?? widget.size.heightIn(data);
    final textStyle = widget.size
        .textIn(data)
        .copyWith(
          decoration:
              widget.variant == RefractionButtonVariant.link &&
                  _isHovered &&
                  enabled
              ? TextDecoration.underline
              : null,
        )
        .merge(style?.textStyle)
        .copyWith(color: colors.foreground);
    final iconSize = style?.iconSize ?? 16;

    final content = DefaultTextStyle.merge(
      style: textStyle,
      child: IconTheme.merge(
        data: IconThemeData(size: iconSize, color: colors.foreground),
        child: ButtonContent(
          isLoading: widget.isLoading,
          loadingLabel: widget.loadingLabel,
          square: iconOnly,
          iconSize: iconSize,
          gap: style?.gap,
          color: colors.foreground,
          child: widget.child,
        ),
      ),
    );

    // A person who pressed it with the keyboard is still there afterwards, also
    // where the app takes onPressed away for as long as it is busy.
    final focusable = widget.onPressed != null || widget.isLoading;
    Widget button = Semantics(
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
          hint: enabled
              ? ButtonShortcut.hintOf(widget.shortcut, widget.action)
              : null,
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
                padding: style?.padding ?? widget.size.paddingIn(data),
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius:
                      style?.borderRadius ??
                      BorderRadius.circular(data.buttonRadius),
                  boxShadow:
                      style?.shadow ??
                      widget.variant.shadowIn(data, enabled: enabled),
                  border: colors.border == null
                      ? null
                      : Border.all(
                          color: colors.border!,
                          width: style?.borderWidth ?? data.lineWidth,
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

    button = ButtonShortcut(
      shortcut: widget.shortcut,
      action: widget.action,
      onPressed: enabled ? widget.onPressed : null,
      inset: iconOnly ? data.spacingSm : data.spacingLg,
      child: button,
    );
    return widget.touchTarget ? TouchArea(child: button) : button;
  }
}

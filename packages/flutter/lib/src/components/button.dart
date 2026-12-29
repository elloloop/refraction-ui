import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/button_colors.dart';
import '../internal/button_look.dart';
import '../internal/button_parts.dart';
import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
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

  /// Whether that ring lies inside the edge, for a button in a strip that would
  /// cut it off.
  final bool? focusRingInside;

  /// How far the focus ring stands off the button: 0 for on its edge. Without
  /// it, the usual small gap.
  final double? ringGap;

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
    this.focusRingInside,
    this.ringGap,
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
      focusRingInside: focusRingInside ?? other.focusRingInside,
      ringGap: ringGap ?? other.ringGap,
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
/// spinner in place of the child: the button dims, keeps its width, its name
/// and the keyboard's focus, and ignores every press. Passing `null` for
/// [onPressed] disables the button: the surface dims and the cursor turns into
/// [SystemMouseCursors.forbidden].
///
/// Give [shortcut] or [action] for keys that press the button from anywhere on
/// the page. Inside a [RefractionShortcutProvider] they show on it while Alt is
/// held down.
///
/// With [href] it is a link that looks like a button.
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

  /// Where the button leads, which makes it a link: a screen reader says so,
  /// and Enter follows it, as Space does not. In a web page the browser shows
  /// the address and opens it in a new tab for a middle click or one with Ctrl,
  /// Command or Shift. A press does [onPressed], or without one follows the
  /// address. Outside of a browser only [onPressed] can open it.
  final String? href;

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
    this.href,
    this.style,
  });

  @override
  State<RefractionButton> createState() => _RefractionButtonState();
}

class _RefractionButtonState extends State<RefractionButton> {
  /// The gap to the focus ring of a button whose style names none.
  static const double _usualRingGap = 2;

  bool _isHovered = false;
  bool _showFocusHighlight = false;

  /// Whether Space is held down on the button.
  bool _spaceDown = false;

  /// Space presses a button as it comes up, as it does in a browser, where
  /// Enter presses on its way down.
  KeyEventResult _onKey(KeyEvent event, VoidCallback? onPressed) {
    if (event.logicalKey != LogicalKeyboardKey.space || onPressed == null) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      _spaceDown = true;
    } else if (event is KeyUpEvent && _spaceDown) {
      _spaceDown = false;
      onPressed();
    }
    return KeyEventResult.handled;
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
    final browser = linkBrowser;
    final address = linkAddress(widget.href);
    final follows = browser != null && address != null;
    final own = widget.onPressed;
    final VoidCallback? press = widget.isLoading || (own == null && !follows)
        ? null
        : () {
            if (follows && (own == null || opensElsewhere)) {
              browser.follow(address, newTab: opensElsewhere);
            } else {
              own!();
            }
          };
    final enabled = press != null;
    // The keys of a shortcut are held for the shortcut, not for a new tab.
    VoidCallback? byShortcut = enabled ? own : null;
    if (enabled && own == null && follows) {
      byShortcut = () => browser.follow(address, newTab: false);
    }
    final isLink = widget.href != null;
    // In a web page a link without an address is none.
    final asLink = isLink && (browser == null || address != null);
    final url = asLink && enabled ? address : null;
    final held = browser != null && url != null;
    if (held) browser.holdClicks();
    final colors = buttonColors(
      widget.variant,
      data,
      hovered: _isHovered && enabled,
      // The button fades as one piece below, not colour by colour.
      enabled: true,
      style: style,
    );
    final iconOnly = widget.size.isSquare;
    final height = style?.height ?? widget.size.heightIn(data);
    final textStyle = widget.size
        .textIn(data)
        .merge(style?.textStyle)
        .copyWith(color: colors.foreground);
    final iconSize = style?.iconSize ?? 16;

    // Words, icons and the spinner change their colour as slowly as the box.
    final content = TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: colors.foreground),
      duration: motionOf(context),
      curve: data.motionCurve,
      builder: (context, color, child) => DefaultTextStyle.merge(
        style: textStyle.copyWith(color: color),
        textAlign: TextAlign.center,
        child: IconTheme.merge(
          data: IconThemeData(size: iconSize, color: color),
          child: ButtonContent(
            isLoading: widget.isLoading,
            loadingLabel: widget.loadingLabel,
            square: iconOnly,
            iconSize: iconSize,
            gap: style?.gap,
            color: color!,
            child: child!,
          ),
        ),
      ),
      child: widget.child,
    );
    final name = widget.isLoading
        ? widget.loadingLabel ?? widget.semanticLabel
        : widget.semanticLabel;

    // A person who pressed it with the keyboard is still there afterwards, also
    // where the app takes onPressed away for as long as it is busy.
    final focusable = own != null || follows || widget.isLoading;
    final ringColor = _showFocusHighlight && focusable
        ? style?.focusRingColor ?? data.colors.ring
        : null;
    final ringInside = style?.focusRingInside ?? false;
    Widget button = Semantics(
      // Or a screen reader takes the text beside the button for its name. It is
      // around the focus, so that name and focus are said of one thing.
      container: true,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, event) => _onKey(event, isLink ? null : press),
        child: FocusableActionDetector(
          enabled: focusable,
          onShowFocusHighlight: (value) =>
              setState(() => _showFocusHighlight = value),
          // Without the focus, a Space that was held down presses nothing.
          onFocusChange: (focused) {
            if (!focused) _spaceDown = false;
          },
          shortcuts: isLink
              ? linkShortcuts
              : const {
                  SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
                  SingleActivator(LogicalKeyboardKey.numpadEnter):
                      ActivateIntent(),
                },
          actions: isLink ? linkActions(press) : pressActions(press),
          child: Semantics(
            label: name,
            hint: enabled
                ? ButtonShortcut.hintOf(widget.shortcut, widget.action)
                : null,
            button: !asLink,
            link: asLink,
            linkUrl: url,
            identifier: held ? linkIdentifier : null,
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
                onTap: press,
                // The middle button opens a link in a new tab.
                onTertiaryTapUp: held
                    ? (_) => browser.follow(url, newTab: true)
                    : null,
                behavior: HitTestBehavior.opaque,
                child: Opacity(
                  opacity: enabled
                      ? 1
                      : style?.disabledOpacity ?? data.disabledOpacity,
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration:
                        focusRing(
                          shown: ringInside && ringColor != null,
                          color: ringColor ?? data.colors.ring,
                          width: data.focusRingWidth,
                          gap: -data.focusRingWidth,
                          borderRadius:
                              style?.borderRadius ??
                              BorderRadius.circular(data.buttonRadius),
                        ) ??
                        const BoxDecoration(),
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
                            style?.shadow ?? widget.variant.shadowIn(data),
                        border: colors.border == null
                            ? null
                            : Border.all(
                                color: colors.border!,
                                width: style?.borderWidth ?? data.lineWidth,
                              ),
                      ),
                      ringGap: style?.ringGap ?? _usualRingGap,
                      focusRing: ringInside ? null : ringColor,
                      // As large as its content, however large the space around it is.
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: LinkUnderline(
                          color:
                              widget.variant == RefractionButtonVariant.link &&
                                  _isHovered &&
                                  enabled
                              ? colors.foreground
                              : null,
                          thickness: (textStyle.fontSize ?? 14) / 14,
                          // A name given to the button stands for what is in it.
                          child: ExcludeSemantics(
                            excluding: name != null,
                            child: content,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    button = ButtonShortcut(
      shortcut: widget.shortcut,
      action: widget.action,
      onPressed: byShortcut,
      inset: iconOnly ? data.spacingSm : data.spacingLg,
      child: button,
    );
    return widget.touchTarget ? TouchArea(child: button) : button;
  }
}

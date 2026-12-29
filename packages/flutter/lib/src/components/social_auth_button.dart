import 'package:flutter/material.dart';

import '../internal/button_look.dart';
import '../internal/provider_mark.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';
import 'button.dart';
import 'shortcut_listener.dart';

/// Identity provider a [RefractionSocialAuthButton] authenticates against.
enum RefractionSocialProvider {
  /// Google.
  google,

  /// GitHub.
  github,

  /// Microsoft.
  microsoft,

  /// Apple.
  apple,
}

/// "Continue with …" label shown on each provider's button.
const Map<RefractionSocialProvider, String> _providerLabels = {
  RefractionSocialProvider.google: 'Continue with Google',
  RefractionSocialProvider.github: 'Continue with GitHub',
  RefractionSocialProvider.microsoft: 'Continue with Microsoft',
  RefractionSocialProvider.apple: 'Continue with Apple',
};

/// The look of a [RefractionSocialAuthButton] and of the
/// [RefractionSocialAuthRow] around some of them.
///
/// What a field leaves out comes from the theme's tokens.
class RefractionSocialAuthButtonStyle
    extends RefractionComponentStyle<RefractionSocialAuthButtonStyle> {
  /// The button's own look: fill, outline, corners, height and text. What it
  /// leaves out comes from the theme's [RefractionButtonStyle].
  final RefractionButtonStyle? button;

  /// The size of the provider's mark, and of the spinner in its place.
  final double? iconSize;

  /// The room between mark and label.
  final double? gap;

  /// The fill of the "Last used" badge.
  final Color? badgeBackground;

  /// The text of the "Last used" badge.
  final Color? badgeForeground;

  /// The corners of the "Last used" badge.
  final BorderRadius? badgeRadius;

  /// The type of the "Last used" badge, on top of the theme's. Its color is
  /// [badgeForeground].
  final TextStyle? badgeTextStyle;

  /// The room between the buttons of a row.
  final double? rowGap;

  /// The smallest width of a button in a row of two. Where two do not fit
  /// beside each other, each has a line of its own.
  final double? rowMinWidth;

  /// Creates a style. Everything is optional.
  const RefractionSocialAuthButtonStyle({
    this.button,
    this.iconSize,
    this.gap,
    this.badgeBackground,
    this.badgeForeground,
    this.badgeRadius,
    this.badgeTextStyle,
    this.rowGap,
    this.rowMinWidth,
  });

  @override
  RefractionSocialAuthButtonStyle merge(
    RefractionSocialAuthButtonStyle? other,
  ) {
    if (other == null) return this;
    return RefractionSocialAuthButtonStyle(
      button: button?.merge(other.button) ?? other.button,
      iconSize: iconSize ?? other.iconSize,
      gap: gap ?? other.gap,
      badgeBackground: badgeBackground ?? other.badgeBackground,
      badgeForeground: badgeForeground ?? other.badgeForeground,
      badgeRadius: badgeRadius ?? other.badgeRadius,
      badgeTextStyle:
          other.badgeTextStyle?.merge(badgeTextStyle) ?? badgeTextStyle,
      rowGap: rowGap ?? other.rowGap,
      rowMinWidth: rowMinWidth ?? other.rowMinWidth,
    );
  }
}

/// A branded social sign-in button built on the outline [RefractionButton].
///
/// Renders the provider's brand mark and a "Continue with …" label. While it is
/// [loading], a spinner as large as the mark takes its place. A "Last used"
/// badge sits on its top edge if it is [lastUsed].
///
/// ```dart
/// RefractionSocialAuthButton(
///   provider: RefractionSocialProvider.google,
///   lastUsed: true,
///   onPressed: _signInWithGoogle,
/// )
/// ```
class RefractionSocialAuthButton extends StatelessWidget {
  /// Identity provider this button authenticates against.
  final RefractionSocialProvider provider;

  /// Marks this as the provider the user signed in with last.
  final bool lastUsed;

  /// The height, the padding and the size of the text, as of any
  /// [RefractionButton]. The mark keeps its size.
  final RefractionButtonSize size;

  /// Shows a spinner in place of the mark. A press does nothing meanwhile, and
  /// the button keeps the focus.
  final bool loading;

  /// The words beside that spinner, which are the name of the button
  /// meanwhile. The default is the label.
  final String? loadingLabel;

  /// Called when the button is tapped. Pass `null` to disable the button.
  final VoidCallback? onPressed;

  /// The keys that press the button, as in [RefractionButton.shortcut].
  final String? shortcut;

  /// In place of [shortcut]: a common action with its usual keys.
  final RefractionShortcutAction? action;

  /// Takes the press of a finger within at least 44×44, as
  /// [RefractionButton.touchTarget] does.
  final bool touchTarget;

  /// The look of this one button, before the theme's own style.
  final RefractionSocialAuthButtonStyle? style;

  /// Creates a [RefractionSocialAuthButton].
  const RefractionSocialAuthButton({
    super.key,
    required this.provider,
    this.size = RefractionButtonSize.defaultSize,
    this.lastUsed = false,
    this.loading = false,
    this.loadingLabel,
    this.onPressed,
    this.shortcut,
    this.action,
    this.touchTarget = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final themed = theme.componentStyle<RefractionSocialAuthButtonStyle>();
    final look = style?.merge(themed) ?? themed;
    const variant = RefractionButtonVariant.outline;
    final button = buttonLook(
      theme,
      [style?.button, themed?.button],
      variant,
      size,
    );
    final gap = look?.gap ?? button?.gap ?? theme.spacingSm;
    final iconSize = look?.iconSize ?? 18;
    final small =
        size == RefractionButtonSize.xs || size == RefractionButtonSize.sm;
    final label = _providerLabels[provider]!;

    final content = Stack(
      clipBehavior: Clip.none,
      // As wide as the space around the button asks for.
      fit: StackFit.passthrough,
      children: [
        RefractionButton(
          variant: variant,
          size: size,
          isLoading: loading,
          loadingLabel: loadingLabel ?? label,
          onPressed: onPressed,
          shortcut: shortcut,
          action: action,
          // Settled already, so nothing in it is corrected a second time.
          style: RefractionButtonStyle(
            variants: {
              variant: RefractionButtonStyle(
                iconSize: iconSize,
                gap: gap,
              ).merge(button),
            },
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: gap,
            children: [
              ProviderMark(provider: provider),
              // Where the button is too narrow for the words they take a
              // second line.
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          ),
        ),
        if (lastUsed)
          // Centred on the top edge just inside the end corner: within the
          // button's width and clear of a neighbour in a row. On a small button
          // it sits higher, clear of the label.
          PositionedDirectional(
            top: 0,
            end: theme.spacingMd,
            child: FractionalTranslation(
              translation: Offset(0, small ? -0.75 : -0.5),
              child: IgnorePointer(
                child: RefractionBadge(
                  size: RefractionBadgeSize.sm,
                  style: RefractionBadgeStyle(
                    background: look?.badgeBackground,
                    foreground: look?.badgeForeground,
                    borderRadius: look?.badgeRadius,
                    textStyle: look?.badgeTextStyle,
                  ),
                  child: const Text('Last used'),
                ),
              ),
            ),
          ),
      ],
    );
    // Outside the stack, whose box is the button's own.
    return touchTarget ? TouchArea(child: content) : content;
  }
}

/// A grid of [RefractionSocialAuthButton]s: two columns where two buttons fit
/// beside each other in it, and else one. It goes by its own width, not by that
/// of the window.
///
/// ```dart
/// RefractionSocialAuthRow(
///   children: [
///     for (final provider in RefractionSocialProvider.values)
///       RefractionSocialAuthButton(
///         provider: provider,
///         onPressed: () => signInWith(provider),
///       ),
///   ],
/// )
/// ```
class RefractionSocialAuthRow extends StatelessWidget {
  /// The social auth buttons to lay out.
  final List<Widget> children;

  /// The width below which there is one column. The default is what two buttons
  /// of [RefractionSocialAuthButtonStyle.rowMinWidth], or 234, and the room
  /// between them take.
  final double? breakpoint;

  /// The room between the buttons, before that of the [style]. The default is
  /// the theme's medium spacing step.
  final double? spacing;

  /// The look of this one row. What it leaves out comes from the
  /// [RefractionSocialAuthButtonStyle] of the theme, and then from its tokens.
  /// It does not reach the buttons.
  final RefractionSocialAuthButtonStyle? style;

  /// Creates a [RefractionSocialAuthRow].
  const RefractionSocialAuthRow({
    super.key,
    required this.children,
    this.breakpoint,
    this.spacing,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final look = RefractionComponentStyle.resolve(context, style);
    final spacing =
        this.spacing ?? look?.rowGap ?? context.refractionTheme.spacingMd;
    final breakpoint =
        this.breakpoint ?? 2 * (look?.rowMinWidth ?? 234.0) + spacing;
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns =
            constraints.maxWidth.isFinite && constraints.maxWidth >= breakpoint;
        if (!twoColumns) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: constraints.maxWidth.isFinite
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.center,
            spacing: spacing,
            children: children,
          );
        }

        final cellWidth = (constraints.maxWidth - spacing) / 2;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(width: cellWidth, child: child),
          ],
        );
      },
    );
  }
}

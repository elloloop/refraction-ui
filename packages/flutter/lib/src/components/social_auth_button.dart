import 'package:flutter/material.dart';
import '../internal/button_look.dart';
import '../internal/provider_mark.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';
import 'button.dart';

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

/// The look of a [RefractionSocialAuthButton], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
class RefractionSocialAuthButtonStyle
    extends RefractionComponentStyle<RefractionSocialAuthButtonStyle> {
  /// The button's own look: fill, outline, corners, height and text. What it
  /// leaves out comes from the theme's [RefractionButtonStyle].
  final RefractionButtonStyle? button;

  /// The size of the provider's mark.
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

  /// Creates a style. Everything is optional.
  const RefractionSocialAuthButtonStyle({
    this.button,
    this.iconSize,
    this.gap,
    this.badgeBackground,
    this.badgeForeground,
    this.badgeRadius,
    this.badgeTextStyle,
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
    );
  }
}

/// A branded social sign-in button built on the outline [RefractionButton].
///
/// Renders the provider's brand mark and a "Continue with …" label, with
/// optional [loading] spinner and a "Last used" badge. Mirrors the
/// React/Astro `SocialAuthButton`.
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

  /// Shows a spinner and disables interaction.
  final bool loading;

  /// Called when the button is tapped. Pass `null` to disable the button.
  final VoidCallback? onPressed;

  /// The look of this one button, before the theme's own style.
  final RefractionSocialAuthButtonStyle? style;

  /// Creates a [RefractionSocialAuthButton].
  const RefractionSocialAuthButton({
    super.key,
    required this.provider,
    this.lastUsed = false,
    this.loading = false,
    this.onPressed,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    final themed = theme.componentStyle<RefractionSocialAuthButtonStyle>();
    final look = style?.merge(themed) ?? themed;
    const variant = RefractionButtonVariant.outline;
    final button = buttonLook(
      theme,
      [style?.button, themed?.button],
      variant,
      RefractionButtonSize.defaultSize,
    );
    final label = _providerLabels[provider]!;

    return Stack(
      clipBehavior: Clip.none,
      // As wide as the space around the button asks for.
      fit: StackFit.passthrough,
      children: [
        RefractionButton(
          variant: variant,
          isLoading: loading,
          onPressed: onPressed,
          // Settled already, so nothing in it is corrected a second time.
          style: button == null
              ? null
              : RefractionButtonStyle(variants: {variant: button}),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconTheme.merge(
                data: IconThemeData(size: look?.iconSize ?? 18),
                child: ProviderMark(provider: provider),
              ),
              SizedBox(width: look?.gap ?? theme.spacingSm),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
        if (lastUsed)
          // Centred on the top edge just inside the end corner: within the
          // button's width and clear of a neighbour in a row.
          PositionedDirectional(
            top: 0,
            end: theme.spacingMd,
            child: FractionalTranslation(
              translation: const Offset(0, -0.5),
              child: IgnorePointer(
                child: RefractionBadge(
                  style: RefractionBadgeStyle(
                    background: look?.badgeBackground,
                    foreground: look?.badgeForeground,
                    borderRadius: look?.badgeRadius,
                    padding: EdgeInsets.symmetric(horizontal: theme.spacingSm),
                    textStyle: TextStyle(
                      fontSize: type.kicker.fontSize,
                    ).merge(look?.badgeTextStyle),
                  ),
                  child: const Text('Last used'),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Responsive grid wrapper for [RefractionSocialAuthButton]s: a single column
/// on narrow widths, two columns once there is room. Mirrors the React/Astro
/// `SocialAuthRow`.
class RefractionSocialAuthRow extends StatelessWidget {
  /// The social auth buttons to lay out.
  final List<Widget> children;

  /// Width below which the row collapses to a single column. Defaults to 480.
  final double breakpoint;

  /// Spacing between buttons. Defaults to the theme's medium spacing step.
  final double? spacing;

  /// Creates a [RefractionSocialAuthRow].
  const RefractionSocialAuthRow({
    super.key,
    required this.children,
    this.breakpoint = 480,
    this.spacing,
  });

  @override
  Widget build(BuildContext context) {
    final spacing = this.spacing ?? context.refractionTheme.spacingMd;
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns =
            constraints.maxWidth.isFinite && constraints.maxWidth >= breakpoint;
        if (!twoColumns) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: spacing),
                children[i],
              ],
            ],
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

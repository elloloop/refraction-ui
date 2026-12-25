import 'package:flutter/material.dart';
import '../internal/at_most_wide.dart';
import '../internal/card_surface.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionCard] and the parts inside it, down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
///
/// ```dart
/// RefractionCard(
///   style: const RefractionCardStyle(
///     borderRadius: BorderRadius.zero,
///     padding: 16,
///   ),
///   child: ...,
/// )
/// ```
class RefractionCardStyle
    extends RefractionComponentStyle<RefractionCardStyle> {
  /// The fill.
  final Color? background;

  /// The text, and the title unless [titleStyle] has a color.
  final Color? foreground;

  /// The outline.
  final Color? borderColor;

  /// The outline's width. `0` draws none.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under the fill.
  final List<BoxShadow>? shadow;

  /// The room inside the header, the content and the footer.
  final double? padding;

  /// The title, on top of the theme's title.
  final TextStyle? titleStyle;

  /// The description, on top of the theme's body text.
  final TextStyle? descriptionStyle;

  /// Creates a style. Everything is optional.
  const RefractionCardStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.titleStyle,
    this.descriptionStyle,
  });

  @override
  RefractionCardStyle merge(RefractionCardStyle? other) {
    if (other == null) return this;
    return RefractionCardStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
    );
  }

  /// The style for a part of a card: the one of the card around it, before
  /// the theme's.
  static RefractionCardStyle? _of(BuildContext context) =>
      RefractionComponentStyle.resolve<RefractionCardStyle>(
        context,
        context.dependOnInheritedWidgetOfExactType<_CardScope>()?.style,
      );
}

/// Hands a card's own style to the parts inside it.
class _CardScope extends InheritedWidget {
  final RefractionCardStyle? style;

  const _CardScope({required this.style, required super.child});

  @override
  bool updateShouldNotify(_CardScope old) => style != old.style;
}

/// A bordered surface that groups related content.
///
/// A [RefractionCard] is a passive container: pair it with the dedicated
/// section widgets — [RefractionCardHeader], [RefractionCardTitle],
/// [RefractionCardDescription], [RefractionCardContent], and
/// [RefractionCardFooter] — to compose a fully-styled card.
///
/// Mirrors the shadcn-ui `Card` family shipped in the React and
/// Astro Refraction UI packages.
///
/// ```dart
/// RefractionCard(
///   child: Column(
///     crossAxisAlignment: CrossAxisAlignment.start,
///     children: [
///       RefractionCardHeader(
///         child: Column(
///           crossAxisAlignment: CrossAxisAlignment.start,
///           children: const [
///             RefractionCardTitle('Account'),
///             SizedBox(height: 4),
///             RefractionCardDescription('Manage your account settings.'),
///           ],
///         ),
///       ),
///       RefractionCardContent(child: Text('Content goes here.')),
///       RefractionCardFooter(child: RefractionButton(
///         onPressed: () {}, child: const Text('Save'),
///       )),
///     ],
///   ),
/// )
/// ```
class RefractionCard extends StatelessWidget {
  /// The content of the card.
  final Widget child;

  /// Inner padding. Defaults to no padding so callers can compose with
  /// section widgets that own their own padding.
  final EdgeInsetsGeometry? padding;

  /// Optional explicit width. Null means hug content.
  final double? width;

  /// Optional explicit height. Null means hug content.
  final double? height;

  /// The look of this card and its parts, before the theme's own card style.
  final RefractionCardStyle? style;

  /// Creates a [RefractionCard] containing [child].
  const RefractionCard({
    super.key,
    required this.child,
    this.padding,
    this.width,
    this.height,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final look = RefractionComponentStyle.resolve<RefractionCardStyle>(
      context,
      style,
    );

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: cardSurface(
        theme,
        background: look?.background,
        borderColor: look?.borderColor,
        borderWidth: look?.borderWidth,
        borderRadius: look?.borderRadius,
        shadow: look?.shadow,
      ),
      child: DefaultTextStyle(
        style: theme.textStyle.copyWith(
          color: look?.foreground ?? theme.colors.cardForeground,
        ),
        child: _CardScope(style: style, child: child),
      ),
    );
  }
}

/// The padded top region of a [RefractionCard].
///
/// Typically wraps a [RefractionCardTitle] and an optional
/// [RefractionCardDescription].
class RefractionCardHeader extends StatelessWidget {
  /// Header content, usually a [Column] of [RefractionCardTitle] and
  /// [RefractionCardDescription].
  final Widget child;

  /// Padding around the header. When null, it is the card style's `padding`,
  /// or the theme's [RefractionThemeData.spacingXl] (24 logical pixels), on
  /// every side.
  final EdgeInsetsGeometry? padding;

  /// Creates a [RefractionCardHeader].
  const RefractionCardHeader({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final spacing =
        RefractionCardStyle._of(context)?.padding ??
        context.refractionTheme.spacingXl;
    return Padding(padding: padding ?? EdgeInsets.all(spacing), child: child);
  }
}

/// A heading-styled title typically placed inside a [RefractionCardHeader].
class RefractionCardTitle extends StatelessWidget {
  /// The title text.
  final String text;

  /// Style overrides merged on top of the default title style.
  final TextStyle? style;

  /// Creates a [RefractionCardTitle].
  const RefractionCardTitle(this.text, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final look = RefractionCardStyle._of(context);
    return Semantics(
      header: true,
      child: Text(
        text,
        style: theme.resolvedTypography.title
            .copyWith(color: look?.foreground ?? theme.colors.cardForeground)
            .merge(look?.titleStyle)
            .merge(style),
      ),
    );
  }
}

/// Subtitle-style supporting text, typically placed under a
/// [RefractionCardTitle].
class RefractionCardDescription extends StatelessWidget {
  /// The description text.
  final String text;

  /// Style overrides merged on top of the default description style.
  final TextStyle? style;

  /// Creates a [RefractionCardDescription].
  const RefractionCardDescription(this.text, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    return Text(
      text,
      style: theme.resolvedTypography.body
          .copyWith(color: theme.colors.mutedForeground)
          .merge(RefractionCardStyle._of(context)?.descriptionStyle)
          .merge(style),
    );
  }
}

/// The main content slot of a [RefractionCard], placed below the header.
class RefractionCardContent extends StatelessWidget {
  /// The body content of the card.
  final Widget child;

  /// Padding around the body. When null, it is the card style's `padding`, or
  /// the theme's [RefractionThemeData.spacingXl] (24 pixels), on the left,
  /// right, and bottom — leaving the top tight against [RefractionCardHeader].
  final EdgeInsetsGeometry? padding;

  /// Creates a [RefractionCardContent].
  const RefractionCardContent({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final spacing =
        RefractionCardStyle._of(context)?.padding ??
        context.refractionTheme.spacingXl;
    return Padding(
      padding:
          padding ??
          EdgeInsets.only(left: spacing, right: spacing, bottom: spacing),
      child: child,
    );
  }
}

/// Bottom region of a [RefractionCard], typically holding action buttons.
///
/// Use [mainAxisAlignment] to say where [child] is. One that does not fit in a
/// line gets the width of the card, so the buttons of a [Wrap] go on to the
/// next line.
class RefractionCardFooter extends StatelessWidget {
  /// Footer content, typically a [RefractionButton] or a small group of them.
  final Widget child;

  /// Padding around the footer. When null, it is the card style's `padding`,
  /// or the theme's [RefractionThemeData.spacingXl] (24 pixels), on the left,
  /// right, and bottom.
  final EdgeInsetsGeometry? padding;

  /// Horizontal alignment of the footer row. Defaults to
  /// [MainAxisAlignment.start].
  final MainAxisAlignment mainAxisAlignment;

  /// Creates a [RefractionCardFooter].
  const RefractionCardFooter({
    super.key,
    required this.child,
    this.padding,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final spacing =
        RefractionCardStyle._of(context)?.padding ??
        context.refractionTheme.spacingXl;
    return Padding(
      padding:
          padding ??
          EdgeInsets.only(left: spacing, right: spacing, bottom: spacing),
      child: Align(
        alignment: switch (mainAxisAlignment) {
          MainAxisAlignment.start ||
          MainAxisAlignment.spaceBetween => AlignmentDirectional.centerStart,
          MainAxisAlignment.end => AlignmentDirectional.centerEnd,
          MainAxisAlignment.center ||
          MainAxisAlignment.spaceAround ||
          MainAxisAlignment.spaceEvenly => AlignmentDirectional.center,
        },
        heightFactor: 1,
        child: AtMostWide(child: child),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/at_most_wide.dart';
import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'card/fill_width.dart';

/// The tone of a [RefractionCard].
enum RefractionCardVariant {
  /// Raised from the page.
  standard,

  /// Lies flat on the page, for content that matters less.
  subtle,

  /// Tinted in the brand's second accent, [RefractionColors.tertiarySoft].
  tertiary,
}

/// The room inside a [RefractionCard] that has no parts of its own.
enum RefractionCardPadding {
  /// None: the header, the content and the footer each bring theirs.
  none,

  /// The card style's `padding`, or the theme's
  /// [RefractionThemeData.cardPadding].
  standard,

  /// The card style's `compactPadding`, or two thirds of the theme's
  /// [RefractionThemeData.cardPadding].
  compact,
}

/// The text size of a [RefractionCardTitle], whatever its heading level.
enum RefractionCardTitleSize {
  /// Four fifths of the theme's title: 16 in the default theme.
  sm,

  /// The theme's title: 20 in the default theme.
  standard,

  /// Six fifths of the theme's title: 24 in the default theme.
  lg,
}

/// The look of a [RefractionCard] and the parts inside it, down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. [variants] corrects
/// single variants, and wins over the fields beside it.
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

  /// The fill under the pointer, of a card that can be pressed.
  final Color? hoverBackground;

  /// The outline under the pointer, of a card that can be pressed.
  final Color? hoverBorderColor;

  /// The shadows under the pointer, of a card that can be pressed.
  final List<BoxShadow>? hoverShadow;

  /// The ring around a card that can be pressed and has the keyboard's focus.
  final Color? focusRingColor;

  /// How long the change under the pointer takes.
  final Duration? duration;

  /// The room inside the header, the content and the footer, and inside a card
  /// with [RefractionCardPadding.standard].
  final double? padding;

  /// The room inside a card with [RefractionCardPadding.compact].
  final double? compactPadding;

  /// The room between the children of a header.
  final double? headerGap;

  /// The room between the children of a footer.
  final double? footerGap;

  /// The title, on top of the theme's title. Its font size is that of
  /// [RefractionCardTitleSize.standard].
  final TextStyle? titleStyle;

  /// The title with [RefractionCardTitleSize.sm], on top of [titleStyle].
  final TextStyle? titleStyleSm;

  /// The title with [RefractionCardTitleSize.lg], on top of [titleStyle].
  final TextStyle? titleStyleLg;

  /// The description, on top of the theme's body text.
  final TextStyle? descriptionStyle;

  /// Corrections for single variants.
  final Map<RefractionCardVariant, RefractionCardStyle> variants;

  /// Creates a style. Everything is optional.
  const RefractionCardStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.hoverBackground,
    this.hoverBorderColor,
    this.hoverShadow,
    this.focusRingColor,
    this.duration,
    this.padding,
    this.compactPadding,
    this.headerGap,
    this.footerGap,
    this.titleStyle,
    this.titleStyleSm,
    this.titleStyleLg,
    this.descriptionStyle,
    this.variants = const {},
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
      hoverBackground: hoverBackground ?? other.hoverBackground,
      hoverBorderColor: hoverBorderColor ?? other.hoverBorderColor,
      hoverShadow: hoverShadow ?? other.hoverShadow,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
      padding: padding ?? other.padding,
      compactPadding: compactPadding ?? other.compactPadding,
      headerGap: headerGap ?? other.headerGap,
      footerGap: footerGap ?? other.footerGap,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      titleStyleSm: other.titleStyleSm?.merge(titleStyleSm) ?? titleStyleSm,
      titleStyleLg: other.titleStyleLg?.merge(titleStyleLg) ?? titleStyleLg,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      variants: variants.isEmpty ? other.variants : variants,
    );
  }

  /// The style of a card with [variant]: its corrections, then the fields that
  /// hold for every card.
  RefractionCardStyle of(RefractionCardVariant variant) =>
      variants[variant]?.merge(this) ?? this;

  /// The style of one card in [context], with [own] before the theme's.
  static RefractionCardStyle? resolve(
    BuildContext context,
    RefractionCardStyle? own,
    RefractionCardVariant variant,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionCardStyle>()?.of(variant);
    return own?.of(variant).merge(themed) ?? themed;
  }
}

/// Tells the parts inside a card about it.
class _CardScope extends InheritedWidget {
  /// The card's own style.
  final RefractionCardStyle? style;

  final RefractionCardVariant variant;

  /// Whether this is the first part of its card: nothing above it leaves room.
  final bool first;

  /// Whether the whole card is one control.
  final bool pressable;

  const _CardScope({
    required this.style,
    required this.variant,
    this.first = false,
    this.pressable = false,
    required super.child,
  });

  static _CardScope? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CardScope>();

  /// The tone of the card around [context].
  static RefractionCardVariant variantOf(BuildContext context) =>
      _of(context)?.variant ?? RefractionCardVariant.standard;

  /// Whether the card around [context] is one control.
  static bool pressableIn(BuildContext context) =>
      _of(context)?.pressable ?? false;

  /// The style of the card around [context], before the theme's.
  static RefractionCardStyle? styleOf(BuildContext context) =>
      RefractionCardStyle.resolve(
        context,
        _of(context)?.style,
        variantOf(context),
      );

  /// The room around a content or a footer. The header above leaves the room
  /// at the top; one that comes first leaves its own.
  static EdgeInsets roomOf(BuildContext context) {
    final room =
        styleOf(context)?.padding ?? context.refractionTheme.cardPadding;
    final first = _of(context)?.first ?? false;
    return EdgeInsets.fromLTRB(room, first ? room : 0, room, room);
  }

  @override
  bool updateShouldNotify(_CardScope old) =>
      style != old.style ||
      variant != old.variant ||
      first != old.first ||
      pressable != old.pressable;
}

/// The colors and shadows of a card without a style.
({
  Color background,
  Color foreground,
  Color description,
  Color border,
  List<BoxShadow>? shadow,
})
_tone(RefractionThemeData theme, RefractionCardVariant variant) {
  final colors = theme.colors;
  return switch (variant) {
    RefractionCardVariant.standard => (
      background: colors.card,
      foreground: colors.cardForeground,
      description: colors.mutedForeground,
      border: colors.border,
      shadow: theme.cardShadow,
    ),
    RefractionCardVariant.subtle => (
      background: colors.surfaceSubtle,
      foreground: colors.cardForeground,
      description: colors.mutedForeground,
      border: colors.border,
      shadow: const [],
    ),
    // Grey text turns muddy on a tint, so the description takes the tint's
    // own ink.
    RefractionCardVariant.tertiary => (
      background: colors.tertiarySoft,
      foreground: colors.tertiarySoftForeground,
      description: colors.tertiarySoftForeground,
      border: Colors.transparent,
      shadow: const [],
    ),
  };
}

/// A bordered surface that groups related content.
///
/// Give it its parts as [children] — [RefractionCardHeader] with a
/// [RefractionCardTitle] and a [RefractionCardDescription], then
/// [RefractionCardContent] and [RefractionCardFooter] — or anything as [child].
///
/// With [onTap] or [href] the whole card is one button, or one link: it answers
/// to the pointer, takes the keyboard's focus, and Enter presses it, as Space
/// does a button.
///
/// ```dart
/// RefractionCard(
///   children: [
///     const RefractionCardHeader(
///       children: [
///         RefractionCardTitle('Account'),
///         RefractionCardDescription('Manage your account settings.'),
///       ],
///     ),
///     const RefractionCardContent(child: Text('Content goes here.')),
///     RefractionCardFooter(
///       children: [
///         RefractionButton(onPressed: _save, child: const Text('Save')),
///       ],
///     ),
///   ],
/// )
///
/// RefractionCard(
///   paddingSize: RefractionCardPadding.standard,
///   isLink: true,
///   onTap: _openBilling,
///   child: const RefractionCardTitle('Billing'),
/// )
/// ```
class RefractionCard extends StatelessWidget {
  /// The content of the card.
  final Widget child;

  /// The parts of the card, one below the other, in place of [child].
  final List<Widget>? children;

  /// The tone. Defaults to [RefractionCardVariant.standard].
  final RefractionCardVariant variant;

  /// The room inside, from the theme. Leave it at [RefractionCardPadding.none]
  /// around a header, a content and a footer, which bring their own.
  final RefractionCardPadding paddingSize;

  /// The room inside, in place of [paddingSize].
  final EdgeInsetsGeometry? padding;

  /// Optional explicit width. Null takes the width there is, or where that has
  /// no end, the width of the content.
  final double? width;

  /// Optional explicit height. Null means hug content.
  final double? height;

  /// Called when the card is pressed. Without it the card is no control.
  final VoidCallback? onTap;

  /// Whether [onTap] opens another place: a screen reader then says "link",
  /// not "button".
  final bool isLink;

  /// Where the card leads, which makes it a link. In a web page the browser
  /// follows it when there is no [onTap].
  final String? href;

  /// The look of this card and its parts, before the theme's own card style.
  final RefractionCardStyle? style;

  /// Creates a [RefractionCard] containing [child] or [children].
  const RefractionCard({
    super.key,
    this.child = const SizedBox.shrink(),
    this.children,
    this.variant = RefractionCardVariant.standard,
    this.paddingSize = RefractionCardPadding.none,
    this.padding,
    this.width,
    this.height,
    this.onTap,
    this.isLink = false,
    this.href,
    this.style,
  });

  bool get _pressable => onTap != null || linkAddress(href) != null;

  /// [part], which nothing in this card stands above.
  Widget _first(Widget part) =>
      part is RefractionCardContent || part is RefractionCardFooter
      ? _CardScope(
          style: style,
          variant: variant,
          first: true,
          pressable: _pressable,
          child: part,
        )
      : part;

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final look = RefractionCardStyle.resolve(context, style, variant);
    final tone = _tone(theme, variant);
    final background = look?.background ?? tone.background;
    final room =
        padding ??
        switch (paddingSize) {
          RefractionCardPadding.none => null,
          RefractionCardPadding.standard => EdgeInsets.all(
            look?.padding ?? theme.cardPadding,
          ),
          RefractionCardPadding.compact => EdgeInsets.all(
            look?.compactPadding ?? theme.cardPadding / 1.5,
          ),
        };
    final parts = children;
    // The text around the card keeps its size in it, as in a web page.
    final content = DefaultTextStyle.merge(
      style: theme.textStyle.copyWith(
        color: look?.foreground ?? tone.foreground,
      ),
      child: _CardScope(
        style: style,
        variant: variant,
        pressable: _pressable,
        child: parts == null
            ? (room == null ? _first(child) : child)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (index, part) in parts.indexed)
                    FillWidth(child: index == 0 ? _first(part) : part),
                ],
              ),
      ),
    );

    BoxDecoration surface({bool hovered = false}) => cardSurface(
      theme,
      background: !hovered
          ? background
          : look?.hoverBackground ??
                (variant == RefractionCardVariant.standard
                    ? cardHover(theme, background)
                    : background),
      borderColor: hovered
          ? look?.hoverBorderColor ?? cardHoverBorder(theme)
          : look?.borderColor ?? tone.border,
      borderWidth: look?.borderWidth,
      borderRadius: look?.borderRadius,
      shadow: hovered
          ? look?.hoverShadow ?? theme.elevationMd
          : look?.shadow ?? tone.shadow,
    );

    Widget wide(Widget card) => width == null ? FillWidth(child: card) : card;

    if (!_pressable) {
      return wide(
        Container(
          width: width,
          height: height,
          padding: room,
          decoration: surface(),
          child: content,
        ),
      );
    }
    final pressable = Pressable(
      link: isLink || linkAddress(href) != null,
      linkUrl: linkAddress(href),
      onPressed: onTap,
      builder: (context, hovered, focused) => AnimatedContainer(
        duration: motionOf(context, look?.duration),
        curve: theme.motionCurve,
        width: width,
        height: height,
        padding: room,
        decoration: surface(hovered: hovered),
        foregroundDecoration: cardFocusRing(
          theme,
          shown: focused,
          color: look?.focusRingColor,
          borderRadius: look?.borderRadius,
        ),
        child: content,
      ),
    );
    return wide(pressable);
  }
}

/// The padded top region of a [RefractionCard].
///
/// Typically wraps a [RefractionCardTitle] and an optional
/// [RefractionCardDescription], which stand below each other as [children].
class RefractionCardHeader extends StatelessWidget {
  /// Header content of your own.
  final Widget child;

  /// What stands in the header, one below the other with the card style's
  /// `headerGap` between them, in place of [child].
  final List<Widget>? children;

  /// Padding around the header. When null, it is the card style's `padding`,
  /// or the theme's [RefractionThemeData.cardPadding] (24 logical pixels), on
  /// every side.
  final EdgeInsetsGeometry? padding;

  /// Creates a [RefractionCardHeader].
  const RefractionCardHeader({
    super.key,
    this.child = const SizedBox.shrink(),
    this.children,
    this.padding,
  });

  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    final look = _CardScope.styleOf(context);
    final parts = children;
    return Padding(
      padding:
          padding ??
          EdgeInsets.all(look?.padding ?? context.refractionTheme.cardPadding),
      child: parts == null
          ? child
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: look?.headerGap ?? _gap,
              children: parts,
            ),
    );
  }
}

/// A heading-styled title typically placed inside a [RefractionCardHeader].
class RefractionCardTitle extends StatelessWidget {
  /// The title text.
  final String text;

  /// The text size. Defaults to [RefractionCardTitleSize.standard].
  final RefractionCardTitleSize size;

  /// The level of the heading for a screen reader, from 1 to 6. Defaults to 3;
  /// pick the one that fits the outline of the page.
  final int headingLevel;

  /// Style overrides merged on top of the default title style.
  final TextStyle? style;

  /// Creates a [RefractionCardTitle].
  const RefractionCardTitle(
    this.text, {
    super.key,
    this.size = RefractionCardTitleSize.standard,
    this.headingLevel = 3,
    this.style,
  }) : assert(
         headingLevel >= 1 && headingLevel <= 6,
         'headingLevel must be from 1 to 6',
       );

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final look = _CardScope.styleOf(context);
    final title = theme.resolvedTypography.title;
    final (factor, own) = switch (size) {
      RefractionCardTitleSize.sm => (0.8, look?.titleStyleSm),
      RefractionCardTitleSize.standard => (1.0, null),
      RefractionCardTitleSize.lg => (1.2, look?.titleStyleLg),
    };
    // The space between the letters is a share of their size.
    final sized = title.apply(
      fontSizeFactor: factor,
      letterSpacingFactor: title.letterSpacing == null ? 1 : factor,
    );
    // A card that is one control is named by its words; a heading in it would
    // take the control's place for a screen reader.
    final heading = !_CardScope.pressableIn(context);
    return Semantics(
      header: heading,
      headingLevel: heading ? headingLevel : null,
      child: Text(
        text,
        style: sized
            .copyWith(
              color:
                  look?.foreground ??
                  _tone(theme, _CardScope.variantOf(context)).foreground,
            )
            .merge(look?.titleStyle)
            .copyWith(
              fontSize: size == RefractionCardTitleSize.standard
                  ? null
                  : sized.fontSize,
            )
            .merge(own)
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
    return Semantics(
      container: !_CardScope.pressableIn(context),
      child: Text(
        text,
        style: theme.resolvedTypography.body
            .copyWith(
              color: _tone(theme, _CardScope.variantOf(context)).description,
            )
            .merge(_CardScope.styleOf(context)?.descriptionStyle)
            .merge(style),
      ),
    );
  }
}

/// The main content slot of a [RefractionCard], placed below the header.
class RefractionCardContent extends StatelessWidget {
  /// The body content of the card.
  final Widget child;

  /// Padding around the body. When null, it is the card style's `padding`, or
  /// the theme's [RefractionThemeData.cardPadding] (24 pixels), on the left,
  /// right, and bottom — leaving the top tight against [RefractionCardHeader].
  /// One that comes first in its card has it at the top too.
  final EdgeInsetsGeometry? padding;

  /// Creates a [RefractionCardContent].
  const RefractionCardContent({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) => Semantics(
    container: !_CardScope.pressableIn(context),
    child: Padding(
      padding: padding ?? _CardScope.roomOf(context),
      child: child,
    ),
  );
}

/// Bottom region of a [RefractionCard], typically holding action buttons.
///
/// Give it the buttons as [children]: they stand side by side with the card
/// style's `footerGap` between them, and what does not fit goes on to the next
/// line. [mainAxisAlignment] says where they are.
class RefractionCardFooter extends StatelessWidget {
  /// Footer content of your own. One that does not fit in a line gets the width
  /// of the card.
  final Widget child;

  /// What stands in the footer, side by side, in place of [child].
  final List<Widget>? children;

  /// Padding around the footer. When null, it is the card style's `padding`,
  /// or the theme's [RefractionThemeData.cardPadding] (24 pixels), on the left,
  /// right, and bottom. A footer that comes first in its card has it at the top
  /// too.
  final EdgeInsetsGeometry? padding;

  /// Horizontal alignment of the footer row. Defaults to
  /// [MainAxisAlignment.start].
  final MainAxisAlignment mainAxisAlignment;

  /// Creates a [RefractionCardFooter].
  const RefractionCardFooter({
    super.key,
    this.child = const SizedBox.shrink(),
    this.children,
    this.padding,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  static const double _gap = 8;

  Widget _row(BuildContext context, List<Widget> parts) {
    final gap = _CardScope.styleOf(context)?.footerGap ?? _gap;
    final (alignment, spread) = switch (mainAxisAlignment) {
      MainAxisAlignment.start => (WrapAlignment.start, false),
      MainAxisAlignment.end => (WrapAlignment.end, false),
      MainAxisAlignment.center => (WrapAlignment.center, false),
      MainAxisAlignment.spaceBetween => (WrapAlignment.spaceBetween, true),
      MainAxisAlignment.spaceAround => (WrapAlignment.spaceAround, true),
      MainAxisAlignment.spaceEvenly => (WrapAlignment.spaceEvenly, true),
    };
    final row = Wrap(
      spacing: gap,
      runSpacing: gap,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: alignment,
      // Read in the order written, whichever side each one stands on.
      children: [
        for (final (index, part) in parts.indexed)
          Semantics(sortKey: OrdinalSortKey(index.toDouble()), child: part),
      ],
    );
    final ordered = Semantics(
      container: true,
      explicitChildNodes: true,
      child: row,
    );
    return spread ? SizedBox(width: double.infinity, child: ordered) : ordered;
  }

  @override
  Widget build(BuildContext context) {
    final parts = children;
    return Padding(
      padding: padding ?? _CardScope.roomOf(context),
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
        child: parts == null ? AtMostWide(child: child) : _row(context, parts),
      ),
    );
  }
}

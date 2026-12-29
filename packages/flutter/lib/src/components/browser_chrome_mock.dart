import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../internal/breathing.dart';
import '../internal/code_text.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';

/// Recording or live stream status for the browser chrome mock.
enum RefractionBrowserChromeStatus {
  /// Live, in the theme's success color.
  live,

  /// Being recorded, in the theme's destructive color.
  rec,
}

/// The look of a [RefractionBrowserChromeMock].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionBrowserChromeMockStyle
    extends RefractionComponentStyle<RefractionBrowserChromeMockStyle> {
  /// Behind the page.
  final Color? background;

  /// The outline, and the line under the bar.
  final Color? borderColor;

  /// Their width.
  final double? borderWidth;

  /// The corners. The page's follow from them.
  final double? radius;

  /// The shadow under the window.
  final List<BoxShadow>? shadow;

  /// The bar above the page.
  final Color? barBackground;

  /// The room around what is in the bar.
  final EdgeInsets? barPadding;

  /// The size of the three buttons of the window.
  final double? dotSize;

  /// The first of them.
  final Color? closeDotColor;

  /// The second.
  final Color? minimizeDotColor;

  /// The third.
  final Color? zoomDotColor;

  /// The address field.
  final Color? urlBackground;

  /// Its outline.
  final Color? urlBorderColor;

  /// Its corners.
  final double? urlRadius;

  /// Its width, where there is room for it.
  final double? urlWidth;

  /// The text of the address. What it leaves out comes from the theme.
  final TextStyle? urlStyle;

  /// The domain, on top of [urlStyle].
  final TextStyle? domainStyle;

  /// The status. What it leaves out comes from the theme's
  /// [RefractionBadgeStyle].
  final RefractionBadgeStyle? badge;

  /// Corrections for a window with one status, as a [badge] of its own.
  final Map<RefractionBrowserChromeStatus, RefractionBrowserChromeMockStyle>
  statuses;

  /// Creates a style. Everything is optional.
  const RefractionBrowserChromeMockStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.radius,
    this.shadow,
    this.barBackground,
    this.barPadding,
    this.dotSize,
    this.closeDotColor,
    this.minimizeDotColor,
    this.zoomDotColor,
    this.urlBackground,
    this.urlBorderColor,
    this.urlRadius,
    this.urlWidth,
    this.urlStyle,
    this.domainStyle,
    this.badge,
    this.statuses = const {},
  });

  @override
  RefractionBrowserChromeMockStyle merge(
    RefractionBrowserChromeMockStyle? other,
  ) {
    if (other == null) return this;
    return RefractionBrowserChromeMockStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      shadow: shadow ?? other.shadow,
      barBackground: barBackground ?? other.barBackground,
      barPadding: barPadding ?? other.barPadding,
      dotSize: dotSize ?? other.dotSize,
      closeDotColor: closeDotColor ?? other.closeDotColor,
      minimizeDotColor: minimizeDotColor ?? other.minimizeDotColor,
      zoomDotColor: zoomDotColor ?? other.zoomDotColor,
      urlBackground: urlBackground ?? other.urlBackground,
      urlBorderColor: urlBorderColor ?? other.urlBorderColor,
      urlRadius: urlRadius ?? other.urlRadius,
      urlWidth: urlWidth ?? other.urlWidth,
      urlStyle: other.urlStyle?.merge(urlStyle) ?? urlStyle,
      domainStyle: other.domainStyle?.merge(domainStyle) ?? domainStyle,
      badge: badge?.merge(other.badge) ?? other.badge,
      statuses: statuses.isEmpty ? other.statuses : statuses,
    );
  }

  /// This style with what it says for [status] on top.
  RefractionBrowserChromeMockStyle of(RefractionBrowserChromeStatus? status) =>
      statuses[status]?.merge(this) ?? this;
}

/// What comes before the path, the query or the fragment, with its scheme if
/// it has one.
final _origin = RegExp(
  r'^(?:[a-z][a-z\d+.-]*://)?[^/?#]*',
  caseSensitive: false,
);

/// A browser window around a screenshot, a demo or any other content, with an
/// address and, if you want, a status.
///
/// The buttons and the address are only for show; the page inside works as
/// usual.
///
/// Mirrors the `@refraction-ui/browser-chrome-mock` React component.
class RefractionBrowserChromeMock extends StatelessWidget {
  /// The address. Its domain is bold, and a long one is cut at its end.
  final String url;

  /// What is happening in the window. The dot of a recording pulses, and stands
  /// still for someone who asked for less motion.
  final RefractionBrowserChromeStatus? status;

  /// The page in the window. It fills the width, without room of its own.
  final Widget child;

  /// What the window is, for a screen reader. Defaults to 'Browser preview'.
  final String semanticLabel;

  /// The look of this one window. What it leaves out comes from the
  /// [RefractionBrowserChromeMockStyle] of the theme, and then from its tokens.
  final RefractionBrowserChromeMockStyle? style;

  /// Creates a [RefractionBrowserChromeMock].
  const RefractionBrowserChromeMock({
    super.key,
    required this.url,
    this.status,
    required this.child,
    this.semanticLabel = 'Browser preview',
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final themed = theme.componentStyle<RefractionBrowserChromeMockStyle>()?.of(
      status,
    );
    final look = style?.of(status).merge(themed) ?? themed;
    final radius = look?.radius ?? theme.radiusLg;
    final lineWidth = look?.borderWidth ?? theme.lineWidth;
    final lineColor = look?.borderColor ?? colors.border;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Container(
        decoration: BoxDecoration(
          color: look?.background ?? colors.card,
          borderRadius: BorderRadius.circular(radius),
          border: lineWidth > 0
              ? Border.all(color: lineColor, width: lineWidth)
              : null,
          boxShadow: look?.shadow ?? theme.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(math.max(0, radius - lineWidth)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    look?.barPadding ??
                    EdgeInsets.symmetric(
                      horizontal: theme.spacingMd,
                      vertical: theme.spacingSm,
                    ),
                decoration: BoxDecoration(
                  color:
                      look?.barBackground ??
                      colors.muted.withValues(alpha: 0.6),
                  border: lineWidth > 0
                      ? Border(
                          bottom: BorderSide(
                            color: lineColor,
                            width: lineWidth,
                          ),
                        )
                      : null,
                ),
                child: _bar(context, look, lineWidth),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(
    BuildContext context,
    RefractionBrowserChromeMockStyle? look,
    double lineWidth,
  ) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final scaler = MediaQuery.textScalerOf(context);
    final addressStyle = codeText(theme, type.kicker)
        .copyWith(
          fontWeight: FontWeight.w400,
          height: 1.5,
          color: colors.mutedForeground,
        )
        .merge(look?.urlStyle);
    final domainStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: colors.foreground,
    ).merge(look?.domainStyle);
    final domain = _origin.stringMatch(url) ?? '';
    final path = url.substring(domain.length);
    final line =
        scaler.scale(addressStyle.fontSize!) * (addressStyle.height ?? 1.5);
    final dotColors = [
      look?.closeDotColor ?? colors.destructiveText,
      look?.minimizeDotColor ?? colors.warning,
      look?.zoomDotColor ?? colors.success,
    ];
    final dotSize = look?.dotSize ?? 10;

    // The address is in the middle of the window, with a status and without.
    return SizedBox(
      height: line + theme.spacingSm + 2 * lineWidth,
      child: CustomMultiChildLayout(
        delegate: _BarLayout(
          gap: theme.spacingMd,
          addressWidth: look?.urlWidth ?? 384,
          direction: Directionality.of(context),
        ),
        children: [
          LayoutId(
            id: _BarPart.dots,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                for (final color in dotColors)
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
          LayoutId(
            id: _BarPart.address,
            child: Container(
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(horizontal: theme.spacingMd),
              decoration: BoxDecoration(
                color: look?.urlBackground ?? colors.background,
                borderRadius: BorderRadius.circular(
                  look?.urlRadius ?? theme.radiusSm,
                ),
                border: lineWidth > 0
                    ? Border.all(
                        color: look?.urlBorderColor ?? colors.border,
                        width: lineWidth,
                      )
                    : null,
              ),
              child: RichText(
                textAlign: TextAlign.center,
                textScaler: scaler,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: addressStyle,
                  children: [
                    TextSpan(text: domain, style: domainStyle),
                    if (path.isNotEmpty) TextSpan(text: path),
                  ],
                ),
              ),
            ),
          ),
          if (status case final status?)
            LayoutId(
              id: _BarPart.status,
              child: _status(context, look, status),
            ),
        ],
      ),
    );
  }

  Widget _status(
    BuildContext context,
    RefractionBrowserChromeMockStyle? look,
    RefractionBrowserChromeStatus status,
  ) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final isRec = status == RefractionBrowserChromeStatus.rec;
    final (fill, text) = isRec
        ? (colors.destructiveText, colors.destructiveText)
        : (colors.success, colors.successText);
    final own = RefractionBadgeStyle(
      // Over the page's colour rather than the bar's, which is too close to the
      // text in a dark theme.
      background: Color.alphaBlend(
        fill.withValues(alpha: 0.08),
        colors.background,
      ),
      foreground: text,
      padding: EdgeInsets.symmetric(horizontal: theme.spacingSm, vertical: 2),
      borderWidth: 0,
      textStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.275,
      ),
    );

    return RefractionBadge(
      size: RefractionBadgeSize.sm,
      style: look?.badge?.merge(own) ?? own,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (isRec)
            Breathing(
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: look?.badge?.foreground ?? text,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          Text(status.name.toUpperCase(), semanticsLabel: status.name),
        ],
      ),
    );
  }
}

enum _BarPart { dots, address, status }

/// The dots, the address and the status in a row, as a grid of three columns
/// lays them: the two ends are as wide as each other while there is room, so
/// that the address is in the middle of the window.
class _BarLayout extends MultiChildLayoutDelegate {
  _BarLayout({
    required this.gap,
    required this.addressWidth,
    required this.direction,
  });

  final double gap;
  final double addressWidth;
  final TextDirection direction;

  @override
  void performLayout(Size size) {
    Size end(_BarPart part) => hasChild(part)
        ? layoutChild(part, BoxConstraints.loose(size))
        : Size.zero;
    final dots = end(_BarPart.dots);
    final status = end(_BarPart.status);
    final width = math.max(
      0.0,
      math.min(addressWidth, size.width - 2 * gap - dots.width - status.width),
    );
    final address = layoutChild(
      _BarPart.address,
      BoxConstraints.tightFor(width: width).copyWith(maxHeight: size.height),
    );
    final rest = size.width - 2 * gap - width;
    final first = math.max(dots.width, math.min(rest / 2, rest - status.width));

    void place(_BarPart part, double start, Size child) {
      if (!hasChild(part)) return;
      final left = direction == TextDirection.ltr
          ? start
          : size.width - start - child.width;
      positionChild(part, Offset(left, (size.height - child.height) / 2));
    }

    place(_BarPart.dots, 0, dots);
    place(_BarPart.address, first + gap, address);
    place(_BarPart.status, size.width - status.width, status);
  }

  @override
  bool shouldRelayout(_BarLayout old) =>
      gap != old.gap ||
      addressWidth != old.addressWidth ||
      direction != old.direction;
}

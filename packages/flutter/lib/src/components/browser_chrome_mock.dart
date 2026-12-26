import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import '../internal/code_text.dart';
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

  /// The three buttons, from the first to the last.
  final List<Color>? dotColors;

  /// The address field.
  final Color? addressBackground;

  /// Its outline.
  final Color? addressBorderColor;

  /// Its corners.
  final double? addressRadius;

  /// Its width, where there is room for it.
  final double? addressWidth;

  /// The text of the address. What it leaves out comes from the theme.
  final TextStyle? addressStyle;

  /// The domain, on top of [addressStyle].
  final TextStyle? domainStyle;

  /// The status. What it leaves out comes from the theme's
  /// [RefractionBadgeStyle].
  final RefractionBadgeStyle? badge;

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
    this.dotColors,
    this.addressBackground,
    this.addressBorderColor,
    this.addressRadius,
    this.addressWidth,
    this.addressStyle,
    this.domainStyle,
    this.badge,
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
      dotColors: dotColors ?? other.dotColors,
      addressBackground: addressBackground ?? other.addressBackground,
      addressBorderColor: addressBorderColor ?? other.addressBorderColor,
      addressRadius: addressRadius ?? other.addressRadius,
      addressWidth: addressWidth ?? other.addressWidth,
      addressStyle: other.addressStyle?.merge(addressStyle) ?? addressStyle,
      domainStyle: other.domainStyle?.merge(domainStyle) ?? domainStyle,
      badge: badge?.merge(other.badge) ?? other.badge,
    );
  }
}

/// What comes before the path, the query or the fragment, with its scheme if
/// it has one.
final _origin = RegExp(
  r'^(?:[a-z][a-z\d+.-]*://)?[^/?#]*',
  caseSensitive: false,
);

/// RefractionBrowserChromeMock — a decorative browser window frame.
///
/// Renders a mock browser chrome with traffic-light dots, a monospace URL bar
/// (bold domain + normal path), an optional status badge, and a content area.
///
/// Mirrors the react-browser-chrome-mock / astro-browser-chrome-mock equivalents.
class RefractionBrowserChromeMock extends StatelessWidget {
  /// URL to display in the address bar. Bold domain + normal path.
  final String url;

  /// Optional status badge shown in the chrome bar.
  final RefractionBrowserChromeStatus? status;

  /// Content to display inside the browser viewport.
  final Widget child;

  /// The look of this one window. What it leaves out comes from the
  /// [RefractionBrowserChromeMockStyle] of the theme, and then from its tokens.
  final RefractionBrowserChromeMockStyle? style;

  /// Creates a [RefractionBrowserChromeMock].
  const RefractionBrowserChromeMock({
    super.key,
    required this.url,
    this.status,
    required this.child,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final look =
        RefractionComponentStyle.resolve<RefractionBrowserChromeMockStyle>(
          context,
          style,
        );
    final radius = look?.radius ?? theme.radiusLg;
    final lineWidth = look?.borderWidth ?? theme.borderWidth;
    final lineColor = look?.borderColor ?? colors.border;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Browser frame for $url',
      child: Container(
        decoration: BoxDecoration(
          color: look?.background ?? colors.card,
          borderRadius: BorderRadius.circular(radius),
          border: lineWidth > 0
              ? Border.all(color: lineColor, width: lineWidth)
              : null,
          boxShadow: look?.shadow ?? theme.elevationSm,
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
        .merge(look?.addressStyle);
    final domainStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: colors.foreground,
    ).merge(look?.domainStyle);
    final domain = _origin.stringMatch(url) ?? '';
    final path = url.substring(domain.length);
    final line =
        scaler.scale(addressStyle.fontSize!) * (addressStyle.height ?? 1.5);
    final dotColors =
        look?.dotColors ??
        [colors.destructiveText, colors.warning, colors.success];
    final dotSize = look?.dotSize ?? 10;

    // The address is in the middle of the window, with a status and without.
    return SizedBox(
      height: line + theme.spacingSm + 2 * lineWidth,
      child: NavigationToolbar(
        middleSpacing: theme.spacingMd,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            for (final color in dotColors)
              Container(
                width: dotSize,
                height: dotSize,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
          ],
        ),
        // The label of the whole window says it already.
        middle: ExcludeSemantics(
          child: Container(
            width: look?.addressWidth ?? 384,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: theme.spacingMd),
            decoration: BoxDecoration(
              color: look?.addressBackground ?? colors.background,
              borderRadius: BorderRadius.circular(
                look?.addressRadius ?? theme.radiusMd,
              ),
              border: lineWidth > 0
                  ? Border.all(
                      color: look?.addressBorderColor ?? colors.border,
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
        trailing: switch (status) {
          null => null,
          final status => _status(context, look, status),
        },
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
        ? (colors.destructive, colors.destructiveText)
        : (colors.success, colors.successText);
    final own = RefractionBadgeStyle(
      // Over the page's colour rather than the bar's, which is too close to the
      // text in a dark theme.
      background: Color.alphaBlend(
        fill.withValues(alpha: 0.08),
        colors.background,
      ),
      foreground: text,
      padding: EdgeInsets.symmetric(horizontal: theme.spacingSm, vertical: 1),
      textStyle: TextStyle(
        fontSize: theme.resolvedTypography.kicker.fontSize,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    );

    return RefractionBadge(
      style: look?.badge?.merge(own) ?? own,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (isRec)
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: look?.badge?.foreground ?? text,
                shape: BoxShape.circle,
              ),
            ),
          Text(status.name.toUpperCase()),
        ],
      ),
    );
  }
}

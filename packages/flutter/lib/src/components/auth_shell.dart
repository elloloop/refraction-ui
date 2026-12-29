import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/card_surface.dart';
import '../internal/shell_look.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionAuthShell] and its card. What a field leaves out
/// comes from the theme's tokens.
class RefractionAuthShellStyle
    extends RefractionComponentStyle<RefractionAuthShellStyle> {
  /// The fill behind the card.
  final Color? background;

  /// The least room between the card and the edge of the window.
  final double? gutter;

  /// The fill of the card.
  final Color? cardBackground;

  /// The text of the card.
  final Color? cardForeground;

  /// The outline of the card.
  final Color? cardBorderColor;

  /// The width of that outline.
  final double? borderWidth;

  /// The corners of the card.
  final BorderRadius? cardBorderRadius;

  /// The room inside the card.
  final double? cardPadding;

  /// The shadow of the card.
  final List<BoxShadow>? cardShadow;

  /// Creates a style. Everything is optional.
  const RefractionAuthShellStyle({
    this.background,
    this.gutter,
    this.cardBackground,
    this.cardForeground,
    this.cardBorderColor,
    this.borderWidth,
    this.cardBorderRadius,
    this.cardPadding,
    this.cardShadow,
  });

  @override
  RefractionAuthShellStyle merge(RefractionAuthShellStyle? other) {
    if (other == null) return this;
    return RefractionAuthShellStyle(
      background: background ?? other.background,
      gutter: gutter ?? other.gutter,
      cardBackground: cardBackground ?? other.cardBackground,
      cardForeground: cardForeground ?? other.cardForeground,
      cardBorderColor: cardBorderColor ?? other.cardBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      cardBorderRadius: cardBorderRadius ?? other.cardBorderRadius,
      cardPadding: cardPadding ?? other.cardPadding,
      cardShadow: cardShadow ?? other.cardShadow,
    );
  }
}

/// How wide the card of a [RefractionAuthShell] gets.
enum RefractionAuthShellMaxWidth {
  /// 320 pixels.
  xs(320),

  /// 384 pixels.
  sm(384),

  /// 448 pixels.
  md(448);

  const RefractionAuthShellMaxWidth(this.width);

  /// The width in logical pixels.
  final double width;
}

/// Where the card of a [RefractionAuthShell] stands.
enum RefractionAuthShellPosition {
  /// In the middle.
  center,

  /// At the side where a line of text starts, with more room beside it in a
  /// wider window. In right-to-left text that is the right.
  left,
}

/// An empty page with a card on it, for signing in, signing up or a new
/// password.
///
/// It fills the room it is given, and scrolls where the card is higher.
///
/// ```dart
/// RefractionAuthShell(
///   semanticLabel: 'Sign in',
///   child: RefractionAuthShellCard(child: SignInForm()),
/// )
/// ```
///
/// See also:
///
///  * [RefractionAppShell], for the app behind it.
class RefractionAuthShell extends StatelessWidget {
  /// The [RefractionAuthShellCard], and what else is on the page.
  final Widget child;

  /// The greatest width of the card.
  final RefractionAuthShellMaxWidth maxWidth;

  /// Where the card stands.
  final RefractionAuthShellPosition position;

  /// Whether the page has a fill of its own, a little off the card.
  final bool showBackground;

  /// What a screen reader calls the page.
  final String semanticLabel;

  /// The look of this one page. What it leaves out comes from the
  /// [RefractionAuthShellStyle] of the theme, and then from its tokens.
  final RefractionAuthShellStyle? style;

  /// Creates a page to sign in.
  const RefractionAuthShell({
    super.key,
    required this.child,
    this.maxWidth = RefractionAuthShellMaxWidth.sm,
    this.position = RefractionAuthShellPosition.center,
    this.showBackground = true,
    this.semanticLabel = 'Authentication',
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final gutter = style?.gutter ?? theme.spacingLg;
    final atStart = position == RefractionAuthShellPosition.left;
    final page = LayoutBuilder(
      builder: (context, constraints) {
        final start = switch (constraints.maxWidth) {
          >= 1024 when atStart => 96.0,
          >= 640 when atStart => 64.0,
          _ => gutter,
        };
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth,
              minHeight: constraints.maxHeight.isFinite
                  ? constraints.maxHeight
                  : 0,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                start,
                gutter,
                gutter,
                gutter,
              ),
              child: Align(
                heightFactor: 1,
                alignment: atStart
                    ? AlignmentDirectional.centerStart
                    : Alignment.center,
                child: child,
              ),
            ),
          ),
        );
      },
    );
    return Semantics(
      role: SemanticsRole.main,
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Material(
        type: showBackground ? MaterialType.canvas : MaterialType.transparency,
        color: showBackground ? style?.background ?? theme.colors.muted : null,
        child: _AuthScope(
          maxWidth: maxWidth.width,
          style: style,
          text: shellText(context, theme, theme.colors.cardForeground),
          child: SafeArea(child: page),
        ),
      ),
    );
  }
}

/// Tells the card how wide it gets and how it looks.
class _AuthScope extends InheritedWidget {
  final double maxWidth;
  final RefractionAuthShellStyle? style;

  /// The text of the page, as it is around the shell.
  final TextStyle text;

  const _AuthScope({
    required this.maxWidth,
    required this.style,
    required this.text,
    required super.child,
  });

  @override
  bool updateShouldNotify(_AuthScope oldWidget) =>
      maxWidth != oldWidget.maxWidth ||
      style != oldWidget.style ||
      text != oldWidget.text;
}

/// The card on a [RefractionAuthShell], which holds the form.
class RefractionAuthShellCard extends StatelessWidget {
  /// The form.
  final Widget child;

  /// Creates the card of a page to sign in.
  const RefractionAuthShellCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final scope = context.dependOnInheritedWidgetOfExactType<_AuthScope>();
    assert(scope != null, 'The card goes in a RefractionAuthShell.');
    final _AuthScope(:maxWidth, :style, :text) = scope!;
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxWidth: maxWidth),
      decoration: cardSurface(
        theme,
        background: style?.cardBackground,
        borderColor: style?.cardBorderColor,
        borderWidth: style?.borderWidth ?? theme.lineWidth,
        borderRadius: style?.cardBorderRadius,
        shadow: style?.cardShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        textStyle: text.copyWith(
          color: style?.cardForeground ?? theme.colors.cardForeground,
        ),
        child: Padding(
          padding: EdgeInsets.all(style?.cardPadding ?? theme.cardPadding),
          child: child,
        ),
      ),
    );
  }
}

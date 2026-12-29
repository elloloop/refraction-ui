import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/even_grid.dart';
import '../internal/shell_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionPageShell] and its parts. What a field leaves out
/// comes from the theme's tokens.
class RefractionPageShellStyle
    extends RefractionComponentStyle<RefractionPageShellStyle> {
  /// The fill of the bar on top.
  final Color? navBackground;

  /// The line below that bar.
  final Color? navBorderColor;

  /// The room above and below what is in a section, and in the footer.
  final double? sectionPaddingY;

  /// The fill of a muted section.
  final Color? sectionMutedBackground;

  /// The fill of a primary section.
  final Color? sectionPrimaryBackground;

  /// The text of a primary section.
  final Color? sectionPrimaryForeground;

  /// The fill of the footer.
  final Color? footerBackground;

  /// The line above the footer.
  final Color? footerBorderColor;

  /// The room between the columns of the footer, and between its rows.
  final double? footerGap;

  /// The width of both lines.
  final double? borderWidth;

  /// The room left and right of every part, on a phone.
  final double? gutter;

  /// The same where the page is at least 640 wide.
  final double? gutterSm;

  /// The same where the page is at least 1024 wide.
  final double? gutterLg;

  /// Creates a style. Everything is optional.
  const RefractionPageShellStyle({
    this.navBackground,
    this.navBorderColor,
    this.sectionPaddingY,
    this.sectionMutedBackground,
    this.sectionPrimaryBackground,
    this.sectionPrimaryForeground,
    this.footerBackground,
    this.footerBorderColor,
    this.footerGap,
    this.borderWidth,
    this.gutter,
    this.gutterSm,
    this.gutterLg,
  });

  @override
  RefractionPageShellStyle merge(RefractionPageShellStyle? other) {
    if (other == null) return this;
    return RefractionPageShellStyle(
      navBackground: navBackground ?? other.navBackground,
      navBorderColor: navBorderColor ?? other.navBorderColor,
      sectionPaddingY: sectionPaddingY ?? other.sectionPaddingY,
      sectionMutedBackground:
          sectionMutedBackground ?? other.sectionMutedBackground,
      sectionPrimaryBackground:
          sectionPrimaryBackground ?? other.sectionPrimaryBackground,
      sectionPrimaryForeground:
          sectionPrimaryForeground ?? other.sectionPrimaryForeground,
      footerBackground: footerBackground ?? other.footerBackground,
      footerBorderColor: footerBorderColor ?? other.footerBorderColor,
      footerGap: footerGap ?? other.footerGap,
      borderWidth: borderWidth ?? other.borderWidth,
      gutter: gutter ?? other.gutter,
      gutterSm: gutterSm ?? other.gutterSm,
      gutterLg: gutterLg ?? other.gutterLg,
    );
  }
}

/// A page of sections below each other, such as the first page of a site: a bar
/// on top, sections that share one width, and a footer. The page scrolls.
///
/// ```dart
/// RefractionPageShell(
///   nav: const RefractionPageShellNav(child: Text('Acme')),
///   footer: const RefractionPageShellFooter(
///     children: [Text('Product'), Text('Company')],
///   ),
///   children: const [
///     RefractionPageShellSection(child: Text('A page for everybody')),
///     RefractionPageShellSection(
///       background: RefractionPageSectionBackground.muted,
///       child: Text('What it does'),
///     ),
///   ],
/// )
/// ```
///
/// See also:
///
///  * [RefractionAppShell], for an app with a sidebar.
///  * [RefractionAuthShell], for a page to sign in.
class RefractionPageShell extends StatelessWidget {
  /// The bar on top: a [RefractionPageShellNav], or a [RefractionNavbar].
  final Widget? nav;

  /// The sections, from top to bottom.
  final List<Widget> children;

  /// The end of the page: a [RefractionPageShellFooter], or a
  /// [RefractionFooter].
  final Widget? footer;

  /// The greatest width of a section and of the footer's columns.
  final double maxWidth;

  /// The height of a [RefractionPageShellNav].
  final double navHeight;

  /// Whether that bar has neither a fill nor a line, for a page that begins
  /// with a picture.
  final bool navTransparent;

  /// Whether [nav] stays on top while the page scrolls below it.
  final bool navSticky;

  /// How many columns a [RefractionPageShellFooter] has where there is room.
  final int footerColumns;

  /// Scrolls the page.
  final ScrollController? controller;

  /// The look of this one page. What it leaves out comes from the
  /// [RefractionPageShellStyle] of the theme, and then from its tokens.
  final RefractionPageShellStyle? style;

  /// Creates a page of sections.
  const RefractionPageShell({
    super.key,
    this.nav,
    required this.children,
    this.footer,
    this.maxWidth = 1280,
    this.navHeight = 64,
    this.navTransparent = false,
    this.navSticky = true,
    this.footerColumns = 4,
    this.controller,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final nav = this.nav;
    final theme = context.refractionTheme;
    final text = shellText(context, theme, theme.colors.foreground);
    return LayoutBuilder(
      builder: (context, constraints) => _PageScope(
        page: this,
        text: text,
        width: constraints.maxWidth,
        style: RefractionComponentStyle.resolve(context, style),
        child: CustomScrollView(
          controller: controller,
          slivers: [
            if (nav != null)
              navSticky
                  ? PinnedHeaderSliver(child: nav)
                  : SliverToBoxAdapter(child: nav),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [...children, ?footer],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tells the parts of a page how wide it is and how it looks.
class _PageScope extends InheritedWidget {
  final RefractionPageShell page;
  final double width;
  final RefractionPageShellStyle? style;

  /// The text of the page, as it is around the shell.
  final TextStyle text;

  const _PageScope({
    required this.page,
    required this.text,
    required this.width,
    required this.style,
    required super.child,
  });

  static _PageScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_PageScope>();
    assert(scope != null, 'The parts of a page go in a RefractionPageShell.');
    return scope!;
  }

  double gutter(BuildContext context) => shellGutter(
    width,
    context.refractionTheme,
    gutter: style?.gutter,
    gutterSm: style?.gutterSm,
    gutterLg: style?.gutterLg,
  );

  @override
  bool updateShouldNotify(_PageScope oldWidget) =>
      page != oldWidget.page ||
      text != oldWidget.text ||
      width != oldWidget.width ||
      style != oldWidget.style;
}

/// The bar on top of a [RefractionPageShell].
class RefractionPageShellNav extends StatelessWidget {
  /// What stands in the bar.
  final Widget child;

  /// What a screen reader calls the bar.
  final String semanticLabel;

  /// Creates the bar on top of a page.
  const RefractionPageShellNav({
    super.key,
    required this.child,
    this.semanticLabel = 'Main navigation',
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final scope = _PageScope.of(context);
    final _PageScope(:page, :style) = scope;
    final line = page.navTransparent
        ? BorderSide.none
        : shellLine(
            theme,
            color: style?.navBorderColor,
            width: style?.borderWidth,
          );
    return Semantics(
      role: SemanticsRole.navigation,
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Material(
        type: page.navTransparent
            ? MaterialType.transparency
            : MaterialType.canvas,
        color: page.navTransparent
            ? null
            : style?.navBackground ?? theme.colors.background,
        child: Container(
          decoration: BoxDecoration(border: Border(bottom: line)),
          child: SafeArea(
            bottom: false,
            child: Container(
              constraints: BoxConstraints(
                // The line below is part of the height.
                minHeight: math.max(0, page.navHeight - line.width),
              ),
              padding: EdgeInsets.symmetric(horizontal: scope.gutter(context)),
              alignment: AlignmentDirectional.centerStart,
              child: DefaultTextStyle.merge(style: scope.text, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// The fill of a [RefractionPageShellSection].
enum RefractionPageSectionBackground {
  /// That of the page.
  normal,

  /// A little off the page.
  muted,

  /// The theme's primary colour, with the text that is readable on it.
  primary,

  /// None, over whatever lies behind.
  none,
}

/// A part of a [RefractionPageShell], with the same width and the same room
/// around it as every other.
class RefractionPageShellSection extends StatelessWidget {
  /// What is in the section.
  final Widget child;

  /// Whether the section reaches from edge to edge.
  final bool fullWidth;

  /// Another greatest width than that of the page.
  final double? maxWidth;

  /// Whether there is room left and right of [child].
  final bool padding;

  /// The fill.
  final RefractionPageSectionBackground background;

  /// Creates a part of a page.
  const RefractionPageShellSection({
    super.key,
    required this.child,
    this.fullWidth = false,
    this.maxWidth,
    this.padding = true,
    this.background = RefractionPageSectionBackground.normal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final scope = _PageScope.of(context);
    final _PageScope(:page, :style) = scope;
    final primary = background == RefractionPageSectionBackground.primary;
    final fill = switch (background) {
      RefractionPageSectionBackground.muted =>
        style?.sectionMutedBackground ?? theme.colors.muted,
      RefractionPageSectionBackground.primary =>
        style?.sectionPrimaryBackground ?? theme.colors.primary,
      RefractionPageSectionBackground.normal ||
      RefractionPageSectionBackground.none => null,
    };
    final foreground = primary
        ? style?.sectionPrimaryForeground ?? theme.colors.primaryForeground
        : theme.colors.foreground;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: fullWidth ? double.infinity : maxWidth ?? page.maxWidth,
        ),
        child: Container(
          width: double.infinity,
          color: fill,
          padding: EdgeInsets.symmetric(
            vertical: style?.sectionPaddingY ?? _sectionPaddingY,
            horizontal: padding ? scope.gutter(context) : 0,
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: primary ? foreground : null),
            child: DefaultTextStyle.merge(
              style: scope.text.copyWith(color: foreground),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

const double _sectionPaddingY = 48;

/// The end of a [RefractionPageShell]: columns of links on a fill of their own.
/// A page narrower than 768 has two beside each other at most.
///
/// See also:
///
///  * [RefractionFooter], which draws the links and a last row too.
class RefractionPageShellFooter extends StatelessWidget {
  /// The columns, one after the other.
  final List<Widget> children;

  /// How many stand beside each other. Without it that is
  /// [RefractionPageShell.footerColumns].
  final int? columns;

  /// Creates the end of a page.
  const RefractionPageShellFooter({
    super.key,
    required this.children,
    this.columns,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final scope = _PageScope.of(context);
    final _PageScope(:page, :style, :width) = scope;
    final columns = this.columns ?? page.footerColumns;
    final gap = style?.footerGap ?? 2 * theme.spacingLg;
    return Semantics(
      role: SemanticsRole.contentInfo,
      container: true,
      explicitChildNodes: true,
      child: Container(
        decoration: BoxDecoration(
          color: style?.footerBackground ?? theme.colors.muted,
          border: Border(
            top: shellLine(
              theme,
              color: style?.footerBorderColor,
              width: style?.borderWidth,
            ),
          ),
        ),
        padding: EdgeInsets.symmetric(
          vertical: style?.sectionPaddingY ?? _sectionPaddingY,
          horizontal: scope.gutter(context),
        ),
        child: SafeArea(
          top: false,
          left: false,
          right: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: page.maxWidth),
              child: DefaultTextStyle.merge(
                style: scope.text,
                child: EvenGrid(
                  columns: width < 768 ? math.min(2, columns) : columns,
                  minWidth: 0,
                  columnGap: gap,
                  rowGap: gap,
                  sameHeight: false,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/dropdown_menu.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'theme_measures.dart';

/// What every menu of the package is drawn with: dropdown and context menu,
/// command palettes, and the lists of a select. One place, so that they cannot
/// drift apart.
class MenuLook {
  /// The look in [context]: [own] first, then the style of the menu around it,
  /// the theme's, and the tokens.
  factory MenuLook.of(BuildContext context, [RefractionMenuStyle? own]) {
    final around = context
        .dependOnInheritedWidgetOfExactType<MenuStyleScope>()
        ?.style;
    return MenuLook._(
      context.refractionTheme,
      RefractionComponentStyle.resolve(context, own?.merge(around) ?? around),
      touch: switch (Theme.of(context).platform) {
        TargetPlatform.android || TargetPlatform.iOS => true,
        _ => false,
      },
    );
  }

  const MenuLook._(this.theme, this.style, {required this.touch});

  final RefractionThemeData theme;
  final RefractionMenuStyle? style;

  /// Whether a finger chooses the rows, which then need more height.
  final bool touch;

  Color get background => style?.background ?? theme.colors.popover;
  Color get foreground => style?.foreground ?? theme.colors.popoverForeground;
  Color get borderColor => style?.borderColor ?? theme.colors.border;

  /// A menu lies on top of other things, so it has an edge in a theme whose
  /// cards have none.
  double get borderWidth => style?.borderWidth ?? theme.lineWidth;
  BorderRadius get borderRadius =>
      style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
  List<BoxShadow>? get shadow => style?.shadow ?? theme.dropdownShadow;

  /// The least width of a menu.
  double get width => style?.width ?? 160;

  /// The room between the edge and the rows.
  EdgeInsets get padding => style?.padding ?? EdgeInsets.all(theme.spacingXs);

  double get itemHeight =>
      style?.itemHeight ??
      (touch ? theme.controlHeightLg : theme.controlHeightSm);
  EdgeInsets get itemPadding =>
      style?.itemPadding ??
      EdgeInsets.symmetric(
        horizontal: theme.spacingSm,
        vertical: theme.spacingXs,
      );
  double get itemGap => style?.itemGap ?? theme.spacingSm;

  /// The corners of a row: those of the surface less the room between them,
  /// so that the two curves share a centre.
  BorderRadius get itemBorderRadius =>
      style?.itemBorderRadius ??
      borderRadius - BorderRadius.circular(padding.left);
  TextStyle get itemTextStyle =>
      theme.resolvedTypography.body.merge(style?.itemTextStyle);

  Color get activeBackground => style?.activeBackground ?? theme.colors.accent;
  Color get activeForeground =>
      style?.activeForeground ?? theme.colors.accentForeground;
  Color get destructive {
    if (style?.destructiveColor case final color?) return color;
    // The theme's is made for the page; it must also be read on its own tint.
    return ColorMath.readableOn(
      theme.colors.destructiveText,
      [background, Color.alphaBlend(destructiveTint, background)],
      // A little to spare for what a screen rounds off.
      minimum: ColorMath.textContrast + 0.1,
    );
  }

  /// Behind the active row when choosing it destroys something.
  Color get destructiveTint =>
      style?.destructiveActiveBackground ??
      (style?.destructiveColor ?? theme.colors.destructiveText).withValues(
        alpha: 0.08,
      );
  double get disabledOpacity => style?.disabledOpacity ?? theme.disabledOpacity;
  Color get ringColor => style?.focusRingColor ?? theme.colors.ring;

  Color get iconColor => style?.iconColor ?? theme.colors.mutedForeground;
  double get iconSize => style?.iconSize ?? 16;

  /// The check or the dot of a chosen row. Without one it has the color of the
  /// row's text.
  Color? get indicatorColor => style?.indicatorColor;

  /// The letters of a row that match a search. A fill would be a second one
  /// beside the active row's, so they are only heavier.
  TextStyle matchStyle({required bool active}) => TextStyle(
    color: active ? activeForeground : foreground,
    backgroundColor: Colors.transparent,
    fontWeight: FontWeight.w600,
  ).merge(style?.matchStyle);

  TextStyle get labelStyle => theme.resolvedTypography.caption
      .copyWith(
        color: theme.colors.mutedForeground,
        fontWeight: FontWeight.w500,
      )
      .merge(style?.labelStyle);
  TextStyle get shortcutStyle => theme.resolvedTypography.caption
      .copyWith(color: theme.colors.mutedForeground)
      .merge(style?.shortcutStyle);
  Color get separatorColor => style?.separatorColor ?? theme.colors.border;

  /// How far a row is from the outside of a surface that has no room of its
  /// own at the sides, as the one of a [MenuAnchor].
  double get rowInset => padding.left + borderWidth;

  BorderSide get _side => _sideOf(borderWidth);

  BorderSide _sideOf(double width) => width == 0
      ? BorderSide.none
      : BorderSide(color: borderColor, width: width);

  /// The surface, for a box in the layout. The one of a [MenuAnchor] is
  /// [menuStyle]. An [edge] and a [shade] of its own take the place of the
  /// menu's.
  BoxDecoration surface({
    bool lifted = true,
    double? edge,
    List<BoxShadow>? shade,
  }) {
    final width = edge ?? borderWidth;
    return BoxDecoration(
      color: background,
      borderRadius: borderRadius,
      border: width == 0 ? null : Border.fromBorderSide(_sideOf(width)),
      boxShadow: shade ?? (lifted ? shadow : null),
    );
  }

  /// The surface of a [MenuAnchor], at least [width] wide. The anchor must not
  /// clip, or the shadow goes.
  MenuStyle menuStyle(double width, {AlignmentGeometry? alignment}) =>
      MenuStyle(
        alignment: alignment,
        backgroundColor: WidgetStatePropertyAll(background),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        // A theme without shadows of its own still lifts a menu.
        elevation: WidgetStatePropertyAll(shadow == null ? 4 : 0),
        shape: WidgetStatePropertyAll(
          _SurfaceShape(
            borderRadius: borderRadius,
            side: _side,
            shadow: shadow ?? const [],
          ),
        ),
        // The rows bring the room at the sides, so that a separator has none.
        padding: WidgetStatePropertyAll(
          EdgeInsets.only(
            top: padding.top + borderWidth,
            bottom: padding.bottom + borderWidth,
          ),
        ),
        minimumSize: WidgetStatePropertyAll(Size(width, 0)),
        visualDensity: VisualDensity.standard,
      );
}

/// Hands the style of one menu to its rows and submenus.
class MenuStyleScope extends InheritedWidget {
  const MenuStyleScope({super.key, required this.style, required super.child});

  final RefractionMenuStyle? style;

  @override
  bool updateShouldNotify(MenuStyleScope oldWidget) => style != oldWidget.style;
}

/// One row of a menu or a list of choices, drawn but not wired.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.child,
    this.icon,
    this.shortcut,
    this.trailing,
    this.active = false,
    this.showFocus = false,
    this.disabled = false,
    this.destructive = false,
    this.inset = 0,
  });

  /// The label.
  final Widget child;

  /// Before the label. An empty box keeps its place in a menu whose other rows
  /// have one.
  final Widget? icon;

  /// The keys that do the same, as text.
  final String? shortcut;

  /// At the very end, such as the arrow of a submenu.
  final Widget? trailing;

  /// Whether it is the one row that the pointer or the keyboard is on.
  final bool active;

  /// Whether to ring it for the keyboard.
  final bool showFocus;
  final bool disabled;
  final bool destructive;

  /// The room left and right of the filled part.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context);
    final ink = destructive
        ? look.destructive
        : active
        ? look.activeForeground
        : look.foreground;
    final fill = destructive ? look.destructiveTint : look.activeBackground;
    final Widget row = Container(
      margin: EdgeInsets.symmetric(horizontal: inset),
      padding: look.itemPadding,
      constraints: BoxConstraints(minHeight: look.itemHeight),
      decoration: BoxDecoration(
        color: active ? fill : null,
        borderRadius: look.itemBorderRadius,
      ),
      foregroundDecoration: showFocus
          ? BoxDecoration(
              borderRadius: look.itemBorderRadius,
              border: Border.all(
                color: look.ringColor,
                width: look.theme.focusRingWidth,
              ),
            )
          : null,
      child: IconTheme.merge(
        data: IconThemeData(
          size: look.iconSize,
          color: active || destructive ? ink : look.iconColor,
        ),
        child: DefaultTextStyle.merge(
          style: look.itemTextStyle.copyWith(color: ink),
          child: Row(
            spacing: look.itemGap,
            children: [
              if (icon case final icon?)
                SizedBox.square(
                  dimension: look.iconSize,
                  child: Center(child: icon),
                ),
              Expanded(child: child),
              if (shortcut case final shortcut?)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: look.theme.spacingLg,
                  ),
                  child: Text(
                    shortcut,
                    style: active
                        ? look.shortcutStyle.copyWith(color: ink)
                        : look.shortcutStyle,
                  ),
                ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
    return disabled ? Opacity(opacity: look.disabledOpacity, child: row) : row;
  }
}

/// The heading of a group of rows.
class MenuHeading extends StatelessWidget {
  const MenuHeading(
    this.label, {
    super.key,
    this.inset = 0,
    this.indented = false,
  });

  final String label;

  /// The same as the rows'.
  final double inset;

  /// Whether it starts where the label of a row with an icon does.
  final bool indented;

  /// The room around the text.
  static EdgeInsets room(MenuLook look) => EdgeInsets.fromLTRB(
    look.itemPadding.left,
    look.theme.spacingSm * 0.75,
    look.itemPadding.right,
    look.theme.spacingSm * 0.75,
  );

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset)
          .add(room(look))
          .add(
            EdgeInsetsDirectional.only(
              start: indented ? look.iconSize + look.itemGap : 0,
            ),
          ),
      child: Semantics(
        header: true,
        child: Text(label, style: look.labelStyle),
      ),
    );
  }
}

/// The check or the dot of a chosen row, in the place of its icon.
class MenuIndicator extends StatelessWidget {
  const MenuIndicator(this.icon, {super.key, this.size});

  final IconData icon;

  /// The size. By default it is that of the icons.
  final double? size;

  @override
  Widget build(BuildContext context) => Icon(
    icon,
    size: size,
    color:
        MenuLook.of(context).indicatorColor ??
        DefaultTextStyle.of(context).style.color,
  );
}

/// The line between groups.
class MenuSeparator extends StatelessWidget {
  const MenuSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context);
    return Padding(
      padding: EdgeInsets.only(
        top: look.padding.top,
        bottom: look.padding.bottom,
      ),
      child: Divider(height: 1, thickness: 1, color: look.separatorColor),
    );
  }
}

/// What a list says when nothing in it matches.
class MenuEmpty extends StatelessWidget {
  const MenuEmpty(
    this.message, {
    super.key,
    this.color,
    this.leading,
    this.top,
    this.bottom,
  });

  final String message;

  /// The color of the text. It is that of muted text by default.
  final Color? color;

  /// Before the message, such as a sign that something is on its way.
  final Widget? leading;

  /// The room above and below, where it stands next to rows. Alone it has more.
  final double? top;
  final double? bottom;

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context);
    final words = Text(
      message,
      textAlign: TextAlign.center,
      style: look.itemTextStyle.copyWith(
        color: color ?? look.theme.colors.mutedForeground,
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        look.padding.left + look.itemPadding.left,
        top ?? look.theme.spacingXl,
        look.padding.right + look.itemPadding.right,
        bottom ?? look.theme.spacingXl,
      ),
      child: leading == null
          ? words
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: look.itemGap,
              children: [
                ?leading,
                Flexible(child: words),
              ],
            ),
    );
  }
}

/// A [MenuRow] that works inside a [MenuAnchor]: an action, or with [submenu]
/// the way into another menu.
class MenuButtonRow extends StatefulWidget {
  const MenuButtonRow({
    super.key,
    required this.label,
    this.icon,
    this.shortcut,
    this.trailing,
    this.destructive = false,
    this.onPressed,
    this.submenu,
  });

  final String label;
  final Widget? icon;
  final String? shortcut;

  /// At the very end, such as the check of a chosen row. The arrow of a
  /// [submenu] takes its place.
  final Widget? trailing;
  final bool destructive;

  /// What choosing it does; without it, and without a [submenu], it is
  /// disabled.
  final VoidCallback? onPressed;

  /// The rows of the menu it opens. An empty one is disabled.
  final List<Widget>? submenu;

  @override
  State<MenuButtonRow> createState() => _MenuButtonRowState();
}

class _MenuButtonRowState extends State<MenuButtonRow> {
  bool _open = false;

  /// Whether the pointer brought the focus here. The keyboard's has a ring.
  bool _pointed = false;

  void _onFocusChange(bool focused) {
    if (!focused && _pointed) setState(() => _pointed = false);
  }

  void _onOpenChanged(bool open) {
    if (mounted) setState(() => _open = open);
  }

  ButtonStyle _style(MenuLook look, {required bool enabled}) => ButtonStyle(
    backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    splashFactory: NoSplash.splashFactory,
    elevation: const WidgetStatePropertyAll(0),
    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
    minimumSize: const WidgetStatePropertyAll(Size.zero),
    shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
    mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.basic),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: VisualDensity.standard,
    // The whole row, in place of the button's own label, which has gaps that
    // cannot be set.
    backgroundBuilder: (context, states, _) {
      final focused = states.contains(WidgetState.focused);
      return MenuRow(
        icon: widget.icon,
        shortcut: widget.shortcut,
        destructive: widget.destructive,
        disabled: !enabled,
        // Not the hovered one: the pointer brings the focus, and the arrows
        // may since have moved it on.
        active:
            enabled &&
            (focused || _open || states.contains(WidgetState.pressed)),
        showFocus: focused && !_pointed,
        inset: look.rowInset,
        trailing: widget.submenu == null
            ? widget.trailing
            : const Icon(Icons.chevron_right),
        child: Text(widget.label),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context);
    final submenu = widget.submenu;
    return MouseRegion(
      opaque: false,
      onEnter: (_) => setState(() => _pointed = true),
      child: submenu == null
          ? MenuItemButton(
              onPressed: widget.onPressed,
              onFocusChange: _onFocusChange,
              style: _style(look, enabled: widget.onPressed != null),
              child: null,
            )
          : SubmenuButton(
              onFocusChange: _onFocusChange,
              onOpen: () => _onOpenChanged(true),
              onClose: () => _onOpenChanged(false),
              style: _style(look, enabled: submenu.isNotEmpty),
              menuStyle: look.menuStyle(look.width),
              clipBehavior: Clip.none,
              menuChildren: [
                if (submenu.isNotEmpty) ...[
                  // The button's own anchor ignores the least width.
                  SizedBox(width: look.width),
                  ...submenu,
                ],
              ],
              child: null,
            ),
    );
  }
}

/// A rounded box that also draws the theme's shadows, which a [Material] cannot
/// take: it only knows an elevation.
class _SurfaceShape extends RoundedRectangleBorder {
  const _SurfaceShape({super.side, super.borderRadius, required this.shadow});

  final List<BoxShadow> shadow;

  @override
  _SurfaceShape copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
  }) => _SurfaceShape(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
    shadow: shadow,
  );

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final box = borderRadius.resolve(textDirection).toRRect(rect);
    final reach = shadow.fold(
      0.0,
      (most, one) => math.max(
        most,
        one.offset.distance + one.spreadRadius + one.blurRadius * 2,
      ),
    );
    canvas.save();
    // Only outside the box: this is painted over the rows.
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect.inflate(reach))
        ..addRRect(box),
    );
    for (final one in shadow) {
      canvas.drawRRect(
        box.shift(one.offset).inflate(one.spreadRadius),
        one.toPaint(),
      );
    }
    canvas.restore();
    super.paint(canvas, rect, textDirection: textDirection);
  }

  @override
  bool operator ==(Object other) =>
      other is _SurfaceShape &&
      other.side == side &&
      other.borderRadius == borderRadius &&
      other.shadow == shadow;

  @override
  int get hashCode => Object.hash(side, borderRadius, shadow);
}

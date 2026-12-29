import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
import '../internal/nav_look.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import 'mobile_nav.dart';
import '../internal/line_icons.dart';

/// The ease-out of the web.
/// The line of a link's name, as on the web, where it also shows on a second
/// line of a long one.
const double _labelLineHeight = 20;

const _easeOut = Cubic(0, 0, 0.2, 1);

/// The navigation of a page on a phone: a button, and the panel of links that
/// it opens in the page.
///
/// It lays its [children] out from top to bottom: anywhere in them a
/// [RefractionMobileNavTrigger], and below it a [RefractionMobileNavContent]
/// with a [RefractionMobileNavLink] for each page.
///
/// The arrow keys, Home and End go through the links, Escape closes the panel
/// and gives the focus back to the button, and a chosen link closes it too.
///
/// It keeps its own state, from [defaultOpen] on, or takes it from [isOpen].
///
/// ```dart
/// RefractionMobileNavMenu(
///   children: [
///     const Row(
///       mainAxisAlignment: MainAxisAlignment.spaceBetween,
///       children: [Text('Acme'), RefractionMobileNavTrigger()],
///     ),
///     RefractionMobileNavContent(
///       children: [
///         for (final page in pages)
///           RefractionMobileNavLink(
///             label: page.name,
///             selected: page == current,
///             onPressed: () => open(page),
///           ),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// See also:
///
///  * [RefractionNavbar], which has a menu of its own.
///  * [RefractionBottomNav], for the few places that a person goes to all the
///    time.
class RefractionMobileNavMenu extends StatefulWidget {
  /// Whether the panel is open, for an owner that holds the state itself.
  final bool? isOpen;

  /// Whether the panel is open at first, without [isOpen].
  final bool defaultOpen;

  /// Called with whether the panel is to be open.
  final ValueChanged<bool>? onOpenChange;

  /// The name of the navigation for a screen reader.
  final String semanticLabel;

  /// The look of this one menu. What it leaves out comes from the
  /// [RefractionMobileNavStyle] of the theme, and then from its tokens.
  final RefractionMobileNavStyle? style;

  /// The button and the panel, with what else stands above or beside them.
  final List<Widget> children;

  /// Creates a menu.
  const RefractionMobileNavMenu({
    super.key,
    this.isOpen,
    this.defaultOpen = false,
    this.onOpenChange,
    this.semanticLabel = 'Main navigation',
    this.style,
    required this.children,
  });

  @override
  State<RefractionMobileNavMenu> createState() =>
      _RefractionMobileNavMenuState();
}

class _RefractionMobileNavMenuState extends State<RefractionMobileNavMenu> {
  final _trigger = FocusNode();
  final _links = <FocusNode>{};
  late bool _own = widget.defaultOpen;

  bool get _open => widget.isOpen ?? _own;

  @override
  void dispose() {
    _trigger.dispose();
    super.dispose();
  }

  void _setOpen(bool open) {
    if (open == _open) return;
    // What is closed cannot hold the focus.
    if (!open && _links.any((link) => link.hasFocus)) _trigger.requestFocus();
    if (widget.isOpen == null) setState(() => _own = open);
    widget.onOpenChange?.call(open);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_open || event is KeyUpEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _trigger.requestFocus();
      _setOpen(false);
      return KeyEventResult.handled;
    }
    final links = _links.where((link) => link.canRequestFocus).toList()
      ..sort((a, b) => a.rect.top.compareTo(b.rect.top));
    final current = links.indexWhere((link) => link.hasPrimaryFocus);
    // A field in the panel keeps its own arrow keys.
    if (links.isEmpty || (current < 0 && !_trigger.hasPrimaryFocus)) {
      return KeyEventResult.ignored;
    }
    final next = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => (current + 1) % links.length,
      LogicalKeyboardKey.arrowUp =>
        current <= 0 ? links.length - 1 : current - 1,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => links.length - 1,
      _ => null,
    };
    if (next == null) return KeyEventResult.ignored;
    links[next].requestFocus();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    return _MenuScope(
      state: this,
      open: _open,
      style: style,
      look: NavLook.of(context, own: style?.entry),
      child: Semantics(
        role: SemanticsRole.navigation,
        container: true,
        explicitChildNodes: true,
        label: widget.semanticLabel,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: _onKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: widget.children,
          ),
        ),
      ),
    );
  }
}

class _MenuScope extends InheritedWidget {
  final _RefractionMobileNavMenuState state;
  final bool open;
  final RefractionMobileNavStyle? style;
  final NavLook look;

  const _MenuScope({
    required this.state,
    required this.open,
    required this.style,
    required this.look,
    required super.child,
  });

  static _MenuScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_MenuScope>();
    assert(
      scope != null,
      'The parts of a mobile nav stand in a RefractionMobileNavMenu.',
    );
    return scope!;
  }

  Color get foreground => style?.foreground ?? look.theme.colors.foreground;

  @override
  bool updateShouldNotify(_MenuScope old) => true;
}

/// The button that opens and closes the panel of a [RefractionMobileNavMenu].
class RefractionMobileNavTrigger extends StatelessWidget {
  /// Its name for a screen reader, which also says whether the panel is open.
  final String label;

  /// What stands on it, in place of the three lines that become a cross.
  final Widget? child;

  /// Creates the button.
  const RefractionMobileNavTrigger({
    super.key,
    this.label = 'Toggle menu',
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final scope = _MenuScope.of(context);
    final _MenuScope(:state, :open, :style, :look) = scope;
    final theme = look.theme;
    final size = style?.triggerSize ?? theme.controlHeightLg;
    final radius =
        style?.triggerBorderRadius ?? BorderRadius.circular(theme.buttonRadius);
    final hoverFill = style?.triggerHoverBackground ?? theme.colors.accent;
    return Pressable(
      focusNode: state._trigger,
      onPressed: () => state._setOpen(!open),
      builder: (context, hovered, focused) {
        final foreground = hovered
            ? style?.triggerHoverForeground ?? theme.colors.accentForeground
            : scope.foreground;
        return Semantics(
          label: label,
          expanded: open,
          excludeSemantics: true,
          child: Container(
            foregroundDecoration: focusRing(
              shown: focused,
              color: look.ringColor,
              width: look.ringWidth,
              borderRadius: radius,
              gap: -look.ringWidth,
            ),
            child: AnimatedContainer(
              duration: look.durationIn(context),
              curve: theme.motionCurve,
              constraints: BoxConstraints(minWidth: size, minHeight: size),
              padding: EdgeInsets.symmetric(horizontal: theme.spacingSm),
              decoration: BoxDecoration(
                color: hovered ? hoverFill : hoverFill.withValues(alpha: 0),
                borderRadius: radius,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: IconTheme.merge(
                  data: IconThemeData(size: 24, color: foreground),
                  child: DefaultTextStyle.merge(
                    style: look
                        .textStyle(selected: false)
                        .copyWith(color: foreground),
                    child:
                        child ??
                        RefractionIcon(
                          open ? RefractionIcons.close : RefractionIcons.menu,
                        ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The panel of a [RefractionMobileNavMenu]. It is as wide as its place and
/// opens in the page, so that what is below it moves down.
class RefractionMobileNavContent extends StatelessWidget {
  /// The links, one below the other, with what else belongs to them.
  final List<Widget> children;

  /// Creates the panel.
  const RefractionMobileNavContent({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final scope = _MenuScope.of(context);
    final _MenuScope(:open, :style, look: NavLook(:theme)) = scope;
    final line = style?.borderWidth ?? theme.lineWidth;
    final panel = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: style?.background ?? theme.colors.background,
        border: line == 0
            ? null
            : Border(
                bottom: BorderSide(
                  color: style?.borderColor ?? theme.colors.border,
                  width: line,
                ),
              ),
      ),
      padding: style?.padding ?? EdgeInsets.all(theme.spacingSm),
      child: IconTheme.merge(
        data: IconThemeData(color: scope.foreground),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: scope.foreground),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
    // Closed, the links are still there: neither the keyboard nor a screen
    // reader may find them.
    return ExcludeFocus(
      excluding: !open,
      child: ExcludeSemantics(
        excluding: !open,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: open ? 1 : 0),
          duration: motionOf(context, style?.duration),
          curve: _easeOut,
          builder: (context, shown, child) => Visibility(
            visible: open || shown > 0,
            maintainState: true,
            child: ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: shown,
                child: Opacity(
                  opacity: shown,
                  // A menu has its links from the first frame on.
                  alwaysIncludeSemantics: true,
                  child: child,
                ),
              ),
            ),
          ),
          child: Semantics(
            // A menu without anything in it is an error.
            role: open && children.isNotEmpty ? SemanticsRole.menu : null,
            container: true,
            explicitChildNodes: true,
            child: panel,
          ),
        ),
      ),
    );
  }
}

/// A link in a [RefractionMobileNavContent].
class RefractionMobileNavLink extends StatefulWidget {
  /// The name of the page.
  final String label;

  /// An icon before the name.
  final Widget? icon;

  /// Whether this is the page that the person is on.
  final bool selected;

  /// Opens the page. The menu closes itself. Without it the link answers
  /// nothing, unless it has an [href] and the app runs in a browser.
  final VoidCallback? onPressed;

  /// The address of the page: in a browser the link can then be opened in a new
  /// tab.
  final String? href;

  /// Creates a link.
  const RefractionMobileNavLink({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onPressed,
    this.href,
  });

  @override
  State<RefractionMobileNavLink> createState() =>
      _RefractionMobileNavLinkState();
}

class _RefractionMobileNavLinkState extends State<RefractionMobileNavLink> {
  final _focus = FocusNode();
  _RefractionMobileNavMenuState? _menu;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final menu = _MenuScope.of(context).state;
    if (menu == _menu) return;
    _menu?._links.remove(_focus);
    _menu = menu.._links.add(_focus);
  }

  @override
  void dispose() {
    _menu?._links.remove(_focus);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _MenuScope(:state, :style, :look) = _MenuScope.of(context);
    final theme = look.theme;
    final address = linkAddress(widget.href);
    final browser = linkBrowser;
    // In a browser an address alone is enough, and choosing it closes the menu
    // as well.
    final onPressed =
        widget.onPressed ??
        (browser == null || address == null
            ? null
            : () => browser.follow(address, newTab: opensElsewhere));
    final entry = NavEntry(
      look: look,
      link: true,
      linkUrl: address,
      focusNode: _focus,
      selected: widget.selected,
      label: widget.label,
      onPressed: onPressed == null
          ? null
          : () {
              state._setOpen(false);
              onPressed();
            },
      builder: (context, text, _) => ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: style?.linkHeight ?? theme.controlHeightLg,
        ),
        child: Padding(
          padding:
              style?.linkPadding ??
              EdgeInsets.symmetric(
                horizontal: theme.spacingMd,
                vertical: theme.spacingSm,
              ),
          child: Row(
            spacing: style?.linkGap ?? theme.spacingMd,
            children: [
              ?widget.icon,
              Expanded(
                child: Text(
                  widget.label,
                  // A theme that gives the links a line of its own keeps it.
                  style: look.style?.textStyle?.height != null
                      ? text
                      : text.copyWith(
                          height:
                              _labelLineHeight /
                              (text.fontSize ?? kDefaultFontSize),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(role: SemanticsRole.menuItem, child: entry),
    );
  }
}

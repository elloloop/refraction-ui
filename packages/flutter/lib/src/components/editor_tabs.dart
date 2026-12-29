import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../internal/focus_ring.dart';
import '../internal/pointer_focus.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import '../internal/line_icons.dart';

/// The look of [RefractionEditorTabs], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionEditorTabsStyle
    extends RefractionComponentStyle<RefractionEditorTabsStyle> {
  /// The bar.
  final Color? background;

  /// The height of the bar. Text that is scaled up may need more.
  final double? height;

  /// The line under the bar and at the sides of the open tab.
  final Color? borderColor;

  /// The width of those lines.
  final double? borderWidth;

  /// The ring inside the tab that has the keyboard's focus.
  final Color? focusRingColor;

  /// The fill of a tab under the pointer.
  final Color? hoverBackground;

  /// The fill of the open tab. The same as the editor below it, so that the two
  /// read as one.
  final Color? selectedBackground;

  /// The name and icon of a tab.
  final Color? foreground;

  /// The name and icon of a tab under the pointer.
  final Color? hoverForeground;

  /// The name and icon of the open tab.
  final Color? selectedForeground;

  /// The line along the top of the open tab.
  final Color? selectedLineColor;

  /// The width of that line. Zero leaves it out, and a negative one draws it
  /// along the bottom.
  final double? selectedLineWidth;

  /// The corners of a tab.
  final BorderRadius? tabBorderRadius;

  /// The room at the start and end of a tab.
  final double? tabPadding;

  /// The room between the icon, the name and the dot.
  final double? gap;

  /// The size of an icon that has none of its own.
  final double? iconSize;

  /// The dot of a file with unsaved changes.
  final Color? dotColor;

  /// The size of the dot.
  final double? dotSize;

  /// The size of the close button.
  final double? closeSize;

  /// The corners of the close button.
  final BorderRadius? closeBorderRadius;

  /// The fill of the close button under the pointer.
  final Color? closeHoverBackground;

  /// The names, on top of the theme's. Their color is one of the foregrounds.
  final TextStyle? textStyle;

  /// How long a tab takes from one look to another.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionEditorTabsStyle({
    this.background,
    this.height,
    this.borderColor,
    this.borderWidth,
    this.focusRingColor,
    this.hoverBackground,
    this.selectedBackground,
    this.foreground,
    this.hoverForeground,
    this.selectedForeground,
    this.selectedLineColor,
    this.selectedLineWidth,
    this.tabBorderRadius,
    this.tabPadding,
    this.gap,
    this.iconSize,
    this.dotColor,
    this.dotSize,
    this.closeSize,
    this.closeBorderRadius,
    this.closeHoverBackground,
    this.textStyle,
    this.duration,
  });

  @override
  RefractionEditorTabsStyle merge(RefractionEditorTabsStyle? other) {
    if (other == null) return this;
    return RefractionEditorTabsStyle(
      background: background ?? other.background,
      height: height ?? other.height,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? other.hoverForeground,
      selectedForeground: selectedForeground ?? other.selectedForeground,
      selectedLineColor: selectedLineColor ?? other.selectedLineColor,
      selectedLineWidth: selectedLineWidth ?? other.selectedLineWidth,
      tabBorderRadius: tabBorderRadius ?? other.tabBorderRadius,
      tabPadding: tabPadding ?? other.tabPadding,
      gap: gap ?? other.gap,
      iconSize: iconSize ?? other.iconSize,
      dotColor: dotColor ?? other.dotColor,
      dotSize: dotSize ?? other.dotSize,
      closeSize: closeSize ?? other.closeSize,
      closeBorderRadius: closeBorderRadius ?? other.closeBorderRadius,
      closeHoverBackground: closeHoverBackground ?? other.closeHoverBackground,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      duration: duration ?? other.duration,
    );
  }
}

/// A single tab entry in the editor tab bar.
class EditorTabData {
  /// Unique identifier for the tab.
  final String id;

  /// Display label (e.g. "solution.py").
  final String label;

  /// Optional icon (typically a Text widget with an emoji or an Icon).
  final Widget? icon;

  /// Whether the tab has unsaved changes (shows a dirty dot).
  final bool dirty;

  /// Whether the tab can be closed: with its close button, or with the Delete
  /// key.
  final bool closable;

  /// Creates the entry of one open file.
  const EditorTabData({
    required this.id,
    required this.label,
    this.icon,
    this.dirty = false,
    this.closable = false,
  });
}

/// An IDE-style open-file tab bar.
///
/// Tab stops at the bar once; the arrow keys, Home and End change the file, and
/// Delete closes one that can be closed. A bar that is too narrow for its tabs
/// scrolls.
class RefractionEditorTabs extends StatefulWidget {
  /// The list of tab entries to render.
  final List<EditorTabData> tabs;

  /// The id of the currently active tab.
  final String activeId;

  /// Called when the user clicks or navigates to a tab.
  final void Function(String id) onSelect;

  /// Called when the user closes a tab: with its close button or the Delete
  /// key. Without it no tab can be closed.
  final void Function(String id)? onClose;

  /// What a screen reader calls the bar, such as "Open files".
  final String? semanticLabel;

  /// The look of this one bar, before the theme's own editor tabs style.
  final RefractionEditorTabsStyle? style;

  /// Creates the bar of the open files.
  const RefractionEditorTabs({
    super.key,
    required this.tabs,
    required this.activeId,
    required this.onSelect,
    this.onClose,
    this.semanticLabel,
    this.style,
  });

  @override
  State<RefractionEditorTabs> createState() => _RefractionEditorTabsState();
}

class _RefractionEditorTabsState extends State<RefractionEditorTabs> {
  final _keys = ChoiceKeys();

  /// The tab the keyboard asked to close. Once it is gone the focus goes on to
  /// the file that is open.
  String? _closing;

  int get _open => widget.tabs.indexWhere((tab) => tab.id == widget.activeId);

  bool _canClose(EditorTabData tab) => tab.closable && widget.onClose != null;

  @override
  void didUpdateWidget(RefractionEditorTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    final closing = _closing;
    if (closing == null || widget.tabs.any((tab) => tab.id == closing)) return;
    _closing = null;
    // A close that took its time leaves the focus where it has gone meanwhile.
    final focus = FocusManager.instance.primaryFocus;
    final here = [
      for (var i = 0; i < oldWidget.tabs.length; i++) _keys[i],
    ].contains(focus);
    if (here || focus == null || focus is FocusScopeNode) _focusOpen();
  }

  void _focusOpen() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final open = _open;
    if (!mounted || open < 0) return;
    final node = _keys[open];
    if (!node.hasPrimaryFocus) return node.requestFocus();
    // Another tab's widget has taken this node over and not heard of its
    // focus, so it would show no ring: the focus is given anew.
    node.unfocus();
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) node.requestFocus();
      })
      ..ensureVisualUpdate();
  });

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.delete) {
      for (final (index, tab) in widget.tabs.indexed) {
        if (!_keys[index].hasFocus || !_canClose(tab)) continue;
        _closing = tab.id;
        widget.onClose!(tab.id);
        return KeyEventResult.handled;
      }
    }
    return _keys.onKey(
      event,
      direction: Directionality.of(context),
      // A row of tabs: up and down stay the page's.
      vertical: false,
      onMove: (index) => widget.onSelect(widget.tabs[index].id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final look = _Look(
      theme,
      RefractionComponentStyle.resolve(context, widget.style),
    );
    final tabs = widget.tabs;
    _keys.update(count: tabs.length, chosen: _open);
    // Two tabs of one id are both drawn, so their keys count them apart.
    final seen = <String, int>{};
    final keys = [
      for (final tab in tabs)
        ValueKey((tab.id, seen[tab.id] = (seen[tab.id] ?? 0) + 1)),
    ];

    return ChoiceKeyListener(
      onKeyEvent: (_, event) => _onKey(event),
      child: PointerFocus(
        // The open tab lies over the line, the others leave it visible.
        builder: (context, pressed) => DecoratedBox(
          decoration: BoxDecoration(
            color: look.style?.background ?? theme.colors.muted,
            border: look.borderWidth > 0
                ? Border(
                    bottom: BorderSide(
                      color: look.borderColor,
                      width: look.borderWidth,
                    ),
                  )
                : null,
          ),
          // As wide as there is room, or as its tabs where the room has no end.
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                // A screen reader goes through the tabs in the order they read.
                textDirection: Directionality.of(context),
                role: tabs.isEmpty ? null : SemanticsRole.tabBar,
                label: widget.semanticLabel,
                child: Row(
                  children: [
                    // An empty bar is as high as one with tabs.
                    if (tabs.isEmpty)
                      SizedBox(height: look.style?.height ?? theme.rowHeight),
                    for (final (index, tab) in tabs.indexed)
                      _EditorTab(
                        key: keys[index],
                        tab: tab,
                        look: look,
                        first: index == 0,
                        open: tab.id == widget.activeId,
                        focusNode: _keys[index],
                        ringShown: !pressed,
                        onSelect: () => widget.onSelect(tab.id),
                        onClose: _canClose(tab)
                            ? () => widget.onClose!(tab.id)
                            : null,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What all tabs of a bar are drawn with.
class _Look {
  const _Look(this.theme, this.style);

  final RefractionThemeData theme;
  final RefractionEditorTabsStyle? style;

  Color get borderColor => style?.borderColor ?? theme.colors.border;
  double get borderWidth => style?.borderWidth ?? theme.lineWidth;
  double get padding => style?.tabPadding ?? theme.spacingMd;
  double get gap => style?.gap ?? theme.spacingSm;
  double get dotSize => style?.dotSize ?? 8;
  double get closeSize => style?.closeSize ?? 20;

  Color foreground({required bool open, required bool hovered}) => open
      ? style?.selectedForeground ?? theme.colors.foreground
      : hovered
      ? style?.hoverForeground ?? theme.colors.foreground
      : style?.foreground ?? theme.colors.mutedForeground;
}

/// One open file.
class _EditorTab extends StatefulWidget {
  final EditorTabData tab;
  final _Look look;
  final bool first;
  final bool open;
  final FocusNode focusNode;
  final bool ringShown;
  final VoidCallback onSelect;
  final VoidCallback? onClose;

  const _EditorTab({
    super.key,
    required this.tab,
    required this.look,
    required this.first,
    required this.open,
    required this.focusNode,
    required this.ringShown,
    required this.onSelect,
    required this.onClose,
  });

  @override
  State<_EditorTab> createState() => _EditorTabState();
}

class _EditorTabState extends State<_EditorTab> {
  final _mouse = RendererBinding.instance.mouseTracker;
  bool _hovered = false;
  bool _closeHovered = false;

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final theme = look.theme;
    final style = look.style;
    final colors = theme.colors;
    final tab = widget.tab;
    final onClose = widget.onClose;
    final duration = motionOf(context, style?.duration);
    final line = style?.selectedLineWidth ?? 2;
    final radius = style?.tabBorderRadius ?? BorderRadius.zero;
    final foreground = look.foreground(open: widget.open, hovered: _hovered);
    final hoverFill =
        style?.hoverBackground ?? colors.background.withValues(alpha: 0.5);

    final dot = DecoratedBox(
      decoration: BoxDecoration(
        color: style?.dotColor ?? colors.warning,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(dimension: look.dotSize),
    );

    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: style?.height ?? theme.rowHeight),
      // The tab has said its name already.
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: look.gap,
          children: [
            if (tab.icon case final icon?)
              IconTheme.merge(
                data: IconThemeData(
                  size: style?.iconSize ?? 16,
                  color: foreground,
                ),
                child: icon,
              ),
            Text(
              tab.label,
              maxLines: 1,
              style: theme.resolvedTypography.body
                  .copyWith(
                    fontWeight: theme.resolvedTypography.label.fontWeight,
                  )
                  .merge(style?.textStyle)
                  .copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );

    final Widget end;
    if (onClose == null) {
      end = tab.dirty
          ? Padding(
              padding: EdgeInsetsDirectional.only(
                start: look.gap,
                end: look.padding,
              ),
              child: dot,
            )
          : SizedBox(width: look.padding);
    } else {
      end = ListenableBuilder(
        listenable: _mouse,
        builder: (context, _) {
          final touch = !_mouse.mouseIsConnected;
          // The dot stands where the close button is and gives way to it under
          // the pointer. Touch has no hover, so there both show.
          final closeShown = touch || _hovered || (widget.open && !tab.dirty);
          return Row(
            children: [
              if (tab.dirty && touch)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: look.gap),
                  child: dot,
                ),
              SizedBox(
                width: look.closeSize + look.padding,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (tab.dirty && !touch)
                      AnimatedOpacity(
                        duration: duration,
                        opacity: _hovered ? 0 : 1,
                        child: dot,
                      ),
                    Semantics(
                      container: true,
                      button: true,
                      label: 'Close ${tab.label}',
                      onTap: onClose,
                      excludeSemantics: true,
                      child: AnimatedOpacity(
                        duration: duration,
                        opacity: closeShown ? 1 : 0,
                        // What cannot be seen cannot be pressed: the press
                        // then opens the file.
                        child: _close(closeShown ? onClose : null, duration),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        container: true,
        role: SemanticsRole.tab,
        selected: widget.open,
        label: tab.dirty ? '${tab.label}, unsaved changes' : tab.label,
        child: ChoiceArea(
          focusNode: widget.focusNode,
          onPressed: widget.onSelect,
          builder: (context, _, focused) => ClipRRect(
            borderRadius: radius,
            child: Stack(
              children: [
                Positioned.fill(
                  // Above the line under the bar, which only the open tab
                  // covers.
                  bottom: widget.open ? 0 : look.borderWidth,
                  child: AnimatedContainer(
                    duration: duration,
                    color: widget.open
                        ? style?.selectedBackground ?? colors.background
                        : _hovered
                        ? hoverFill
                        : hoverFill.withValues(alpha: 0),
                  ),
                ),
                if (widget.open && look.borderWidth > 0) ...[
                  // The bar's own edge stands before the first one.
                  if (!widget.first) _side(look, start: true),
                  _side(look, start: false),
                ],
                if (widget.open && line != 0)
                  Positioned(
                    top: line > 0 ? 0 : null,
                    bottom: line < 0 ? 0 : null,
                    left: 0,
                    right: 0,
                    height: line.abs(),
                    child: ColoredBox(
                      color: style?.selectedLineColor ?? colors.primary,
                    ),
                  ),
                Padding(
                  // The sides of the open tab have their room in every tab, so
                  // that no tab moves when another is opened.
                  padding: EdgeInsetsDirectional.only(
                    start: look.padding + look.borderWidth,
                    end: look.borderWidth,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [content, end],
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration:
                          focusRing(
                            shown: focused && widget.ringShown,
                            color: style?.focusRingColor ?? colors.ring,
                            width: theme.focusRingWidth,
                            borderRadius: radius,
                            gap: -theme.focusRingWidth,
                          ) ??
                          const BoxDecoration(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _side(_Look look, {required bool start}) =>
      PositionedDirectional(
        top: 0,
        bottom: 0,
        start: start ? 0 : null,
        end: start ? null : 0,
        width: look.borderWidth,
        child: ColoredBox(color: look.borderColor),
      );

  Widget _close(VoidCallback? onClose, Duration duration) {
    final look = widget.look;
    final hoverFill =
        look.style?.closeHoverBackground ??
        look.theme.colors.foreground.withValues(alpha: 0.1);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _closeHovered = true),
      onExit: (_) => setState(() => _closeHovered = false),
      // The press leaves the focus where it is, in the editor or on a tab.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onClose,
        child: SizedBox(
          width: look.closeSize + look.padding,
          height: look.style?.height ?? look.theme.rowHeight,
          child: Center(
            child: AnimatedContainer(
              duration: duration,
              width: look.closeSize,
              height: look.closeSize,
              decoration: BoxDecoration(
                color: _closeHovered
                    ? hoverFill
                    : hoverFill.withValues(alpha: 0),
                borderRadius:
                    look.style?.closeBorderRadius ??
                    BorderRadius.circular(math.min(4, look.theme.radiusMd)),
              ),
              child: RefractionIcon(
                RefractionIcons.close,
                size: look.closeSize * 0.7,
                color: look.foreground(open: false, hovered: _closeHovered),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

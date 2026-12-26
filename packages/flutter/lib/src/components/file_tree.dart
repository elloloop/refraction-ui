import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/focus_ring.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// A single node in a [RefractionFileTree].
///
/// Can represent either a file or a folder (which can contain [children]).
class RefractionFileTreeNode {
  /// Unique identifier for this node.
  final String id;

  /// The text displayed for this node.
  final String label;

  /// Whether this node acts as a folder (can be expanded/collapsed).
  final bool isFolder;

  /// The child nodes if [isFolder] is true.
  final List<RefractionFileTreeNode>? children;

  /// Optional icon to display next to the label. If null, a default folder
  /// or file icon is used based on [isFolder] and expanded state.
  final Widget? icon;

  /// Creates a file tree node.
  const RefractionFileTreeNode({
    required this.id,
    required this.label,
    this.isFolder = false,
    this.children,
    this.icon,
  });
}

/// The look of a [RefractionFileTree].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionFileTreeStyle
    extends RefractionComponentStyle<RefractionFileTreeStyle> {
  /// The least height of a row.
  final double? rowHeight;

  /// The room around the content of a row, before its indent.
  final EdgeInsets? padding;

  /// How much further in each level starts.
  final double? indent;

  /// The room between chevron, icon and name.
  final double? gap;

  /// The corners of a row.
  final BorderRadius? borderRadius;

  /// The names. Merged over the theme's body text.
  final TextStyle? textStyle;

  /// The selected name, merged over [textStyle].
  final TextStyle? selectedTextStyle;

  /// The names.
  final Color? foreground;

  /// The name and icons of the selected row.
  final Color? selectedForeground;

  /// A row under the pointer.
  final Color? hoverBackground;

  /// A row being pressed.
  final Color? pressedBackground;

  /// The selected row.
  final Color? selectedBackground;

  /// Chevrons, folders and files.
  final Color? iconColor;

  /// The width and height of the icons.
  final double? iconSize;

  /// The focus ring, drawn inside the row.
  final Color? focusRingColor;

  /// The width of the focus ring.
  final double? focusRingWidth;

  /// Creates a style. Everything is optional.
  const RefractionFileTreeStyle({
    this.rowHeight,
    this.padding,
    this.indent,
    this.gap,
    this.borderRadius,
    this.textStyle,
    this.selectedTextStyle,
    this.foreground,
    this.selectedForeground,
    this.hoverBackground,
    this.pressedBackground,
    this.selectedBackground,
    this.iconColor,
    this.iconSize,
    this.focusRingColor,
    this.focusRingWidth,
  });

  @override
  RefractionFileTreeStyle merge(RefractionFileTreeStyle? other) {
    if (other == null) return this;
    return RefractionFileTreeStyle(
      rowHeight: rowHeight ?? other.rowHeight,
      padding: padding ?? other.padding,
      indent: indent ?? other.indent,
      gap: gap ?? other.gap,
      borderRadius: borderRadius ?? other.borderRadius,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      selectedTextStyle:
          other.selectedTextStyle?.merge(selectedTextStyle) ??
          selectedTextStyle,
      foreground: foreground ?? other.foreground,
      selectedForeground: selectedForeground ?? other.selectedForeground,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      iconColor: iconColor ?? other.iconColor,
      iconSize: iconSize ?? other.iconSize,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
    );
  }
}

/// A highly customizable, deeply nestable file tree component themed with
/// [RefractionTheme].
///
/// This component is the Flutter equivalent of a headless file tree, handling
/// keyboard navigation, selection, and expansion state natively.
class RefractionFileTree extends StatefulWidget {
  /// The root-level nodes of the tree.
  final List<RefractionFileTreeNode> nodes;

  /// Set of currently expanded folder node IDs. If provided, the tree's
  /// expansion state is completely controlled by the parent.
  final Set<String>? expandedIds;

  /// The ID of the currently selected node, if any.
  final String? selectedId;

  /// Callback fired when a node is tapped (whether it's a file or folder).
  final ValueChanged<String>? onNodeSelect;

  /// Callback fired when a folder's expansion state is toggled.
  final ValueChanged<String>? onNodeToggle;

  /// The indent in pixels for each level of nesting. Wins over
  /// [RefractionFileTreeStyle.indent]; 16.0 when neither says anything.
  final double? indent;

  /// The look of this one tree. What it leaves out comes from the
  /// [RefractionFileTreeStyle] of the theme, and then from its tokens.
  final RefractionFileTreeStyle? style;

  /// Creates a [RefractionFileTree].
  const RefractionFileTree({
    super.key,
    required this.nodes,
    this.expandedIds,
    this.selectedId,
    this.onNodeSelect,
    this.onNodeToggle,
    this.indent,
    this.style,
  });

  @override
  State<RefractionFileTree> createState() => _RefractionFileTreeState();
}

class _RefractionFileTreeState extends State<RefractionFileTree> {
  late Set<String> _internalExpandedIds = {...?widget.expandedIds};

  Set<String> get _expandedIds => widget.expandedIds ?? _internalExpandedIds;

  /// The row the keys act on while the tree has the focus.
  String? _focusedId;

  /// Whether the keyboard's focus is shown.
  bool _showFocus = false;

  late final FocusNode _focusNode = FocusNode(
    debugLabel: 'RefractionFileTree',
    onKeyEvent: _onKeyEvent,
  );

  @override
  void didUpdateWidget(RefractionFileTree oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Left to itself, the tree goes on from what its owner showed last.
    final expandedIds = widget.expandedIds;
    if (expandedIds != null) _internalExpandedIds = {...expandedIds};
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  bool _isExpanded(String id) => _expandedIds.contains(id);

  void _toggleNode(String id) {
    if (widget.expandedIds == null) {
      setState(() {
        if (!_internalExpandedIds.remove(id)) _internalExpandedIds.add(id);
      });
    }
    widget.onNodeToggle?.call(id);
  }

  void _selectNode(String id) {
    setState(() => _focusedId = id);
    if (!_focusNode.hasFocus) _focusNode.requestFocus();
    widget.onNodeSelect?.call(id);
  }

  void _onFocusChange(bool focused) {
    if (!focused) return;
    // Tab enters at the row left last, else at the selected one, else the first.
    final visible = {for (final node in _flattenTree(widget.nodes)) node.id};
    if (visible.isEmpty || visible.contains(_focusedId)) return;
    setState(
      () => _focusedId = visible.contains(widget.selectedId)
          ? widget.selectedId
          : visible.first,
    );
  }

  List<RefractionFileTreeNode> _flattenTree(
    List<RefractionFileTreeNode> nodes,
  ) {
    final List<RefractionFileTreeNode> flat = [];
    void traverse(List<RefractionFileTreeNode> currentNodes) {
      for (final node in currentNodes) {
        flat.add(node);
        if (node.isFolder && _isExpanded(node.id) && node.children != null) {
          traverse(node.children!);
        }
      }
    }

    traverse(nodes);
    return flat;
  }

  KeyEventResult _onKeyEvent(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent ||
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final rows = _flattenTree(widget.nodes);
    if (rows.isEmpty) return KeyEventResult.ignored;
    final index = rows.indexWhere((row) => row.id == _focusedId);
    final row = index < 0 ? null : rows[index];
    final open = row != null && row.isFolder && _isExpanded(row.id);

    void focus(String? id) {
      if (id != null) setState(() => _focusedId = id);
    }

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        focus(rows[(index + 1).clamp(0, rows.length - 1)].id);
      case LogicalKeyboardKey.arrowUp:
        focus(
          rows[index < 0 ? rows.length - 1 : (index - 1).clamp(0, index)].id,
        );
      case LogicalKeyboardKey.home:
        focus(rows.first.id);
      case LogicalKeyboardKey.end:
        focus(rows.last.id);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.space:
        if (row == null) break;
        row.isFolder ? _toggleNode(row.id) : _selectNode(row.id);
      case LogicalKeyboardKey.arrowRight:
        if (row == null || !row.isFolder) break;
        if (!open) {
          _toggleNode(row.id);
        } else if (row.children?.isNotEmpty ?? false) {
          focus(rows[index + 1].id);
        }
      case LogicalKeyboardKey.arrowLeft:
        if (row == null) break;
        open ? _toggleNode(row.id) : focus(_findParentId(widget.nodes, row.id));
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  String? _findParentId(List<RefractionFileTreeNode> nodes, String targetId) {
    for (final node in nodes) {
      if (node.isFolder && node.children != null) {
        if (node.children!.any((c) => c.id == targetId)) {
          return node.id;
        }
        final found = _findParentId(node.children!, targetId);
        if (found != null) return found;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final rows = <Widget>[];
    void add(List<RefractionFileTreeNode> nodes, int depth) {
      for (final node in nodes) {
        final expanded = node.isFolder && _isExpanded(node.id);
        rows.add(
          _FileTreeRow(
            key: ValueKey(node.id),
            node: node,
            style: style,
            inset: (widget.indent ?? style?.indent ?? 16) * depth,
            expanded: expanded,
            selected: widget.selectedId == node.id,
            focused: _showFocus && _focusedId == node.id,
            onTap: () {
              if (node.isFolder) _toggleNode(node.id);
              _selectNode(node.id);
            },
          ),
        );
        if (expanded) add(node.children ?? const [], depth + 1);
      }
    }

    add(widget.nodes, 0);
    return FocusableActionDetector(
      focusNode: _focusNode,
      onFocusChange: _onFocusChange,
      onShowFocusHighlight: (shown) => setState(() => _showFocus = shown),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: rows,
      ),
    );
  }
}

class _FileTreeRow extends StatefulWidget {
  final RefractionFileTreeNode node;
  final RefractionFileTreeStyle? style;
  final double inset;
  final bool expanded;
  final bool selected;
  final bool focused;
  final VoidCallback onTap;

  const _FileTreeRow({
    super.key,
    required this.node,
    required this.style,
    required this.inset,
    required this.expanded,
    required this.selected,
    required this.focused,
    required this.onTap,
  });

  @override
  State<_FileTreeRow> createState() => _FileTreeRowState();
}

class _FileTreeRowState extends State<_FileTreeRow> {
  bool _hovered = false;
  bool _pressed = false;

  void _press(bool pressed) => setState(() => _pressed = pressed);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = widget.style;
    final node = widget.node;
    final selected = widget.selected;

    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusSm);
    final ringWidth = style?.focusRingWidth ?? theme.focusRingWidth;
    final gap = style?.gap ?? 6;
    final iconSize = style?.iconSize ?? 16;
    final foreground = selected
        ? style?.selectedForeground ?? colors.accentForeground
        : style?.foreground ?? colors.foreground;
    final hover = style?.hoverBackground ?? colors.muted;
    final fill = selected
        ? style?.selectedBackground ?? colors.accent
        : _pressed
        ? style?.pressedBackground ??
              Color.lerp(colors.muted, colors.foreground, 0.06)!
        : _hovered
        ? hover
        : hover.withValues(alpha: 0);
    var text = theme.resolvedTypography.body.merge(style?.textStyle);
    if (selected) {
      text = text
          .copyWith(fontWeight: FontWeight.w500)
          .merge(style?.selectedTextStyle);
    }

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        expanded: node.isFolder ? widget.expanded : null,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onTapDown: (_) => _press(true),
            onTapUp: (_) => _press(false),
            onTapCancel: () => _press(false),
            child: AnimatedContainer(
              duration: motionOf(context),
              curve: theme.motionCurve,
              constraints: BoxConstraints(
                minHeight: style?.rowHeight ?? theme.controlHeightSm,
              ),
              padding:
                  (style?.padding ??
                          EdgeInsets.symmetric(
                            horizontal: theme.spacingSm,
                            vertical: theme.spacingXs,
                          ))
                      .add(EdgeInsetsDirectional.only(start: widget.inset)),
              decoration: BoxDecoration(color: fill, borderRadius: radius),
              // Inside the row: a scrolling sidebar would cut an outer ring off.
              foregroundDecoration: focusRing(
                shown: widget.focused,
                color: style?.focusRingColor ?? colors.ring,
                width: ringWidth,
                borderRadius: radius,
                gap: -ringWidth,
              ),
              child: IconTheme.merge(
                data: IconThemeData(
                  size: iconSize,
                  color: selected
                      ? foreground
                      : style?.iconColor ?? colors.mutedForeground,
                ),
                child: Row(
                  spacing: gap,
                  children: [
                    if (node.isFolder)
                      AnimatedRotation(
                        duration: motionOf(context),
                        curve: theme.motionCurve,
                        turns: !widget.expanded
                            ? 0
                            : Directionality.of(context) == TextDirection.rtl
                            ? -0.25
                            : 0.25,
                        child: const Icon(Icons.keyboard_arrow_right),
                      )
                    else
                      SizedBox(width: iconSize),
                    node.icon ??
                        Icon(
                          !node.isFolder
                              ? Icons.insert_drive_file_outlined
                              : widget.expanded
                              ? Icons.folder_open
                              : Icons.folder_outlined,
                        ),
                    Expanded(
                      child: Text(
                        node.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.copyWith(color: foreground),
                      ),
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

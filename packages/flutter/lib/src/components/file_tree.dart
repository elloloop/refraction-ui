import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/focus_ring.dart';
import '../internal/modifier_keys.dart';
import '../internal/name_text.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../internal/line_icons.dart';

/// A single node in a [RefractionFileTree].
///
/// Can represent either a file or a folder (which can contain [children]).
class RefractionFileTreeNode {
  /// Unique identifier for this node.
  final String id;

  /// The text displayed for this node.
  final String label;

  /// Whether this node is a folder, which opens and closes. A node with
  /// [children] always is one, also when the list is empty.
  final bool isFolder;

  /// What is in the folder.
  final List<RefractionFileTreeNode>? children;

  /// Optional icon to display next to the label. If null, a default folder
  /// or file icon is used based on [isFolder] and expanded state.
  final Widget? icon;

  /// Greys the node out. It stays in sight, but is not selected, opened or
  /// closed.
  final bool disabled;

  /// Creates a file tree node.
  const RefractionFileTreeNode({
    required this.id,
    required this.label,
    bool isFolder = false,
    this.children,
    this.icon,
    this.disabled = false,
  }) : isFolder = isFolder || children != null;
}

/// The look of a [RefractionFileTree].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionFileTreeStyle
    extends RefractionComponentStyle<RefractionFileTreeStyle> {
  /// The least height of a row, 28 by default. On a phone or a tablet a row is
  /// never less than 44 high.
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

  /// How much of a disabled row is left to see.
  final double? disabledOpacity;

  /// How long hover, press and the turn of a chevron take.
  final Duration? duration;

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
    this.disabledOpacity,
    this.duration,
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
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      duration: duration ?? other.duration,
    );
  }
}

/// Files in their folders, as in the side bar of an editor.
///
/// Folders open and close, and one row is selected. The tree keeps track of
/// both itself, from [initialExpandedIds] and [initialSelectedId] on, unless
/// [expandedIds] and [selectedId] say what is open and selected.
///
/// Tab goes to the tree once. The arrow keys, Home and End move between the
/// rows; the arrow key a chevron points to opens a folder and the other one
/// closes it. Enter and Space do what a press does: they select a row, and
/// open or close a folder.
class RefractionFileTree extends StatefulWidget {
  /// The root-level nodes of the tree.
  final List<RefractionFileTreeNode> nodes;

  /// Set of currently expanded folder node IDs. If provided, the tree's
  /// expansion state is completely controlled by the parent.
  final Set<String>? expandedIds;

  /// The folders that are open at first, when [expandedIds] is null.
  final Set<String> initialExpandedIds;

  /// The ID of the selected node. When null, the tree keeps track itself.
  final String? selectedId;

  /// The node that is selected at first, when [selectedId] is null.
  final String? initialSelectedId;

  /// Called with the ids of all open folders when one opens or closes.
  final ValueChanged<Set<String>>? onExpandedChange;

  /// Called with the id of the file or folder that was chosen.
  final ValueChanged<String>? onSelectionChange;

  /// Callback fired when a node is tapped (whether it's a file or folder).
  @Deprecated('Use onSelectionChange')
  final ValueChanged<String>? onNodeSelect;

  /// What a screen reader says of how deep a row lies, from its level, 1 at
  /// the top.
  final String Function(int level) levelLabel;

  /// Callback fired when a folder's expansion state is toggled.
  @Deprecated('Use onExpandedChange, which is given all open folders')
  final ValueChanged<String>? onNodeToggle;

  /// What a screen reader calls the tree.
  final String semanticLabel;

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
    this.initialExpandedIds = const {},
    this.selectedId,
    this.initialSelectedId,
    this.onExpandedChange,
    this.onSelectionChange,
    @Deprecated('Use onSelectionChange') this.onNodeSelect,
    @Deprecated('Use onExpandedChange, which is given all open folders')
    this.onNodeToggle,
    this.semanticLabel = 'File tree',
    this.levelLabel = _level,
    this.indent,
    this.style,
  });

  @override
  State<RefractionFileTree> createState() => _RefractionFileTreeState();
}

class _RefractionFileTreeState extends State<RefractionFileTree> {
  late Set<String> _internalExpandedIds = {
    ...widget.expandedIds ?? widget.initialExpandedIds,
  };

  Set<String> get _expandedIds => widget.expandedIds ?? _internalExpandedIds;

  late String? _internalSelectedId = widget.initialSelectedId;

  String? get _selectedId => widget.selectedId ?? _internalSelectedId;

  /// The row the keys act on while the tree has the focus.
  String? _focusedId;

  /// Whether the tree has the focus.
  bool _hasFocus = false;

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
    if (widget.selectedId != oldWidget.selectedId) {
      _internalSelectedId = widget.selectedId;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  bool _isExpanded(String id) => _expandedIds.contains(id);

  void _toggleNode(String id) {
    final expandedIds = {..._expandedIds};
    if (!expandedIds.remove(id)) expandedIds.add(id);
    if (widget.expandedIds == null) {
      setState(() => _internalExpandedIds = expandedIds);
    }
    widget.onExpandedChange?.call(expandedIds);
    // ignore: deprecated_member_use_from_same_package
    widget.onNodeToggle?.call(id);
  }

  void _selectNode(String id) {
    if (_selectedId == id) return;
    if (widget.selectedId == null) setState(() => _internalSelectedId = id);
    widget.onSelectionChange?.call(id);
    // ignore: deprecated_member_use_from_same_package
    widget.onNodeSelect?.call(id);
  }

  /// What a press on [node] does, and Enter and Space on it.
  void _choose(RefractionFileTreeNode node) {
    if (node.disabled) return;
    // Selected first, so that whoever hears of the folder knows of it.
    _selectNode(node.id);
    if (node.isFolder) _toggleNode(node.id);
  }

  void _press(RefractionFileTreeNode node) {
    setState(() => _focusedId = node.id);
    if (!_focusNode.hasFocus) _focusNode.requestFocus();
    _choose(node);
  }

  void _onFocusChange(bool focused) {
    setState(() => _hasFocus = focused);
    if (!focused) return;
    // Tab enters at the row left last, else at the selected one, else the first.
    final visible = {for (final node in _flattenTree(widget.nodes)) node.id};
    if (visible.isEmpty || visible.contains(_focusedId)) return;
    setState(
      () => _focusedId = visible.contains(_selectedId)
          ? _selectedId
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
    if (event is KeyUpEvent || shortcutModifierHeld()) {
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

    final rtl = Directionality.of(context) == TextDirection.rtl;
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
        if (row != null) _choose(row);
      case LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.arrowLeft:
        if (row == null) break;
        // The arrow key the chevron of a closed folder points to goes in.
        if ((event.logicalKey == LogicalKeyboardKey.arrowRight) != rtl) {
          if (!row.isFolder) break;
          if (!open) {
            if (!row.disabled) _toggleNode(row.id);
          } else if (row.children?.isNotEmpty ?? false) {
            focus(rows[index + 1].id);
          }
        } else if (open && !row.disabled) {
          _toggleNode(row.id);
        } else {
          focus(_findParentId(widget.nodes, row.id));
        }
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
            level: widget.levelLabel(depth + 1),
            expanded: expanded,
            selected: _selectedId == node.id,
            focused: _hasFocus && _focusedId == node.id,
            showFocus: _showFocus,
            onTap: () => _press(node),
          ),
        );
        if (expanded) add(node.children ?? const [], depth + 1);
      }
    }

    add(widget.nodes, 0);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        focusNode: _focusNode,
        // The row the keys act on says that it has the focus.
        includeFocusSemantics: false,
        onFocusChange: _onFocusChange,
        onShowFocusHighlight: (shown) => setState(() => _showFocus = shown),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: rows,
        ),
      ),
    );
  }
}

String _level(int level) => 'Level $level';

class _FileTreeRow extends StatefulWidget {
  final RefractionFileTreeNode node;
  final RefractionFileTreeStyle? style;
  final double inset;

  /// How deep the row lies, in words.
  final String level;
  final bool expanded;
  final bool selected;

  /// Whether the keys act on this row.
  final bool focused;

  /// Whether the focus is drawn: it came by the keyboard.
  final bool showFocus;
  final VoidCallback onTap;

  const _FileTreeRow({
    super.key,
    required this.node,
    required this.style,
    required this.inset,
    required this.level,
    required this.expanded,
    required this.selected,
    required this.focused,
    required this.showFocus,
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
  void didUpdateWidget(_FileTreeRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.focused || oldWidget.focused || !widget.showFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final policy in [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        Scrollable.ensureVisible(context, alignmentPolicy: policy);
      }
    });
  }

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
        : _pressed && !node.disabled
        ? style?.pressedBackground ??
              Color.lerp(colors.muted, colors.foreground, 0.06)!
        : _hovered && !node.disabled
        ? hover
        : hover.withValues(alpha: 0);
    final duration = motionOf(context, style?.duration);
    final enabled = !node.disabled;
    var text = theme.resolvedTypography.body
        .copyWith(height: 1.375)
        .merge(style?.textStyle);
    if (selected) {
      text = text
          .copyWith(fontWeight: FontWeight.w500)
          .merge(style?.selectedTextStyle);
    }

    Widget row = AnimatedContainer(
      duration: duration,
      curve: theme.motionCurve,
      constraints: BoxConstraints(
        minHeight: TouchArea.byFinger(context)
            // A finger needs its room, whatever height is asked for.
            ? math.max(theme.controlHeightLg, style?.rowHeight ?? 0)
            : style?.rowHeight ?? 28,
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
        shown: widget.focused && widget.showFocus,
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
                duration: duration,
                curve: theme.motionCurve,
                // Shut, it points to where the tree goes on, and turns from
                // there down.
                turns: widget.expanded
                    ? 0.25
                    : Directionality.of(context) == TextDirection.rtl
                    ? 0.5
                    : 0,
                child: const RefractionIcon(RefractionIcons.treeChevron),
              )
            else
              SizedBox(width: iconSize),
            if (node.icon case final icon?)
              // In the room of an icon, so that names start on one line.
              SizedBox.square(
                dimension: iconSize,
                child: FittedBox(fit: BoxFit.scaleDown, child: icon),
              )
            else
              RefractionIcon(
                !node.isFolder
                    ? RefractionIcons.uploadFile
                    : widget.expanded
                    ? RefractionIcons.folderOpen
                    : RefractionIcons.folder,
              ),
            Expanded(
              child: NameText(
                node.label,
                style: text.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
    if (!enabled) {
      row = Opacity(
        opacity: style?.disabledOpacity ?? theme.disabledOpacity,
        child: row,
      );
    }

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: selected,
        hint: widget.level,
        expanded: node.isFolder ? widget.expanded : null,
        focusable: true,
        focused: widget.focused,
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? widget.onTap : null,
            onTapDown: enabled ? (_) => _press(true) : null,
            onTapUp: enabled ? (_) => _press(false) : null,
            onTapCancel: enabled ? () => _press(false) : null,
            child: row,
          ),
        ),
      ),
    );
  }
}

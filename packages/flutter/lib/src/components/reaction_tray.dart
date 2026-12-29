import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/menu_look.dart';
import '../internal/pressable.dart';
import '../internal/roving_grid.dart';
import '../theme/refraction_component_style.dart';
import 'dropdown_menu.dart';
import '../internal/line_icons.dart';

/// One reaction in a [RefractionReactionTray].
@immutable
class RefractionReactionOption {
  /// What tells this reaction from the others.
  final String id;

  /// The reaction, usually a [Text] with one emoji. It takes its size from the
  /// tray.
  final Widget glyph;

  /// The name of the reaction, for a screen reader and the tooltip.
  final String label;

  /// Whether the reader has already reacted with it.
  final bool isActive;

  /// Creates a reaction.
  const RefractionReactionOption({
    required this.id,
    required this.glyph,
    required this.label,
    this.isActive = false,
  });
}

/// The look of a [RefractionReactionTray].
///
/// What a field leaves out comes from the theme's tokens.
///
/// ```dart
/// RefractionReactionTrayStyle(
///   menu: RefractionMenuStyle(borderRadius: BorderRadius.circular(32)),
///   gap: 8,
/// )
/// ```
class RefractionReactionTrayStyle
    extends RefractionComponentStyle<RefractionReactionTrayStyle> {
  /// The surface, the corners of a reaction, and what is under the pointer:
  /// the look that every menu has.
  final RefractionMenuStyle? menu;

  /// The room between the reactions.
  final double? gap;

  /// The width and height of a reaction, at least 44.
  final double? cellSize;

  /// How large a glyph is drawn.
  final double? glyphSize;

  /// The size of the arrow that shows the rest.
  final double? iconSize;

  /// The fill of a reaction that is the reader's.
  final Color? selectedBackground;

  /// The fill of a reaction that is the reader's, under the pointer.
  final Color? selectedHoverBackground;

  /// The outline of a reaction that is the reader's.
  final Color? selectedBorderColor;

  /// The width of that outline.
  final double? selectedBorderWidth;

  /// Creates a style. Everything is optional.
  const RefractionReactionTrayStyle({
    this.menu,
    this.gap,
    this.cellSize,
    this.glyphSize,
    this.iconSize,
    this.selectedBackground,
    this.selectedHoverBackground,
    this.selectedBorderColor,
    this.selectedBorderWidth,
  });

  @override
  RefractionReactionTrayStyle merge(RefractionReactionTrayStyle? other) {
    if (other == null) return this;
    return RefractionReactionTrayStyle(
      menu: menu?.merge(other.menu) ?? other.menu,
      gap: gap ?? other.gap,
      cellSize: cellSize ?? other.cellSize,
      glyphSize: glyphSize ?? other.glyphSize,
      iconSize: iconSize ?? other.iconSize,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      selectedHoverBackground:
          selectedHoverBackground ?? other.selectedHoverBackground,
      selectedBorderColor: selectedBorderColor ?? other.selectedBorderColor,
      selectedBorderWidth: selectedBorderWidth ?? other.selectedBorderWidth,
    );
  }
}

/// A few reactions to choose from, with the rest behind a button.
///
/// It is one stop for the Tab key; the arrow keys move inside it. In a narrow
/// place it puts fewer reactions in a row.
///
/// ```dart
/// RefractionReactionTray(
///   options: const [
///     RefractionReactionOption(id: '+1', glyph: Text('👍'), label: 'Thumbs up'),
///     RefractionReactionOption(id: 'heart', glyph: Text('❤️'), label: 'Heart'),
///   ],
///   onSelected: (option) => react(option.id),
/// )
/// ```
///
/// See also:
///
///  * [RefractionReactionBar], the reactions that people gave.
///  * [RefractionEmojiPicker], every emoji.
class RefractionReactionTray extends StatefulWidget {
  /// The reactions, the most used first.
  final List<RefractionReactionOption> options;

  /// Called with the reaction that the reader chooses.
  final ValueChanged<RefractionReactionOption>? onSelected;

  /// How many reactions are shown before the button for the rest.
  final int inlineCount;

  /// Whether the rest are shown at first.
  final bool initiallyExpanded;

  /// The name of the button that shows the rest.
  final String moreLabel;

  /// The name of that button while the rest are shown.
  final String fewerLabel;

  /// The width and height of a reaction, at least 44. Defaults to that of the
  /// [style], and then to 44.
  final double? cellSize;

  /// How large a glyph is drawn, never larger than its cell. Defaults to that
  /// of the [style], and then to 24.
  final double? glyphSize;

  /// Whether the first reaction takes the focus.
  final bool autofocus;

  /// The name of the tray for a screen reader.
  final String semanticLabel;

  /// The look of this one tray. What it leaves out comes from the
  /// [RefractionReactionTrayStyle] of the theme, and then from its tokens.
  final RefractionReactionTrayStyle? style;

  /// Creates a tray of reactions.
  const RefractionReactionTray({
    super.key,
    required this.options,
    this.onSelected,
    this.inlineCount = 6,
    this.initiallyExpanded = false,
    this.moreLabel = 'More reactions',
    this.fewerLabel = 'Fewer reactions',
    this.cellSize,
    this.glyphSize,
    this.autofocus = false,
    this.semanticLabel = 'Reactions',
    this.style,
  }) : assert(inlineCount >= 0, 'inlineCount must not be negative'),
       assert(
         cellSize == null || cellSize >= _leastCell,
         'a finger needs 44 pixels',
       ),
       assert(glyphSize == null || glyphSize > 0, 'a glyph has a size');

  static const _leastCell = 44.0;

  @override
  State<RefractionReactionTray> createState() => _RefractionReactionTrayState();
}

class _RefractionReactionTrayState extends State<RefractionReactionTray> {
  final _focus = RovingGridFocus();
  late bool _expanded = widget.initiallyExpanded;
  String? _popping;
  Timer? _pop;

  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.focus(0);
      });
    }
  }

  @override
  void dispose() {
    _pop?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _select(RefractionReactionOption option) {
    widget.onSelected?.call(option);
    if (MediaQuery.disableAnimationsOf(context)) return;
    _pop?.cancel();
    setState(() => _popping = option.id);
    _pop = Timer(const Duration(milliseconds: 180), () {
      setState(() => _popping = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final look = MenuLook.of(context, style?.menu);
    final gap = style?.gap ?? look.theme.spacingXs;
    // It grows with the reader's text size, as the web's tray does with theirs.
    final cellSize = MediaQuery.textScalerOf(context).scale(
      math.max(
        RefractionReactionTray._leastCell,
        widget.cellSize ?? style?.cellSize ?? 0,
      ),
    );
    final edges = look.padding.horizontal + 2 * look.borderWidth;
    return LayoutBuilder(
      builder: (context, constraints) {
        final total = widget.options.length;
        final step = cellSize + gap;
        final fit = constraints.hasBoundedWidth
            ? math.max(1, (constraints.maxWidth - edges + gap) ~/ step)
            : total + 1;
        // The button for the rest takes a cell of the first row.
        final wanted = math.min(widget.inlineCount, total);
        final inline = wanted < total || wanted > fit
            ? math.min(wanted, fit - 1)
            : wanted;
        final overflow = inline < total;
        final columns = math.max(1, overflow ? inline + 1 : inline);
        Widget option(RefractionReactionOption option, FocusNode node) =>
            _option(option, node, look, style, cellSize);
        final cells = <Widget Function(FocusNode)>[
          for (final each in widget.options.take(inline))
            (node) => option(each, node),
          if (overflow) ...[
            (node) => _toggle(inline, node, look, style, cellSize),
            if (_expanded)
              for (final each in widget.options.skip(inline))
                (node) => option(each, node),
          ],
        ];
        _focus.resize(cells.length);
        return _grid(cells, columns, look, gap);
      },
    );
  }

  Widget _grid(
    List<Widget Function(FocusNode)> cells,
    int columns,
    MenuLook look,
    double gap,
  ) {
    final direction = Directionality.of(context);
    // As wide as its columns, also where the parent stretches it.
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.table,
        label: widget.semanticLabel,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: (_, event) =>
              _focus.onKey(event, columns: columns, direction: direction),
          child: Container(
            padding: look.padding,
            decoration: look.surface(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [
                for (var row = 0; row < cells.length; row += columns)
                  Semantics(
                    container: true,
                    explicitChildNodes: true,
                    role: SemanticsRole.row,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: gap,
                      children: [
                        for (
                          var i = row;
                          i < math.min(row + columns, cells.length);
                          i++
                        )
                          Semantics(
                            container: true,
                            explicitChildNodes: true,
                            role: SemanticsRole.cell,
                            child: cells[i](_focus[i]),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell({
    required double size,
    required String label,
    required FocusNode focusNode,
    required VoidCallback onPressed,
    required MenuLook look,
    required Widget Function(bool hovered) child,
    Color? background,
    Color? hoverBackground,
    BoxBorder? border,
    bool selected = false,
    bool? expanded,
  }) {
    final ringWidth = look.theme.focusRingWidth;
    return LabelTooltip(
      label: label,
      child: Pressable(
        focusNode: focusNode,
        onPressed: onPressed,
        builder: (context, hovered, focused) => Semantics(
          label: label,
          selected: selected ? true : null,
          expanded: expanded,
          child: AnimatedContainer(
            duration: motionOf(context),
            curve: look.theme.motionCurve,
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: hovered
                  ? hoverBackground ?? look.activeBackground
                  : background,
              borderRadius: look.itemBorderRadius,
              border: border,
            ),
            // Inside the edge: the reactions stand close, and a ring around
            // one would touch the next.
            foregroundDecoration: focusRing(
              shown: focused,
              color: look.ringColor,
              width: ringWidth,
              borderRadius: look.itemBorderRadius,
              gap: -ringWidth,
            ),
            child: ExcludeSemantics(child: child(hovered)),
          ),
        ),
      ),
    );
  }

  Widget _option(
    RefractionReactionOption option,
    FocusNode node,
    MenuLook look,
    RefractionReactionTrayStyle? style,
    double cellSize,
  ) {
    final theme = look.theme;
    final glyphSize = math.min(
      cellSize,
      MediaQuery.textScalerOf(
        context,
      ).scale(widget.glyphSize ?? style?.glyphSize ?? 24),
    );
    final selected = option.isActive;
    Color tint(double alpha) => Color.alphaBlend(
      theme.colors.primary.withValues(alpha: alpha),
      look.background,
    );
    return _cell(
      size: cellSize,
      label: option.label,
      focusNode: node,
      onPressed: () => _select(option),
      look: look,
      selected: selected,
      background: selected ? style?.selectedBackground ?? tint(0.08) : null,
      hoverBackground: selected
          ? style?.selectedHoverBackground ??
                style?.selectedBackground ??
                tint(0.16)
          : null,
      border: selected
          ? Border.all(
              color: style?.selectedBorderColor ?? theme.colors.primary,
              width: style?.selectedBorderWidth ?? look.borderWidth,
            )
          : null,
      child: (hovered) {
        final ink = hovered && !selected
            ? look.activeForeground
            : look.foreground;
        return AnimatedScale(
          scale: _popping == option.id ? 1.25 : 1,
          duration: motionOf(context),
          curve: theme.motionCurve,
          // Sized with the cell above, so it is not scaled once more.
          child: MediaQuery.withNoTextScaling(
            child: IconTheme.merge(
              data: IconThemeData(size: glyphSize, color: ink),
              child: DefaultTextStyle(
                style: theme.textStyle.copyWith(
                  color: ink,
                  fontSize: glyphSize,
                  height: 1,
                ),
                child: option.glyph,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _toggle(
    int index,
    FocusNode node,
    MenuLook look,
    RefractionReactionTrayStyle? style,
    double cellSize,
  ) => _cell(
    size: cellSize,
    label: _expanded ? widget.fewerLabel : widget.moreLabel,
    focusNode: node,
    onPressed: () => setState(() {
      _expanded = !_expanded;
      _focus.current = index;
    }),
    look: look,
    expanded: _expanded,
    child: (hovered) => AnimatedRotation(
      turns: _expanded ? 0.5 : 0,
      duration: motionOf(context),
      curve: look.theme.motionCurve,
      child: RefractionIcon(
        RefractionIcons.chevronDown,
        size: style?.iconSize ?? 20,
        color: hovered ? look.activeForeground : look.iconColor,
      ),
    ),
  );
}

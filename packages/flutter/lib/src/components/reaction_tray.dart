import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../internal/label_tooltip.dart';
import '../internal/pressable.dart';
import '../internal/roving_grid.dart';
import '../theme/refraction_theme.dart';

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

  /// The width and height of a reaction, at least 44.
  final double cellSize;

  /// How large a glyph is drawn.
  final double glyphSize;

  /// Whether the first reaction takes the focus.
  final bool autofocus;

  /// The name of the tray for a screen reader.
  final String semanticLabel;

  /// Creates a tray of reactions.
  const RefractionReactionTray({
    super.key,
    required this.options,
    this.onSelected,
    this.inlineCount = 6,
    this.initiallyExpanded = false,
    this.moreLabel = 'More reactions',
    this.fewerLabel = 'Fewer reactions',
    this.cellSize = 44,
    this.glyphSize = 24,
    this.autofocus = false,
    this.semanticLabel = 'Reactions',
  }) : assert(inlineCount >= 0, 'inlineCount must not be negative'),
       assert(cellSize >= 44, 'a finger needs 44 pixels'),
       assert(glyphSize > 0 && glyphSize <= cellSize, 'glyphs fit in a cell');

  @override
  State<RefractionReactionTray> createState() => _RefractionReactionTrayState();
}

class _RefractionReactionTrayState extends State<RefractionReactionTray> {
  static const double _gap = 4;

  /// The space and the border around the cells, on both sides.
  static const double _edges = 10;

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
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final total = widget.options.length;
      final step = widget.cellSize + _gap;
      final fit = constraints.hasBoundedWidth
          ? math.max(1, (constraints.maxWidth - _edges + _gap) ~/ step)
          : total + 1;
      // The button for the rest takes a cell of the first row.
      final wanted = math.min(widget.inlineCount, total);
      final inline = wanted < total || wanted > fit
          ? math.min(wanted, fit - 1)
          : wanted;
      final overflow = inline < total;
      final columns = math.max(1, overflow ? inline + 1 : inline);
      final cells = <Widget Function(FocusNode)>[
        for (final option in widget.options.take(inline))
          (node) => _option(option, node),
        if (overflow) ...[
          (node) => _toggle(inline, node),
          if (_expanded)
            for (final option in widget.options.skip(inline))
              (node) => _option(option, node),
        ],
      ];
      _focus.resize(cells.length);
      return _grid(cells, columns);
    },
  );

  Widget _grid(List<Widget Function(FocusNode)> cells, int columns) {
    final theme = context.refractionTheme;
    final direction = Directionality.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: (_, event) =>
            _focus.onKey(event, columns: columns, direction: direction),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: theme.colors.popover,
            borderRadius: BorderRadius.circular(theme.radiusLg),
            border: Border.all(color: theme.colors.border),
            boxShadow: theme.elevationMd,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _gap,
            children: [
              for (var row = 0; row < cells.length; row += columns)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: _gap,
                  children: [
                    for (
                      var i = row;
                      i < math.min(row + columns, cells.length);
                      i++
                    )
                      cells[i](_focus[i]),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cell({
    required String label,
    required FocusNode focusNode,
    required VoidCallback onPressed,
    required Color? background,
    required Widget child,
    Color? border,
    bool? toggled,
    bool? expanded,
  }) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return LabelTooltip(
      label: label,
      child: Pressable(
        focusNode: focusNode,
        onPressed: onPressed,
        builder: (context, hovered, focused) => Semantics(
          label: label,
          toggled: toggled,
          expanded: expanded,
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 150),
            width: widget.cellSize,
            height: widget.cellSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: hovered && border == null ? colors.accent : background,
              borderRadius: BorderRadius.circular(theme.radiusLg),
              border: Border.all(
                color: focused ? colors.ring : border ?? Colors.transparent,
                width: 2,
              ),
            ),
            child: ExcludeSemantics(child: child),
          ),
        ),
      ),
    );
  }

  Widget _option(RefractionReactionOption option, FocusNode node) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return _cell(
      label: option.label,
      focusNode: node,
      onPressed: () => _select(option),
      toggled: option.isActive,
      background: option.isActive
          ? colors.primary.withValues(alpha: 0.1)
          : null,
      border: option.isActive ? colors.primary : null,
      child: AnimatedScale(
        scale: _popping == option.id ? 1.25 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        // The cell has one size, so the glyph has one as well.
        child: MediaQuery.withNoTextScaling(
          child: IconTheme.merge(
            data: IconThemeData(
              size: widget.glyphSize,
              color: colors.foreground,
            ),
            child: DefaultTextStyle(
              style: theme.textStyle.copyWith(
                color: colors.foreground,
                fontSize: widget.glyphSize,
                height: 1,
              ),
              child: option.glyph,
            ),
          ),
        ),
      ),
    );
  }

  Widget _toggle(int index, FocusNode node) {
    final colors = context.refractionColors;
    return _cell(
      label: _expanded ? widget.fewerLabel : widget.moreLabel,
      focusNode: node,
      onPressed: () => setState(() {
        _expanded = !_expanded;
        _focus.current = index;
      }),
      expanded: _expanded,
      background: colors.muted,
      child: AnimatedRotation(
        turns: _expanded ? 0.5 : 0,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 150),
        child: Icon(
          Icons.keyboard_arrow_down,
          size: 20,
          color: colors.mutedForeground,
        ),
      ),
    );
  }
}

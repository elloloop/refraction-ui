import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/announce.dart';
import '../internal/focus_ring.dart';
import '../internal/said_region.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// Builder function for rendering items inside a [RefractionSortableList].
typedef RefractionSortableItemBuilder<T> =
    Widget Function(T item, {required int index, required Widget dragHandle});

/// The look of a [RefractionSortableList], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
class RefractionSortableListStyle
    extends RefractionComponentStyle<RefractionSortableListStyle> {
  /// The room between the rows.
  final double? spacing;

  /// The fill of a row.
  final Color? background;

  /// The outline of a row.
  final Color? borderColor;

  /// The width of the outline.
  final double? borderWidth;

  /// The corners of a row.
  final BorderRadius? borderRadius;

  /// The shadow of a row in its place.
  final List<BoxShadow>? shadow;

  /// The least height of a row.
  final double? minHeight;

  /// The room around the content of a row.
  final EdgeInsetsGeometry? padding;

  /// The room between the grip and the content.
  final double? gripGap;

  /// The text of a row, on top of the theme's text.
  final TextStyle? textStyle;

  /// The grip.
  final Color? gripColor;

  /// The grip under the pointer.
  final Color? gripHoverColor;

  /// The fill behind the grip under the pointer.
  final Color? gripHoverBackground;

  /// The corners of that fill, and of the focus ring.
  final BorderRadius? gripBorderRadius;

  /// The focus ring of the grip.
  final Color? focusRingColor;

  /// The time a change of the grip takes.
  final Duration? duration;

  /// The fill of the row that is being dragged.
  final Color? draggingBackground;

  /// The outline of the row that is being dragged.
  final Color? draggingBorderColor;

  /// The shadow of the row that is being dragged.
  final List<BoxShadow>? draggingShadow;

  /// Creates a style. Everything is optional.
  const RefractionSortableListStyle({
    this.spacing,
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.minHeight,
    this.padding,
    double? gripGap,
    @Deprecated('Use gripGap') double? gap,
    this.textStyle,
    this.gripColor,
    this.gripHoverColor,
    this.gripHoverBackground,
    this.gripBorderRadius,
    this.focusRingColor,
    this.duration,
    this.draggingBackground,
    this.draggingBorderColor,
    this.draggingShadow,
  }) : gripGap = gripGap ?? gap;

  /// The room between the grip and the content.
  @Deprecated('Use gripGap')
  double? get gap => gripGap;

  @override
  RefractionSortableListStyle merge(RefractionSortableListStyle? other) {
    if (other == null) return this;
    return RefractionSortableListStyle(
      spacing: spacing ?? other.spacing,
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      minHeight: minHeight ?? other.minHeight,
      padding: padding ?? other.padding,
      gripGap: gripGap ?? other.gripGap,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      gripColor: gripColor ?? other.gripColor,
      gripHoverColor: gripHoverColor ?? other.gripHoverColor,
      gripHoverBackground: gripHoverBackground ?? other.gripHoverBackground,
      gripBorderRadius: gripBorderRadius ?? other.gripBorderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
      draggingBackground: draggingBackground ?? other.draggingBackground,
      draggingBorderColor: draggingBorderColor ?? other.draggingBorderColor,
      draggingShadow: draggingShadow ?? other.draggingShadow,
    );
  }
}

/// A generic, accessible drag-to-reorder vertical list.
///
/// Each row has a grip at its start to drag it by. With the keyboard on a grip
/// the arrow keys move its row by one place, and Home and End to the top and
/// the bottom. A screen reader has the same moves as actions of the row, and
/// says each new place.
///
/// The `dragHandle` that [renderItem] gets moves the row too, for content with
/// a grip of its own.
class RefractionSortableList<T> extends StatefulWidget {
  /// The ordered list of items to render.
  final List<T> items;

  /// Function to extract a unique key for each item.
  final dynamic Function(T item, int index) getKey;

  /// Builder function to render the custom UI content of a single item.
  final RefractionSortableItemBuilder<T> renderItem;

  /// Callback when items have been reordered. Receives the updated list.
  final void Function(List<T>)? onReorder;

  /// When true, disables drag and keyboard reordering, and dims the list.
  final bool disabled;

  /// The name of each grip. The text of its row follows it.
  final String gripLabel;

  /// What a screen reader says once a row stands in its new place. 1 is the
  /// top.
  final String Function(int position, int count) movedLabel;

  /// The name of the list for a screen reader.
  final String? semanticLabel;

  /// The look of this one list, before the theme's own style.
  final RefractionSortableListStyle? style;

  /// Creates a list whose rows can be dragged into another order.
  const RefractionSortableList({
    super.key,
    required this.items,
    required this.getKey,
    required this.renderItem,
    this.onReorder,
    this.disabled = false,
    this.gripLabel = 'Reorder item',
    this.movedLabel = _moved,
    this.semanticLabel,
    this.style,
  });

  static String _moved(int position, int count) =>
      'Moved to $position of $count';

  @override
  State<RefractionSortableList<T>> createState() =>
      _RefractionSortableListState<T>();
}

/// How far the box of a grip goes beyond its icon, which stands on the padding
/// of the row.
const double _gripOverhang = 6;

class _RefractionSortableListState<T> extends State<RefractionSortableList<T>> {
  /// What was said last, for a platform that reads it from the screen.
  String _said = '';

  void _reorder(int from, int to) {
    final onReorder = widget.onReorder;
    if (from == to || onReorder == null) return;
    final list = List<T>.of(widget.items);
    list.insert(to, list.removeAt(from));
    onReorder(list);
    final message = widget.movedLabel(to + 1, list.length);
    announce(context, message);
    if (needsLiveRegion(context)) setState(() => _said = message);
  }

  Widget _grip(int index, {required bool dragging}) => _Grip(
    index: index,
    count: widget.items.length,
    label: widget.gripLabel,
    disabled: widget.disabled,
    dragging: dragging,
    style: widget.style,
    onMove: (to) => _reorder(index, to),
  );

  /// The padding of a row, less what the grip's box takes of it.
  EdgeInsets _aroundGrip(BuildContext context, EdgeInsetsGeometry padding) {
    final text = Directionality.of(context);
    final inside = padding.resolve(text);
    double less(double side) => math.max(0, side - _gripOverhang);
    return switch (text) {
      TextDirection.ltr => inside.copyWith(left: less(inside.left)),
      TextDirection.rtl => inside.copyWith(right: less(inside.right)),
    };
  }

  /// The row at [index]. [lift] goes from 0, in its place, to 1, dragged.
  Widget _row(BuildContext context, int index, {double lift = 0}) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final background = style?.background ?? colors.card;
    final grip = _grip(index, dragging: lift > 0);
    return Padding(
      // Between rows only: none above the first or below the last.
      padding: EdgeInsets.only(
        top: index == 0 ? 0 : style?.spacing ?? theme.spacingXs,
      ),
      child: Container(
        constraints: BoxConstraints(
          minHeight: style?.minHeight ?? theme.controlHeightLg,
        ),
        decoration: BoxDecoration(
          color: Color.lerp(
            background,
            style?.draggingBackground ?? background,
            lift,
          ),
          borderRadius:
              style?.borderRadius ?? BorderRadius.circular(theme.radiusSm),
          border: Border.all(
            color: Color.lerp(
              style?.borderColor ?? colors.border,
              style?.draggingBorderColor ?? colors.ring,
              lift,
            )!,
            width: style?.borderWidth ?? theme.lineWidth,
          ),
          boxShadow: lift == 0
              ? style?.shadow
              : BoxShadow.lerpList(
                  style?.shadow,
                  style?.draggingShadow ?? theme.elevationLg,
                  lift,
                ),
        ),
        padding: _aroundGrip(
          context,
          style?.padding ??
              EdgeInsets.symmetric(
                horizontal: theme.spacingMd,
                vertical: theme.spacingSm,
              ),
        ),
        child: Row(
          spacing: math.max(
            0,
            (style?.gripGap ?? theme.spacingMd) - _gripOverhang,
          ),
          children: [
            grip,
            Expanded(
              child: DefaultTextStyle.merge(
                style: theme.resolvedTypography.body
                    .copyWith(
                      color: colors.cardForeground,
                      // Lines of 20, as of a label.
                      height: theme.resolvedTypography.label.height,
                    )
                    .merge(style?.textStyle),
                child: widget.renderItem(
                  widget.items[index],
                  index: index,
                  dragHandle: grip,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The row at [index] as an item of the list. What is in it is told as one,
  /// so that the button of its grip is named after the row.
  Widget _item(BuildContext context, int index, _RowKey key) => Semantics(
    key: ValueKey(key),
    // Told with the node the list makes for each row, right under its own.
    role: SemanticsRole.listItem,
    // The list keys a row by its place too; this keeps its focus as it moves.
    child: KeyedSubtree(
      key: key,
      child: MergeSemantics(
        child: Builder(builder: (context) => _row(context, index)),
      ),
    ),
  );

  /// A key for each row, one of its own even where two items share theirs.
  List<_RowKey> _keys() {
    final seen = <Object, int>{};
    return [
      for (final (index, item) in widget.items.indexed)
        _RowKey(
          this,
          widget.getKey(item, index),
          seen.update(
            widget.getKey(item, index),
            (times) => times + 1,
            ifAbsent: () => 0,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final keys = _keys();
    final list = CustomScrollView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverSemantics(
          container: true,
          role: SemanticsRole.list,
          label: widget.semanticLabel,
          sliver: SliverReorderableList(
            itemCount: widget.items.length,
            itemBuilder: (context, index) => _item(context, index, keys[index]),
            onReorderItem: _reorder,
            // The row is built again, so that its shadow follows its corners.
            proxyDecorator: (_, index, animation) => Material(
              type: MaterialType.transparency,
              child: AnimatedBuilder(
                animation: animation,
                builder: (context, _) => _row(
                  context,
                  index,
                  lift: Curves.easeOut.transform(animation.value),
                ),
              ),
            ),
          ),
        ),
      ],
    );
    return SaidRegion(
      said: _said,
      child: widget.disabled
          ? MouseRegion(
              cursor: SystemMouseCursors.forbidden,
              child: AbsorbPointer(
                child: Opacity(
                  opacity: context.refractionTheme.disabledOpacity,
                  child: list,
                ),
              ),
            )
          : list,
    );
  }
}

/// Names the row of an item, wherever it stands in its list.
class _RowKey extends GlobalKey {
  final State owner;
  final Object id;

  /// Which of the items with this [id] it is.
  final int nth;

  const _RowKey(this.owner, this.id, this.nth) : super.constructor();

  @override
  bool operator ==(Object other) =>
      other is _RowKey &&
      other.owner == owner &&
      other.id == id &&
      other.nth == nth;

  @override
  int get hashCode => Object.hash(owner, id, nth);
}

/// Moves a row by [step] places, or [far] to that end of the list.
class _MoveIntent extends Intent {
  final int step;
  final bool far;

  const _MoveIntent(this.step, {this.far = false});
}

/// What a row is dragged by, and moved with the keyboard.
class _Grip extends StatefulWidget {
  final int index;
  final int count;
  final String label;
  final bool disabled;

  /// Whether it is that of the row under the pointer.
  final bool dragging;

  final RefractionSortableListStyle? style;

  /// Brings its row to another place.
  final ValueChanged<int> onMove;

  const _Grip({
    required this.index,
    required this.count,
    required this.label,
    required this.disabled,
    required this.dragging,
    required this.style,
    required this.onMove,
  });

  @override
  State<_Grip> createState() => _GripState();
}

class _GripState extends State<_Grip> {
  static const _shortcuts = <ShortcutActivator, Intent>{
    SingleActivator(LogicalKeyboardKey.arrowUp): _MoveIntent(-1),
    SingleActivator(LogicalKeyboardKey.arrowLeft): _MoveIntent(-1),
    SingleActivator(LogicalKeyboardKey.arrowDown): _MoveIntent(1),
    SingleActivator(LogicalKeyboardKey.arrowRight): _MoveIntent(1),
    SingleActivator(LogicalKeyboardKey.home): _MoveIntent(-1, far: true),
    SingleActivator(LogicalKeyboardKey.end): _MoveIntent(1, far: true),
  };

  bool _hovered = false;
  bool _focused = false;

  void _move(_MoveIntent intent) {
    final last = widget.count - 1;
    final to = intent.far
        ? (intent.step < 0 ? 0 : last)
        : (widget.index + intent.step).clamp(0, last);
    if (to != widget.index) widget.onMove(to);
  }

  Widget _look(RefractionThemeData theme) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final isLit = !widget.disabled && (_hovered || widget.dragging);
    final borderRadius =
        style?.gripBorderRadius ??
        BorderRadius.circular(math.min(theme.radiusSm, 6));
    return AnimatedContainer(
      duration: motionOf(context, style?.duration),
      curve: theme.motionCurve,
      width: 16 + 2 * _gripOverhang,
      height: 16 + 2 * _gripOverhang,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isLit
            ? style?.gripHoverBackground ?? theme.colors.muted
            : (style?.gripHoverBackground ?? theme.colors.muted).withValues(
                alpha: 0,
              ),
        borderRadius: borderRadius,
      ),
      foregroundDecoration: focusRing(
        shown: _focused,
        color: style?.focusRingColor ?? theme.colors.ring,
        width: theme.focusRingWidth,
        borderRadius: borderRadius,
        gap: 0,
      ),
      child: CustomPaint(
        size: const Size.square(16),
        painter: _GripPainter(
          isLit
              ? style?.gripHoverColor ?? theme.colors.foreground
              : style?.gripColor ?? theme.colors.mutedForeground,
        ),
      ),
    );
  }

  /// What a screen reader offers besides the keys, which a phone has not.
  Map<CustomSemanticsAction, VoidCallback> _moves(BuildContext context) {
    final words = Localizations.of<WidgetsLocalizations>(
      context,
      WidgetsLocalizations,
    );
    if (widget.disabled || words == null) return const {};
    void to(int step, {bool far = false}) => _move(_MoveIntent(step, far: far));
    return {
      if (widget.index > 0) ...{
        CustomSemanticsAction(label: words.reorderItemToStart): () =>
            to(-1, far: true),
        CustomSemanticsAction(label: words.reorderItemUp): () => to(-1),
      },
      if (widget.index < widget.count - 1) ...{
        CustomSemanticsAction(label: words.reorderItemDown): () => to(1),
        CustomSemanticsAction(label: words.reorderItemToEnd): () =>
            to(1, far: true),
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final look = _look(context.refractionTheme);
    final semantics = Semantics(
      button: true,
      enabled: !widget.disabled,
      label: widget.label,
      customSemanticsActions: _moves(context),
      child: look,
    );
    if (widget.disabled) return semantics;
    return TouchArea(
      // The detector reports hover only after a key press on a touch device,
      // so a mouse on a tablet needs its own region.
      child: MouseRegion(
        cursor: widget.dragging
            ? SystemMouseCursors.grabbing
            : SystemMouseCursors.grab,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: FocusableActionDetector(
          mouseCursor: MouseCursor.defer,
          shortcuts: _shortcuts,
          actions: {
            _MoveIntent: CallbackAction<_MoveIntent>(
              onInvoke: (intent) {
                _move(intent);
                return null;
              },
            ),
          },
          onShowFocusHighlight: (shown) => setState(() => _focused = shown),
          child: ReorderableDragStartListener(
            index: widget.index,
            child: semantics,
          ),
        ),
      ),
    );
  }
}

/// Three lines, one above the other.
class _GripPainter extends CustomPainter {
  final Color color;

  const _GripPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (final y in const [4.0, 8.0, 12.0]) {
      canvas.drawLine(Offset(2, y), Offset(size.width - 2, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GripPainter oldDelegate) => color != oldDelegate.color;
}

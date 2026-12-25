import 'package:flutter/material.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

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

  /// The least height of a row.
  final double? minHeight;

  /// The room around the content of a row.
  final EdgeInsetsGeometry? padding;

  /// The room between the grip and the content.
  final double? gap;

  /// The text of a row, on top of the theme's text.
  final TextStyle? textStyle;

  /// The grip.
  final Color? gripColor;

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
    this.minHeight,
    this.padding,
    this.gap,
    this.textStyle,
    this.gripColor,
    this.draggingBorderColor,
    this.draggingShadow,
  });

  @override
  RefractionSortableListStyle merge(RefractionSortableListStyle? other) {
    if (other == null) return this;
    return RefractionSortableListStyle(
      spacing: spacing ?? other.spacing,
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      minHeight: minHeight ?? other.minHeight,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      gripColor: gripColor ?? other.gripColor,
      draggingBorderColor: draggingBorderColor ?? other.draggingBorderColor,
      draggingShadow: draggingShadow ?? other.draggingShadow,
    );
  }
}

/// A generic, accessible drag-to-reorder vertical list.
///
/// Users can drag elements to reorder them via the [dragHandle] exposed
/// in the [renderItem] builder function.
class RefractionSortableList<T> extends StatelessWidget {
  /// The ordered list of items to render.
  final List<T> items;

  /// Function to extract a unique key for each item.
  final dynamic Function(T item, int index) getKey;

  /// Builder function to render the custom UI content of a single item.
  final RefractionSortableItemBuilder<T> renderItem;

  /// Callback when items have been reordered. Receives the updated list.
  final void Function(List<T>)? onReorder;

  /// When true, disables drag reordering.
  final bool disabled;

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
    this.style,
  });

  Widget _grip(BuildContext context, int index) {
    final theme = context.refractionTheme;
    final color =
        RefractionComponentStyle.resolve(context, style)?.gripColor ??
        theme.colors.mutedForeground;
    final icon = SizedBox(
      width: theme.spacingXl,
      height: theme.controlHeightSm,
      child: Center(
        child: CustomPaint(
          size: const Size(12, 9),
          painter: _GripPainter(color),
        ),
      ),
    );
    if (disabled) return icon;
    return ReorderableDragStartListener(
      index: index,
      child: MouseRegion(cursor: SystemMouseCursors.grab, child: icon),
    );
  }

  /// The row at [index]. [lift] goes from 0, in its place, to 1, dragged.
  Widget _row(BuildContext context, int index, {double lift = 0}) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: (style?.spacing ?? theme.spacingXs) / 2,
      ),
      child: Container(
        constraints: BoxConstraints(
          minHeight: style?.minHeight ?? theme.controlHeightLg,
        ),
        decoration: BoxDecoration(
          color: style?.background ?? colors.card,
          borderRadius:
              style?.borderRadius ?? BorderRadius.circular(theme.radiusMd),
          border: Border.all(
            color: Color.lerp(
              style?.borderColor ?? colors.border,
              style?.draggingBorderColor ?? colors.ring,
              lift,
            )!,
            width: style?.borderWidth ?? theme.borderWidth,
          ),
          boxShadow: lift == 0
              ? null
              : BoxShadow.lerpList(
                  null,
                  style?.draggingShadow ?? theme.elevationLg,
                  lift,
                ),
        ),
        padding:
            style?.padding ??
            EdgeInsets.symmetric(
              horizontal: theme.spacingSm,
              vertical: theme.spacingXs,
            ),
        child: Row(
          spacing: style?.gap ?? theme.spacingSm,
          children: [
            _grip(context, index),
            Expanded(
              child: DefaultTextStyle.merge(
                style: theme.resolvedTypography.body
                    .copyWith(color: colors.cardForeground)
                    .merge(style?.textStyle),
                child: renderItem(
                  items[index],
                  index: index,
                  dragHandle: _grip(context, index),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _reorder(int from, int to) {
    final list = List<T>.of(items);
    list.insert(to, list.removeAt(from));
    onReorder?.call(list);
  }

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: disabled ? context.refractionTheme.disabledOpacity : 1,
    child: AbsorbPointer(
      absorbing: disabled,
      child: ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        itemCount: items.length,
        itemBuilder: (context, index) => KeyedSubtree(
          key: ValueKey(getKey(items[index], index)),
          child: Builder(builder: (context) => _row(context, index)),
        ),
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
  );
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
    for (final y in [0.75, size.height / 2, size.height - 0.75]) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GripPainter oldDelegate) => color != oldDelegate.color;
}

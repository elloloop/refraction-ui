import 'package:flutter/material.dart';
import '../internal/first_line.dart';
import '../internal/focus_ring.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Layout orientation of the timeline.
enum RefractionTimelineOrientation {
  /// Items stack vertically with a left-aligned marker rail.
  vertical,

  /// Items sit side-by-side horizontally with the marker rail running across.
  horizontal,
}

/// Visual status of a single timeline item.
enum RefractionTimelineItemStatus {
  /// Event completed.
  done,

  /// Event currently active.
  current,

  /// Event upcoming.
  upcoming,

  /// Default state.
  defaultStatus,
}

/// Data describing a single event in the timeline.
class RefractionTimelineItemData {
  /// Unique identifier for the item.
  final String id;

  /// Primary label shown beside or below the marker.
  final String title;

  /// Optional timestamp / date string.
  final String? time;

  /// Additional detail text.
  final String? description;

  /// Visual status of this item. Defaults to [RefractionTimelineItemStatus.defaultStatus].
  final RefractionTimelineItemStatus status;

  /// Creates a [RefractionTimelineItemData].
  const RefractionTimelineItemData({
    required this.id,
    required this.title,
    this.time,
    this.description,
    this.status = RefractionTimelineItemStatus.defaultStatus,
  });
}

/// The look of a [RefractionTimeline], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionTimelineStyle
    extends RefractionComponentStyle<RefractionTimelineStyle> {
  /// The width and height of a marker.
  final double? markerSize;

  /// The corners of a marker. Without them it is a circle.
  final BorderRadius? markerRadius;

  /// The outline's width of a marker.
  final double? markerBorderWidth;

  /// The fill of a marker.
  final Color? markerBackground;

  /// The outline of a marker.
  final Color? markerBorderColor;

  /// The soft ring around a marker. Only the current one has it, unless this
  /// is set. It takes no room.
  final Color? haloColor;

  /// How wide the soft ring is. `0` draws none.
  final double? haloWidth;

  /// The line from an event to the next one.
  final Color? connectorColor;

  /// How thick that line is. `0` draws none.
  final double? connectorWidth;

  /// The room between the line and a marker.
  final double? connectorGap;

  /// The time of an event.
  final Color? timeColor;

  /// The times, on top of the theme's caption. Their color is [timeColor].
  final TextStyle? timeStyle;

  /// The title of an event.
  final Color? titleColor;

  /// The titles, on top of the theme's body text. Their color is [titleColor].
  final TextStyle? titleStyle;

  /// The description of an event.
  final Color? descriptionColor;

  /// The descriptions, on top of the theme's caption. Their color is
  /// [descriptionColor].
  final TextStyle? descriptionStyle;

  /// The room between a marker and its text.
  final double? gap;

  /// The room between two events, one below the other.
  final double? itemGap;

  /// The width of an event, side by side with the others.
  final double? itemWidth;

  /// Corrections for the events of one status.
  final Map<RefractionTimelineItemStatus, RefractionTimelineStyle> statuses;

  /// Creates a style. Everything is optional.
  const RefractionTimelineStyle({
    this.markerSize,
    this.markerRadius,
    this.markerBorderWidth,
    this.markerBackground,
    this.markerBorderColor,
    this.haloColor,
    this.haloWidth,
    this.connectorColor,
    this.connectorWidth,
    this.connectorGap,
    this.timeColor,
    this.timeStyle,
    this.titleColor,
    this.titleStyle,
    this.descriptionColor,
    this.descriptionStyle,
    this.gap,
    this.itemGap,
    this.itemWidth,
    this.statuses = const {},
  });

  @override
  RefractionTimelineStyle merge(RefractionTimelineStyle? other) {
    if (other == null) return this;
    return RefractionTimelineStyle(
      markerSize: markerSize ?? other.markerSize,
      markerRadius: markerRadius ?? other.markerRadius,
      markerBorderWidth: markerBorderWidth ?? other.markerBorderWidth,
      markerBackground: markerBackground ?? other.markerBackground,
      markerBorderColor: markerBorderColor ?? other.markerBorderColor,
      haloColor: haloColor ?? other.haloColor,
      haloWidth: haloWidth ?? other.haloWidth,
      connectorColor: connectorColor ?? other.connectorColor,
      connectorWidth: connectorWidth ?? other.connectorWidth,
      connectorGap: connectorGap ?? other.connectorGap,
      timeColor: timeColor ?? other.timeColor,
      timeStyle: other.timeStyle?.merge(timeStyle) ?? timeStyle,
      titleColor: titleColor ?? other.titleColor,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionColor: descriptionColor ?? other.descriptionColor,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      gap: gap ?? other.gap,
      itemGap: itemGap ?? other.itemGap,
      itemWidth: itemWidth ?? other.itemWidth,
      statuses: statuses.isEmpty ? other.statuses : statuses,
    );
  }

  /// The style of an event with [status]: the corrections for that status, then
  /// the fields that hold for every event.
  RefractionTimelineStyle of(RefractionTimelineItemStatus status) =>
      statuses[status]?.merge(this) ?? this;

  /// The style of an event in [context], with [own] before the theme's.
  static RefractionTimelineStyle? resolve(
    BuildContext context,
    RefractionTimelineStyle? own,
    RefractionTimelineItemStatus status,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionTimelineStyle>()?.of(status);
    return own?.of(status).merge(themed) ?? themed;
  }
}

/// A time-ordered list of events with a marker rail.
///
/// Mirrors the React/Astro `Timeline` component. Supports vertical (default)
/// and horizontal orientations.
///
/// ```dart
/// RefractionTimeline(
///   items: const [
///     RefractionTimelineItemData(
///       id: '1',
///       title: 'Project Started',
///       time: 'Jan 2026',
///       status: RefractionTimelineItemStatus.done,
///     ),
///     RefractionTimelineItemData(
///       id: '2',
///       title: 'Beta Launch',
///       time: 'Feb 2026',
///       status: RefractionTimelineItemStatus.current,
///     ),
///     RefractionTimelineItemData(
///       id: '3',
///       title: 'Production Release',
///       time: 'Mar 2026',
///       status: RefractionTimelineItemStatus.upcoming,
///     ),
///   ],
/// )
/// ```
class RefractionTimeline extends StatelessWidget {
  /// Ordered list of events to display.
  final List<RefractionTimelineItemData> items;

  /// Layout direction. Defaults to [RefractionTimelineOrientation.vertical].
  final RefractionTimelineOrientation orientation;

  /// Optional render override for a single item.
  final Widget Function(
    BuildContext context,
    RefractionTimelineItemData item,
    int index,
    bool isLast,
  )?
  renderItem;

  /// The look of this one timeline, before the theme's own timeline style.
  final RefractionTimelineStyle? style;

  /// Creates a [RefractionTimeline].
  const RefractionTimeline({
    super.key,
    required this.items,
    this.orientation = RefractionTimelineOrientation.vertical,
    this.renderItem,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final isVertical = orientation == RefractionTimelineOrientation.vertical;
    final children = [
      for (final (index, item) in items.indexed)
        Semantics(
          container: true,
          selected: item.status == RefractionTimelineItemStatus.current
              ? true
              : null,
          child:
              renderItem?.call(
                context,
                item,
                index,
                index == items.length - 1,
              ) ??
              _TimelineItem(
                item: item,
                previous: index == 0 ? null : items[index - 1],
                isLast: index == items.length - 1,
                isVertical: isVertical,
                style: style,
              ),
        ),
    ];

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Timeline',
      child: isVertical
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: children,
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              // The room that the ring around the current marker needs.
              padding: EdgeInsets.only(
                top: RefractionTheme.of(context).data.spacingXs,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: children,
              ),
            ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final RefractionTimelineItemData item;

  /// The event before this one, whose line ends at this marker.
  final RefractionTimelineItemData? previous;
  final bool isLast;
  final bool isVertical;
  final RefractionTimelineStyle? style;

  const _TimelineItem({
    required this.item,
    required this.previous,
    required this.isLast,
    required this.isVertical,
    required this.style,
  });

  @override
  Widget build(BuildContext context) =>
      isVertical ? _buildVertical(context) : _buildHorizontal(context);

  Widget _buildVertical(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final shared = RefractionComponentStyle.resolve(context, style);
    final connectorGap = shared?.connectorGap ?? _connectorGap;
    final insets = firstLineInsets(
      context,
      markSize: shared?.markerSize ?? _markerSize,
      style: _hasTime ? _timeStyle(context) : _titleStyle(context),
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: shared?.gap ?? 14,
        children: [
          Column(
            children: [
              SizedBox(height: insets.mark),
              _marker(context),
              if (!isLast)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: connectorGap,
                      // The next marker stands as far down as this one.
                      bottom: (connectorGap - insets.mark).clamp(
                        0,
                        double.infinity,
                      ),
                    ),
                    child: _connector(context, item),
                  ),
                ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                top: insets.text,
                bottom: isLast ? 0 : shared?.itemGap ?? data.spacingXl,
              ),
              child: _text(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontal(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final shared = RefractionComponentStyle.resolve(context, style);

    return SizedBox(
      width: shared?.itemWidth ?? 150,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Each event draws half of the line on either side of its marker.
          Row(
            spacing: shared?.connectorGap ?? _connectorGap,
            children: [
              Expanded(child: _connector(context, previous)),
              _marker(context),
              Expanded(child: _connector(context, isLast ? null : item)),
            ],
          ),
          SizedBox(height: shared?.gap ?? data.spacingMd),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: data.spacingSm),
            child: _text(context),
          ),
        ],
      ),
    );
  }

  static const double _markerSize = 12;
  static const double _connectorGap = 6;

  bool get _hasTime => item.time?.isNotEmpty ?? false;

  Widget _marker(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionTimelineStyle.resolve(
      context,
      this.style,
      item.status,
    );
    final (fill, line) = switch (item.status) {
      RefractionTimelineItemStatus.done => (colors.primary, colors.primary),
      RefractionTimelineItemStatus.current => (
        Colors.transparent,
        colors.primary,
      ),
      RefractionTimelineItemStatus.upcoming => (
        colors.muted,
        colors.mutedForeground.withValues(alpha: 0.35),
      ),
      RefractionTimelineItemStatus.defaultStatus => (
        Colors.transparent,
        colors.mutedForeground.withValues(alpha: 0.6),
      ),
    };
    final halo =
        style?.haloColor ??
        (item.status == RefractionTimelineItemStatus.current
            ? colors.primary.withValues(alpha: 0.2)
            : null);
    final haloWidth = style?.haloWidth ?? 3;
    final radius = style?.markerRadius;
    final shape = radius == null ? BoxShape.circle : BoxShape.rectangle;
    final size = style?.markerSize ?? _markerSize;

    return AnimatedContainer(
      duration: motionOf(context),
      curve: data.motionCurve,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: radius,
        color: style?.markerBackground ?? fill,
        border: Border.all(
          color: style?.markerBorderColor ?? line,
          width: style?.markerBorderWidth ?? 2,
        ),
      ),
      foregroundDecoration: halo == null || haloWidth <= 0
          ? null
          : BoxDecoration(
              shape: shape,
              borderRadius: radius,
              border: Border.all(
                color: halo,
                width: haloWidth,
                strokeAlign: BorderSide.strokeAlignOutside,
              ),
            ),
    );
  }

  /// The line from [from] to the next event; only its room without one.
  Widget _connector(BuildContext context, RefractionTimelineItemData? from) {
    if (from == null) return const SizedBox.shrink();
    final data = RefractionTheme.of(context).data;
    final style = RefractionTimelineStyle.resolve(
      context,
      this.style,
      from.status,
    );
    final width = style?.connectorWidth ?? 2;
    return AnimatedContainer(
      duration: motionOf(context),
      curve: data.motionCurve,
      width: isVertical ? width : null,
      height: isVertical ? null : width,
      color:
          style?.connectorColor ??
          (from.status == RefractionTimelineItemStatus.done
              ? data.colors.primary
              : data.colors.border),
    );
  }

  TextStyle _timeStyle(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionTimelineStyle.resolve(
      context,
      this.style,
      item.status,
    );
    return data.resolvedTypography.caption
        .merge(style?.timeStyle)
        .copyWith(color: style?.timeColor ?? data.colors.mutedForeground);
  }

  TextStyle _titleStyle(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final type = data.resolvedTypography;
    final style = RefractionTimelineStyle.resolve(
      context,
      this.style,
      item.status,
    );
    return type.body
        .copyWith(fontWeight: type.label.fontWeight)
        .merge(style?.titleStyle)
        .copyWith(color: style?.titleColor ?? data.colors.foreground);
  }

  Widget _text(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionTimelineStyle.resolve(
      context,
      this.style,
      item.status,
    );
    final align = isVertical ? TextAlign.start : TextAlign.center;
    return Column(
      crossAxisAlignment: isVertical
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_hasTime)
          Text(item.time!, style: _timeStyle(context), textAlign: align),
        Text(item.title, style: _titleStyle(context), textAlign: align),
        if (item.description case final description?
            when description.isNotEmpty)
          Text(
            description,
            style: data.resolvedTypography.caption
                .merge(style?.descriptionStyle)
                .copyWith(
                  color: style?.descriptionColor ?? data.colors.mutedForeground,
                ),
            textAlign: align,
          ),
      ],
    );
  }
}

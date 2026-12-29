import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../internal/even_grid.dart';
import '../internal/focus_ring.dart';
import '../internal/room_for_ring.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// The look of a [RefractionSlotPicker], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionSlotPickerStyle
    extends RefractionComponentStyle<RefractionSlotPickerStyle> {
  /// The fill of a day and of a time.
  final Color? background;

  /// The fill under the pointer. Defaults to [background].
  final Color? hoverBackground;

  /// The fill of the chosen day and time.
  final Color? selectedBackground;

  /// The fill of the chosen ones under the pointer. Defaults to
  /// [selectedBackground].
  final Color? selectedHoverBackground;

  /// The text of a day and of a time.
  final Color? foreground;

  /// The text under the pointer. Defaults to [foreground].
  final Color? hoverForeground;

  /// The text of the chosen day and time.
  final Color? selectedForeground;

  /// The outline of a day and of a time. The chosen ones have none.
  final Color? borderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The shadows around a day and a time.
  final List<BoxShadow>? shadow;

  /// The ring around the one that has the keyboard's focus.
  final Color? focusRingColor;

  /// The least width of a day.
  final double? dayWidth;

  /// The room inside a day.
  final EdgeInsetsGeometry? dayPadding;

  /// The corners of a day.
  final BorderRadius? dayBorderRadius;

  /// The least width of a time. As many as fit stand side by side.
  final double? slotWidth;

  /// The least height of a time. Text that is scaled up may need more, and on
  /// a phone or a tablet it is never under 44.
  final double? slotHeight;

  /// The room inside a time.
  final EdgeInsetsGeometry? slotPadding;

  /// The corners of a time.
  final BorderRadius? slotBorderRadius;

  /// The room between two days, and between two times.
  final double? spacing;

  /// The room between the days and the times.
  final double? sectionSpacing;

  /// The headings, on top of the theme's label style.
  final TextStyle? labelStyle;

  /// The time zone, on top of the theme's caption style.
  final TextStyle? timezoneStyle;

  /// The name of the weekday, on top of the theme's caption style. A chosen
  /// day has [selectedForeground] instead of its color.
  final TextStyle? weekdayStyle;

  /// The day of the month, on top of the theme's title style. Its color is
  /// [foreground].
  final TextStyle? dayStyle;

  /// The times, on top of the theme's body style. Their color is [foreground].
  final TextStyle? slotStyle;

  /// The line for a day without times, on top of the theme's body style.
  final TextStyle? emptyStyle;

  /// How much of a time that is taken shows, from 0 to 1.
  final double? disabledOpacity;

  /// Creates a style. Everything is optional.
  const RefractionSlotPickerStyle({
    this.background,
    this.hoverBackground,
    this.selectedBackground,
    this.selectedHoverBackground,
    this.foreground,
    this.hoverForeground,
    this.selectedForeground,
    this.borderColor,
    this.borderWidth,
    this.shadow,
    this.focusRingColor,
    this.dayWidth,
    this.dayPadding,
    this.dayBorderRadius,
    this.slotWidth,
    this.slotHeight,
    this.slotPadding,
    this.slotBorderRadius,
    this.spacing,
    this.sectionSpacing,
    this.labelStyle,
    this.timezoneStyle,
    this.weekdayStyle,
    this.dayStyle,
    this.slotStyle,
    this.emptyStyle,
    this.disabledOpacity,
  });

  @override
  RefractionSlotPickerStyle merge(RefractionSlotPickerStyle? other) {
    if (other == null) return this;
    TextStyle? text(TextStyle? mine, TextStyle? theirs) =>
        theirs?.merge(mine) ?? mine;
    return RefractionSlotPickerStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? background ?? other.hoverBackground,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      selectedHoverBackground:
          selectedHoverBackground ??
          selectedBackground ??
          other.selectedHoverBackground,
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? foreground ?? other.hoverForeground,
      selectedForeground: selectedForeground ?? other.selectedForeground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      shadow: shadow ?? other.shadow,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      dayWidth: dayWidth ?? other.dayWidth,
      dayPadding: dayPadding ?? other.dayPadding,
      dayBorderRadius: dayBorderRadius ?? other.dayBorderRadius,
      slotWidth: slotWidth ?? other.slotWidth,
      slotHeight: slotHeight ?? other.slotHeight,
      slotPadding: slotPadding ?? other.slotPadding,
      slotBorderRadius: slotBorderRadius ?? other.slotBorderRadius,
      spacing: spacing ?? other.spacing,
      sectionSpacing: sectionSpacing ?? other.sectionSpacing,
      labelStyle: text(labelStyle, other.labelStyle),
      timezoneStyle: text(timezoneStyle, other.timezoneStyle),
      weekdayStyle: text(weekdayStyle, other.weekdayStyle),
      dayStyle: text(dayStyle, other.dayStyle),
      slotStyle: text(slotStyle, other.slotStyle),
      emptyStyle: text(emptyStyle, other.emptyStyle),
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
    );
  }
}

/// A single day chip shown in the day-selector row.
class SlotDay {
  /// Unique identifier for the day (e.g. "2024-06-14").
  final String id;

  /// Short weekday label (e.g. "Fri").
  final String weekday;

  /// Day-of-month label (e.g. "14" or 14).
  final dynamic dayNum;

  const SlotDay({
    required this.id,
    required this.weekday,
    required this.dayNum,
  });
}

/// The currently-selected day + time slot pair.
class SlotSelection {
  /// The `id` of the selected day.
  final String dayId;

  /// The selected time slot string (e.g. "10:00 AM"). An empty one is a day
  /// without a time yet.
  final String slot;

  const SlotSelection({required this.dayId, required this.slot});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SlotSelection &&
          runtimeType == other.runtimeType &&
          dayId == other.dayId &&
          slot == other.slot;

  @override
  int get hashCode => dayId.hashCode ^ slot.hashCode;
}

/// A Calendly-style day + time-slot booking picker.
///
/// The days stand in a row that scrolls where they do not fit, and the times
/// of the chosen one below it, as many side by side as there is room for. Tab
/// stops once at the days and once at the times, and the arrow keys choose.
///
/// Picking a day shows its times and calls [onDaySelected]. [onChange] is
/// called once there is a time as well, which is at once when the chosen time
/// is free on the new day too.
///
/// ```dart
/// RefractionSlotPicker(
///   days: const [
///     SlotDay(id: '2026-06-15', weekday: 'Mon', dayNum: 15),
///     SlotDay(id: '2026-06-16', weekday: 'Tue', dayNum: 16),
///   ],
///   slotsByDay: const {
///     '2026-06-15': ['9:00 AM', '10:00 AM', '2:00 PM'],
///     '2026-06-16': ['11:00 AM', '3:00 PM'],
///   },
///   timezoneLabel: 'Eastern Time',
///   value: visit,
///   onChange: (selection) => setState(() => visit = selection),
/// )
/// ```
class RefractionSlotPicker extends StatefulWidget {
  /// The list of days to show as chips.
  final List<SlotDay> days;

  /// Map of dayId -> available time slot strings.
  final Map<String, List<String>> slotsByDay;

  /// Controlled selection value.
  final SlotSelection? value;

  /// Initial selection for uncontrolled usage.
  final SlotSelection? defaultValue;

  /// Called when the user picks a day and a time.
  final void Function(SlotSelection)? onChange;

  /// The day whose times show, when the app holds it. Without it the picker
  /// does.
  final String? selectedDayId;

  /// The day whose times show at first. Without it that of the selection.
  final String? initialSelectedDayId;

  /// Called when another day is picked, before there is a time on it. Load its
  /// times here.
  final ValueChanged<String>? onDaySelected;

  /// Label shown beside [timeLabel] (e.g. "Eastern Time").
  final String? timezoneLabel;

  /// Slot strings that should be rendered as disabled.
  final List<String> disabledSlots;

  /// The heading of the days, and their name for a screen reader.
  final String dayLabel;

  /// The heading of the times, and their name for a screen reader.
  final String timeLabel;

  /// Stands in place of the times on a day that has none.
  final String emptyLabel;

  /// The look of this one picker, before the theme's own slot picker style.
  final RefractionSlotPickerStyle? style;

  const RefractionSlotPicker({
    super.key,
    required this.days,
    required this.slotsByDay,
    this.value,
    this.defaultValue,
    this.onChange,
    this.selectedDayId,
    this.initialSelectedDayId,
    this.onDaySelected,
    this.timezoneLabel,
    this.disabledSlots = const [],
    this.dayLabel = 'Pick a day',
    this.timeLabel = 'Pick a time',
    this.emptyLabel = 'No times on this day.',
    this.style,
  });

  @override
  State<RefractionSlotPicker> createState() => _RefractionSlotPickerState();
}

class _RefractionSlotPickerState extends State<RefractionSlotPicker> {
  /// The least height of what a finger presses, as in a web page.
  static const double _fingerHeight = 44;

  /// The thickness of a browser's thin scrollbar.
  static const double _scrollbar = 6;

  SlotSelection? _internalSelection;
  final _dayScroll = ScrollController();

  /// The day whose times are shown, for the selection [_openedFor]. Without a
  /// time it is no selection yet, so it is held here until that changes.
  String? _openedDayId;
  SlotSelection? _openedFor;
  final _dayKeys = ChoiceKeys();
  final _slotKeys = ChoiceKeys();

  @override
  void initState() {
    super.initState();
    _internalSelection = widget.defaultValue;
    _openedDayId = widget.initialSelectedDayId;
    _openedFor = _effectiveSelection;
  }

  @override
  void dispose() {
    _dayKeys.dispose();
    _slotKeys.dispose();
    _dayScroll.dispose();
    super.dispose();
  }

  SlotSelection? get _effectiveSelection => widget.value ?? _internalSelection;

  String? get _shownDayId {
    if (widget.selectedDayId case final dayId?) return dayId;
    final selection = _effectiveSelection;
    final opened = _openedFor == selection ? _openedDayId : null;
    return opened ?? selection?.dayId;
  }

  void _select(SlotSelection next) {
    if (widget.value == null) setState(() => _internalSelection = next);
    widget.onChange?.call(next);
  }

  void _selectDay(String dayId) {
    final selection = _effectiveSelection;
    final another = dayId != _shownDayId;
    setState(() {
      _openedDayId = dayId;
      _openedFor = selection;
    });
    if (another) widget.onDaySelected?.call(dayId);
    // The time goes along only where it is free on the new day too.
    final slot = selection?.slot;
    final slots = widget.slotsByDay[dayId] ?? const [];
    if (slots.contains(slot) && !widget.disabledSlots.contains(slot)) {
      _select(SlotSelection(dayId: dayId, slot: slot!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final type = data.resolvedTypography;
    final muted = data.colors.mutedForeground;

    final days = widget.days;
    final selection = _effectiveSelection;
    final dayId = _shownDayId;
    final chosenSlot = selection?.dayId == dayId ? selection?.slot : null;
    final slots = widget.slotsByDay[dayId] ?? const <String>[];
    bool free(int index) => !widget.disabledSlots.contains(slots[index]);
    void selectSlot(int index) =>
        _select(SlotSelection(dayId: dayId!, slot: slots[index]));

    _dayKeys.update(
      count: days.length,
      chosen: days.indexWhere((day) => day.id == dayId),
    );
    _slotKeys.update(
      count: slots.length,
      chosen: slots.indexWhere((slot) => slot == chosenSlot),
      enabled: free,
    );

    final label = type.label
        .copyWith(
          color: data.colors.foreground,
          fontWeight: FontWeight.w600,
          height: 1.5,
        )
        .merge(style?.labelStyle);
    final spacing = style?.spacing ?? data.spacingSm;
    final height = style?.slotHeight ?? data.controlHeightMd;
    final slotHeight = TouchArea.byFinger(context)
        ? math.max(height, _fingerHeight)
        : height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.dayLabel, style: label),
        SizedBox(height: data.spacingSm),
        _Group(
          label: widget.dayLabel,
          keys: _dayKeys,
          onMove: (index) => _selectDay(days[index].id),
          // The row may scroll, and a focus ring lies around its days. The
          // thumb lets a mouse without a sideways wheel reach the later ones.
          child: RawScrollbar(
            controller: _dayScroll,
            thumbVisibility: !TouchArea.byFinger(context),
            thickness: _scrollbar,
            radius: const Radius.circular(_scrollbar / 2),
            thumbColor: muted.withValues(alpha: 0.4),
            child: ScrollConfiguration(
              // The thumb above is the only one.
              behavior: ScrollConfiguration.of(
                context,
              ).copyWith(scrollbars: false),
              child: ClipRect(
                clipper: const RoomForRing(),
                child: SingleChildScrollView(
                  controller: _dayScroll,
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    spacing: spacing,
                    children: [
                      for (final (index, day) in days.indexed)
                        _Item(
                          style: style,
                          focusNode: _dayKeys[index],
                          label: '${day.weekday} ${day.dayNum}',
                          selected: day.id == dayId,
                          onPressed: () => _selectDay(day.id),
                          borderRadius:
                              style?.dayBorderRadius ??
                              BorderRadius.circular(data.radiusMd),
                          constraints: BoxConstraints(
                            minWidth: style?.dayWidth ?? 56,
                          ),
                          padding:
                              style?.dayPadding ??
                              EdgeInsets.symmetric(
                                horizontal: data.spacingMd,
                                vertical: 10,
                              ),
                          builder: (color) => Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: data.spacingXs,
                            children: [
                              Text(
                                day.weekday,
                                style: type.caption
                                    .copyWith(color: muted, height: 1)
                                    .merge(style?.weekdayStyle)
                                    .copyWith(
                                      color: day.id == dayId ? color : null,
                                    ),
                              ),
                              Text(
                                '${day.dayNum}',
                                style: _digits(type.body)
                                    .copyWith(
                                      fontSize: type.body.fontSize! + 2,
                                      fontWeight: FontWeight.w600,
                                      height: 1,
                                    )
                                    .merge(style?.dayStyle)
                                    .copyWith(color: color),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (dayId != null) ...[
          SizedBox(height: style?.sectionSpacing ?? 20),
          // Read as one line: the heading, then the time zone.
          Semantics(
            label: [widget.timeLabel, ?widget.timezoneLabel].join(' '),
            excludeSemantics: true,
            child: Wrap(
              spacing: data.spacingSm,
              // Near to standing on one baseline.
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(widget.timeLabel, style: label),
                if (widget.timezoneLabel case final timezone?)
                  Text(
                    timezone,
                    style: type.caption
                        .copyWith(color: muted, height: 1.5)
                        .merge(style?.timezoneStyle),
                  ),
              ],
            ),
          ),
          SizedBox(height: data.spacingSm),
          if (slots.isEmpty)
            Container(
              constraints: BoxConstraints(minHeight: height),
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                widget.emptyLabel,
                style: type.body
                    .copyWith(color: muted)
                    .merge(style?.emptyStyle),
              ),
            )
          else
            _Group(
              label: widget.timeLabel,
              keys: _slotKeys,
              onMove: selectSlot,
              child: EvenGrid(
                columns: EvenGrid.asManyAsFit,
                minWidth: MediaQuery.textScalerOf(
                  context,
                ).scale(style?.slotWidth ?? 88),
                columnGap: spacing,
                rowGap: spacing,
                children: [
                  for (final (index, slot) in slots.indexed)
                    _Item(
                      style: style,
                      focusNode: _slotKeys[index],
                      label: slot,
                      selected: slot == chosenSlot,
                      disabled: !free(index),
                      onPressed: () => selectSlot(index),
                      borderRadius:
                          style?.slotBorderRadius ??
                          BorderRadius.circular(data.buttonRadius),
                      constraints: BoxConstraints(minHeight: slotHeight),
                      padding:
                          style?.slotPadding ??
                          EdgeInsets.symmetric(
                            horizontal: data.spacingSm,
                            vertical: data.spacingXs,
                          ),
                      builder: (color) => Text(
                        slot,
                        textAlign: TextAlign.center,
                        style: _digits(type.body)
                            .copyWith(fontWeight: FontWeight.w500)
                            .merge(style?.slotStyle)
                            .copyWith(color: color),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  /// Numbers of one width, so that days and times line up.
  static TextStyle _digits(TextStyle style) =>
      style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

/// One choice out of several, to a screen reader and to the keyboard.
class _Group extends StatelessWidget {
  final String label;
  final ChoiceKeys keys;
  final ValueChanged<int> onMove;
  final Widget child;

  const _Group({
    required this.label,
    required this.keys,
    required this.onMove,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    role: SemanticsRole.radioGroup,
    label: label,
    child: ChoiceKeyListener(
      onKeyEvent: (_, event) => keys.onKey(
        event,
        direction: Directionality.of(context),
        onMove: onMove,
      ),
      child: child,
    ),
  );
}

/// A day or a time: an outlined button that is filled once chosen.
class _Item extends StatelessWidget {
  final RefractionSlotPickerStyle? style;
  final FocusNode focusNode;
  final String label;
  final bool selected;
  final bool disabled;
  final VoidCallback onPressed;
  final BorderRadius borderRadius;
  final BoxConstraints constraints;
  final EdgeInsetsGeometry padding;

  /// Draws what is inside in the color of the state now.
  final Widget Function(Color color) builder;

  const _Item({
    required this.style,
    required this.focusNode,
    required this.label,
    required this.selected,
    required this.onPressed,
    required this.borderRadius,
    required this.constraints,
    required this.padding,
    required this.builder,
    this.disabled = false,
  });

  Color _fill(RefractionThemeData data, bool hovered) {
    final colors = data.colors;
    if (selected) {
      final fill = style?.selectedBackground;
      if (!hovered) return fill ?? colors.primary;
      return style?.selectedHoverBackground ??
          fill ??
          colors.primary.withValues(alpha: 0.9);
    }
    final fill = style?.background;
    if (!hovered) return fill ?? colors.background;
    return style?.hoverBackground ?? fill ?? colors.accent;
  }

  Color _text(RefractionThemeData data, bool hovered) {
    final colors = data.colors;
    if (selected) return style?.selectedForeground ?? colors.primaryForeground;
    final text = style?.foreground;
    if (!hovered) return text ?? colors.foreground;
    return style?.hoverForeground ?? text ?? colors.accentForeground;
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final borderWidth = style?.borderWidth ?? data.lineWidth;
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        enabled: !disabled,
        label: label,
        child: ChoiceArea(
          focusNode: focusNode,
          disabled: disabled,
          onPressed: onPressed,
          builder: (context, hovered, focused) => Opacity(
            opacity: disabled
                ? style?.disabledOpacity ?? data.disabledOpacity
                : 1,
            child: AnimatedContainer(
              duration: motionOf(context),
              curve: data.motionCurve,
              constraints: constraints,
              padding: padding,
              decoration: BoxDecoration(
                color: _fill(data, hovered),
                borderRadius: borderRadius,
                boxShadow: style?.shadow ?? data.buttonShadow,
                // The chosen one keeps the room of its outline, so that a
                // choice does not change the size.
                border: borderWidth > 0
                    ? Border.all(
                        color: selected
                            ? Colors.transparent
                            : style?.borderColor ?? data.colors.input,
                        width: borderWidth,
                      )
                    : null,
              ),
              foregroundDecoration: focusRing(
                shown: focused,
                color: style?.focusRingColor ?? data.colors.ring,
                width: data.focusRingWidth,
                borderRadius: borderRadius,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: ExcludeSemantics(child: builder(_text(data, hovered))),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

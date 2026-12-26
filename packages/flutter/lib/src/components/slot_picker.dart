import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../internal/focus_ring.dart';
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

  /// The least height of a time. Text that is scaled up may need more.
  final double? slotHeight;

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
    this.slotBorderRadius,
    this.spacing,
    this.sectionSpacing,
    this.labelStyle,
    this.timezoneStyle,
    this.weekdayStyle,
    this.dayStyle,
    this.slotStyle,
    this.emptyStyle,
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
      slotBorderRadius: slotBorderRadius ?? other.slotBorderRadius,
      spacing: spacing ?? other.spacing,
      sectionSpacing: sectionSpacing ?? other.sectionSpacing,
      labelStyle: text(labelStyle, other.labelStyle),
      timezoneStyle: text(timezoneStyle, other.timezoneStyle),
      weekdayStyle: text(weekdayStyle, other.weekdayStyle),
      dayStyle: text(dayStyle, other.dayStyle),
      slotStyle: text(slotStyle, other.slotStyle),
      emptyStyle: text(emptyStyle, other.emptyStyle),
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

  /// The selected time slot string (e.g. "10:00 AM").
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
class RefractionSlotPicker extends StatefulWidget {
  /// The list of days to show as chips.
  final List<SlotDay> days;

  /// Map of dayId -> available time slot strings.
  final Map<String, List<String>> slotsByDay;

  /// Controlled selection value.
  final SlotSelection? value;

  /// Initial selection for uncontrolled usage.
  final SlotSelection? defaultValue;

  /// Called when the user picks a day or a time. A day picked before a time
  /// comes with an empty [SlotSelection.slot].
  final void Function(SlotSelection)? onChange;

  /// Label shown beside the "Pick a time" heading (e.g. "Eastern Time").
  final String? timezoneLabel;

  /// Slot strings that should be rendered as disabled.
  final List<String> disabledSlots;

  /// The look of this one picker, before the theme's own slot picker style.
  final RefractionSlotPickerStyle? style;

  const RefractionSlotPicker({
    super.key,
    required this.days,
    required this.slotsByDay,
    this.value,
    this.defaultValue,
    this.onChange,
    this.timezoneLabel,
    this.disabledSlots = const [],
    this.style,
  });

  @override
  State<RefractionSlotPicker> createState() => _RefractionSlotPickerState();
}

class _RefractionSlotPickerState extends State<RefractionSlotPicker> {
  SlotSelection? _internalSelection;
  final _dayKeys = ChoiceKeys();
  final _slotKeys = ChoiceKeys();

  @override
  void initState() {
    super.initState();
    _internalSelection = widget.defaultValue;
  }

  @override
  void dispose() {
    _dayKeys.dispose();
    _slotKeys.dispose();
    super.dispose();
  }

  SlotSelection? get _effectiveSelection => widget.value ?? _internalSelection;

  void _select(SlotSelection next) {
    if (widget.value == null) setState(() => _internalSelection = next);
    widget.onChange?.call(next);
  }

  void _selectDay(String dayId) {
    final slots = widget.slotsByDay[dayId] ?? const [];
    final slot = _effectiveSelection?.slot ?? '';
    // The time goes along only where it is free on the new day too.
    final keep = slots.contains(slot) && !widget.disabledSlots.contains(slot);
    _select(SlotSelection(dayId: dayId, slot: keep ? slot : ''));
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final type = data.resolvedTypography;
    final muted = data.colors.mutedForeground;

    final days = widget.days;
    final selection = _effectiveSelection;
    final dayId = selection?.dayId;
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
      chosen: slots.indexWhere((slot) => slot == selection?.slot),
      enabled: free,
    );

    final label = type.label
        .copyWith(color: data.colors.foreground, fontWeight: FontWeight.w600)
        .merge(style?.labelStyle);
    final spacing = style?.spacing ?? data.spacingSm;
    final slotHeight = style?.slotHeight ?? data.controlHeightLg;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Pick a day', style: label),
        SizedBox(height: data.spacingSm),
        _Group(
          keys: _dayKeys,
          onMove: (index) => _selectDay(days[index].id),
          // The row may scroll, and a focus ring lies around its days.
          child: ClipRect(
            clipper: const _RoomForRing(),
            child: SingleChildScrollView(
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
                      borderRadius: style?.dayBorderRadius,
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
                        spacing: 2,
                        children: [
                          Text(
                            day.weekday,
                            style: type.caption
                                .copyWith(color: muted)
                                .merge(style?.weekdayStyle)
                                .copyWith(
                                  color: day.id == dayId ? color : null,
                                ),
                          ),
                          Text(
                            '${day.dayNum}',
                            style: _digits(type.title)
                                .copyWith(fontSize: type.body.fontSize! + 2)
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
        if (dayId != null) ...[
          SizedBox(height: style?.sectionSpacing ?? 20),
          Wrap(
            spacing: data.spacingSm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Pick a time', style: label),
              if (widget.timezoneLabel case final timezone?)
                Text(
                  timezone,
                  style: type.caption
                      .copyWith(color: muted)
                      .merge(style?.timezoneStyle),
                ),
            ],
          ),
          SizedBox(height: data.spacingSm),
          if (slots.isEmpty)
            Container(
              constraints: BoxConstraints(minHeight: slotHeight),
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                'No times on this day.',
                style: type.body
                    .copyWith(color: muted)
                    .merge(style?.emptyStyle),
              ),
            )
          else
            _Group(
              keys: _slotKeys,
              onMove: selectSlot,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final least = MediaQuery.textScalerOf(
                    context,
                  ).scale(style?.slotWidth ?? 88);
                  final columns = math.max(
                    1,
                    (width + spacing) ~/ (least + spacing),
                  );
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final (index, slot) in slots.indexed)
                        SizedBox(
                          // A hair less, or rounding could push the last one
                          // of a row to the next.
                          width:
                              (width - spacing * (columns - 1)) / columns -
                              0.01,
                          child: _Item(
                            style: style,
                            focusNode: _slotKeys[index],
                            label: slot,
                            selected: slot == selection?.slot,
                            disabled: !free(index),
                            onPressed: () => selectSlot(index),
                            borderRadius: style?.slotBorderRadius,
                            constraints: BoxConstraints(minHeight: slotHeight),
                            padding: EdgeInsets.symmetric(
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
                        ),
                    ],
                  );
                },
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

/// The room for a focus ring around what is inside.
class _RoomForRing extends CustomClipper<Rect> {
  const _RoomForRing();

  @override
  Rect getClip(Size size) => (Offset.zero & size).inflate(6);

  @override
  bool shouldReclip(_RoomForRing oldClipper) => false;
}

/// One choice out of several, to a screen reader and to the keyboard.
class _Group extends StatelessWidget {
  final ChoiceKeys keys;
  final ValueChanged<int> onMove;
  final Widget child;

  const _Group({required this.keys, required this.onMove, required this.child});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    role: SemanticsRole.radioGroup,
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
  final BorderRadius? borderRadius;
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
    final radius = borderRadius ?? BorderRadius.circular(data.radiusMd);
    final borderWidth = style?.borderWidth ?? data.borderWidth;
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
            opacity: disabled ? data.disabledOpacity : 1,
            child: AnimatedContainer(
              duration: motionOf(context),
              curve: data.motionCurve,
              constraints: constraints,
              padding: padding,
              decoration: BoxDecoration(
                color: _fill(data, hovered),
                borderRadius: radius,
                boxShadow: style?.shadow,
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
                borderRadius: radius,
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

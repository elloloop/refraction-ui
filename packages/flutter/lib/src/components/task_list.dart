import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/selectable_words.dart';
import '../internal/announce.dart';
import '../internal/choice_mark.dart';
import '../internal/corrected_style.dart';
import '../internal/focus_ring.dart';
import '../internal/frame_safe_notifier.dart';
import '../internal/inner_corners.dart';
import '../internal/label_tooltip.dart';
import '../internal/modifier_keys.dart';
import '../internal/press_look.dart';
import '../internal/pressable.dart' show PressReport;
import '../internal/rise_in.dart';
import '../internal/said_region.dart';
import '../internal/task_selection.dart';
import '../internal/theme_measures.dart';
import '../internal/words_and_control.dart';
import '../theme/refraction_colors.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'badge.dart';
import 'button.dart';
import 'checkbox.dart';
import 'icon_button.dart';
import 'task_dates.dart';
import '../internal/line_icons.dart';

/// The width and height of the boxes, unless a style says otherwise.
const double _boxSize = 16;

/// The least a title has beside the due date and the slots at its end. With
/// less they go below it.
const double _titleMinWidth = 128;

/// The look of a [RefractionTaskList] and of everything in it, down to the
/// pixel. What a field leaves out comes from the theme's tokens.
///
/// A list, a group and a row each take one: what a row says wins over its
/// group, and what a group says over its list. A [RefractionBulkActionBar]
/// takes one too.
class RefractionTaskListStyle
    extends RefractionComponentStyle<RefractionTaskListStyle> {
  /// The text and the icons.
  final Color? foreground;

  /// The room between two groups.
  final double? gap;

  /// The room at the start and the end of a header, a row and the bar.
  final double? horizontalPadding;

  /// The ring in the header or row that has the keyboard's focus.
  final Color? focusRingColor;

  /// How long a change of colour and the opening of a group take.
  final Duration? duration;

  /// The words beside the box that selects every row.
  final Color? selectAllForeground;

  /// The fill of a group.
  final Color? groupBackground;

  /// The outline of a group.
  final Color? groupBorderColor;

  /// The width of the outline of a group.
  final double? groupBorderWidth;

  /// The corners of a group.
  final BorderRadius? groupBorderRadius;

  /// The shadows under a group. By default there are none.
  final List<BoxShadow>? groupShadow;

  /// The fill of a header under the pointer or held down.
  final Color? headerHoverBackground;

  /// The least height of a header.
  final double? headerHeight;

  /// The title of a group, on top of the theme's body text. Its colour is
  /// [foreground], [overdueTitleColor] or [doneTitleColor].
  final TextStyle? titleTextStyle;

  /// The title of the group of overdue tasks.
  final Color? overdueTitleColor;

  /// The title of the group of finished tasks.
  final Color? doneTitleColor;

  /// The counts and the chevron of a header, and the words of an empty group.
  final Color? summaryColor;

  /// The counts of a header, on top of the theme's caption. Their colour is
  /// [summaryColor].
  final TextStyle? summaryTextStyle;

  /// The lines above and between the rows.
  final Color? rowBorderColor;

  /// The width of the lines above and between the rows.
  final double? rowBorderWidth;

  /// The fill of a row under the pointer or held down.
  final Color? rowHoverBackground;

  /// The fill of a selected row.
  final Color? rowSelectedBackground;

  /// The text of a selected row.
  final Color? rowSelectedForeground;

  /// The least height of a row.
  final double? rowHeight;

  /// The room above and below the content of a row.
  final double? rowVerticalPadding;

  /// The text of a row, on top of the theme's body text. Its colour is
  /// [foreground], [rowSelectedForeground] or [completedColor].
  final TextStyle? rowTextStyle;

  /// The title of an unseen task, on top of [rowTextStyle].
  final TextStyle? unseenTextStyle;

  /// The title of a finished task.
  final Color? completedColor;

  /// The boxes, on top of the theme's own [RefractionCheckboxStyle].
  final RefractionCheckboxStyle? checkbox;

  /// The corners of the box that finishes a task. It is round without them.
  final BorderRadius? checkBorderRadius;

  /// The dot of an unseen task.
  final Color? unseenDotColor;

  /// The corners of a due date.
  final BorderRadius? dueBorderRadius;

  /// The text of a due date, on top of the theme's badge.
  final TextStyle? dueTextStyle;

  /// The fill of a due date.
  final Color? dueBackground;

  /// The text of a due date.
  final Color? dueForeground;

  /// The fill of a due date that is today.
  final Color? dueSoonBackground;

  /// The text of a due date that is today.
  final Color? dueSoonForeground;

  /// The fill of a due date that has passed.
  final Color? dueOverdueBackground;

  /// The fill of a due date that has passed, in a selected row.
  final Color? dueOverdueSelectedBackground;

  /// The text of a due date that has passed.
  final Color? dueOverdueForeground;

  /// The fill of a [RefractionBulkActionBar].
  final Color? barBackground;

  /// The text of the bar.
  final Color? barForeground;

  /// The outline of the bar.
  final Color? barBorderColor;

  /// The corners of the bar.
  final BorderRadius? barBorderRadius;

  /// The shadows under the bar.
  final List<BoxShadow>? barShadow;

  /// The button that clears the selection.
  final RefractionIconButtonStyle? clearButton;

  /// Creates a style. Everything is optional.
  const RefractionTaskListStyle({
    this.foreground,
    this.gap,
    this.horizontalPadding,
    this.focusRingColor,
    this.duration,
    this.selectAllForeground,
    this.groupBackground,
    this.groupBorderColor,
    this.groupBorderWidth,
    this.groupBorderRadius,
    this.groupShadow,
    this.headerHoverBackground,
    this.headerHeight,
    this.titleTextStyle,
    this.overdueTitleColor,
    this.doneTitleColor,
    this.summaryColor,
    this.summaryTextStyle,
    this.rowBorderColor,
    this.rowBorderWidth,
    this.rowHoverBackground,
    this.rowSelectedBackground,
    this.rowSelectedForeground,
    this.rowHeight,
    this.rowVerticalPadding,
    this.rowTextStyle,
    this.unseenTextStyle,
    this.completedColor,
    this.checkbox,
    this.checkBorderRadius,
    this.unseenDotColor,
    this.dueBorderRadius,
    this.dueTextStyle,
    this.dueBackground,
    this.dueForeground,
    this.dueSoonBackground,
    this.dueSoonForeground,
    this.dueOverdueBackground,
    this.dueOverdueSelectedBackground,
    this.dueOverdueForeground,
    this.barBackground,
    this.barForeground,
    this.barBorderColor,
    this.barBorderRadius,
    this.barShadow,
    this.clearButton,
  });

  @override
  RefractionTaskListStyle merge(RefractionTaskListStyle? other) {
    if (other == null) return this;
    return RefractionTaskListStyle(
      foreground: foreground ?? other.foreground,
      gap: gap ?? other.gap,
      horizontalPadding: horizontalPadding ?? other.horizontalPadding,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
      selectAllForeground: selectAllForeground ?? other.selectAllForeground,
      groupBackground: groupBackground ?? other.groupBackground,
      groupBorderColor: groupBorderColor ?? other.groupBorderColor,
      groupBorderWidth: groupBorderWidth ?? other.groupBorderWidth,
      groupBorderRadius: groupBorderRadius ?? other.groupBorderRadius,
      groupShadow: groupShadow ?? other.groupShadow,
      headerHoverBackground:
          headerHoverBackground ?? other.headerHoverBackground,
      headerHeight: headerHeight ?? other.headerHeight,
      titleTextStyle:
          other.titleTextStyle?.merge(titleTextStyle) ?? titleTextStyle,
      overdueTitleColor: overdueTitleColor ?? other.overdueTitleColor,
      doneTitleColor: doneTitleColor ?? other.doneTitleColor,
      summaryColor: summaryColor ?? other.summaryColor,
      summaryTextStyle:
          other.summaryTextStyle?.merge(summaryTextStyle) ?? summaryTextStyle,
      rowBorderColor: rowBorderColor ?? other.rowBorderColor,
      rowBorderWidth: rowBorderWidth ?? other.rowBorderWidth,
      rowHoverBackground: rowHoverBackground ?? other.rowHoverBackground,
      rowSelectedBackground:
          rowSelectedBackground ?? other.rowSelectedBackground,
      rowSelectedForeground:
          rowSelectedForeground ?? other.rowSelectedForeground,
      rowHeight: rowHeight ?? other.rowHeight,
      rowVerticalPadding: rowVerticalPadding ?? other.rowVerticalPadding,
      rowTextStyle: other.rowTextStyle?.merge(rowTextStyle) ?? rowTextStyle,
      unseenTextStyle:
          other.unseenTextStyle?.merge(unseenTextStyle) ?? unseenTextStyle,
      completedColor: completedColor ?? other.completedColor,
      checkbox: checkbox?.merge(other.checkbox) ?? other.checkbox,
      checkBorderRadius: checkBorderRadius ?? other.checkBorderRadius,
      unseenDotColor: unseenDotColor ?? other.unseenDotColor,
      dueBorderRadius: dueBorderRadius ?? other.dueBorderRadius,
      dueTextStyle: other.dueTextStyle?.merge(dueTextStyle) ?? dueTextStyle,
      dueBackground: dueBackground ?? other.dueBackground,
      dueForeground: dueForeground ?? other.dueForeground,
      dueSoonBackground: dueSoonBackground ?? other.dueSoonBackground,
      dueSoonForeground: dueSoonForeground ?? other.dueSoonForeground,
      dueOverdueBackground: dueOverdueBackground ?? other.dueOverdueBackground,
      dueOverdueSelectedBackground:
          dueOverdueSelectedBackground ?? other.dueOverdueSelectedBackground,
      dueOverdueForeground: dueOverdueForeground ?? other.dueOverdueForeground,
      barBackground: barBackground ?? other.barBackground,
      barForeground: barForeground ?? other.barForeground,
      barBorderColor: barBorderColor ?? other.barBorderColor,
      barBorderRadius: barBorderRadius ?? other.barBorderRadius,
      barShadow: barShadow ?? other.barShadow,
      clearButton: clearButton?.merge(other.clearButton) ?? other.clearButton,
    );
  }

  /// The style of a part in [context]: [own] first, then that of the group and
  /// the list around it, then the theme's.
  static RefractionTaskListStyle? _of(
    BuildContext context,
    RefractionTaskListStyle? own,
  ) {
    var given = own;
    for (final outer in [
      _InGroup.maybeOf(context)?.style,
      _InList.maybeOf(context)?.style,
    ]) {
      given = given?.merge(outer) ?? outer;
    }
    return RefractionComponentStyle.resolve(context, given);
  }
}

/// What the parts measure and are drawn with, where a style says nothing.
class _Look {
  final RefractionThemeData data;
  final RefractionTaskListStyle? style;

  const _Look(this.data, this.style);

  factory _Look.of(BuildContext context, RefractionTaskListStyle? own) => _Look(
    RefractionTheme.of(context).data,
    RefractionTaskListStyle._of(context, own),
  );

  RefractionColors get colors => data.colors;

  double get horizontalPadding => style?.horizontalPadding ?? data.spacingLg;

  /// Between the parts of a header and of a row.
  double get partGap => data.spacingMd;

  Color get foreground => style?.foreground ?? colors.cardForeground;
  Color get quiet => style?.summaryColor ?? colors.mutedForeground;
  Color get ring => style?.focusRingColor ?? colors.ring;

  double get groupBorderWidth => style?.groupBorderWidth ?? data.lineWidth;
  BorderRadius get groupCorners =>
      style?.groupBorderRadius ?? BorderRadius.circular(data.radiusLg);

  /// The corners of what lies inside the outline of a group.
  BorderRadius get innerGroupCorners =>
      innerCorners(groupCorners, groupBorderWidth);

  double get rowHeight => style?.rowHeight ?? data.controlHeightLg;
  double get rowLineWidth => style?.rowBorderWidth ?? data.lineWidth;
  BorderSide get rowLine => rowLineWidth <= 0
      ? BorderSide.none
      : BorderSide(
          color: style?.rowBorderColor ?? colors.borderSubtle,
          width: rowLineWidth,
        );

  TextStyle get rowText => data.resolvedTypography.body
      .copyWith(height: 1.25 / 0.875)
      .merge(style?.rowTextStyle);

  /// The focus ring inside the edge of a header or a row. It is a decoration
  /// also while it is not [shown], so that what lies under it stays the same.
  BoxDecoration ringIn(BorderRadius? corners, {required bool shown}) =>
      focusRing(
        shown: shown,
        color: ring,
        width: data.focusRingWidth,
        borderRadius: corners,
        gap: -data.focusRingWidth,
      ) ??
      const BoxDecoration();

  /// The boxes, in the time of the list.
  RefractionCheckboxStyle get checkbox {
    final own = RefractionCheckboxStyle(duration: style?.duration);
    return style?.checkbox?.merge(own) ?? own;
  }

  RefractionCheckboxStyle? box(
    BuildContext context, [
    RefractionCheckboxStyle? own,
  ]) => correctedStyle(
    context,
    own?.merge(checkbox) ?? checkbox,
    (style) => style.of(RefractionCheckboxSize.defaultSize),
  );
}

// ------------------------------------------------------- What the keys stop at

/// The focus of a header or a row.
class _StopFocus extends FocusNode {
  _StopFocus() {
    addListener(() {
      if (!hasFocus) byPress = false;
    });
  }

  /// Whether a press gave it the focus, and not a key: no ring shows then, as
  /// in a browser.
  bool byPress = false;

  void take({required bool byPress}) {
    this.byPress = byPress;
    requestFocus();
  }

  bool get showsRing =>
      hasPrimaryFocus &&
      !byPress &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
}

/// A header or a row: what the arrow keys go through.
abstract interface class _Stop {
  _StopFocus get focus;

  /// The task of a row. A header has none.
  String? get taskId;

  BuildContext get context;
}

/// The headers and rows of a list that can be seen.
class _Stops extends FrameSafeNotifier {
  final _all = <_Stop>{};

  /// From top to bottom, as they were laid out last.
  List<_Stop> _order = const [];
  bool _noting = false;

  /// The tasks of the rows, in no order.
  Iterable<String> get taskIds => _all.map((stop) => stop.taskId).nonNulls;

  void add(_Stop stop) {
    if (_all.add(stop)) changed();
  }

  /// Takes out one that leaves. The focus it has goes to what takes its place,
  /// such as from a finished task to the next one.
  void remove(_Stop stop) {
    if (!_all.remove(stop)) return;
    if (stop.focus.hasFocus) {
      final at = _order.indexOf(stop);
      final heirs = [
        ..._order.skip(at + 1),
        ..._order.take(math.max(at, 0)).toList().reversed,
      ];
      final byPress = stop.focus.byPress;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // A row that only moved has kept it.
        if (isDisposed || _all.contains(stop)) return;
        heirs.where(_all.contains).firstOrNull?.focus.take(byPress: byPress);
      });
    }
    changed();
  }

  void changed() {
    noteOrder();
    notifyListeners();
  }

  /// Remembers the order once the next frame is laid out: a stop that leaves
  /// has no place any more.
  void noteOrder() {
    if (_noting) return;
    _noting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _noting = false;
      if (!isDisposed) _order = inOrder();
    });
  }

  List<_Stop> inOrder() {
    final tops = {
      for (final stop in _all)
        // A list that is kept while it is scrolled away has no place.
        if (stop.context.findRenderObject() case final RenderBox box
            when box.attached)
          stop: box.localToGlobal(Offset.zero).dy,
    };
    return tops.keys.toList()..sort((a, b) => tops[a]!.compareTo(tops[b]!));
  }

  KeyEventResult onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || shortcutModifierHeld()) {
      return KeyEventResult.ignored;
    }
    // In a text field the keys move the cursor.
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused?.findAncestorStateOfType<EditableTextState>() != null) {
      return KeyEventResult.ignored;
    }
    final stops = inOrder();
    final now = stops.indexWhere((stop) => stop.focus.hasFocus);
    if (now == -1) return KeyEventResult.ignored;
    final next = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => now + 1,
      LogicalKeyboardKey.arrowUp => now - 1,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => stops.length - 1,
      _ => null,
    };
    if (next == null) return KeyEventResult.ignored;
    final stop = stops[next.clamp(0, stops.length - 1)];
    stop.focus.take(byPress: false);
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(stop.context, alignmentPolicy: policy);
    }
    return KeyEventResult.handled;
  }
}

// ----------------------------------------------------------------------- List

/// Tells the groups and rows of a list what they need of it.
class _InList extends InheritedWidget {
  final _Stops stops;
  final bool selectionMode;
  final Set<String> selectedIds;

  /// Selects a row or not, or the range up to it.
  final void Function(String taskId, {required bool range}) toggle;
  final RefractionTaskListStyle? style;

  const _InList({
    required this.stops,
    required this.selectionMode,
    required this.selectedIds,
    required this.toggle,
    required this.style,
    required super.child,
  });

  static _InList? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InList>();

  @override
  bool updateShouldNotify(_InList old) =>
      stops != old.stops ||
      selectionMode != old.selectionMode ||
      style != old.style ||
      !setEquals(selectedIds, old.selectedIds);
}

/// Tasks in groups that fold, with a box to finish each of them.
///
/// Put a [RefractionTaskGroup] in it for each group, and a [RefractionTaskRow]
/// in the group for each task. [RefractionTaskDates] sorts tasks by when they
/// are due.
///
/// With the keyboard, the up and down arrows go from one header or row to the
/// next, across the groups, and Home and End to the first and the last. Space
/// finishes a task and Enter opens it.
///
/// With [selectionMode] each row has a second box, and one above the list
/// selects every row that can be seen. Space then selects, and with Shift it
/// selects the range from the row that was selected last, as a press on the box
/// with Shift does. Show what can be done with the selected tasks in a
/// [RefractionBulkActionBar].
///
/// ```dart
/// RefractionTaskList(
///   semanticLabel: 'My tasks',
///   children: [
///     RefractionTaskGroup(
///       title: 'Today',
///       children: [
///         for (final task in tasks)
///           RefractionTaskRow(
///             taskId: task.id,
///             title: task.title,
///             completed: task.done,
///             onCompletedChanged: (done) => save(task, done: done),
///             onTap: () => open(task),
///           ),
///       ],
///     ),
///   ],
/// )
/// ```
class RefractionTaskList extends StatefulWidget {
  /// The groups, from top to bottom.
  final List<Widget> children;

  /// What the list is, for a screen reader, such as "My tasks".
  final String? semanticLabel;

  /// Shows the boxes that select rows.
  final bool selectionMode;

  /// The [RefractionTaskRow.taskId] of the selected rows, for a list whose
  /// owner holds them.
  final Set<String>? selectedIds;

  /// The rows that are selected at first, for a list that holds them itself.
  final Set<String> initialSelectedIds;

  /// Told of the selected rows when they change.
  final ValueChanged<Set<String>>? onSelectedIdsChanged;

  /// The words beside the box that selects every row.
  final String selectAllLabel;

  /// The look of this one list, before the theme's own task list style.
  final RefractionTaskListStyle? style;

  /// Creates a list of tasks.
  const RefractionTaskList({
    super.key,
    required this.children,
    this.semanticLabel,
    this.selectionMode = false,
    this.selectedIds,
    this.initialSelectedIds = const {},
    this.onSelectedIdsChanged,
    this.selectAllLabel = 'Select all',
    this.style,
  });

  @override
  State<RefractionTaskList> createState() => _RefractionTaskListState();
}

class _RefractionTaskListState extends State<RefractionTaskList> {
  final _stops = _Stops();
  late Set<String> _selectedIds = {...widget.initialSelectedIds};
  String? _anchor;

  TaskSelection get _selection =>
      TaskSelection(widget.selectedIds ?? _selectedIds, _anchor);

  void _select(TaskSelection selection) {
    _anchor = selection.anchor;
    if (widget.selectedIds == null) {
      setState(() => _selectedIds = selection.ids);
    }
    widget.onSelectedIdsChanged?.call({...selection.ids});
  }

  void _toggle(String taskId, {required bool range}) => _select(
    range
        ? _selection.extendedTo(taskId, [
            for (final stop in _stops.inOrder()) ?stop.taskId,
          ])
        : _selection.toggled(taskId),
  );

  @override
  void didUpdateWidget(RefractionTaskList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _stops.noteOrder();
  }

  @override
  void dispose() {
    _stops.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SelectableWords(child: _tasks(context));

  Widget _tasks(BuildContext context) {
    final look = _Look.of(context, widget.style);
    final gap = look.style?.gap ?? look.data.spacingLg;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _stops.onKey,
        child: _InList(
          stops: _stops,
          selectionMode: widget.selectionMode,
          // A copy: an owner may change the set it gave.
          selectedIds: {..._selection.ids},
          toggle: _toggle,
          style: widget.style,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.selectionMode)
                Padding(
                  // The box is high enough for a finger, and so it seems
                  // further away from the first group than it is.
                  padding: EdgeInsets.only(
                    bottom: math.max(0, gap - look.data.spacingSm),
                  ),
                  child: ListenableBuilder(
                    listenable: _stops,
                    builder: (_, _) => _selectAll(look),
                  ),
                ),
              for (final (index, child) in widget.children.indexed) ...[
                if (index > 0) SizedBox(height: gap),
                child,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _selectAll(_Look look) {
    final covered = _selection.covers(_stops.taskIds);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: MergeSemantics(
        child: Semantics(
          checked: covered ?? false,
          mixed: covered == null ? true : null,
          enabled: true,
          child: ChoiceLook(
            onPressed: () => _select(_selection.toggledAll(_stops.taskIds)),
            builder: (context, hovered, focused, pressed) => ConstrainedBox(
              constraints: BoxConstraints(minHeight: look.data.controlHeightLg),
              child: Padding(
                // In one line with the boxes of the rows.
                padding: EdgeInsets.symmetric(
                  horizontal: look.horizontalPadding + look.groupBorderWidth,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: look.partGap + _selectBoxGap,
                  children: [
                    CheckMark(
                      checked: covered ?? false,
                      mixed: covered == null,
                      hovered: hovered,
                      focused: focused,
                      pressed: pressed,
                      dimension: _boxSize,
                      style: look.box(context),
                    ),
                    Flexible(
                      child: Text(
                        widget.selectAllLabel,
                        style: look.rowText.copyWith(
                          color:
                              look.style?.selectAllForeground ??
                              look.colors.mutedForeground,
                        ),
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

/// The room after a box that selects, on top of that between two parts.
const double _selectBoxGap = 4;

// ---------------------------------------------------------------------- Group

/// Tells a row what it needs of the group around it.
class _InGroup extends InheritedWidget {
  /// Whether the group is open.
  final bool open;

  /// Whether nothing of the group comes below the row.
  final bool last;
  final RefractionTaskListStyle? style;

  const _InGroup({
    super.key,
    required this.open,
    required this.last,
    required this.style,
    required super.child,
  });

  static _InGroup? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InGroup>();

  @override
  bool updateShouldNotify(_InGroup old) =>
      open != old.open || last != old.last || style != old.style;
}

/// A titled group of tasks in a [RefractionTaskList] that folds.
///
/// The header is a button that opens and closes the group. The rows of a closed
/// group are not built: neither the keys nor "Select all" reach them.
///
/// ```dart
/// RefractionTaskGroup(
///   title: 'Overdue',
///   bucket: RefractionTaskDueBucket.overdue,
///   counts: const RefractionTaskGroupCounts(open: 4, overdue: 1),
///   children: rows,
/// )
/// ```
class RefractionTaskGroup extends StatefulWidget {
  /// What the group is called, such as "Overdue".
  final String title;

  /// The rows. Give each a key, or let it be a [RefractionTaskRow], so that a
  /// row stays the same when one above it leaves.
  final List<Widget> children;

  /// The number in the header, without [counts]. Defaults to the number of
  /// [children].
  final int? count;

  /// What the header counts, such as "4 open · 1 overdue".
  final RefractionTaskGroupCounts? counts;

  /// The words of [counts].
  final RefractionTaskCountLabels countLabels;

  /// Which of the groups by due date this is. That of the finished tasks is
  /// closed at first, and the title of the overdue ones has a colour.
  final RefractionTaskDueBucket? bucket;

  /// Whether the group is open, where its owner holds that.
  final bool? expanded;

  /// Whether it is open at first, where it holds that itself. Defaults to true,
  /// but for the group of the finished tasks.
  final bool? initiallyExpanded;

  /// Told when the header is pressed, with whether the group shall be open.
  final ValueChanged<bool>? onExpandedChanged;

  /// Stands at the end of the header, such as a button that adds a task.
  final Widget? trailing;

  /// Shown in place of the rows when there are none.
  final String? emptyLabel;

  /// The look of this one group, before that of the list.
  final RefractionTaskListStyle? style;

  /// Creates a group of tasks.
  const RefractionTaskGroup({
    super.key,
    required this.title,
    this.children = const [],
    this.count,
    this.counts,
    this.countLabels = const RefractionTaskCountLabels(),
    this.bucket,
    this.expanded,
    this.initiallyExpanded,
    this.onExpandedChanged,
    this.trailing,
    this.emptyLabel,
    this.style,
  });

  @override
  State<RefractionTaskGroup> createState() => _RefractionTaskGroupState();
}

class _RefractionTaskGroupState extends State<RefractionTaskGroup>
    with SingleTickerProviderStateMixin
    implements _Stop {
  @override
  final focus = _StopFocus();

  @override
  String? get taskId => null;

  late bool _openedHere =
      widget.initiallyExpanded ?? widget.bucket != RefractionTaskDueBucket.done;
  late final AnimationController _fold;
  _Stops? _stops;
  bool _hovered = false;

  bool get _open => widget.expanded ?? _openedHere;

  @override
  void initState() {
    super.initState();
    _fold = AnimationController(vsync: this, value: _open ? 1 : 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final stops = _InList.maybeOf(context)?.stops;
    if (stops == _stops) return;
    _stops?.remove(this);
    _stops = stops?..add(this);
  }

  @override
  void didUpdateWidget(RefractionTaskGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    _turn();
    _stops?.noteOrder();
  }

  @override
  void deactivate() {
    _stops?.remove(this);
    _stops = null;
    super.deactivate();
  }

  @override
  void dispose() {
    _fold.dispose();
    focus.dispose();
    super.dispose();
  }

  void _turn() {
    if (_open == _fold.isForwardOrCompleted) return;
    _fold.duration = motionOf(
      context,
      RefractionTaskListStyle._of(context, widget.style)?.duration,
    );
    _open ? _fold.forward() : _fold.reverse();
  }

  void _press() {
    // The arrow keys go on from here.
    focus.take(byPress: focus.byPress || !focus.hasPrimaryFocus);
    final open = !_open;
    if (widget.expanded == null) {
      setState(() => _openedHere = open);
      _turn();
    }
    widget.onExpandedChanged?.call(open);
  }

  @override
  Widget build(BuildContext context) {
    final look = _Look.of(context, widget.style);
    return DefaultTextStyle.merge(
      style: TextStyle(color: look.foreground),
      child: IconTheme.merge(
        data: IconThemeData(color: look.foreground),
        child: Container(
          decoration: BoxDecoration(
            color: look.style?.groupBackground ?? look.colors.card,
            borderRadius: look.groupCorners,
            border: Border.all(
              color: look.style?.groupBorderColor ?? look.colors.border,
              width: look.groupBorderWidth,
            ),
            boxShadow: look.style?.groupShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _header(look),
              AnimatedBuilder(
                animation: _fold,
                builder: (context, child) => _open || !_fold.isDismissed
                    ? child!
                    : const SizedBox.shrink(),
                // What closes is still there: neither the keyboard nor a
                // screen reader may find it.
                child: ExcludeFocus(
                  excluding: !_open,
                  child: ExcludeSemantics(
                    excluding: !_open,
                    child: SizeTransition(
                      sizeFactor: _fold.drive(
                        CurveTween(curve: look.data.motionCurve),
                      ),
                      alignment: AlignmentDirectional.topStart,
                      child: FadeTransition(opacity: _fold, child: _body(look)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(_Look look) {
    final style = look.style;
    final corners = look.innerGroupCorners;
    final radius = _open
        ? BorderRadius.only(
            topLeft: corners.topLeft,
            topRight: corners.topRight,
          )
        : corners;
    final counts = widget.counts;
    final summary =
        counts?.summary(widget.countLabels) ??
        '${widget.count ?? widget.children.length}';
    final titleColor = switch (widget.bucket) {
      RefractionTaskDueBucket.overdue =>
        style?.overdueTitleColor ?? look.colors.destructiveText,
      RefractionTaskDueBucket.done =>
        style?.doneTitleColor ?? look.colors.mutedForeground,
      _ => look.foreground,
    };
    final hoverFill = style?.headerHoverBackground ?? look.colors.muted;

    return AnimatedContainer(
      duration: motionOf(context, style?.duration),
      curve: look.data.motionCurve,
      padding: EdgeInsetsDirectional.only(end: look.data.spacingSm),
      decoration: BoxDecoration(
        // Up to the end, also under what stands there.
        color: _hovered ? hoverFill : hoverFill.withValues(alpha: 0),
        borderRadius: radius,
      ),
      child: Row(
        spacing: look.data.spacingSm,
        children: [
          Expanded(
            child: MouseRegion(
              opaque: false,
              onEnter: (_) => setState(() => _hovered = true),
              onExit: (_) => setState(() => _hovered = false),
              child: PressLook(
                onPressed: _press,
                focusNode: focus,
                builder: (context, _, _, pressed) => Semantics(
                  expanded: _open,
                  label: '${widget.title}, $summary',
                  child: ExcludeSemantics(
                    child: ListenableBuilder(
                      listenable: focus,
                      builder: (context, child) => Container(
                        constraints: BoxConstraints(
                          minHeight:
                              style?.headerHeight ?? look.data.controlHeightLg,
                        ),
                        padding: EdgeInsetsDirectional.only(
                          start: look.horizontalPadding,
                        ),
                        // Always there: without one the chevron would be built
                        // anew, and jump instead of turning.
                        decoration: BoxDecoration(
                          color: pressed && !_hovered ? hoverFill : null,
                          borderRadius: radius,
                        ),
                        foregroundDecoration: look.ringIn(
                          radius,
                          shown: focus.showsRing,
                        ),
                        child: child,
                      ),
                      child: Row(
                        spacing: look.partGap,
                        children: [
                          AnimatedRotation(
                            duration: motionOf(context, style?.duration),
                            curve: look.data.motionCurve,
                            // The icon points to where the text goes on, and
                            // turns down from there.
                            turns: !_open
                                ? 0
                                : Directionality.of(context) ==
                                      TextDirection.rtl
                                ? -0.25
                                : 0.25,
                            child: RefractionIcon(
                              RefractionIcons.chevronRight,
                              mirrorsInRtl: true,
                              size: 16,
                              color: look.quiet,
                            ),
                          ),
                          Expanded(
                            child: Wrap(
                              spacing: look.data.spacingSm,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  widget.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: look.data.resolvedTypography.body
                                      .copyWith(
                                        height: 1.25 / 0.875,
                                        fontWeight: FontWeight.w600,
                                      )
                                      .merge(style?.titleTextStyle)
                                      .copyWith(color: titleColor),
                                ),
                                Text(
                                  summary,
                                  style: look.data.resolvedTypography.caption
                                      .copyWith(
                                        height: 1 / 0.75,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      )
                                      .merge(style?.summaryTextStyle)
                                      .copyWith(color: look.quiet),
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
          ),
          ?widget.trailing,
        ],
      ),
    );
  }

  Widget _body(_Look look) {
    final line = Border(top: look.rowLine);
    if (widget.children.isEmpty) {
      final words = widget.emptyLabel;
      if (words == null) return const SizedBox.shrink();
      return Container(
        constraints: BoxConstraints(minHeight: look.rowHeight),
        padding: EdgeInsets.symmetric(
          horizontal: look.horizontalPadding,
          vertical: look.style?.rowVerticalPadding ?? look.data.spacingSm,
        ),
        decoration: BoxDecoration(border: line),
        alignment: AlignmentDirectional.centerStart,
        child: Text(words, style: look.rowText.copyWith(color: look.quiet)),
      );
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.list,
      child: Container(
        decoration: BoxDecoration(border: line),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, child) in widget.children.indexed)
              _InGroup(
                key: _keyOf(child),
                open: _open,
                last: index == widget.children.length - 1,
                style: widget.style,
                child: child,
              ),
          ],
        ),
      ),
    );
  }

  /// Keeps a row the same when one above it leaves, also without a key.
  static Key? _keyOf(Widget child) => switch (child) {
    Widget(:final key?) => ValueKey(key),
    RefractionTaskRow(:final taskId) => ValueKey(taskId),
    _ => null,
  };
}

// ------------------------------------------------------------------------ Row

/// The words of a [RefractionTaskRow]. Give those you want to say otherwise,
/// such as in another language.
@immutable
class RefractionTaskRowLabels {
  /// The name of the box that finishes the task.
  final String Function(String title) complete;

  /// The name of the box that selects the task.
  final String Function(String title) select;

  /// Said of a finished task.
  final String completed;

  /// Said of a task that is not finished.
  final String notCompleted;

  /// Said of a task nobody has looked at.
  final String unseen;

  /// Said of a selected task.
  final String selected;

  /// Why the task cannot be finished, without a
  /// [RefractionTaskRow.readOnlyReason].
  final String readOnly;

  /// Creates the words. What is left out is English.
  const RefractionTaskRowLabels({
    this.complete = _complete,
    this.select = _select,
    this.completed = 'Completed',
    this.notCompleted = 'Not completed',
    this.unseen = 'Unseen',
    this.selected = 'Selected',
    this.readOnly = 'You can’t complete this task',
  });

  static String _complete(String title) => 'Complete $title';
  static String _select(String title) => 'Select $title';
}

/// One task in a [RefractionTaskGroup]: a box to finish it, its title, when it
/// is due, a status and who does it.
///
/// Finishing a task shows the tick at once, and tells [onCompletedChanged] a
/// moment later, so that a list which moves finished tasks away does so after
/// the reader has seen it. Pressing the box again in that time takes it back.
/// For a reader who asked for less motion it is told at once.
///
/// ```dart
/// final due = RefractionTaskDue.describe(task.due, today: today);
///
/// RefractionTaskRow(
///   taskId: task.id,
///   title: task.title,
///   completed: task.done,
///   dueLabel: due?.label,
///   dueTone: due?.tone ?? RefractionTaskDueTone.normal,
///   owner: RefractionAvatar(
///     fallbackText: task.owner,
///     semanticLabel: 'Assigned to ${task.owner}',
///     sizeName: RefractionAvatarSize.sm,
///   ),
///   onCompletedChanged: (done) => save(task, done: done),
///   onTap: () => open(task),
/// )
/// ```
class RefractionTaskRow extends StatefulWidget {
  /// What the task is known by: in the selection, and to keep the row the same
  /// when others come and go. No two rows of a list have the same.
  final String taskId;

  /// What is to be done.
  final String title;

  /// Whether the task is finished.
  final bool completed;

  /// Told when the reader finishes the task or takes that back. Without it the
  /// box can only be read.
  final ValueChanged<bool>? onCompletedChanged;

  /// Opens the task: on a press beside the boxes, and on Enter.
  final VoidCallback? onTap;

  /// Whether this reader may not finish the task: the box is faded and says
  /// why.
  final bool readOnly;

  /// Why the box can only be read: its tooltip, and what a screen reader says.
  final String? readOnlyReason;

  /// Whether nobody has looked at the task: a dot stands before it and the
  /// title is stronger.
  final bool unseen;

  /// When it is due, in words. See [RefractionTaskDue.describe].
  final String? dueLabel;

  /// How urgently [dueLabel] reads. A finished task is never urgent.
  final RefractionTaskDueTone dueTone;

  /// Its status, such as a `RefractionStatusBadge`.
  final Widget? status;

  /// Who does it, such as a small `RefractionAvatar`.
  final Widget? owner;

  /// How long the tick shows before [onCompletedChanged] is told.
  final Duration completionSettle;

  /// What a screen reader calls the row. Defaults to [title].
  final String? semanticLabel;

  /// The words of the boxes and of what a screen reader is told.
  final RefractionTaskRowLabels labels;

  /// The look of this one row, before that of the group.
  final RefractionTaskListStyle? style;

  /// Creates the row of a task.
  const RefractionTaskRow({
    super.key,
    required this.taskId,
    required this.title,
    this.completed = false,
    this.onCompletedChanged,
    this.onTap,
    this.readOnly = false,
    this.readOnlyReason,
    this.unseen = false,
    this.dueLabel,
    this.dueTone = RefractionTaskDueTone.normal,
    this.status,
    this.owner,
    this.completionSettle = const Duration(milliseconds: 650),
    this.semanticLabel,
    this.labels = const RefractionTaskRowLabels(),
    this.style,
  });

  @override
  State<RefractionTaskRow> createState() => _RefractionTaskRowState();
}

class _RefractionTaskRowState extends State<RefractionTaskRow>
    with PressReport
    implements _Stop {
  @override
  final focus = _StopFocus();

  @override
  String? get taskId => widget.taskId;

  _Stops? _stops;
  bool _hovered = false;
  bool _held = false;

  @override
  ValueChanged<bool>? get onPressedChanged =>
      (held) => setState(() => _held = held);

  /// Runs while the tick shows and nobody has been told of it.
  Timer? _settling;

  bool get _completing => _settling != null;
  bool get _completed => _completing || widget.completed;
  bool get _completable =>
      !widget.readOnly && widget.onCompletedChanged != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A row of a closed group is on its way out.
    final stops = _InGroup.maybeOf(context)?.open ?? true
        ? _InList.maybeOf(context)?.stops
        : null;
    if (stops == _stops) return;
    _stops?.remove(this);
    _stops = stops?..add(this);
  }

  @override
  void didUpdateWidget(RefractionTaskRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.taskId == oldWidget.taskId) return;
    _stopSettling();
    _stops?.changed();
  }

  @override
  void deactivate() {
    _stops?.remove(this);
    _stops = null;
    super.deactivate();
  }

  @override
  void dispose() {
    // Nobody is told of a task whose row has gone.
    _stopSettling();
    focus.dispose();
    super.dispose();
  }

  void _stopSettling() {
    _settling?.cancel();
    _settling = null;
  }

  void _turn() {
    if (!_completable) return;
    if (_completing) {
      setState(_stopSettling);
      return;
    }
    final completed = !widget.completed;
    final settle = widget.completionSettle;
    if (!completed ||
        settle <= Duration.zero ||
        MediaQuery.disableAnimationsOf(context)) {
      widget.onCompletedChanged!(completed);
      return;
    }
    setState(() {
      _settling = Timer(settle, () {
        setState(() => _settling = null);
        // The callback of now: another task may have been finished meanwhile.
        widget.onCompletedChanged?.call(true);
      });
    });
  }

  void _select({bool? range}) => _InList.maybeOf(context)?.toggle(
    widget.taskId,
    range: range ?? HardwareKeyboard.instance.isShiftPressed,
  );

  /// The arrow keys go on from the row that was pressed.
  void _takeFocus() => setState(() => focus.take(byPress: true));

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    // A key in a control of the row is that control's.
    if (event is KeyUpEvent ||
        !node.hasPrimaryFocus ||
        shortcutModifierHeld()) {
      return KeyEventResult.ignored;
    }
    final VoidCallback? act = switch (event.logicalKey) {
      LogicalKeyboardKey.enter ||
      LogicalKeyboardKey.numpadEnter => widget.onTap,
      LogicalKeyboardKey.space =>
        _InList.maybeOf(context)?.selectionMode ?? false ? _select : _turn,
      _ => null,
    };
    if (act == null) return KeyEventResult.ignored;
    if (focus.byPress) setState(() => focus.byPress = false);
    // A key held down repeats; the row does it once.
    if (event is KeyDownEvent) act();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final look = _Look.of(context, widget.style);
    final style = look.style;
    final list = _InList.maybeOf(context);
    final group = _InGroup.maybeOf(context);
    final selecting = list?.selectionMode ?? false;
    final selected = selecting && list!.selectedIds.contains(widget.taskId);
    final last = group?.last ?? true;
    // The last row lies in the lower corners of its group.
    final inner = look.innerGroupCorners;
    final corners = last
        ? BorderRadius.only(
            bottomLeft: inner.bottomLeft,
            bottomRight: inner.bottomRight,
          )
        : null;
    final ink = selected
        ? style?.rowSelectedForeground ?? look.colors.accentForeground
        : look.foreground;
    final hoverFill =
        style?.rowHoverBackground ?? look.colors.muted.withValues(alpha: 0.6);
    final text = look.rowText.copyWith(color: ink);
    final opens = widget.onTap != null;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: group == null ? SemanticsRole.none : SemanticsRole.listItem,
      child: MouseRegion(
        cursor: opens ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: opens
              ? () {
                  _takeFocus();
                  widget.onTap!();
                }
              : null,
          onTapDown: opens ? (_) => reportPress(true) : null,
          onTapUp: opens ? (_) => reportPress(false) : null,
          onTapCancel: opens ? () => reportPress(false) : null,
          child: Focus(
            focusNode: focus,
            includeSemantics: false,
            onKeyEvent: _onKey,
            child: ListenableBuilder(
              listenable: focus,
              builder: (context, child) => DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: look.ringIn(corners, shown: focus.showsRing),
                child: child,
              ),
              child: AnimatedContainer(
                duration: motionOf(context, style?.duration),
                curve: look.data.motionCurve,
                constraints: BoxConstraints(minHeight: look.rowHeight),
                decoration: BoxDecoration(
                  color: selected
                      ? style?.rowSelectedBackground ?? look.colors.accent
                      : _hovered || _held
                      ? hoverFill
                      : hoverFill.withValues(alpha: 0),
                  border: last ? null : Border(bottom: look.rowLine),
                  borderRadius: corners,
                ),
                child: DefaultTextStyle.merge(
                  style: text,
                  child: IconTheme.merge(
                    data: IconThemeData(color: ink),
                    child: Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [
                        Row(
                          children: [
                            if (selecting) _selectBox(look, selected: selected),
                            _completeBox(look, selecting: selecting),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsetsDirectional.only(
                                  top:
                                      style?.rowVerticalPadding ??
                                      look.data.spacingSm,
                                  bottom:
                                      style?.rowVerticalPadding ??
                                      look.data.spacingSm,
                                  end: look.horizontalPadding,
                                ),
                                child: _content(
                                  look,
                                  text,
                                  selecting: selecting,
                                  selected: selected,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (widget.unseen)
                          PositionedDirectional(
                            // In the room before the row, so that every title
                            // starts at one line.
                            start: (look.horizontalPadding - _dotSize) / 2,
                            // It lies on the box's press area.
                            child: IgnorePointer(
                              child: SizedBox.square(
                                dimension: _dotSize,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color:
                                        style?.unseenDotColor ??
                                        look.colors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const double _dotSize = 6;

  Widget _selectBox(_Look look, {required bool selected}) => _RowBox(
    label: widget.labels.select(widget.title),
    checked: selected,
    onPressed: () {
      _takeFocus();
      _select();
    },
    onActivated: () => _select(range: false),
    height: look.rowHeight - look.rowLineWidth,
    padding: EdgeInsetsDirectional.only(
      start: look.horizontalPadding,
      end: _selectBoxGap,
    ),
    style: look.box(context),
  );

  Widget _completeBox(_Look look, {required bool selecting}) => _RowBox(
    label: widget.labels.complete(widget.title),
    checked: _completed,
    pops: _completing,
    readOnlyReason: _completable
        ? null
        : widget.readOnlyReason ?? widget.labels.readOnly,
    onPressed: () {
      _takeFocus();
      _turn();
    },
    onActivated: _turn,
    height: look.rowHeight - look.rowLineWidth,
    padding: EdgeInsetsDirectional.only(
      start: selecting ? look.partGap : look.horizontalPadding,
      end: look.partGap,
    ),
    style: look.box(
      context,
      RefractionCheckboxStyle(
        borderRadius:
            look.style?.checkBorderRadius ??
            BorderRadius.circular(look.data.radiusPill),
      ),
    ),
  );

  Widget _content(
    _Look look,
    TextStyle text, {
    required bool selecting,
    required bool selected,
  }) {
    final style = look.style;
    final words = widget.labels;
    final color = _completed && !selected
        ? style?.completedColor ?? look.colors.mutedForeground
        : text.color;
    final titleStyle =
        (widget.unseen
                ? text
                      .copyWith(fontWeight: FontWeight.w600)
                      .merge(style?.unseenTextStyle)
                : text)
            .copyWith(
              color: color,
              decoration: _completed ? TextDecoration.lineThrough : null,
              // Without it the line has the color of the app's own text style.
              decorationColor: color,
            );
    final title = ListenableBuilder(
      listenable: focus,
      builder: (context, child) => Semantics(
        container: true,
        excludeSemantics: true,
        button: widget.onTap != null,
        label: widget.semanticLabel ?? widget.title,
        // All that is told by a look alone, in words.
        value: [
          _completed ? words.completed : words.notCompleted,
          if (widget.unseen) words.unseen,
          if (selected) words.selected,
          ?widget.dueLabel,
        ].join(', '),
        hint: _completable ? null : widget.readOnlyReason ?? words.readOnly,
        selected: selecting ? selected : null,
        focusable: true,
        focused: focus.hasPrimaryFocus,
        onTap: widget.onTap,
        child: child,
      ),
      child: Text(
        widget.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: titleStyle,
      ),
    );

    final beside = [
      if (widget.dueLabel case final due?)
        ExcludeSemantics(child: _due(look, due, selected: selected)),
      ?widget.status,
      ?widget.owner,
    ];
    if (beside.isEmpty) return title;
    final size = text.fontSize ?? 14;
    return WordsAndControl(
      // Large text asks for more.
      wordsMinWidth:
          _titleMinWidth * MediaQuery.textScalerOf(context).scale(size) / size,
      gap: look.partGap,
      belowGap: look.data.spacingXs,
      words: title,
      control: _GapsInWidth(
        gaps: look.partGap * (beside.length - 1),
        child: Wrap(
          spacing: look.partGap,
          runSpacing: look.data.spacingXs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: beside,
        ),
      ),
    );
  }

  Widget _due(_Look look, String label, {required bool selected}) {
    final style = look.style;
    final colors = look.colors;
    final (background, foreground) = switch (_completed
        ? RefractionTaskDueTone.normal
        : widget.dueTone) {
      RefractionTaskDueTone.normal => (
        style?.dueBackground ?? colors.muted,
        style?.dueForeground ?? colors.mutedForeground,
      ),
      RefractionTaskDueTone.soon => (
        style?.dueSoonBackground ?? colors.warning.withValues(alpha: 0.16),
        style?.dueSoonForeground ?? colors.foreground,
      ),
      RefractionTaskDueTone.overdue => (
        // Red on red on the fill of a selected row is too faint to read.
        selected
            ? style?.dueOverdueSelectedBackground ?? colors.card
            : style?.dueOverdueBackground ??
                  colors.destructiveText.withValues(alpha: 0.09),
        style?.dueOverdueForeground ?? colors.destructiveText,
      ),
    };
    return RefractionBadge(
      variant: RefractionBadgeVariant.secondary,
      style: RefractionBadgeStyle(
        background: background,
        foreground: foreground,
        borderRadius: style?.dueBorderRadius,
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        textStyle: const TextStyle(
          fontFeatures: [FontFeature.tabularFigures()],
        ).merge(style?.dueTextStyle),
      ),
      child: Text(label),
    );
  }
}

/// Adds the gaps to the width that a wrap asks for: it leaves its own spacing
/// out, and would then break a line that has room.
class _GapsInWidth extends SingleChildRenderObjectWidget {
  final double gaps;

  const _GapsInWidth({required this.gaps, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGapsInWidth(gaps);

  @override
  void updateRenderObject(BuildContext context, _RenderGapsInWidth box) =>
      box.gaps = gaps;
}

class _RenderGapsInWidth extends RenderProxyBox {
  _RenderGapsInWidth(this._gaps);

  double _gaps;

  set gaps(double value) {
    if (value == _gaps) return;
    _gaps = value;
    markNeedsLayout();
  }

  @override
  double computeMaxIntrinsicWidth(double height) =>
      super.computeMaxIntrinsicWidth(height) + _gaps;
}

/// A box in a row. It takes the press of a finger in the whole height of the
/// row and up to what stands beside it.
class _RowBox extends StatefulWidget {
  final String label;
  final bool checked;

  /// Whether the box has just been ticked: it then comes in with a pop.
  final bool pops;

  /// Why it can only be read. It then fades, and shows and says this.
  final String? readOnlyReason;

  /// What a finger or the pointer does.
  final VoidCallback onPressed;

  /// What a screen reader does.
  final VoidCallback onActivated;
  final double height;
  final EdgeInsetsGeometry padding;
  final RefractionCheckboxStyle? style;

  const _RowBox({
    required this.label,
    required this.checked,
    this.pops = false,
    this.readOnlyReason,
    required this.onPressed,
    required this.onActivated,
    required this.height,
    required this.padding,
    required this.style,
  });

  @override
  State<_RowBox> createState() => _RowBoxState();
}

class _RowBoxState extends State<_RowBox> {
  bool _hovered = false;
  bool _held = false;

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final reason = widget.readOnlyReason;
    final readOnly = reason != null;

    Widget mark = CheckMark(
      checked: widget.checked,
      hovered: _hovered && !readOnly,
      pressed: _held && !readOnly,
      dimension: _boxSize,
      style: widget.style,
    );
    if (widget.pops) {
      mark = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        builder: (context, shown, child) => Opacity(
          opacity: shown,
          child: Transform.scale(scale: 0.9 + 0.1 * shown, child: child),
        ),
        child: mark,
      );
    }
    if (readOnly) {
      mark = LabelTooltip(
        label: reason,
        child: Opacity(
          opacity: widget.style?.disabledOpacity ?? data.disabledOpacity,
          child: mark,
        ),
      );
    }

    return Semantics(
      container: true,
      excludeSemantics: true,
      checked: widget.checked,
      enabled: !readOnly,
      label: widget.label,
      hint: reason,
      onTap: readOnly ? null : widget.onActivated,
      child: MouseRegion(
        cursor: readOnly
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // A press on a box never opens the task, also where it does nothing.
          onTap: widget.onPressed,
          onTapDown: (_) => setState(() => _held = true),
          onTapUp: (_) => setState(() => _held = false),
          onTapCancel: () => setState(() => _held = false),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: widget.height),
            child: Padding(
              padding: widget.padding,
              child: Center(widthFactor: 1, heightFactor: 1, child: mark),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ Bulk action bar

/// The words of a [RefractionBulkActionBar].
@immutable
class RefractionBulkActionBarLabels {
  /// How many are selected.
  final String Function(int count) selected;

  /// Creates the words. What is left out is English.
  const RefractionBulkActionBarLabels({this.selected = _selected});

  static String _selected(int count) => '$count selected';
}

/// How many rows are selected, and what can be done with them.
///
/// It shows while [count] is above zero and takes no room otherwise. A screen
/// reader is told the count whenever it changes.
///
/// Put it below the list, so that the first selected row does not push the
/// others away.
///
/// ```dart
/// RefractionBulkActionBar(
///   count: selected.length,
///   onClear: () => setState(selected.clear),
///   children: [
///     RefractionButton(
///       size: RefractionButtonSize.sm,
///       variant: RefractionButtonVariant.outline,
///       onPressed: completeSelected,
///       child: const Text('Complete'),
///     ),
///   ],
/// )
/// ```
class RefractionBulkActionBar extends StatefulWidget {
  /// How many are selected.
  final int count;

  /// What can be done with them, such as small buttons.
  final List<Widget> children;

  /// Selects nothing. Without it the bar has no button for that.
  final VoidCallback? onClear;

  /// The name of the button that calls [onClear].
  final String clearLabel;

  /// The words of the bar.
  final RefractionBulkActionBarLabels labels;

  /// What the bar is, for a screen reader.
  final String semanticLabel;

  /// The look of this one bar, before the theme's own task list style.
  final RefractionTaskListStyle? style;

  /// Creates a bar for a selection.
  const RefractionBulkActionBar({
    super.key,
    required this.count,
    this.children = const [],
    this.onClear,
    this.clearLabel = 'Clear selection',
    this.labels = const RefractionBulkActionBarLabels(),
    this.semanticLabel = 'Bulk actions',
    this.style,
  });

  @override
  State<RefractionBulkActionBar> createState() =>
      _RefractionBulkActionBarState();
}

class _RefractionBulkActionBarState extends State<RefractionBulkActionBar> {
  /// What was said last, for a platform that reads it from the screen.
  String _said = '';

  static String _words(RefractionBulkActionBar bar) =>
      bar.count > 0 ? bar.labels.selected(bar.count) : '';

  @override
  void didUpdateWidget(RefractionBulkActionBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final words = _words(widget);
    if (words == _words(oldWidget)) return;
    _said = words;
    if (words.isNotEmpty) announce(context, words);
  }

  @override
  Widget build(BuildContext context) => SaidRegion(
    said: _said,
    child: widget.count > 0
        ? RiseIn(from: 8, child: _bar())
        : const SizedBox.shrink(),
  );

  Widget _bar() {
    final look = _Look.of(context, widget.style);
    final data = look.data;
    final style = look.style;
    final ink = style?.barForeground ?? look.colors.popoverForeground;
    final text = look.rowText.copyWith(color: ink);
    final clear = RefractionIconButtonStyle(
      dimension: data.controlHeightLg,
      iconSize: 16,
      button: RefractionButtonStyle(
        foreground: look.colors.mutedForeground,
        hoverForeground: ink,
        hoverBackground: look.colors.muted,
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: Container(
        padding: EdgeInsetsDirectional.fromSTEB(
          look.horizontalPadding,
          _barPadding,
          _barPadding,
          _barPadding,
        ),
        decoration: BoxDecoration(
          color: style?.barBackground ?? look.colors.popover,
          borderRadius:
              style?.barBorderRadius ?? BorderRadius.circular(data.radiusLg),
          border: Border.all(
            color: style?.barBorderColor ?? look.colors.border,
            width: data.lineWidth,
          ),
          boxShadow: style?.barShadow ?? data.elevationMd,
        ),
        child: DefaultTextStyle.merge(
          style: text,
          child: IconTheme.merge(
            data: IconThemeData(color: ink),
            child: Row(
              spacing: look.partGap,
              children: [
                Text(
                  _words(widget),
                  style: text.copyWith(
                    fontWeight: FontWeight.w500,
                    // The count keeps its width as it goes up.
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Expanded(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: data.controlHeightLg,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      // As high as the actions, and not as the place it has.
                      heightFactor: 1,
                      child: Wrap(
                        spacing: data.spacingSm,
                        runSpacing: data.spacingSm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: widget.children,
                      ),
                    ),
                  ),
                ),
                if (widget.onClear != null)
                  RefractionIconButton(
                    icon: const RefractionIcon(RefractionIcons.close),
                    label: widget.clearLabel,
                    onPressed: widget.onClear,
                    style: style?.clearButton?.merge(clear) ?? clear,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const double _barPadding = 6;
}

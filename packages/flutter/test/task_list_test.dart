import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

const _titles = {'a': 'Write', 'b': 'Review', 'c': 'Ship', 'd': 'Plan'};

/// Three tasks of today and one that is done, in a list that keeps them.
class _Tasks extends StatefulWidget {
  final bool selectionMode;
  final ValueChanged<String>? onOpen;
  final ValueChanged<Set<String>>? onSelected;
  final Set<String> initialSelectedIds;

  const _Tasks({
    this.selectionMode = false,
    this.onOpen,
    this.onSelected,
    this.initialSelectedIds = const {},
  });

  @override
  State<_Tasks> createState() => _TasksState();
}

class _TasksState extends State<_Tasks> {
  final _done = {'d'};

  Widget _row(String id) => RefractionTaskRow(
    taskId: id,
    title: _titles[id]!,
    completed: _done.contains(id),
    onCompletedChanged: (done) =>
        setState(() => done ? _done.add(id) : _done.remove(id)),
    onTap: widget.onOpen == null ? null : () => widget.onOpen!(id),
  );

  @override
  Widget build(BuildContext context) => RefractionTaskList(
    semanticLabel: 'My tasks',
    selectionMode: widget.selectionMode,
    initialSelectedIds: widget.initialSelectedIds,
    onSelectedIdsChanged: widget.onSelected,
    children: [
      RefractionTaskGroup(
        title: 'Today',
        bucket: RefractionTaskDueBucket.today,
        children: [
          for (final id in _titles.keys)
            if (!_done.contains(id)) _row(id),
        ],
      ),
      RefractionTaskGroup(
        title: 'Done',
        bucket: RefractionTaskDueBucket.done,
        children: [
          for (final id in _titles.keys)
            if (_done.contains(id)) _row(id),
        ],
      ),
    ],
  );
}

Finder _box(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

/// Whether the header or the row with [title] has the focus.
bool _focused(WidgetTester tester, String title) =>
    Focus.of(tester.element(find.text(title))).hasPrimaryFocus;

bool _ringed(WidgetTester tester, String title) => tester
    .widgetList<DecoratedBox>(
      find.ancestor(of: find.text(title), matching: find.byType(DecoratedBox)),
    )
    .any(
      (box) =>
          box.position == DecorationPosition.foreground &&
          (box.decoration as BoxDecoration).border != null,
    );

/// The fill, the line and the corners of the row with [title].
BoxDecoration _rowLook(WidgetTester tester, String title) =>
    tester
            .widget<AnimatedContainer>(
              find
                  .ancestor(
                    of: find.text(title),
                    matching: find.byType(AnimatedContainer),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

Rect _rowRect(WidgetTester tester, String title) => tester.getRect(
  find
      .ancestor(of: find.text(title), matching: find.byType(AnimatedContainer))
      .first,
);

TextStyle _styleOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

Widget _alone(
  RefractionTaskRow row, {
  RefractionTaskListStyle? list,
  RefractionTaskListStyle? group,
  bool selectionMode = false,
}) => RefractionTaskList(
  style: list,
  selectionMode: selectionMode,
  initialSelectedIds: selectionMode ? {row.taskId} : const {},
  children: [
    RefractionTaskGroup(title: 'Today', style: group, children: [row]),
  ],
);

void main() {
  final colors = RefractionThemeData.minimalLight().colors;
  const settled = Duration(milliseconds: 650);

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  /// Shows [child] and gives its first header the focus by the keyboard.
  Future<void> enter(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(themed(child, width: 600));
    await press(tester, LogicalKeyboardKey.tab);
  }

  group('a group', () {
    testWidgets('that is closed has no rows, and its header opens it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themed(const _Tasks(), width: 600));
      expect(find.text('Write'), findsOne);
      expect(find.text('Plan'), findsNothing);
      expect(
        find.semantics.byLabel('Done, 1'),
        isSemantics(
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          hasTapAction: true,
        ),
      );
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Plan'), findsOne);
      expect(find.semantics.byLabel('Done, 1'), isSemantics(isExpanded: true));

      await tester.tap(find.text('Done'));
      // While it closes nobody can reach the row any more.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Plan'), findsOne);
      expect(find.semantics.byLabel('Plan'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('Plan'), findsNothing);
      handle.dispose();
    });

    testWidgets('can be opened by its owner alone', (tester) async {
      final asked = <bool>[];
      Widget group({required bool expanded}) => themed(
        width: 600,
        RefractionTaskList(
          children: [
            RefractionTaskGroup(
              title: 'Today',
              expanded: expanded,
              onExpandedChanged: asked.add,
              children: const [RefractionTaskRow(taskId: 'a', title: 'Write')],
            ),
          ],
        ),
      );
      await tester.pumpWidget(group(expanded: false));
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(asked, [true]);
      expect(find.text('Write'), findsNothing);
      await tester.pumpWidget(group(expanded: true));
      await tester.pumpAndSettle();
      expect(find.text('Write'), findsOne);
    });

    testWidgets('says its counts, or how many rows it has', (tester) async {
      await tester.pumpWidget(
        themed(
          width: 600,
          const RefractionTaskList(
            children: [
              RefractionTaskGroup(
                title: 'Overdue',
                bucket: RefractionTaskDueBucket.overdue,
                counts: RefractionTaskGroupCounts(open: 4, overdue: 1),
              ),
              RefractionTaskGroup(title: 'Many', count: 120),
              RefractionTaskGroup(title: 'None', emptyLabel: 'Nothing here.'),
            ],
          ),
        ),
      );
      expect(find.text('4 open · 1 overdue'), findsOne);
      expect(find.text('120'), findsOne);
      expect(find.text('0'), findsOne);
      expect(find.text('Nothing here.'), findsOne);
      expect(_styleOf(tester, 'Overdue').color, colors.destructiveText);
      expect(_styleOf(tester, 'Many').color, colors.cardForeground);
    });
  });

  group('the keyboard', () {
    testWidgets('goes from header to row across the groups', (tester) async {
      await enter(tester, const _Tasks());
      expect(_focused(tester, 'Today'), isTrue);
      expect(_ringed(tester, 'Today'), isTrue);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(tester, 'Write'), isTrue);
      expect(_ringed(tester, 'Write'), isTrue);
      expect(_ringed(tester, 'Today'), isFalse);
      await press(tester, LogicalKeyboardKey.end);
      expect(_focused(tester, 'Done'), isTrue);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(tester, 'Done'), isTrue);
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(_focused(tester, 'Ship'), isTrue);
      await press(tester, LogicalKeyboardKey.home);
      expect(_focused(tester, 'Today'), isTrue);

      // A row that comes in is one of them.
      await press(tester, LogicalKeyboardKey.end);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(tester, 'Plan'), isTrue);
    });

    testWidgets('leaves an arrow with a modifier to the app', (tester) async {
      await enter(tester, const _Tasks());
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await press(tester, LogicalKeyboardKey.end);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(_focused(tester, 'Done'), isFalse);
    });

    testWidgets('opens a task with Enter and finishes it with Space, once', (
      tester,
    ) async {
      final opened = <String>[];
      final told = <bool>[];
      await enter(
        tester,
        _alone(
          RefractionTaskRow(
            taskId: 'a',
            title: 'Write',
            onTap: () => opened.add('a'),
            onCompletedChanged: told.add,
          ),
        ),
      );
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      expect(opened, ['a']);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(told, isEmpty);
      await tester.pump(settled);
      expect(told, [true]);
      expect(opened, ['a']);
    });

    testWidgets('goes on from the row that takes the place of a finished one', (
      tester,
    ) async {
      await enter(tester, const _Tasks());
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(tester, 'Review'), isTrue);
      await press(tester, LogicalKeyboardKey.space);
      await tester.pump(settled);
      await tester.pumpAndSettle();
      expect(find.text('Review'), findsNothing);
      expect(_focused(tester, 'Ship'), isTrue);
      expect(_ringed(tester, 'Ship'), isTrue);

      // The last of a group: the next header.
      await press(tester, LogicalKeyboardKey.space);
      await tester.pump(settled);
      await tester.pumpAndSettle();
      expect(_focused(tester, 'Done'), isTrue);
    });

    testWidgets('goes on from the row that was pressed, without a ring', (
      tester,
    ) async {
      final opened = <String>[];
      await enter(tester, _Tasks(onOpen: opened.add));
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(opened, ['b']);
      expect(_focused(tester, 'Review'), isTrue);
      expect(_ringed(tester, 'Review'), isFalse);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(tester, 'Ship'), isTrue);
      expect(_ringed(tester, 'Ship'), isTrue);
    });
  });

  group('finishing a task', () {
    testWidgets('shows the tick at once and tells it a moment later', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final told = <bool>[];
      final opened = <String>[];
      await tester.pumpWidget(
        themed(
          width: 600,
          _alone(
            RefractionTaskRow(
              taskId: 'a',
              title: 'Write',
              onTap: () => opened.add('a'),
              onCompletedChanged: told.add,
            ),
          ),
        ),
      );
      await tester.tap(_box('Complete Write'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.semantics.byLabel('Complete Write'),
        isSemantics(isChecked: true),
      );
      expect(_styleOf(tester, 'Write').decoration, TextDecoration.lineThrough);
      expect(told, isEmpty);
      // Pressed again in that time it is taken back.
      await tester.tap(_box('Complete Write'));
      await tester.pump(const Duration(seconds: 2));
      expect(told, isEmpty);
      expect(
        find.semantics.byLabel('Complete Write'),
        isSemantics(isChecked: false),
      );

      await tester.tap(_box('Complete Write'));
      await tester.pump();
      await tester.pump(settled);
      expect(told, [true]);
      expect(opened, isEmpty);
      handle.dispose();
    });

    testWidgets('is told at once to a reader who asked for less motion, and so '
        'is taking it back', (tester) async {
      final told = <bool>[];
      Widget row({required bool completed}) => MediaQuery(
        data: MediaQueryData(disableAnimations: !completed),
        child: _alone(
          RefractionTaskRow(
            taskId: 'a',
            title: 'Write',
            completed: completed,
            onCompletedChanged: told.add,
          ),
        ),
      );
      await tester.pumpWidget(themed(row(completed: false), width: 600));
      await tester.tap(_box('Complete Write'));
      expect(told, [true]);
      await tester.pumpWidget(themed(row(completed: true), width: 600));
      await tester.tap(_box('Complete Write'));
      expect(told, [true, false]);
    });

    testWidgets('one after the other finishes both', (tester) async {
      var done = const <String>{};
      await tester.pumpWidget(
        themed(
          width: 600,
          StatefulBuilder(
            builder: (context, setState) {
              // As in an app that makes its callbacks from the tasks of now.
              final before = done;
              return RefractionTaskList(
                children: [
                  RefractionTaskGroup(
                    title: 'Today',
                    children: [
                      for (final id in ['a', 'b'])
                        RefractionTaskRow(
                          taskId: id,
                          title: _titles[id]!,
                          completed: before.contains(id),
                          onCompletedChanged: (_) =>
                              setState(() => done = {...before, id}),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      );
      await tester.tap(_box('Complete Write'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(_box('Complete Review'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      await tester.pump(settled);
      expect(done, {'a', 'b'});
    });

    testWidgets('is not told once the row has gone', (tester) async {
      final told = <bool>[];
      await tester.pumpWidget(
        themed(
          _alone(
            RefractionTaskRow(
              taskId: 'a',
              title: 'Write',
              onCompletedChanged: told.add,
            ),
          ),
        ),
      );
      await tester.tap(_box('Complete Write'));
      await tester.pump();
      await tester.pumpWidget(themed(const SizedBox()));
      await tester.pump(settled);
      expect(told, isEmpty);
    });

    testWidgets('that this reader may not finish says why and opens nothing', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final opened = <String>[];
      await tester.pumpWidget(
        themed(
          width: 600,
          _alone(
            RefractionTaskRow(
              taskId: 'a',
              title: 'Sign',
              readOnly: true,
              readOnlyReason: 'Only Sam can complete this',
              onCompletedChanged: (_) => fail('it may not be finished'),
              onTap: () => opened.add('a'),
            ),
          ),
        ),
      );
      expect(
        find.semantics.byLabel('Complete Sign'),
        isSemantics(
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
          hint: 'Only Sam can complete this',
        ),
      );
      await tester.tap(_box('Complete Sign'));
      await tester.pump(settled);
      expect(opened, isEmpty);
      await tester.longPress(_box('Complete Sign'));
      await tester.pumpAndSettle();
      expect(find.text('Only Sam can complete this'), findsOne);
      handle.dispose();
    });
  });

  group('selecting', () {
    testWidgets('takes rows, ranges and all that can be seen', (tester) async {
      final handle = tester.ensureSemantics();
      final told = <Set<String>>[];
      await tester.pumpWidget(
        themed(width: 600, _Tasks(selectionMode: true, onSelected: told.add)),
      );
      SemanticsFinder all() => find.semantics.byLabel('Select all');
      expect(all(), isSemantics(isChecked: false, isCheckStateMixed: false));

      await tester.tap(_box('Select Write'));
      await tester.pumpAndSettle();
      expect(told.last, {'a'});
      expect(all(), isSemantics(isCheckStateMixed: true));

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.tap(_box('Select Ship'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(told.last, {'a', 'b', 'c'});
      expect(all(), isSemantics(isChecked: true));
      expect(_rowLook(tester, 'Review').color, colors.accent);

      // The task in the closed group was never among them.
      await tester.tap(find.text('Select all'));
      await tester.pumpAndSettle();
      expect(told.last, isEmpty);
      await tester.tap(find.text('Select all'));
      expect(told.last, {'a', 'b', 'c'});
      handle.dispose();
    });

    testWidgets('works with Space, and with Shift for a range', (tester) async {
      final told = <Set<String>>[];
      await enter(
        tester,
        _Tasks(
          selectionMode: true,
          onSelected: told.add,
          initialSelectedIds: const {'d'},
        ),
      );
      // The box above the list is the first stop.
      await press(tester, LogicalKeyboardKey.tab);
      expect(_focused(tester, 'Today'), isTrue);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.space);
      expect(told.last, {'a', 'd'});
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await press(tester, LogicalKeyboardKey.space);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(told.last, {'a', 'b', 'c', 'd'});
    });

    testWidgets('belongs to the owner who holds the set', (tester) async {
      final told = <Set<String>>[];
      const held = {'a'};
      await tester.pumpWidget(
        themed(
          width: 600,
          RefractionTaskList(
            selectionMode: true,
            selectedIds: held,
            onSelectedIdsChanged: told.add,
            children: [
              RefractionTaskGroup(
                title: 'Today',
                children: [
                  for (final id in ['a', 'b'])
                    RefractionTaskRow(taskId: id, title: _titles[id]!),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(_box('Select Review'));
      await tester.pumpAndSettle();
      expect(told, [
        {'a', 'b'},
      ]);
      expect(_rowLook(tester, 'Review').color, isNot(colors.accent));
      expect(_rowLook(tester, 'Write').color, colors.accent);
    });
  });

  testWidgets('a screen reader hears a list of rows, each with its state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        width: 600,
        _alone(
          selectionMode: true,
          RefractionTaskRow(
            taskId: 'a',
            title: 'Write',
            unseen: true,
            dueLabel: 'Today',
            dueTone: RefractionTaskDueTone.soon,
            onCompletedChanged: (_) {},
            onTap: () {},
          ),
        ),
      ),
    );
    final title = find.semantics.byLabel('Write');
    expect(
      title,
      isSemantics(
        value: 'Not completed, Unseen, Selected, Today',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    final row = title.evaluate().single.parent!;
    expect(row.role, SemanticsRole.listItem);
    expect(row.parent!.role, SemanticsRole.list);
    // The due date is said with the title, and not once more.
    expect(find.semantics.byLabel('Today'), findsNothing);
    expect(find.semantics.byLabel('Select Write'), findsOne);
    handle.dispose();
  });

  group('the look', () {
    testWidgets('of a row is that of the web', (tester) async {
      await tester.pumpWidget(
        themed(
          width: 600,
          RefractionTaskList(
            children: [
              RefractionTaskGroup(
                title: 'Today',
                children: [
                  RefractionTaskRow(
                    taskId: 'a',
                    title: 'Write',
                    unseen: true,
                    onCompletedChanged: (_) {},
                  ),
                  RefractionTaskRow(
                    taskId: 'b',
                    title: 'Review',
                    completed: true,
                    dueLabel: '3d overdue',
                    dueTone: RefractionTaskDueTone.overdue,
                    onCompletedChanged: (_) {},
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      final row = _rowRect(tester, 'Write');
      expect(row.height, 44);
      expect(_rowRect(tester, 'Review').height, 44);
      // 16 pixels, a box of 16 and 12 more.
      expect(tester.getTopLeft(find.text('Write')).dx - row.left, 44);
      expect(tester.getRect(_box('Complete Write')).size, const Size(44, 43));
      expect(_styleOf(tester, 'Write').fontWeight, FontWeight.w600);
      expect(_styleOf(tester, 'Review').color, colors.mutedForeground);

      // A line between two rows, and the corners of the group in the last one.
      final line = _rowLook(tester, 'Write').border! as Border;
      expect(line.bottom.color, colors.borderSubtle);
      expect(_rowLook(tester, 'Write').borderRadius, isNull);
      expect(_rowLook(tester, 'Review').border, isNull);
      expect(_rowLook(tester, 'Review').borderRadius, isNotNull);

      // What is done is never urgent.
      final badge = tester.widget<RefractionBadge>(
        find.widgetWithText(RefractionBadge, '3d overdue'),
      );
      expect(badge.style!.foreground, colors.mutedForeground);
    });

    testWidgets('of a row under the pointer', (tester) async {
      await tester.pumpWidget(themed(const _Tasks(), width: 600));
      await hover(tester, find.text('Write'));
      expect(
        _rowLook(tester, 'Write').color,
        colors.muted.withValues(alpha: 0.6),
      );
      expect(_rowLook(tester, 'Review').color!.a, 0);
    });

    testWidgets('puts the due date below the title where there is no room', (
      tester,
    ) async {
      Future<void> show(double width, {double scale = 1}) => tester.pumpWidget(
        themed(
          width: width,
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: _alone(
              const RefractionTaskRow(
                taskId: 'a',
                title: 'Send the report of the quarter to finance',
                dueLabel: '3d overdue',
                status: Text('In review'),
                owner: Text('SA'),
              ),
            ),
          ),
        ),
      );
      final title = find.textContaining('Send the report');
      final due = find.text('3d overdue');
      await show(600);
      expect(tester.getCenter(due).dy, closeTo(tester.getCenter(title).dy, 1));
      expect(
        tester.getCenter(find.text('SA')).dy,
        closeTo(tester.getCenter(due).dy, 1),
      );
      await show(300);
      expect(
        tester.getTopLeft(due).dy,
        greaterThan(tester.getBottomLeft(title).dy),
      );
      expect(tester.getTopLeft(due).dx - 8, tester.getTopLeft(title).dx);
      await show(360, scale: 2);
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(due).dy,
        greaterThan(tester.getBottomLeft(title).dy),
      );
    });

    testWidgets('is mirrored where the text goes from right to left', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(const _Tasks(), width: 600, direction: TextDirection.rtl),
      );
      final row = _rowRect(tester, 'Write');
      expect(row.right - tester.getTopRight(find.text('Write')).dx, 44);
      double turns(String title) => tester
          .widget<AnimatedRotation>(
            find.descendant(
              of: find.widgetWithText(RefractionTaskGroup, title),
              matching: find.byType(AnimatedRotation),
            ),
          )
          .turns;
      expect(turns('Today'), -0.25);
      expect(turns('Done'), 0);
    });

    testWidgets('a row keeps its state when the one above it leaves', (
      tester,
    ) async {
      final told = <String>[];
      Widget rows(List<String> ids) => themed(
        width: 600,
        RefractionTaskList(
          children: [
            RefractionTaskGroup(
              title: 'Today',
              children: [
                for (final id in ids)
                  RefractionTaskRow(
                    taskId: id,
                    title: _titles[id]!,
                    onCompletedChanged: (_) => told.add(id),
                  ),
              ],
            ),
          ],
        ),
      );
      await tester.pumpWidget(rows(['a', 'b']));
      await tester.tap(_box('Complete Review'));
      await tester.pump();
      await tester.pumpWidget(rows(['b']));
      await tester.pump(settled);
      expect(told, ['b']);
    });
  });

  testWidgets('a style of a row wins over its group, then the list, then the '
      'theme', (tester) async {
    const theme = Color(0xFF110000);
    const list = Color(0xFF220000);
    const group = Color(0xFF330000);
    const own = Color(0xFF440000);
    await tester.pumpWidget(
      themed(
        width: 600,
        theme: RefractionThemeData.minimalLight().copyWith(
          componentStyles: const [
            RefractionTaskListStyle(
              foreground: theme,
              summaryColor: theme,
              titleTextStyle: TextStyle(fontSize: 18),
              rowHeight: 60,
              checkbox: RefractionCheckboxStyle(size: 20),
            ),
          ],
        ),
        RefractionTaskList(
          style: const RefractionTaskListStyle(foreground: list, gap: 3),
          children: [
            RefractionTaskGroup(
              title: 'Today',
              style: const RefractionTaskListStyle(foreground: group),
              children: const [
                RefractionTaskRow(taskId: 'a', title: 'Write'),
                RefractionTaskRow(
                  taskId: 'b',
                  title: 'Review',
                  style: RefractionTaskListStyle(
                    foreground: own,
                    rowHeight: 50,
                  ),
                ),
              ],
            ),
            const RefractionTaskGroup(title: 'Later'),
          ],
        ),
      ),
    );
    expect(_styleOf(tester, 'Later').color, list);
    expect(_styleOf(tester, 'Later').fontSize, 18);
    expect(_styleOf(tester, '2').color, theme);
    expect(_styleOf(tester, 'Write').color, group);
    expect(_styleOf(tester, 'Review').color, own);
    expect(_rowRect(tester, 'Write').height, 60);
    expect(_rowRect(tester, 'Review').height, 50);
    // The start, a box of 20 and the gap.
    expect(
      tester.getTopLeft(find.text('Write')).dx - _rowRect(tester, 'Write').left,
      16 + 20 + 12,
    );
    final groups = find.byType(RefractionTaskGroup);
    expect(
      tester.getTopLeft(groups.last).dy - tester.getBottomLeft(groups.first).dy,
      3,
    );
  });

  group('the bar of a selection', () {
    testWidgets('shows, and is said, while something is selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var cleared = 0;
      Widget bar(int count) => themed(
        width: 500,
        RefractionBulkActionBar(
          count: count,
          onClear: () => cleared++,
          children: [
            RefractionButton(
              size: RefractionButtonSize.sm,
              onPressed: () {},
              child: const Text('Complete'),
            ),
          ],
        ),
      );
      List<String> said() => [
        for (final said in tester.takeAnnouncements()) said.message,
      ];
      await tester.pumpWidget(bar(0));
      expect(find.text('Complete'), findsNothing);
      expect(tester.getSize(find.byType(RefractionBulkActionBar)).height, 0);
      expect(said(), isEmpty);

      await tester.pumpWidget(bar(2));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOne);
      expect(find.semantics.byLabel('Bulk actions'), findsOne);
      expect(said(), ['2 selected']);
      // A button of 44, 6 around it and the outline.
      expect(tester.getSize(find.byType(RefractionBulkActionBar)).height, 58);

      await tester.pumpWidget(bar(3));
      expect(said(), ['3 selected']);
      await tester.tap(findLineIcon(RefractionIcons.close));
      expect(cleared, 1);
      await tester.pumpWidget(bar(0));
      await tester.pumpAndSettle();
      expect(find.text('Complete'), findsNothing);
      expect(said(), isEmpty);
      handle.dispose();
    });

    testWidgets('takes other words and a style', (tester) async {
      await tester.pumpWidget(
        themed(
          width: 500,
          RefractionBulkActionBar(
            count: 2,
            labels: RefractionBulkActionBarLabels(
              selected: (count) => '$count gewählt',
            ),
            style: const RefractionTaskListStyle(
              barForeground: Color(0xFF123456),
              clearButton: RefractionIconButtonStyle(dimension: 30),
            ),
            onClear: () {},
          ),
        ),
      );
      expect(_styleOf(tester, '2 gewählt').color, const Color(0xFF123456));
      final button = tester.widget<RefractionIconButton>(
        find.byType(RefractionIconButton),
      );
      expect(button.style!.dimension, 30);
      expect(button.style!.iconSize, 16);
    });
  });

  expectReadableInEveryTheme(
    'a task list',
    () => Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 16,
        children: [
          RefractionTaskList(
            selectionMode: true,
            initialSelectedIds: const {'late', 'finished', 'now'},
            children: [
              RefractionTaskGroup(
                title: 'Overdue',
                bucket: RefractionTaskDueBucket.overdue,
                counts: const RefractionTaskGroupCounts(open: 3, overdue: 2),
                children: [
                  for (final (id, tone, completed) in const [
                    ('late', RefractionTaskDueTone.overdue, false),
                    ('later', RefractionTaskDueTone.overdue, false),
                    ('now', RefractionTaskDueTone.soon, false),
                    ('soon', RefractionTaskDueTone.soon, false),
                    ('some day', RefractionTaskDueTone.normal, false),
                    ('finished', RefractionTaskDueTone.normal, true),
                    ('put away', RefractionTaskDueTone.normal, true),
                  ])
                    RefractionTaskRow(
                      taskId: id,
                      title: 'Send it $id',
                      dueLabel: 'Due $id',
                      dueTone: tone,
                      completed: completed,
                      onCompletedChanged: (_) {},
                    ),
                ],
              ),
              const RefractionTaskGroup(
                title: 'Done',
                bucket: RefractionTaskDueBucket.done,
              ),
              const RefractionTaskGroup(title: 'Later', emptyLabel: 'Nothing.'),
            ],
          ),
          RefractionBulkActionBar(count: 2, onClear: () {}),
        ],
      ),
    ),
    size: const Size(700, 900),
  );

  testWidgets('what stands beside a title stays on one line while it fits', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        _alone(
          const RefractionTaskRow(
            taskId: 't',
            title: 'Call',
            status: SizedBox(key: Key('status'), width: 80, height: 10),
            owner: SizedBox(key: Key('owner'), width: 80, height: 10),
          ),
        ),
        width: 600,
      ),
    );
    final status = tester.getRect(find.byKey(const Key('status')));
    final owner = tester.getRect(find.byKey(const Key('owner')));
    expect(owner.top, status.top);
    expect(owner.left - status.right, 12);
  });

  testWidgets('the words of the rows can be selected', (tester) async {
    await tester.pumpWidget(
      themed(
        _alone(const RefractionTaskRow(taskId: 't', title: 'Call')),
        width: 600,
      ),
    );
    expect(find.byType(SelectionArea), findsOneWidget);
  });
}

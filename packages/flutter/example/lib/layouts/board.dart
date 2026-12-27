import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the board has to show.
enum BoardState { ready, loading, empty, error }

// ---------------- Sample data: the repairs of a bicycle workshop ----------------

enum _Stage {
  waiting(
    'Waiting',
    rule: 'Start with the top card.',
    empty: 'Nothing is waiting.',
  ),
  repair('Repair', limit: 3, empty: 'All three stands are free.'),
  test('Test', limit: 2, empty: 'Move a finished repair here.'),
  ready(
    'Ready',
    rule: 'Leaves the board when collected.',
    empty: 'Nothing to collect.',
  );

  const _Stage(this.title, {this.limit, this.rule = '', required this.empty});

  /// One short word: on a phone all of them stand side by side.
  final String title;

  /// The most repairs it should hold. Left out where any number is fine.
  final int? limit;

  /// One line under the title, in a stage without a limit.
  final String rule;

  /// What an empty stage says.
  final String empty;

  bool isFull(int total) => limit != null && total >= limit!;

  bool isOver(int total) => limit != null && total > limit!;

  /// Every stage has a line here, so the first cards of all columns stand
  /// level.
  String note(int total) {
    final limit = this.limit;
    if (limit == null) return rule;
    if (total < limit) return 'Limit $limit. Room for ${limit - total} more.';
    final word = isOver(total) ? 'Over' : 'Full';
    return '$word: $total of $limit. Finish one first.';
  }

  /// The stage in a list to choose from. The limit warns; it does not forbid.
  String option(int total) => isFull(total) ? '$title (full)' : title;
}

enum _Mechanic {
  nobody('Nobody yet', ''),
  ines('Ines Marsh', 'IM'),
  tomas('Tomas Bak', 'TB'),
  yuki('Yuki Arai', 'YA');

  const _Mechanic(this.label, this.initials);

  final String label;
  final String initials;
}

enum _Due {
  any('Any day'),
  late('Late'),
  today('Due today');

  const _Due(this.label);

  final String label;
}

/// The day of the sample data. In your app, use today's date.
final _today = DateTime(2025, 5, 13);

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _dayLabel(DateTime day) => '${day.day} ${_months[day.month - 1]}';

/// The choices for how long a repair takes. 0 is not estimated yet.
const _minutes = [0, 15, 30, 45, 60, 90, 120, 180];

String _timeLabel(int minutes) => [
  if (minutes == 0) 'Not estimated',
  if (minutes >= 60) '${minutes ~/ 60} h',
  if (minutes % 60 > 0) '${minutes % 60} min',
].join(' ');

class _Repair {
  const _Repair(
    this.id,
    this.title, {
    this.stage = _Stage.waiting,
    this.bike = '',
    this.customer = '',
    this.due,
    this.minutes = 0,
    this.mechanic = _Mechanic.nobody,
    this.blocked = '',
    this.notes = '',
  });

  final String id;
  final String title;
  final _Stage stage;
  final String bike;
  final String customer;

  /// The day it was promised for.
  final DateTime? due;
  final int minutes;
  final _Mechanic mechanic;

  /// Why nobody can go on with it.
  final String blocked;
  final String notes;

  /// A repair that is ready can no longer be late.
  bool get isLate =>
      due != null && due!.isBefore(_today) && stage != _Stage.ready;

  String get dueLabel => switch (due) {
    null => 'No day promised',
    final day when day == _today => 'Due today',
    final day when isLate => 'Late, due ${_dayLabel(day)}',
    final day => 'Due ${_dayLabel(day)}',
  };

  _Repair copyWith({
    _Stage? stage,
    String? bike,
    String? customer,
    DateTime? due,
    int? minutes,
    _Mechanic? mechanic,
    String? notes,
  }) => _Repair(
    id,
    title,
    stage: stage ?? this.stage,
    bike: bike ?? this.bike,
    customer: customer ?? this.customer,
    due: due ?? this.due,
    minutes: minutes ?? this.minutes,
    mechanic: mechanic ?? this.mechanic,
    blocked: blocked,
    notes: notes ?? this.notes,
  );
}

/// The order here is the order on the board.
final _repairs = [
  _Repair(
    '1',
    'Rear brake rubs on the rim',
    bike: 'Red city bike',
    customer: 'Maya Lind',
    due: DateTime(2025, 5, 13),
    minutes: 30,
  ),
  _Repair(
    '2',
    'Replace worn chain and cassette',
    bike: 'Grey road bike',
    customer: 'Jonas Weber',
    due: DateTime(2025, 5, 14),
    minutes: 60,
  ),
  _Repair(
    '3',
    'Front wheel is out of true',
    bike: 'Blue touring bike',
    customer: 'Amara Osei',
    due: DateTime(2025, 5, 15),
    minutes: 45,
    mechanic: _Mechanic.ines,
  ),
  _Repair(
    '4',
    'New bottom bracket',
    bike: 'Green cargo bike',
    customer: 'Petra Novak',
    due: DateTime(2025, 5, 16),
    minutes: 90,
    blocked: 'Waiting for a part',
  ),
  _Repair(
    '5',
    'Full service before a long trip',
    bike: 'Black touring bike',
    customer: 'Leo Martin',
    due: DateTime(2025, 5, 20),
    minutes: 180,
  ),
  _Repair(
    '6',
    'Gears skip under load',
    stage: _Stage.repair,
    bike: 'White mountain bike',
    customer: 'Sofia Reyes',
    due: DateTime(2025, 5, 12),
    minutes: 45,
    mechanic: _Mechanic.tomas,
    notes: 'Skips in the two smallest cogs. Check the hanger first.',
  ),
  _Repair(
    '7',
    'Fit a new motor cable',
    stage: _Stage.repair,
    bike: 'Silver electric bike',
    customer: 'Erik Dahl',
    due: DateTime(2025, 5, 13),
    minutes: 120,
    mechanic: _Mechanic.ines,
  ),
  _Repair(
    '8',
    'Straighten the fork',
    stage: _Stage.repair,
    bike: 'Orange gravel bike',
    customer: 'Nadia Haddad',
    due: DateTime(2025, 5, 14),
    minutes: 60,
    mechanic: _Mechanic.yuki,
    blocked: 'Customer to approve price',
  ),
  _Repair(
    '9',
    'Puncture and new tube',
    stage: _Stage.ready,
    bike: 'Yellow folding bike',
    customer: 'Owen Clarke',
    due: DateTime(2025, 5, 13),
    minutes: 15,
    mechanic: _Mechanic.yuki,
  ),
  _Repair(
    '10',
    'Bleed both brakes',
    stage: _Stage.ready,
    bike: 'Black mountain bike',
    customer: 'Lucia Ferri',
    due: DateTime(2025, 5, 14),
    minutes: 60,
    mechanic: _Mechanic.tomas,
  ),
];

// ---------------------------------- Sizes ----------------------------------

/// Under this width the board shows one stage at a time.
const _phoneBelow = 768.0;
const _columnMin = 280.0;
const _columnMax = 352.0;
const _columnGap = 12.0;

/// The room between the cards, which is the board's own.
const _cardGap = 8.0;

// ---------------------------------- Screen ---------------------------------

/// Work that moves through stages: a column for each stage, a card for each
/// piece of work.
class BoardLayout extends StatefulWidget {
  const BoardLayout({super.key, this.state = BoardState.ready});

  final BoardState state;

  @override
  State<BoardLayout> createState() => _BoardLayoutState();
}

class _BoardLayoutState extends State<BoardLayout> {
  late BoardState _view;
  late List<_Repair> _all;

  final _search = TextEditingController();
  _Mechanic? _mechanic;
  _Due _due = _Due.any;

  _Stage _phoneStage = _Stage.waiting;
  _Stage? _addingTo;
  final _addFocus = FocusNode();

  String? _draggedId;

  /// Where the dragged card would land: above a card, or at the end.
  ({_Stage stage, String? above})? _drop;

  /// From the corner of the dragged card to the pointer.
  Offset _grip = Offset.zero;
  EdgeDraggingAutoScroller? _edgeScroller;

  final _sideways = ScrollController();

  /// A card keeps its key in every stage, and with it the focus.
  final _cardKeys = <String, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(BoardLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state) _start();
  }

  void _start() {
    _view = widget.state;
    _all = widget.state == BoardState.empty ? [] : _repairs;
    _addingTo = null;
    _resetFilters();
  }

  @override
  void dispose() {
    _search.dispose();
    _addFocus.dispose();
    _edgeScroller?.stopAutoScroll();
    _sideways.dispose();
    super.dispose();
  }

  // -------------------------------- Rules --------------------------------

  bool get _filtered =>
      _search.text.trim().isNotEmpty || _mechanic != null || _due != _Due.any;

  bool get _isLoaded => _view == BoardState.ready || _view == BoardState.empty;

  bool get _isEmpty => _isLoaded && _all.isEmpty && _addingTo == null;

  bool _matches(_Repair repair) {
    final text = '${repair.title} ${repair.bike} ${repair.customer}';
    return text.toLowerCase().contains(_search.text.trim().toLowerCase()) &&
        (_mechanic == null || repair.mechanic == _mechanic) &&
        switch (_due) {
          _Due.any => true,
          _Due.late => repair.isLate,
          _Due.today => repair.due == _today,
        };
  }

  /// The cards on show in [stage], from the top.
  List<_Repair> _shownIn(_Stage stage) => [
    for (final repair in _all)
      if (repair.stage == stage && _matches(repair)) repair,
  ];

  /// How many a stage holds, with those that a filter hides.
  int _total(_Stage stage) =>
      _all.where((repair) => repair.stage == stage).length;

  void _resetFilters() {
    _search.clear();
    _mechanic = null;
    _due = _Due.any;
  }

  // -------------------------------- Actions --------------------------------

  /// The repairs with one of them put [above] another, or at the end of the
  /// stage.
  List<_Repair> _placed(String id, _Stage stage, String? above) {
    final moved = _all.firstWhere((repair) => repair.id == id);
    final others = [
      for (final repair in _all)
        if (repair.id != id) repair,
    ];
    final at = others.indexWhere((repair) => repair.id == above);
    return others
      ..insert(at < 0 ? others.length : at, moved.copyWith(stage: stage));
  }

  void _move(_Repair repair, _Stage to, {String? above}) {
    final from = repair.stage;
    final before = _all.where((other) => other.stage == from).toList();
    final at = before.indexWhere((other) => other.id == repair.id);
    // Undo puts the card back above the one it stood on, so whatever else has
    // changed since then stays.
    final next = before.elementAtOrNull(at + 1)?.id;
    if (to == from && above == next) return;

    setState(() => _all = _placed(repair.id, to, above));
    final total = _total(to);
    final over = to.isOver(total)
        ? ': $total of ${to.limit}, over the limit'
        : '';
    RefractionSnackbar.show(
      context: context,
      message: to == from
          ? 'New order in ${to.title}'
          : 'Moved to ${to.title}$over',
      actionLabel: 'Undo',
      onAction: () {
        if (mounted) setState(() => _all = _placed(repair.id, from, next));
      },
    );
  }

  /// Moves with the menu. The card lands on top, where it is seen.
  void _moveToTop(_Repair repair, _Stage to) =>
      _move(repair, to, above: _shownIn(to).firstOrNull?.id);

  /// One step up or down among the cards on show.
  void _shift(_Repair repair, int by) {
    final cards = _shownIn(repair.stage);
    final at = cards.indexWhere((other) => other.id == repair.id);
    final above = by < 0 ? at - 1 : at + 2;
    _move(repair, repair.stage, above: cards.elementAtOrNull(above)?.id);
  }

  void _startAdding(_Stage stage) {
    setState(() {
      _addingTo = stage;
      _phoneStage = stage;
    });
    _showForm(stage);
  }

  void _add(_Stage stage, String title) {
    setState(() {
      _all = [..._all, _Repair('${_all.length + 1}', title, stage: stage)];
      // A filter could hide what was just added.
      _resetFilters();
    });
    _showForm(stage);
  }

  void _showForm(_Stage stage) {
    _addFocus.requestFocus();
    _scrollToEnd(stage);
  }

  /// The form stands at the end of its column. A list knows how long it is only
  /// once it has built its last child, so this goes on until the end stays put.
  void _scrollToEnd(_Stage stage) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final card = _shownIn(stage)
          .map((repair) => _cardKeys[repair.id]?.currentContext)
          .nonNulls
          .firstOrNull;
      if (card == null) return;
      final position = Scrollable.of(card, axis: Axis.vertical).position;
      if (position.pixels >= position.maxScrollExtent) return;
      position.jumpTo(position.maxScrollExtent);
      _scrollToEnd(stage);
    });
  }

  void _open(_Repair repair) {
    RefractionSheet.show<void>(
      context: context,
      title: Text(repair.title),
      description: Text(
        repair.blocked.isEmpty
            ? 'Changes are saved as you make them.'
            : repair.blocked,
      ),
      content: _RepairForm(
        repair: repair,
        option: (stage) => stage.option(_total(stage)),
        onStage: (stage) => _moveToTop(
          _all.firstWhere((current) => current.id == repair.id),
          stage,
        ),
        onChanged: (changed) => setState(() {
          _all = [
            for (final current in _all)
              if (current.id == changed.id)
                changed.copyWith(stage: current.stage)
              else
                current,
          ];
        }),
      ),
      actions: [
        Builder(
          builder: (context) => RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ),
      ],
    );
  }

  // -------------------------------- Dragging -------------------------------

  /// The card the dragged one would push down: the first whose middle is below
  /// the pointer.
  String? _cardUnder(_Stage stage, DragTargetDetails<_Repair> details) {
    final pointer = details.offset + _grip;
    for (final repair in _shownIn(stage)) {
      final box = _cardKeys[repair.id]?.currentContext?.findRenderObject();
      if (repair.id == details.data.id || box is! RenderBox) continue;
      final middle = box.localToGlobal(box.size.center(Offset.zero));
      if (pointer.dy < middle.dy) return repair.id;
    }
    return null;
  }

  /// Scrolls the board while a card is held at its left or right edge.
  void _scrollAtEdge(BuildContext card, Offset pointer) {
    final board = Scrollable.maybeOf(card, axis: Axis.horizontal);
    if (board == null) return;
    if (_edgeScroller?.scrollable != board) {
      _edgeScroller = EdgeDraggingAutoScroller(board, velocityScalar: 40);
    }
    _edgeScroller!.startAutoScrollIfNecessary(
      Rect.fromCenter(center: pointer, width: 96, height: 1),
    );
  }

  void _endDrag() {
    _edgeScroller?.stopAutoScroll();
    setState(() {
      _draggedId = null;
      _drop = null;
    });
  }

  // --------------------------------- Build ---------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;

    return Material(
      color: theme.colors.background,
      textStyle: theme.textStyle,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final phone = width < _phoneBelow;
            final edge = phone ? theme.spacingLg : theme.spacingXl;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(edge, edge, edge, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: theme.spacingLg,
                    children: [
                      RefractionPageHeader(
                        title: const Text('Repairs'),
                        actions: [
                          if (_isLoaded && !_isEmpty)
                            RefractionButton(
                              onPressed: () => _startAdding(_Stage.waiting),
                              child: const Text('New repair'),
                            ),
                        ],
                      ),
                      if (!_isEmpty) _filters(theme, phone: phone),
                      if (phone && _isLoaded && !_isEmpty)
                        RefractionSegmentedControl<_Stage>(
                          value: _phoneStage,
                          onChanged: (stage) =>
                              setState(() => _phoneStage = stage),
                          items: [
                            for (final stage in _Stage.values)
                              RefractionSegmentedControlItem(
                                value: stage,
                                label:
                                    '${stage.title} ${_shownIn(stage).length}',
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: _body(theme, phone: phone, width: width),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _filters(RefractionThemeData theme, {required bool phone}) {
    final search = RefractionInput(
      controller: _search,
      placeholder: 'Search work, bike or customer',
      leadingIcon: const Icon(Icons.search),
      disabled: !_isLoaded,
      onChanged: (_) => setState(() {}),
    );
    final mechanic = Semantics(
      label: 'Mechanic',
      child: RefractionSelect<_Mechanic?>(
        value: _mechanic,
        disabled: !_isLoaded,
        onChanged: (chosen) => setState(() => _mechanic = chosen),
        items: [
          const DropdownMenuItem(child: Text('All mechanics')),
          for (final mechanic in _Mechanic.values)
            DropdownMenuItem(value: mechanic, child: Text(mechanic.label)),
        ],
      ),
    );
    final due = Semantics(
      label: 'Promised for',
      child: RefractionSelect<_Due>(
        value: _due,
        disabled: !_isLoaded,
        onChanged: (chosen) => setState(() => _due = chosen!),
        items: [
          for (final due in _Due.values)
            DropdownMenuItem(value: due, child: Text(due.label)),
        ],
      ),
    );
    final shown = _all.where(_matches).length;
    final result = [
      Semantics(
        liveRegion: true,
        child: Text(
          '$shown of ${_all.length} repairs',
          style: theme.resolvedTypography.body.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
      ),
      RefractionButton(
        variant: RefractionButtonVariant.ghost,
        size: RefractionButtonSize.sm,
        onPressed: () => setState(_resetFilters),
        child: const Text('Clear filters'),
      ),
    ];

    if (phone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacingSm,
        children: [
          search,
          Row(
            spacing: theme.spacingSm,
            children: [
              Expanded(child: mechanic),
              Expanded(child: due),
            ],
          ),
          if (_filtered && _isLoaded)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: result,
            ),
        ],
      );
    }
    return Wrap(
      spacing: theme.spacingSm,
      runSpacing: theme.spacingSm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(width: 288, child: search),
        SizedBox(width: 176, child: mechanic),
        SizedBox(width: 144, child: due),
        if (_filtered && _isLoaded) ...result,
      ],
    );
  }

  Widget _body(
    RefractionThemeData theme, {
    required bool phone,
    required double width,
  }) {
    if (_view == BoardState.loading) {
      return Semantics(
        label: 'Loading repairs',
        liveRegion: true,
        child: _columns(
          theme,
          phone: phone,
          width: width,
          column: (stage, width) => _LoadingColumn(stage: stage, width: width),
        ),
      );
    }
    if (_view == BoardState.error) {
      return _Centered(
        child: RefractionEmptyState(
          icon: const Icon(Icons.error_outline),
          tone: RefractionEmptyStateTone.danger,
          title: const Text('The board did not load'),
          description: const Text(
            'Your repairs are safe. Check the connection and try again.',
          ),
          actions: [
            RefractionButton(
              onPressed: () => setState(() => _view = BoardState.ready),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    if (_isEmpty) {
      return _Centered(
        child: RefractionEmptyState(
          icon: const Icon(Icons.view_kanban_outlined),
          title: const Text('No repairs yet'),
          description: const Text(
            'Each repair is a card. It moves from Waiting to Ready, so '
            'everybody sees what comes next.',
          ),
          actions: [
            RefractionButton(
              onPressed: () => _startAdding(_Stage.waiting),
              child: const Text('New repair'),
            ),
          ],
        ),
      );
    }
    if (_filtered && !_all.any(_matches)) {
      return _Centered(
        child: RefractionEmptyState(
          icon: const Icon(Icons.search),
          title: const Text('No repairs match'),
          description: Text(
            '${_all.length} repairs are hidden by the search and the filters.',
          ),
          actions: [
            RefractionButton(
              variant: RefractionButtonVariant.outline,
              onPressed: () => setState(_resetFilters),
              child: const Text('Clear filters'),
            ),
          ],
        ),
      );
    }
    return _columns(
      theme,
      phone: phone,
      width: width,
      column: (stage, width) =>
          _column(theme, stage, phone: phone, width: width),
    );
  }

  /// One stage on a phone. Elsewhere all of them, side by side: the board
  /// scrolls sideways when they do not fit, the page never does.
  Widget _columns(
    RefractionThemeData theme, {
    required bool phone,
    required double width,
    required Widget Function(_Stage stage, double width) column,
  }) {
    if (phone) {
      final edge = theme.spacingLg;
      return Padding(
        padding: EdgeInsets.fromLTRB(edge, theme.spacingMd, edge, edge),
        child: column(_phoneStage, width - 2 * edge),
      );
    }
    final edge = theme.spacingXl;
    final stages = _Stage.values.length;
    final room = width - 2 * edge - (stages - 1) * _columnGap;
    return Scrollbar(
      controller: _sideways,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _sideways,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.fromLTRB(edge, theme.spacingMd, edge, edge),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _columnGap,
          children: [
            for (final stage in _Stage.values)
              column(stage, (room / stages).clamp(_columnMin, _columnMax)),
          ],
        ),
      ),
    );
  }

  Widget _column(
    RefractionThemeData theme,
    _Stage stage, {
    required bool phone,
    required double width,
  }) {
    final colors = theme.colors;
    final total = _total(stage);
    final cards = _shownIn(stage);

    return DragTarget<_Repair>(
      onMove: (details) {
        final drop = (stage: stage, above: _cardUnder(stage, details));
        if (drop != _drop) setState(() => _drop = drop);
      },
      onLeave: (_) => setState(() => _drop = null),
      onAcceptWithDetails: (details) =>
          _move(details.data, stage, above: _cardUnder(stage, details)),
      builder: (context, _, _) {
        final drop = _drop?.stage == stage ? _drop : null;
        return RefractionKanbanColumn(
          def: KanbanColumnDef(
            id: stage.name,
            title: stage.title,
            note: stage.note(total),
          ),
          count: cards.length,
          style: RefractionKanbanBoardStyle(
            columnWidth: width,
            cardGap: _cardGap,
            accentColor: stage.isOver(total)
                ? colors.destructive
                : stage.isFull(total)
                ? colors.warning
                : null,
          ),
          children: [
            for (final (index, repair) in cards.indexed)
              _card(
                theme,
                repair,
                draggable: !phone,
                width: width - 2 * theme.spacingMd,
                first: index == 0,
                last: index == cards.length - 1,
                line: drop == null
                    ? null
                    : drop.above == repair.id
                    ? _Line.above
                    : drop.above == null && index == cards.length - 1
                    ? _Line.below
                    : null,
              ),
            if (cards.isEmpty)
              _EmptyStage(
                text: total > 0 ? 'No match in this stage.' : stage.empty,
                highlighted: drop != null,
              ),
            if (_addingTo == stage)
              _AddRepair(
                // The form moves down with each card it adds, and keeps the
                // focus.
                key: const ValueKey('add'),
                focusNode: _addFocus,
                onMissing: () => _showForm(stage),
                onAdd: (title) => _add(stage, title),
                onCancel: () => setState(() => _addingTo = null),
              )
            else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: RefractionButton(
                  variant: RefractionButtonVariant.ghost,
                  size: RefractionButtonSize.sm,
                  onPressed: () => _startAdding(stage),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [Icon(Icons.add, size: 16), Text('Add repair')],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _card(
    RefractionThemeData theme,
    _Repair repair, {
    required bool draggable,
    required double width,
    required bool first,
    required bool last,
    required _Line? line,
  }) {
    final face = _RepairCard(repair: repair, onTap: () => _open(repair));
    // A finger scrolls the board. It moves a card with the menu.
    final pointer = switch (Theme.of(context).platform) {
      TargetPlatform.android || TargetPlatform.iOS => false,
      _ => draggable,
    };

    return Stack(
      key: _cardKeys.putIfAbsent(repair.id, GlobalKey.new),
      clipBehavior: Clip.none,
      children: [
        if (pointer)
          Builder(
            builder: (context) => Draggable<_Repair>(
              data: repair,
              dragAnchorStrategy: (draggable, context, position) =>
                  _grip = childDragAnchorStrategy(draggable, context, position),
              onDragStarted: () => setState(() => _draggedId = repair.id),
              onDragUpdate: (details) =>
                  _scrollAtEdge(context, details.globalPosition),
              onDragEnd: (_) => _endDrag(),
              // It is drawn over the app, where this theme may not reach.
              feedback: InheritedTheme.captureAll(
                context,
                SizedBox(
                  width: width,
                  child: Opacity(
                    opacity: 0.9,
                    child: _RepairCard(repair: repair),
                  ),
                ),
              ),
              child: Opacity(
                opacity: repair.id == _draggedId ? 0.5 : 1,
                child: face,
              ),
            ),
          )
        else
          face,
        PositionedDirectional(
          top: 0,
          end: 0,
          child: _MoveMenu(
            repair: repair,
            option: (stage) => stage.option(_total(stage)),
            onMove: (stage) => _moveToTop(repair, stage),
            onUp: first ? null : () => _shift(repair, -1),
            onDown: last ? null : () => _shift(repair, 1),
          ),
        ),
        if (line != null)
          Positioned(
            left: 0,
            right: 0,
            top: line == _Line.above ? -_cardGap / 2 - 1 : null,
            bottom: line == _Line.below ? -_cardGap / 2 - 1 : null,
            child: Container(height: 2, color: theme.colors.primary),
          ),
      ],
    );
  }
}

/// Where the line stands that shows where a card will land.
enum _Line { above, below }

// ---------------------------------- Parts ----------------------------------

/// Only what helps to choose the next repair.
class _RepairCard extends StatelessWidget {
  const _RepairCard({required this.repair, this.onTap});

  final _Repair repair;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final muted = type.caption.copyWith(color: colors.mutedForeground);
    final subject = [
      repair.bike,
      repair.customer,
    ].where((part) => part.isNotEmpty).join(', ');

    return RefractionKanbanCard(
      clickable: true,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: theme.spacingSm,
        children: [
          Padding(
            // The menu button lies here.
            padding: EdgeInsetsDirectional.only(end: theme.spacingXl),
            child: Text(
              repair.title,
              style: type.label.copyWith(color: colors.cardForeground),
            ),
          ),
          if (subject.isNotEmpty) Text(subject, style: muted),
          if (repair.blocked.isNotEmpty)
            RefractionStatusBadge(
              label: repair.blocked,
              dotColor: colors.warning,
            ),
          ConstrainedBox(
            // As high with an avatar as without one.
            constraints: const BoxConstraints(minHeight: 24),
            child: Row(
              spacing: theme.spacingMd,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: theme.spacingMd,
                    children: [
                      Text(
                        repair.dueLabel,
                        style: repair.isLate
                            ? muted.copyWith(
                                color: colors.destructiveText,
                                fontWeight: FontWeight.w500,
                              )
                            : muted,
                      ),
                      if (repair.minutes > 0 && repair.stage != _Stage.ready)
                        Text(_timeLabel(repair.minutes), style: muted),
                    ],
                  ),
                ),
                if (repair.mechanic != _Mechanic.nobody)
                  Semantics(
                    label: repair.mechanic.label,
                    excludeSemantics: true,
                    child: RefractionAvatar(
                      fallbackText: repair.mechanic.initials,
                      size: 24,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoveMenu extends StatelessWidget {
  const _MoveMenu({
    required this.repair,
    required this.option,
    required this.onMove,
    required this.onUp,
    required this.onDown,
  });

  final _Repair repair;
  final String Function(_Stage stage) option;
  final ValueChanged<_Stage> onMove;
  final VoidCallback? onUp;
  final VoidCallback? onDown;

  @override
  Widget build(BuildContext context) {
    return RefractionDropdownMenu(
      triggerBuilder: (context, toggle) => RefractionIconButton(
        icon: const Icon(Icons.more_horiz),
        label: 'Move ${repair.title}',
        size: RefractionIconButtonSize.xs,
        showTooltip: false,
        onPressed: toggle,
      ),
      items: [
        RefractionDropdownGroup(
          label: 'Move to',
          children: [
            for (final stage in _Stage.values)
              RefractionDropdownItem(
                label: stage == repair.stage
                    ? '${stage.title} (now)'
                    : option(stage),
                disabled: stage == repair.stage,
                onSelected: () => onMove(stage),
              ),
          ],
        ),
        const RefractionDropdownDivider(),
        RefractionDropdownItem(
          label: 'Move up',
          disabled: onUp == null,
          onSelected: onUp,
        ),
        RefractionDropdownItem(
          label: 'Move down',
          disabled: onDown == null,
          onSelected: onDown,
        ),
      ],
    );
  }
}

/// Keeps the full width of the column, so that a card can be dropped on it.
class _EmptyStage extends StatelessWidget {
  const _EmptyStage({required this.text, required this.highlighted});

  final String text;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacingMd,
        vertical: theme.spacingXl,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: highlighted ? colors.primary : colors.border),
        borderRadius: BorderRadius.circular(theme.radiusMd),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.resolvedTypography.body.copyWith(
          color: colors.mutedForeground,
        ),
      ),
    );
  }
}

/// Asks for the one thing a card cannot do without. The rest is filled in on
/// the opened card.
class _AddRepair extends StatefulWidget {
  const _AddRepair({
    super.key,
    required this.focusNode,
    required this.onMissing,
    required this.onAdd,
    required this.onCancel,
  });

  final FocusNode focusNode;

  /// Nothing was written. The form gets longer by the line that says so.
  final VoidCallback onMissing;
  final ValueChanged<String> onAdd;
  final VoidCallback onCancel;

  @override
  State<_AddRepair> createState() => _AddRepairState();
}

class _AddRepairState extends State<_AddRepair> {
  final _title = TextEditingController();
  bool _missing = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _submit() {
    final words = _title.text.trim();
    setState(() => _missing = words.isEmpty);
    if (words.isEmpty) return widget.onMissing();
    _title.clear();
    widget.onAdd(words);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Actions(
      // Escape.
      actions: {
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) => widget.onCancel(),
        ),
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacingSm,
        children: [
          RefractionField(
            label: 'What needs doing?',
            child: RefractionInput(
              controller: _title,
              focusNode: widget.focusNode,
              validationState: _missing
                  ? RefractionInputValidationState.invalid
                  : null,
              onSubmitted: (_) => _submit(),
            ),
          ),
          if (_missing)
            Semantics(
              liveRegion: true,
              child: Text(
                'Write what needs doing, such as “New brake pads”.',
                style: theme.resolvedTypography.caption.copyWith(
                  color: theme.colors.destructiveText,
                ),
              ),
            ),
          Wrap(
            spacing: theme.spacingSm,
            children: [
              RefractionButton(
                variant: RefractionButtonVariant.secondary,
                size: RefractionButtonSize.sm,
                onPressed: _submit,
                child: const Text('Add'),
              ),
              RefractionButton(
                variant: RefractionButtonVariant.ghost,
                size: RefractionButtonSize.sm,
                onPressed: widget.onCancel,
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Every field of a repair. The sheet around it is a page of its own, so the
/// form holds what it shows and hands each change on.
class _RepairForm extends StatefulWidget {
  const _RepairForm({
    required this.repair,
    required this.option,
    required this.onStage,
    required this.onChanged,
  });

  final _Repair repair;
  final String Function(_Stage stage) option;
  final ValueChanged<_Stage> onStage;
  final ValueChanged<_Repair> onChanged;

  @override
  State<_RepairForm> createState() => _RepairFormState();
}

class _RepairFormState extends State<_RepairForm> {
  late _Repair _repair = widget.repair;
  late final _bike = TextEditingController(text: _repair.bike);
  late final _customer = TextEditingController(text: _repair.customer);
  late final _notes = TextEditingController(text: _repair.notes);

  @override
  void dispose() {
    _bike.dispose();
    _customer.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _change(_Repair changed) {
    setState(() => _repair = changed);
    widget.onChanged(changed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacingLg,
      children: [
        RefractionField(
          label: 'Stage',
          child: RefractionSelect<_Stage>(
            value: _repair.stage,
            onChanged: (stage) {
              widget.onStage(stage!);
              setState(() => _repair = _repair.copyWith(stage: stage));
            },
            items: [
              for (final stage in _Stage.values)
                DropdownMenuItem(
                  value: stage,
                  child: Text(
                    stage == _repair.stage ? stage.title : widget.option(stage),
                  ),
                ),
            ],
          ),
        ),
        RefractionField(
          label: 'Mechanic',
          child: RefractionSelect<_Mechanic>(
            value: _repair.mechanic,
            onChanged: (mechanic) =>
                _change(_repair.copyWith(mechanic: mechanic)),
            items: [
              for (final mechanic in _Mechanic.values)
                DropdownMenuItem(value: mechanic, child: Text(mechanic.label)),
            ],
          ),
        ),
        RefractionField(
          label: 'Promised for',
          child: RefractionDatePicker(
            value: _repair.due,
            placeholder: 'No day promised',
            onChanged: (day) => _change(_repair.copyWith(due: day)),
          ),
        ),
        RefractionField(
          label: 'Work',
          child: RefractionSelect<int>(
            value: _repair.minutes,
            onChanged: (minutes) => _change(_repair.copyWith(minutes: minutes)),
            items: [
              for (final minutes in _minutes)
                DropdownMenuItem(
                  value: minutes,
                  child: Text(_timeLabel(minutes)),
                ),
            ],
          ),
        ),
        RefractionField(
          label: 'Bike',
          child: RefractionInput(
            controller: _bike,
            onChanged: (bike) => _change(_repair.copyWith(bike: bike)),
          ),
        ),
        RefractionField(
          label: 'Customer',
          child: RefractionInput(
            controller: _customer,
            onChanged: (name) => _change(_repair.copyWith(customer: name)),
          ),
        ),
        RefractionField(
          label: 'Notes',
          child: RefractionTextarea(
            controller: _notes,
            onChanged: (notes) => _change(_repair.copyWith(notes: notes)),
          ),
        ),
      ],
    );
  }
}

/// Stands where the column will stand, so nothing jumps when the cards arrive.
class _LoadingColumn extends StatelessWidget {
  const _LoadingColumn({required this.stage, required this.width});

  final _Stage stage;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final cards = stage.limit ?? 3;
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: theme.colors.muted.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(theme.radiusLg),
      ),
      child: ListView(
        padding: EdgeInsets.all(theme.spacingMd),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: RefractionSkeleton(
              shape: SkeletonShape.text,
              width: 96,
              height: 14,
            ),
          ),
          SizedBox(height: theme.spacingLg),
          const RefractionSkeleton(height: 24),
          for (var card = 0; card < cards; card++)
            Padding(
              padding: const EdgeInsets.only(top: _cardGap),
              child: const RefractionSkeleton(height: 104),
            ),
        ],
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: EdgeInsets.all(context.refractionTheme.spacingLg),
      child: child,
    ),
  );
}

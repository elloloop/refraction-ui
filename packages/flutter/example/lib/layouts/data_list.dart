import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the screen has to show.
enum DataListLayoutState {
  /// The orders are there.
  ready,

  /// The orders are on their way.
  loading,

  /// Nobody has made an order yet.
  empty,

  /// The orders could not be fetched.
  error,
}

/// A table of purchase orders to search, filter, sort, select and act on.
///
/// Under 768 pixels each row becomes a compact item of three lines, and the
/// filters and the sort order move into a sheet.
class DataListLayout extends StatelessWidget {
  /// What the screen has to show.
  final DataListLayoutState state;

  /// Called with the number of an order whose name was pressed.
  final ValueChanged<String>? onOpen;

  /// Called with the numbers of the orders to export.
  final ValueChanged<List<String>>? onExport;

  /// Creates the screen.
  const DataListLayout({
    super.key,
    this.state = DataListLayoutState.ready,
    this.onOpen,
    this.onExport,
  });

  @override
  Widget build(BuildContext context) => _PurchaseOrders(
    // A new key starts the screen over, so every state has its own data.
    key: ValueKey(state),
    state: state,
    onOpen: onOpen,
    onExport: onExport,
  );
}

class _PurchaseOrders extends StatefulWidget {
  final DataListLayoutState state;
  final ValueChanged<String>? onOpen;
  final ValueChanged<List<String>>? onExport;

  const _PurchaseOrders({
    super.key,
    required this.state,
    this.onOpen,
    this.onExport,
  });

  @override
  State<_PurchaseOrders> createState() => _PurchaseOrdersState();
}

class _PurchaseOrdersState extends State<_PurchaseOrders> {
  static const _pageSize = 10;

  final _search = TextEditingController();
  final _scroll = ScrollController();
  final _list = GlobalKey();
  Timer? _retry;

  late bool _loading = widget.state == DataListLayoutState.loading;
  late bool _failed = widget.state == DataListLayoutState.error;
  late List<_Order> _orders = widget.state == DataListLayoutState.empty
      ? const []
      : _sampleOrders;

  // In a product these live in the address, so that going back shows the same
  // rows.
  String _status = '';
  String _supplier = '';
  _Sort _sort = _Sort.newest;
  int _page = 1;
  Set<String> _selected = const {};

  bool get _ready => !_loading && !_failed;

  List<String> get _terms => RefractionHighlightText.splitQuery(_search.text);

  List<_Filter> get _filters => [
    _Filter(
      label: 'Status',
      all: 'All statuses',
      options: [for (final status in _Status.values) status.label],
      value: _status,
      apply: (value) => _status = value,
    ),
    _Filter(
      label: 'Supplier',
      all: 'All suppliers',
      options: _suppliers,
      value: _supplier,
      apply: (value) => _supplier = value,
    ),
  ];

  /// Every order that the search and the filters leave, in the chosen order.
  List<_Order> get _matching {
    final words = [for (final term in _terms) term.toLowerCase()];
    return [
      for (final order in _orders)
        if ((_status.isEmpty || order.status.label == _status) &&
            (_supplier.isEmpty || order.supplier == _supplier) &&
            words.every(order.searchText.contains))
          order,
    ]..sort(_sort.compare);
  }

  @override
  void dispose() {
    _retry?.cancel();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Puts other rows on show: from the first page, with nothing selected out
  /// of sight.
  void _show(VoidCallback change) => setState(() {
    change();
    _page = 1;
    _selected = const {};
  });

  void _clearFilters() {
    _status = '';
    _supplier = '';
  }

  void _clearAll() {
    _search.clear();
    _clearFilters();
  }

  void _sortBy(_Sort sort) => setState(() {
    _sort = sort;
    _page = 1;
  });

  void _goTo(int page) {
    setState(() => _page = page);
    // Only when the first row is above the edge of the window.
    Scrollable.ensureVisible(
      _list.currentContext!,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
  }

  void _select(Iterable<String> ids, bool on) => setState(
    () => _selected = on
        ? {..._selected, ...ids}
        : _selected.difference(ids.toSet()),
  );

  void _say(String message, {VoidCallback? undo}) => RefractionSnackbar.show(
    context: context,
    message: message,
    actionLabel: undo == null ? null : 'Undo',
    onAction: undo,
  );

  void _moveTo(Iterable<_Order> changed, _Status status, String message) {
    final before = _orders;
    final ids = {for (final order in changed) order.id};
    setState(
      () => _orders = [
        for (final order in before)
          ids.contains(order.id) ? order.copyWith(status: status) : order,
      ],
    );
    _say(
      message,
      undo: () {
        if (mounted) setState(() => _orders = before);
      },
    );
  }

  void _add(_Order order, String Function(String id) message) {
    final last = _orders.fold(1000, (last, o) => math.max(last, o.number));
    final id = 'PO-${last + 1}';
    // The new order is now the first row, whatever was on show.
    _show(() {
      _orders = [order.copyWith(id: id, status: _Status.draft), ..._orders];
      _clearAll();
      _sort = _Sort.newest;
    });
    _say(message(id));
  }

  Future<void> _create() async {
    final order = await RefractionDialog.show<_Order>(
      context: context,
      title: const Text('New purchase order'),
      content: const _NewOrderForm(),
    );
    if (order != null && mounted) _add(order, (id) => '$id saved as a draft');
  }

  void _export(List<_Order> orders) {
    widget.onExport?.call([for (final order in orders) order.id]);
    _say('${_count(orders.length)} exported');
  }

  void _tryAgain() {
    setState(() {
      _failed = false;
      _loading = true;
    });
    _retry = Timer(
      const Duration(milliseconds: 900),
      () => setState(() => _loading = false),
    );
  }

  void _openFilters() {
    RefractionSheet.show<void>(
      context: context,
      side: RefractionSheetSide.bottom,
      height: math.min(520, MediaQuery.sizeOf(context).height * 0.85),
      showDragHandle: true,
      title: const Text('Filter and sort'),
      // The sheet is a route of its own: it is drawn again with the page.
      content: StatefulBuilder(
        builder: (sheet, refresh) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            for (final filter in _filters)
              RefractionField(
                label: filter.label,
                child: _FilterSelect(
                  filter: filter,
                  size: RefractionSelectSize.lg,
                  onChanged: (value) {
                    _show(() => filter.apply(value));
                    refresh(() {});
                  },
                ),
              ),
            RefractionField(
              label: 'Sort by',
              child: RefractionSelect<_Sort>(
                size: RefractionSelectSize.lg,
                value: _sort,
                items: [
                  for (final sort in _Sort.values)
                    DropdownMenuItem(value: sort, child: Text(sort.words)),
                ],
                onChanged: (sort) {
                  _sortBy(sort!);
                  refresh(() {});
                },
              ),
            ),
            RefractionButton(
              size: RefractionButtonSize.lg,
              onPressed: () => Navigator.of(sheet).pop(),
              child: Text('Show ${_count(_matching.length)}'),
            ),
            RefractionButton(
              size: RefractionButtonSize.lg,
              variant: RefractionButtonVariant.outline,
              onPressed: () {
                _show(_clearFilters);
                refresh(() {});
              },
              child: const Text('Clear filters'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final matching = _matching;
    final selected = [
      for (final order in matching)
        if (_selected.contains(order.id)) order,
    ];

    return Material(
      color: colors.background,
      textStyle: theme.resolvedTypography.body.copyWith(
        color: colors.foreground,
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 768;
            final edge = compact ? 16.0 : 24.0;
            return Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    // The last row and the pages can be scrolled clear of the
                    // bar.
                    padding: EdgeInsets.fromLTRB(
                      edge,
                      edge,
                      edge,
                      selected.isEmpty ? edge : 128,
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1232),
                        child: _content(context, matching, compact: compact),
                      ),
                    ),
                  ),
                ),
                if (_ready && selected.isNotEmpty)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Center(
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 576),
                        child: _bulkBar(theme, selected, matching),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    List<_Order> matching, {
    required bool compact,
  }) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final empty = _ready && _orders.isEmpty;
    final pages = math.max(1, (matching.length / _pageSize).ceil());
    final page = math.min(_page, pages);
    final start = (page - 1) * _pageSize;
    final rows = matching.skip(start).take(_pageSize).toList();
    final applied = [
      for (final filter in _filters)
        if (filter.value.isNotEmpty) filter,
    ];
    final newOrder = RefractionButton(
      onPressed: _create,
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Icon(Icons.add),
          Flexible(child: Text('New order')),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        RefractionPageHeader(
          title: Text.rich(
            TextSpan(
              text: 'Purchase orders',
              children: [
                if (_ready && !empty)
                  TextSpan(
                    text: ' ${_orders.length}',
                    style: TextStyle(
                      color: colors.mutedForeground,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
          ),
          actions: [if (!empty) newOrder],
        ),
        if (!empty) _toolbar(applied, compact: compact),
        if (_ready && applied.isNotEmpty) _chips(applied),
        Container(
          key: _list,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.card,
            border: Border.all(color: colors.border, width: theme.borderWidth),
            borderRadius: BorderRadius.circular(theme.radiusLg),
          ),
          child: _failed
              ? RefractionEmptyState(
                  tone: RefractionEmptyStateTone.danger,
                  icon: const Icon(Icons.warning_amber),
                  title: const Text('The orders did not load'),
                  description: const Text(
                    'The server did not answer within 10 seconds. Nothing is '
                    'lost.',
                  ),
                  actions: [
                    RefractionButton(
                      variant: RefractionButtonVariant.outline,
                      onPressed: _tryAgain,
                      child: const Text('Try again'),
                    ),
                  ],
                )
              : empty
              ? RefractionEmptyState(
                  icon: const Icon(Icons.description_outlined),
                  title: const Text('No purchase orders yet'),
                  description: const Text(
                    'An order says what you are buying, from whom and by when. '
                    'Once it is approved, the supplier gets it by email.',
                  ),
                  actions: [newOrder],
                )
              : _ready && rows.isEmpty
              ? _noResults(applied)
              : _rows(theme, rows, compact: compact),
        ),
        if (_ready && rows.isNotEmpty)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  '${start + 1}–${start + rows.length} of ${matching.length}',
                  style: TextStyle(color: colors.mutedForeground),
                ),
              ),
              if (pages > 1)
                RefractionPagination(
                  page: page,
                  totalPages: pages,
                  onPageChanged: _goTo,
                ),
            ],
          ),
      ],
    );
  }

  Widget _toolbar(List<_Filter> applied, {required bool compact}) {
    final search = RefractionFieldControl(
      label: 'Search orders',
      child: RefractionInput(
        controller: _search,
        disabled: !_ready,
        placeholder: 'Search number, item or supplier',
        leadingIcon: const Icon(Icons.search),
        suffix: _search.text.isEmpty
            ? null
            : RefractionIconButton(
                icon: const Icon(Icons.close),
                label: 'Clear search',
                size: RefractionIconButtonSize.xs,
                minTapTarget: 28,
                onPressed: () => _show(_search.clear),
              ),
        onChanged: (_) => _show(() {}),
      ),
    );
    if (compact) {
      return Row(
        spacing: 8,
        children: [
          Expanded(child: search),
          RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: _ready ? _openFilters : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                const Icon(Icons.filter_list),
                const Text('Filters'),
                if (applied.isNotEmpty) Text('${applied.length}'),
              ],
            ),
          ),
        ],
      );
    }
    return Row(
      spacing: 8,
      children: [
        SizedBox(width: 288, child: search),
        for (final filter in _filters)
          SizedBox(
            width: 176,
            child: RefractionFieldControl(
              label: filter.label,
              child: _FilterSelect(
                filter: filter,
                disabled: !_ready,
                onChanged: (value) => _show(() => filter.apply(value)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _chips(List<_Filter> applied) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final filter in applied)
        RefractionButton(
          variant: RefractionButtonVariant.secondary,
          size: RefractionButtonSize.sm,
          onPressed: () => _show(() => filter.apply('')),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Flexible(child: Text('${filter.label}: ${filter.value}')),
              const Icon(Icons.close, size: 14, semanticLabel: 'Remove'),
            ],
          ),
        ),
      RefractionButton(
        variant: RefractionButtonVariant.ghost,
        size: RefractionButtonSize.sm,
        onPressed: () => _show(_clearFilters),
        child: const Text('Clear filters'),
      ),
    ],
  );

  Widget _noResults(List<_Filter> applied) {
    final query = _search.text.trim();
    final on = [
      for (final filter in applied)
        '${filter.label.toLowerCase()} “${filter.value}”',
    ].join(' and ');
    return RefractionEmptyState(
      icon: const Icon(Icons.search),
      title: Text(
        query.isEmpty
            ? 'No orders match these filters'
            : 'No orders match “$query”',
      ),
      description: Text(
        applied.isEmpty
            ? 'Check the spelling, or search for fewer words.'
            : 'Only orders with $on were searched.',
      ),
      actions: [
        RefractionButton(
          variant: RefractionButtonVariant.outline,
          onPressed: () => _show(_clearAll),
          child: const Text('Clear search and filters'),
        ),
      ],
    );
  }

  Widget _bulkBar(
    RefractionThemeData theme,
    List<_Order> selected,
    List<_Order> matching,
  ) {
    final colors = theme.colors;
    final toApprove = [
      for (final order in selected)
        if (order.status == _Status.awaitingApproval) order,
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Selected orders',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        decoration: BoxDecoration(
          color: colors.popover,
          border: Border.all(color: colors.border, width: theme.borderWidth),
          borderRadius: BorderRadius.circular(theme.radiusLg),
          boxShadow: theme.elevationLg,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    '${selected.length} selected',
                    style: TextStyle(
                      color: colors.popoverForeground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (selected.length < matching.length)
                  RefractionButton(
                    variant: RefractionButtonVariant.link,
                    size: RefractionButtonSize.sm,
                    onPressed: () =>
                        _select([for (final order in matching) order.id], true),
                    child: Text('Select all ${matching.length}'),
                  ),
              ],
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                if (toApprove.isNotEmpty)
                  RefractionButton(
                    variant: RefractionButtonVariant.outline,
                    size: RefractionButtonSize.sm,
                    onPressed: () {
                      _moveTo(
                        toApprove,
                        _Status.ordered,
                        '${_count(toApprove.length)} approved',
                      );
                      setState(() => _selected = const {});
                    },
                    child: Text('Approve ${toApprove.length}'),
                  ),
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  size: RefractionButtonSize.sm,
                  onPressed: () {
                    _export(selected);
                    setState(() => _selected = const {});
                  },
                  child: Text('Export ${selected.length}'),
                ),
                RefractionIconButton(
                  icon: const Icon(Icons.close),
                  label: 'Clear selection',
                  size: RefractionIconButtonSize.sm,
                  onPressed: () => setState(() => _selected = const {}),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The orders of this page, or grey ones in their place while they load.
  Widget _rows(
    RefractionThemeData theme,
    List<_Order> rows, {
    required bool compact,
  }) {
    if (compact) {
      if (!_ready) {
        return _Loading(
          child: Column(
            children: [
              for (var i = 0; i < 8; i++) _CompactRow.loading(last: i == 7),
            ],
          ),
        );
      }
      return Column(
        children: [
          for (final order in rows)
            _CompactRow(
              key: ValueKey(order.id),
              selected: _selected.contains(order.id),
              last: order == rows.last,
              tick: _wideTick(order),
              name: _name(order),
              supplier: _marked('${order.id} · ${order.supplier}'),
              status: _StatusBadge(order.status),
              due: 'Due ${_day(order.due)}',
              total: _money(order.total),
              menu: _menu(order),
            ),
        ],
      );
    }

    final ids = [for (final order in rows) order.id];
    final all = ids.isNotEmpty && ids.every(_selected.contains);
    Widget heading(String label, _Sort first, _Sort other) => _SortHeading(
      label: label,
      first: first,
      other: other,
      sort: _sort,
      onSort: _ready ? _sortBy : null,
    );
    final table = RefractionTable(
      semanticLabel: 'Purchase orders',
      columns: [
        RefractionTableColumn(
          label: 'Select',
          width: const FixedColumnWidth(40),
          header: RefractionFieldControl(
            label: 'Select all orders on this page',
            child: RefractionCheckbox(
              value: all,
              disabled: !_ready,
              onChanged: (on) => _select(ids, on ?? false),
            ),
          ),
        ),
        RefractionTableColumn(
          label: 'Order',
          width: const MaxColumnWidth(
            FixedColumnWidth(150),
            FlexColumnWidth(3),
          ),
          header: heading('Order', _Sort.newest, _Sort.oldest),
        ),
        RefractionTableColumn(
          label: 'Supplier',
          width: const MaxColumnWidth(
            FixedColumnWidth(110),
            FlexColumnWidth(2),
          ),
          header: heading('Supplier', _Sort.supplier, _Sort.supplierReversed),
        ),
        const RefractionTableColumn(
          label: 'Status',
          width: IntrinsicColumnWidth(),
        ),
        RefractionTableColumn(
          label: 'Due',
          numeric: true,
          width: const IntrinsicColumnWidth(),
          header: heading('Due', _Sort.dueSoonest, _Sort.dueLatest),
        ),
        RefractionTableColumn(
          label: 'Total',
          numeric: true,
          align: RefractionTableAlign.end,
          width: const IntrinsicColumnWidth(),
          header: heading('Total', _Sort.highestTotal, _Sort.lowestTotal),
        ),
        const RefractionTableColumn(
          label: 'Actions',
          width: FixedColumnWidth(68),
          header: SizedBox.shrink(),
        ),
      ],
      rows: [
        if (_ready)
          for (final order in rows)
            RefractionTableRow(
              key: ValueKey(order.id),
              cells: [
                _tick(order),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _name(order),
                    DefaultTextStyle.merge(
                      style: theme.resolvedTypography.caption.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                      child: _marked(order.id),
                    ),
                  ],
                ),
                _marked(order.supplier),
                _StatusBadge(order.status),
                Text(_day(order.due)),
                Text(_money(order.total)),
                _menu(order),
              ],
            )
        else
          for (var i = 0; i < 8; i++)
            const RefractionTableRow(
              cells: [
                _Grey(16, 16),
                _Grey(140, 16),
                _Grey(90, 16),
                _Grey(104, 20),
                _Grey(48, 16),
                _Grey(72, 16),
                SizedBox(height: 44),
              ],
            ),
      ],
    );
    return _ready ? table : _Loading(child: table);
  }

  Widget _tick(_Order order) => RefractionFieldControl(
    label: 'Select ${order.id}',
    child: RefractionCheckbox(
      value: _selected.contains(order.id),
      onChanged: (on) => _select([order.id], on ?? false),
    ),
  );

  /// The same box, which answers to a press in 44 pixels.
  Widget _wideTick(_Order order) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: () => _select([order.id], !_selected.contains(order.id)),
    child: SizedBox.square(dimension: 44, child: Center(child: _tick(order))),
  );

  Widget _marked(String text) => RefractionHighlightText(text, terms: _terms);

  Widget _name(_Order order) => _Pressable(
    isLink: true,
    onPressed: () => widget.onOpen?.call(order.id),
    builder: (context, active) => DefaultTextStyle.merge(
      style: TextStyle(
        fontWeight: FontWeight.w500,
        decoration: active ? TextDecoration.underline : null,
      ),
      child: _marked(order.item),
    ),
  );

  Widget _menu(_Order order) => RefractionDropdownMenu(
    width: 180,
    triggerBuilder: (context, toggle) => RefractionIconButton(
      icon: const Icon(Icons.more_horiz),
      label: 'Actions for ${order.id}',
      size: RefractionIconButtonSize.sm,
      showTooltip: false,
      onPressed: toggle,
    ),
    items: [
      if (order.status == _Status.awaitingApproval)
        RefractionDropdownItem(
          label: 'Approve',
          onSelected: () =>
              _moveTo([order], _Status.ordered, '${order.id} approved'),
        ),
      RefractionDropdownItem(
        label: 'Duplicate',
        onSelected: () => _add(order, (id) => '$id made from ${order.id}'),
      ),
      RefractionDropdownItem(
        label: 'Export',
        onSelected: () => _export([order]),
      ),
      if (order.status != _Status.received &&
          order.status != _Status.cancelled) ...[
        const RefractionDropdownDivider(),
        RefractionContextMenuItem(
          label: 'Cancel order',
          destructive: true,
          onSelected: () =>
              _moveTo([order], _Status.cancelled, '${order.id} cancelled'),
        ),
      ],
    ],
  );
}

/// One way to leave out rows.
class _Filter {
  final String label;
  final String all;
  final List<String> options;

  /// The chosen option, or nothing for all of them.
  final String value;
  final ValueChanged<String> apply;

  const _Filter({
    required this.label,
    required this.all,
    required this.options,
    required this.value,
    required this.apply,
  });
}

class _FilterSelect extends StatelessWidget {
  final _Filter filter;
  final bool disabled;
  final RefractionSelectSize? size;
  final ValueChanged<String> onChanged;

  const _FilterSelect({
    required this.filter,
    required this.onChanged,
    this.disabled = false,
    this.size,
  });

  @override
  Widget build(BuildContext context) => RefractionSelect<String>(
    size: size,
    disabled: disabled,
    value: filter.value,
    items: [
      DropdownMenuItem(value: '', child: Text(filter.all)),
      for (final option in filter.options)
        DropdownMenuItem(value: option, child: Text(option)),
    ],
    onChanged: (value) => onChanged(value ?? ''),
  );
}

/// The heading of a column that sorts the rows.
class _SortHeading extends StatelessWidget {
  final String label;

  /// The order of a first press, and the one of the press after it.
  final _Sort first;
  final _Sort other;
  final _Sort sort;
  final ValueChanged<_Sort>? onSort;

  const _SortHeading({
    required this.label,
    required this.first,
    required this.other,
    required this.sort,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = sort == first || sort == other;
    final arrow = Icon(
      (sorted ? sort : first).ascending
          ? Icons.arrow_upward
          : Icons.arrow_downward,
      size: 12,
    );
    return _Pressable(
      label: sorted ? '$label, ${sort.words}' : '$label, sort',
      onPressed: onSort == null
          ? null
          : () => onSort!(sort == first ? other : first),
      builder: (context, active) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Flexible(child: Text(label)),
          // It keeps its room while hidden, so no column moves when the sort
          // changes.
          Opacity(
            opacity: sorted
                ? 1
                : active
                ? 0.5
                : 0,
            child: arrow,
          ),
        ],
      ),
    );
  }
}

/// Words that can be pressed, with a pointer or with the keyboard.
class _Pressable extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool isLink;

  /// What a screen reader says instead of the words on show.
  final String? label;

  /// Draws the words; `active` while they are pointed at or have the focus.
  final Widget Function(BuildContext context, bool active) builder;

  const _Pressable({
    required this.onPressed,
    required this.builder,
    this.isLink = false,
    this.label,
  });

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final enabled = widget.onPressed != null;
    return Semantics(
      container: true,
      link: widget.isLink,
      button: !widget.isLink,
      enabled: enabled,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (on) => setState(() => _hovered = on),
        onShowFocusHighlight: (on) => setState(() => _focused = on),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: Container(
            foregroundDecoration: _focused
                ? BoxDecoration(
                    border: Border.all(
                      color: theme.colors.ring,
                      width: theme.focusRingWidth,
                    ),
                    borderRadius: BorderRadius.circular(theme.radiusSm),
                  )
                : null,
            child: ExcludeSemantics(
              excluding: widget.label != null,
              child: widget.builder(context, enabled && (_hovered || _focused)),
            ),
          ),
        ),
      ),
    );
  }
}

/// One order on a phone: the name and the menu; the number and the supplier;
/// the status, the date and the total.
class _CompactRow extends StatelessWidget {
  final bool selected;
  final bool last;
  final Widget? tick;
  final Widget name;
  final Widget supplier;
  final Widget status;
  final String? due;
  final String? total;
  final Widget? menu;

  const _CompactRow({
    super.key,
    required this.selected,
    required this.last,
    required this.tick,
    required this.name,
    required this.supplier,
    required this.status,
    required this.due,
    required this.total,
    required this.menu,
  });

  /// A grey one of the same height.
  const _CompactRow.loading({required this.last})
    : selected = false,
      tick = null,
      name = const _Grey(180, 16),
      supplier = const _Grey(150, 14),
      status = const _Grey(104, 20),
      due = null,
      total = null,
      menu = null;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final muted = theme.resolvedTypography.caption.copyWith(
      color: colors.mutedForeground,
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 4, 4, 12),
      decoration: BoxDecoration(
        color: selected ? colors.muted : null,
        border: last
            ? null
            : Border(
                bottom: BorderSide(
                  color: colors.borderSubtle,
                  width: theme.borderWidth,
                ),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox.square(dimension: 44, child: tick),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        heightFactor: 1,
                        child: name,
                      ),
                    ),
                    SizedBox.square(dimension: 44, child: menu),
                  ],
                ),
                DefaultTextStyle.merge(style: muted, child: supplier),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            status,
                            if (due case final due?) Text(due, style: muted),
                          ],
                        ),
                        if (total case final total?)
                          Text(
                            total,
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                      ],
                    ),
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

/// Says once that the orders are loading, instead of every grey block.
class _Loading extends StatelessWidget {
  final Widget child;

  const _Loading({required this.child});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: 'Loading orders',
    child: ExcludeSemantics(child: child),
  );
}

/// A grey block in the place of words.
class _Grey extends StatelessWidget {
  final double width;
  final double height;

  const _Grey(this.width, this.height);

  @override
  Widget build(BuildContext context) => RefractionSkeleton(
    shape: SkeletonShape.text,
    width: width,
    height: height,
  );
}

class _StatusBadge extends StatelessWidget {
  final _Status status;

  const _StatusBadge(this.status);

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionColors;
    return RefractionStatusBadge(
      label: status.label,
      dotColor: switch (status) {
        _Status.draft => colors.mutedForeground,
        _Status.awaitingApproval => colors.warning,
        _Status.ordered => colors.info,
        _Status.overdue => colors.destructive,
        _Status.received => colors.success,
        _Status.cancelled => colors.mutedForeground.withValues(alpha: 0.5),
      },
    );
  }
}

/// Asks for the three things a draft needs, and closes the dialog with them.
class _NewOrderForm extends StatefulWidget {
  const _NewOrderForm();

  @override
  State<_NewOrderForm> createState() => _NewOrderFormState();
}

class _NewOrderFormState extends State<_NewOrderForm> {
  final _item = TextEditingController();
  final _itemFocus = FocusNode();
  String? _supplier;
  DateTime? _due;
  bool _submitted = false;

  @override
  void dispose() {
    _item.dispose();
    _itemFocus.dispose();
    super.dispose();
  }

  void _save() {
    final item = _item.text.trim();
    final (supplier, due) = (_supplier, _due);
    if (item.isEmpty || supplier == null || due == null) {
      setState(() => _submitted = true);
      if (item.isEmpty) _itemFocus.requestFocus();
      return;
    }
    Navigator.of(
      context,
    ).pop(_Order('', item, supplier, _Status.draft, _isoDay(due), 0));
  }

  Widget _field({
    required String label,
    required bool missing,
    required String problem,
    required Widget child,
    String? help,
  }) {
    final shown = _submitted && missing;
    return RefractionField(
      label: label,
      hint: help,
      error: shown ? problem : null,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final noItem = _item.text.trim().isEmpty;
    return SizedBox(
      width: 464,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            const Text(
              'It is saved as a draft. You add lines and prices on the '
              'order’s own page.',
            ),
            _field(
              label: 'What are you ordering?',
              missing: noItem,
              problem: 'Enter what you are ordering.',
              help: 'The supplier sees this as the title.',
              child: RefractionInput(
                controller: _item,
                focusNode: _itemFocus,
                placeholder: 'Desk lamps, 30',
                validationState: _submitted && noItem
                    ? RefractionInputValidationState.invalid
                    : null,
                onChanged: (_) => setState(() {}),
              ),
            ),
            _field(
              label: 'Supplier',
              missing: _supplier == null,
              problem: 'Choose a supplier.',
              child: RefractionSelect<String>(
                value: _supplier,
                placeholder: 'Choose a supplier',
                items: [
                  for (final supplier in _suppliers)
                    DropdownMenuItem(value: supplier, child: Text(supplier)),
                ],
                onChanged: (supplier) => setState(() => _supplier = supplier),
              ),
            ),
            _field(
              label: 'Delivery due',
              missing: _due == null,
              problem: 'Choose the day you need it.',
              child: RefractionDatePicker(
                value: _due,
                placeholder: 'Choose a day',
                onChanged: (due) => setState(() => _due = due),
              ),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                RefractionButton(
                  onPressed: _save,
                  child: const Text('Save draft'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _count(int orders) => '$orders ${orders == 1 ? 'order' : 'orders'}';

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

/// `2026-04-14` as "14 Apr".
String _day(String iso) {
  final date = DateTime.parse(iso);
  return '${date.day} ${_months[date.month - 1]}';
}

String _isoDay(DateTime date) => date.toIso8601String().substring(0, 10);

/// 3480 as "€3,480.00".
String _money(double amount) {
  final [whole, cents] = amount.toStringAsFixed(2).split('.');
  final grouped = whole.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]},',
  );
  return '€$grouped.$cents';
}

/// Every order the rows can stand in. The first of a pair is what the first
/// press on its heading gives.
enum _Sort {
  newest('Newest first'),
  oldest('Oldest first', ascending: true),
  supplier('Supplier, A to Z', ascending: true),
  supplierReversed('Supplier, Z to A'),
  dueSoonest('Due soonest first', ascending: true),
  dueLatest('Due latest first'),
  highestTotal('Highest total first'),
  lowestTotal('Lowest total first', ascending: true);

  final String words;
  final bool ascending;

  const _Sort(this.words, {this.ascending = false});

  int compare(_Order a, _Order b) {
    final order = switch (this) {
      newest || oldest => a.number.compareTo(b.number),
      supplier || supplierReversed => a.supplier.compareTo(b.supplier),
      dueSoonest || dueLatest => a.due.compareTo(b.due),
      highestTotal || lowestTotal => a.total.compareTo(b.total),
    };
    // Equal rows go by number, so they never swap places between two visits.
    if (order == 0) return b.number.compareTo(a.number);
    return ascending ? order : -order;
  }
}

/// Every status, in the order an order goes through them.
enum _Status {
  draft('Draft'),
  awaitingApproval('Awaiting approval'),
  ordered('Ordered'),
  overdue('Late'),
  received('Received'),
  cancelled('Cancelled');

  final String label;

  const _Status(this.label);
}

class _Order {
  final String id;
  final String item;
  final String supplier;
  final _Status status;

  /// The day it is due, as `2026-04-14`.
  final String due;
  final double total;

  const _Order(
    this.id,
    this.item,
    this.supplier,
    this.status,
    this.due,
    this.total,
  );

  int get number => int.parse(id.substring(3));

  String get searchText => '$id $item $supplier'.toLowerCase();

  _Order copyWith({String? id, _Status? status}) =>
      _Order(id ?? this.id, item, supplier, status ?? this.status, due, total);
}

final List<String> _suppliers = {
  for (final order in _sampleOrders) order.supplier,
}.toList()..sort();

const _sampleOrders = [
  _Order(
    'PO-1048',
    'Meeting room chairs, 24',
    'Tidewell Seating',
    _Status.awaitingApproval,
    '2026-04-14',
    3480,
  ),
  _Order(
    'PO-1047',
    'Oak table tops, 12',
    'Alderbrook Timber',
    _Status.awaitingApproval,
    '2026-04-21',
    5136,
  ),
  _Order(
    'PO-1046',
    'Letterhead and envelopes',
    'Quillmark Paper',
    _Status.draft,
    '2026-04-09',
    412.5,
  ),
  _Order(
    'PO-1045',
    'Pendant lights for the canteen',
    'Lumen & Shade',
    _Status.ordered,
    '2026-04-02',
    1874.4,
  ),
  _Order(
    'PO-1044',
    'Lunch for the open day, 80 people',
    'Fig & Barley Catering',
    _Status.awaitingApproval,
    '2026-04-17',
    1160,
  ),
  _Order(
    'PO-1043',
    'Floor sockets and fitting',
    'Copperline Electrical',
    _Status.overdue,
    '2026-03-20',
    2298.75,
  ),
  _Order(
    'PO-1042',
    'Recycled copier paper, 40 boxes',
    'Quillmark Paper',
    _Status.ordered,
    '2026-03-31',
    958,
  ),
  _Order(
    'PO-1041',
    'Desk lamps, 30',
    'Lumen & Shade',
    _Status.received,
    '2026-03-18',
    1347,
  ),
  _Order(
    'PO-1040',
    'Bar stools, 10',
    'Tidewell Seating',
    _Status.overdue,
    '2026-03-19',
    1290,
  ),
  _Order(
    'PO-1039',
    'Birch shelving, 6 bays',
    'Alderbrook Timber',
    _Status.ordered,
    '2026-04-07',
    2744.6,
  ),
  _Order(
    'PO-1038',
    'Coffee and fruit, April',
    'Fig & Barley Catering',
    _Status.draft,
    '2026-04-01',
    636,
  ),
  _Order(
    'PO-1037',
    'Emergency lighting check',
    'Copperline Electrical',
    _Status.received,
    '2026-03-12',
    480,
  ),
  _Order(
    'PO-1036',
    'Stacking chairs, 60',
    'Tidewell Seating',
    _Status.received,
    '2026-03-10',
    4140,
  ),
  _Order(
    'PO-1035',
    'Printed notebooks, 500',
    'Quillmark Paper',
    _Status.cancelled,
    '2026-03-24',
    1825,
  ),
  _Order(
    'PO-1034',
    'Reception counter in ash',
    'Alderbrook Timber',
    _Status.ordered,
    '2026-04-28',
    7950,
  ),
  _Order(
    'PO-1033',
    'Track lights for the showroom',
    'Lumen & Shade',
    _Status.received,
    '2026-03-05',
    3216.8,
  ),
  _Order(
    'PO-1032',
    'Workshop breakfast, 25 people',
    'Fig & Barley Catering',
    _Status.received,
    '2026-03-03',
    287.5,
  ),
  _Order(
    'PO-1031',
    'Charging points, 4',
    'Copperline Electrical',
    _Status.awaitingApproval,
    '2026-05-06',
    6420,
  ),
  _Order(
    'PO-1030',
    'Acoustic desk screens, 18',
    'Tidewell Seating',
    _Status.received,
    '2026-02-27',
    2682,
  ),
  _Order(
    'PO-1029',
    'Labels and packing tape',
    'Quillmark Paper',
    _Status.received,
    '2026-02-25',
    194.2,
  ),
  _Order(
    'PO-1028',
    'Skirting and trim',
    'Alderbrook Timber',
    _Status.received,
    '2026-02-20',
    873.9,
  ),
  _Order(
    'PO-1027',
    'Warehouse strip lights, 48',
    'Lumen & Shade',
    _Status.received,
    '2026-02-18',
    2208,
  ),
  _Order(
    'PO-1026',
    'Board dinner, 14 people',
    'Fig & Barley Catering',
    _Status.cancelled,
    '2026-02-13',
    910,
  ),
  _Order(
    'PO-1025',
    'New fuse board',
    'Copperline Electrical',
    _Status.received,
    '2026-02-11',
    1565.3,
  ),
];

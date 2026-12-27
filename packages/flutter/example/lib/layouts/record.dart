import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the page has to show.
enum RecordState { ready, loading, empty, error }

// ---------------------------------- Data -----------------------------------

/// The next step of an order: the one main action of the page.
typedef _Step = ({String action, _Status to, String entry, String message});

enum _Status {
  draft('Draft'),
  toPack('To pack'),
  packed('Packed'),
  shipped('Shipped'),
  canceled('Canceled');

  const _Status(this.label);

  final String label;

  /// Whether the order can still be changed.
  bool get isOpen => this != shipped && this != canceled;

  /// A status without a next step has no main button.
  _Step? get next => switch (this) {
    toPack => (
      action: 'Mark as packed',
      to: packed,
      entry: 'You marked the order as packed',
      message: 'Order marked as packed',
    ),
    packed => (
      action: 'Mark as shipped',
      to: shipped,
      entry: 'You marked the order as shipped',
      message: 'Order marked as shipped',
    ),
    draft || shipped || canceled => null,
  };

  Color dot(RefractionColors colors) => switch (this) {
    toPack => colors.warning,
    packed => colors.info,
    shipped => colors.success,
    draft || canceled => colors.mutedForeground,
  };
}

/// One value of a fact that is chosen from a list.
abstract interface class _Option {
  String get label;
}

enum _Delivery implements _Option {
  standard('Standard', 1200),
  express('Express', 2800),
  pickup('Pickup', 0);

  const _Delivery(this.label, this.price);

  @override
  final String label;
  final int price;
}

enum _Person implements _Option {
  nobody('Nobody'),
  nora('Nora Lindqvist'),
  samuel('Samuel Adeyemi'),
  mei('Mei Tanaka');

  const _Person(this.label);

  @override
  final String label;
}

class _Line {
  const _Line(this.sku, this.name, this.quantity, this.price);

  final String sku;
  final String name;
  final int quantity;

  /// Cents.
  final int price;

  int get total => quantity * price;
}

@immutable
class _Order {
  const _Order({
    required this.status,
    this.shipBy,
    this.delivery = _Delivery.standard,
    this.assignee = _Person.nobody,
    this.reference = '',
    this.note = '',
    this.lines = const [],
    required this.history,
  });

  final _Status status;
  final DateTime? shipBy;
  final _Delivery delivery;
  final _Person assignee;
  final String reference;
  final String note;
  final List<_Line> lines;

  /// The newest first.
  final List<RefractionTimelineItemData> history;

  int get itemsCost => lines.fold(0, (sum, line) => sum + line.total);
  int get deliveryCost => lines.isEmpty ? 0 : delivery.price;
  int get tax => (itemsCost * 0.08).round();
  int get total => itemsCost + deliveryCost + tax;

  _Order copyWith({
    _Status? status,
    DateTime? shipBy,
    _Delivery? delivery,
    _Person? assignee,
    String? reference,
    String? note,
    List<_Line>? lines,
    List<RefractionTimelineItemData>? history,
  }) => _Order(
    status: status ?? this.status,
    shipBy: shipBy ?? this.shipBy,
    delivery: delivery ?? this.delivery,
    assignee: assignee ?? this.assignee,
    reference: reference ?? this.reference,
    note: note ?? this.note,
    lines: lines ?? this.lines,
    history: history ?? this.history,
  );
}

final _placedOn = DateTime(2026, 5, 4);

const _lines = [
  _Line('GLV-M-100', 'Nitrile gloves, medium, box of 100', 12, 950),
  _Line('ROL-50', 'Couch roll, 50 m', 6, 725),
  _Line('THM-02', 'Digital thermometer', 3, 2400),
];

final _placed = _Order(
  status: _Status.toPack,
  shipBy: DateTime(2026, 5, 8),
  assignee: _Person.samuel,
  reference: 'PO-7714',
  lines: _lines,
  history: const [
    RefractionTimelineItemData(
      id: 'address',
      time: 'May 5, 2026, 9:20 AM',
      title: 'Nora Lindqvist changed the delivery address',
      description: 'Side entrance instead of the main door',
    ),
    RefractionTimelineItemData(
      id: 'assigned',
      time: 'May 4, 2026, 2:05 PM',
      title: 'Nora Lindqvist assigned the order to Samuel Adeyemi',
    ),
    RefractionTimelineItemData(
      id: 'invoice',
      time: 'May 4, 2026, 10:14 AM',
      title: 'Invoice 20931 sent',
      description: 'To accounts@harborstreet.example',
    ),
    RefractionTimelineItemData(
      id: 'placed',
      time: 'May 4, 2026, 10:12 AM',
      title: 'Miriam Okafor placed the order',
      description: 'On the website',
    ),
  ],
);

const _draft = _Order(
  status: _Status.draft,
  history: [
    RefractionTimelineItemData(
      id: 'started',
      time: 'May 4, 2026, 10:12 AM',
      title: 'Nora Lindqvist started the order',
    ),
  ],
);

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

String _day(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';

String _money(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

/// Stands in for the router, and for the mail and the phone app.
void _open(String address) {}

/// Stands in for putting the address of this page on the clipboard.
void _copyAddress() {}

/// Stands in for the print dialog.
void _printPackingSlip() {}

// ---------------------------------- Page -----------------------------------

/// From here the four key facts are in one row, and the groups of the side
/// column stand next to each other under the items.
const double _medium = 768;

/// From here the side column is beside the items.
const double _wide = 1024;

const double _maxWidth = 1152;
const double _sideWidth = 320;

/// The page of one order: what it is, where it stands, what to do next, and
/// everything known about it.
class RecordLayout extends StatelessWidget {
  const RecordLayout({super.key, this.state = RecordState.ready});

  final RecordState state;

  @override
  Widget build(BuildContext context) =>
      _OrderPage(key: ValueKey(state), state: state);
}

class _OrderPage extends StatefulWidget {
  const _OrderPage({super.key, required this.state});

  final RecordState state;

  @override
  State<_OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<_OrderPage> {
  /// They keep what was typed when a turned tablet moves them.
  final _sideKey = GlobalKey();
  final _activityKey = GlobalKey();

  late _Order _order = widget.state == RecordState.empty ? _draft : _placed;
  late bool _failed = widget.state == RecordState.error;
  int _changes = 0;

  void _say(String message, {VoidCallback? undo}) => RefractionSnackbar.show(
    context: context,
    message: message,
    actionLabel: undo == null ? null : 'Undo',
    onAction: undo,
  );

  /// Every change of the order goes through here, so every change is in its
  /// history. A change with a [message] can be undone.
  void _change(_Order next, String title, {String? about, String? message}) {
    final before = _order;
    final id = 'change-${_changes++}';
    setState(() {
      _order = next.copyWith(
        history: [
          RefractionTimelineItemData(
            id: id,
            time: 'Just now',
            title: title,
            description: about,
          ),
          ...before.history,
        ],
      );
    });
    if (message == null) return;
    _say(
      message,
      undo: () {
        if (!mounted) return;
        // Facts and notes that were changed in the meantime stay.
        setState(() {
          _order = _order.copyWith(
            status: before.status,
            lines: before.lines,
            history: [
              for (final entry in _order.history)
                if (entry.id != id) entry,
            ],
          );
        });
      },
    );
  }

  void _changeFact(_Order next, String label, String before, String after) {
    String words(String value) => value.isEmpty ? 'nothing' : value;
    _change(
      next,
      'You changed ${label.toLowerCase()}',
      about: 'From ${words(before)} to ${words(after)}',
    );
  }

  Future<void> _cancel() async {
    final confirmed = await RefractionDialog.show<bool>(
      context: context,
      barrierDismissible: false,
      title: const Text('Cancel order 10482?'),
      content: const Text(
        'Its items go back into stock. A canceled order cannot be opened '
        'again.',
      ),
      actions: const [
        _Answer(
          'Keep order',
          confirms: false,
          variant: RefractionButtonVariant.outline,
        ),
        _Answer(
          'Cancel order',
          confirms: true,
          variant: RefractionButtonVariant.destructive,
        ),
      ],
    );
    if (confirmed != true || !mounted) return;
    _change(
      _order.copyWith(status: _Status.canceled),
      'You canceled the order',
    );
    // It also takes the place of an Undo that is still on offer.
    _say('Order canceled');
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final body = theme.resolvedTypography.body.copyWith(
      color: theme.colors.foreground,
    );
    return Scaffold(
      backgroundColor: theme.colors.background,
      body: DefaultTextStyle(
        style: body,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final edge = width < _medium ? 16.0 : 24.0;
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(edge, edge, edge, 64),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _maxWidth),
                    child: _page(width),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _page(double width) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const RefractionBreadcrumbs(
        items: [
          BreadcrumbItem(label: 'Orders', href: '/orders'),
          BreadcrumbItem(label: 'Order 10482'),
        ],
        onNavigate: _open,
      ),
      const SizedBox(height: 12),
      _header(),
      if (_failed)
        Padding(padding: const EdgeInsets.only(top: 40), child: _error())
      else if (widget.state == RecordState.loading)
        _Loading(width: width)
      else ...[
        const SizedBox(height: 24),
        _keyFacts(width),
        const SizedBox(height: 24),
        _Regions(
          width: width,
          main: _Items(
            order: _order,
            compact: width < 576,
            onAdd: () => _change(
              _order.copyWith(status: _Status.toPack, lines: _lines),
              'You added ${_lines.length} items',
              message: '${_lines.length} items added',
            ),
          ),
          side: KeyedSubtree(key: _sideKey, child: _side(width)),
          activity: _Activity(
            key: _activityKey,
            history: _order.history,
            onNote: (note) => _change(_order, 'You added a note', about: note),
          ),
        ),
      ],
    ],
  );

  Widget _header() {
    final theme = context.refractionTheme;
    final next = _order.status.next;
    final isDraft = widget.state == RecordState.empty;
    final ready = !_failed && widget.state != RecordState.loading;
    return RefractionPageHeader(
      style: RefractionPageHeaderStyle(
        titleStyle: theme.resolvedTypography.headline.copyWith(fontSize: 24),
        textGap: 8,
      ),
      title: const Text('Order 10482'),
      description: ready
          ? Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                RefractionStatusBadge(
                  label: _order.status.label,
                  dotColor: _order.status.dot(theme.colors),
                ),
                const _Link(
                  'Harbor Street Clinic',
                  to: '/customers/harbor-street-clinic',
                  inline: true,
                ),
                Text('${isDraft ? 'Started' : 'Placed'} ${_day(_placedOn)}'),
              ],
            )
          : _failed
          ? null
          : const _Bar(256),
      actions: ready
          ? [
              RefractionDropdownMenu(
                triggerBuilder: (context, toggle) => RefractionIconButton(
                  icon: const Icon(Icons.more_horiz),
                  label: 'More actions',
                  variant: RefractionButtonVariant.outline,
                  onPressed: toggle,
                ),
                items: [
                  RefractionDropdownItem(
                    label: 'Copy link',
                    onSelected: () {
                      _copyAddress();
                      _say('Link copied');
                    },
                  ),
                  if (_order.lines.isNotEmpty)
                    const RefractionDropdownItem(
                      label: 'Print packing slip',
                      onSelected: _printPackingSlip,
                    ),
                  if (_order.status.isOpen) ...[
                    const RefractionDropdownDivider(),
                    RefractionContextMenuItem(
                      label: 'Cancel order…',
                      destructive: true,
                      onSelected: _cancel,
                    ),
                  ],
                ],
              ),
              if (next != null)
                RefractionButton(
                  onPressed: () => _change(
                    _order.copyWith(status: next.to),
                    next.entry,
                    message: next.message,
                  ),
                  child: Text(next.action),
                ),
            ]
          : const [],
    );
  }

  Widget _error() => Semantics(
    liveRegion: true,
    child: RefractionEmptyState(
      tone: RefractionEmptyStateTone.danger,
      icon: const Icon(Icons.warning_amber_rounded),
      title: const Text('This order could not be loaded'),
      description: const Text(
        'Nothing in it has changed. Check your connection and try again.',
      ),
      actions: [
        RefractionButton(
          variant: RefractionButtonVariant.outline,
          onPressed: () => setState(() => _failed = false),
          child: const Text('Try again'),
        ),
      ],
    ),
  );

  Widget _keyFacts(double width) {
    final order = _order;
    final canChange = order.status.isOpen;
    final shipBy = order.shipBy;
    return _KeyFacts(
      width: width,
      children: [
        _DateFact(
          label: 'Ship by',
          value: shipBy,
          add: 'Choose a date',
          earliest: _placedOn,
          onSave: canChange
              ? (date) => _changeFact(
                  _order.copyWith(shipBy: date),
                  'Ship by',
                  shipBy == null ? '' : _day(shipBy),
                  _day(date),
                )
              : null,
        ),
        _ChoiceFact<_Delivery>(
          label: 'Delivery',
          value: order.delivery,
          options: _Delivery.values,
          onSave: canChange
              ? (delivery) => _changeFact(
                  _order.copyWith(delivery: delivery),
                  'Delivery',
                  order.delivery.label,
                  delivery.label,
                )
              : null,
        ),
        _ChoiceFact<_Person>(
          label: 'Assigned to',
          value: order.assignee,
          options: _Person.values,
          none: _Person.nobody,
          add: 'Choose a person',
          onSave: canChange
              ? (person) => _changeFact(
                  _order.copyWith(assignee: person),
                  'Assigned to',
                  order.assignee.label,
                  person.label,
                )
              : null,
        ),
        _Fact(label: 'Total', child: _Value(_money(order.total))),
      ],
    );
  }

  Widget _side(double width) {
    final order = _order;
    final canChange = order.status.isOpen;
    final isDraft = widget.state == RecordState.empty;
    return _Side(
      width: width,
      details: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          _Fact(
            label: 'Payment',
            child: _Value(isDraft ? 'Not invoiced yet' : 'Due Jun 3, 2026'),
          ),
          _TextFact(
            label: 'Customer reference',
            value: order.reference,
            add: 'Add a reference',
            onSave: canChange
                ? (reference) => _changeFact(
                    _order.copyWith(reference: reference),
                    'Customer reference',
                    order.reference,
                    reference,
                  )
                : null,
          ),
          _TextFact(
            label: 'Delivery note',
            value: order.note,
            add: 'Add a note for the driver',
            onSave: canChange
                ? (note) => _changeFact(
                    _order.copyWith(note: note),
                    'Delivery note',
                    order.note,
                    note,
                  )
                : null,
          ),
        ],
      ),
      contact: const _Contact(),
      related: _Related(invoiced: !isDraft),
    );
  }
}

/// One of the two buttons of a question.
class _Answer extends StatelessWidget {
  const _Answer(this.label, {required this.confirms, required this.variant});

  final String label;
  final bool confirms;
  final RefractionButtonVariant variant;

  @override
  Widget build(BuildContext context) => RefractionButton(
    variant: variant,
    onPressed: () => Navigator.of(context).pop(confirms),
    child: Text(label),
  );
}

// ------------------------------- Arrangement -------------------------------

/// The main section, the side column and the history: beside each other on a
/// wide page, in this order below each other on any other.
class _Regions extends StatelessWidget {
  const _Regions({
    required this.width,
    required this.main,
    required this.side,
    required this.activity,
  });

  final double width;
  final Widget main;
  final Widget side;
  final Widget activity;

  @override
  Widget build(BuildContext context) {
    if (width < _wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [main, side, activity],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 24,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [main, activity],
          ),
        ),
        SizedBox(width: _sideWidth, child: side),
      ],
    );
  }
}

/// Equal columns that keep their children, and what is typed in them, when
/// their number changes.
class _Columns extends StatelessWidget {
  const _Columns({
    required this.count,
    required this.rowGap,
    required this.children,
  });

  static const double _gap = 24;

  final int count;
  final double rowGap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final room = constraints.maxWidth - _gap * (count - 1);
      return Wrap(
        spacing: _gap,
        runSpacing: rowGap,
        children: [
          for (final child in children)
            SizedBox(width: (room / count).floorToDouble(), child: child),
        ],
      );
    },
  );
}

class _KeyFacts extends StatelessWidget {
  const _KeyFacts({required this.width, required this.children});

  final double width;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final line = BorderSide(
      color: theme.colors.border,
      width: theme.borderWidth,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(top: line, bottom: line),
      ),
      child: _Columns(
        count: width < _medium ? 2 : 4,
        rowGap: 12,
        children: children,
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({
    required this.width,
    required this.details,
    required this.contact,
    required this.related,
  });

  final double width;
  final Widget details;
  final Widget contact;
  final Widget related;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: 'About this order',
    child: RefractionCard(
      padding: const EdgeInsets.all(20),
      child: _Columns(
        count: width >= _medium && width < _wide ? 3 : 1,
        rowGap: 32,
        children: [
          _Section(title: 'Details', child: details),
          _Section(title: 'Contact', child: contact),
          _Section(title: 'Related', child: related),
        ],
      ),
    ),
  );
}

TextStyle _headingStyle(BuildContext context) =>
    context.refractionTheme.resolvedTypography.title.copyWith(fontSize: 16);

TextStyle _mutedStyle(BuildContext context) =>
    TextStyle(color: context.refractionColors.mutedForeground);

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Semantics(
        header: true,
        headingLevel: 2,
        child: Text(title, style: _headingStyle(context)),
      ),
      child,
    ],
  );
}

// ---------------------------------- Facts ----------------------------------

/// Whether the person has a finger and no pointer that could hover.
bool _isTouch(BuildContext context) => switch (Theme.of(context).platform) {
  TargetPlatform.android ||
  TargetPlatform.iOS ||
  TargetPlatform.fuchsia => true,
  TargetPlatform.linux ||
  TargetPlatform.macOS ||
  TargetPlatform.windows => false,
};

/// A value and the field it turns into have the same height, so nothing moves.
double _valueHeight(BuildContext context) => _isTouch(context) ? 44 : 32;

const _valuePadding = EdgeInsets.symmetric(horizontal: 8, vertical: 4);
const _valueStyle = TextStyle(fontWeight: FontWeight.w500);

/// A label above its value. The value inside it takes the label as its name.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return RefractionField(
      label: label,
      style: RefractionFieldStyle(
        labelStyle: theme.resolvedTypography.caption.copyWith(
          color: theme.colors.mutedForeground,
        ),
        gap: 0,
      ),
      child: child,
    );
  }
}

/// A value that nobody can change here.
class _Value extends StatelessWidget {
  const _Value(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => RefractionFieldControl(
    child: Container(
      constraints: BoxConstraints(minHeight: _valueHeight(context)),
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(text.isEmpty ? 'None' : text, style: _valueStyle),
    ),
  );
}

/// Moves a control out by its own padding, so that its text stands exactly
/// under the label.
class _Outdent extends StatelessWidget {
  const _Outdent({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Directionality.of(context) == TextDirection.ltr
        ? Offset(-_valuePadding.left, 0)
        : Offset(_valuePadding.left, 0),
    child: child,
  );
}

/// A value that a press changes.
class _ValueButton extends StatelessWidget {
  const _ValueButton({
    required this.text,
    required this.add,
    required this.icon,
    required this.onPressed,
    this.focusNode,
  });

  final String text;

  /// What an empty value offers, such as "Add a reference".
  final String add;
  final IconData icon;
  final VoidCallback onPressed;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final isTouch = _isTouch(context);
    return _Outdent(
      child: RefractionFieldControl(
        child: _Pressable(
          hint: 'Edit',
          focusNode: focusNode,
          onPressed: onPressed,
          builder: (context, active) => Container(
            constraints: BoxConstraints(minHeight: _valueHeight(context)),
            padding: _valuePadding,
            decoration: BoxDecoration(
              color: active ? colors.accent : null,
              borderRadius: BorderRadius.circular(theme.radiusSm),
            ),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    text.isEmpty ? add : text,
                    style: text.isEmpty
                        ? TextStyle(
                            color: active
                                ? colors.accentForeground
                                : colors.mutedForeground,
                          )
                        : _valueStyle.copyWith(
                            color: active ? colors.accentForeground : null,
                          ),
                  ),
                ),
                Icon(
                  icon,
                  size: 14,
                  color: active
                      ? colors.accentForeground
                      : isTouch
                      ? colors.mutedForeground
                      // It keeps its place, so the text does not move.
                      : colors.mutedForeground.withValues(alpha: 0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A fact that is one of a few: a press opens the choices, a choice saves.
class _ChoiceFact<T extends _Option> extends StatelessWidget {
  const _ChoiceFact({
    required this.label,
    required this.value,
    required this.options,
    required this.onSave,
    this.none,
    this.add = '',
  });

  final String label;
  final T value;
  final List<T> options;

  /// Null when nobody can change the fact here.
  final ValueChanged<T>? onSave;

  /// The option that stands for no value, and what is shown for it.
  final T? none;
  final String add;

  @override
  Widget build(BuildContext context) {
    final onSave = this.onSave;
    final text = value == none ? '' : value.label;
    return _Fact(
      label: label,
      child: onSave == null
          ? _Value(text)
          : RefractionDropdownMenu(
              triggerBuilder: (context, toggle) => _ValueButton(
                text: text,
                add: add,
                icon: Icons.expand_more,
                onPressed: toggle,
              ),
              items: [
                for (final option in options)
                  RefractionContextMenuRadioItem<T>(
                    label: option.label,
                    value: option,
                    groupValue: value,
                    onChanged: (chosen) {
                      if (chosen != value) onSave(chosen);
                    },
                  ),
              ],
            ),
    );
  }
}

/// A fact that is a date: a press opens the calendar, a day saves. Days before
/// [earliest] cannot be chosen, so there is no wrong date to report.
class _DateFact extends StatelessWidget {
  const _DateFact({
    required this.label,
    required this.value,
    required this.add,
    required this.earliest,
    required this.onSave,
  });

  final String label;
  final DateTime? value;
  final String add;
  final DateTime earliest;

  /// Null when nobody can change the fact here.
  final ValueChanged<DateTime>? onSave;

  @override
  Widget build(BuildContext context) {
    final onSave = this.onSave;
    final value = this.value;
    final colors = context.refractionColors;
    return _Fact(
      label: label,
      child: onSave == null
          ? _Value(value == null ? '' : _day(value))
          : _Outdent(
              child: RefractionDatePicker(
                value: value,
                minDate: earliest,
                placeholder: add,
                // The picker writes numbers only. A format without its letters
                // is shown as it is: here the date in words.
                format: value == null ? 'YYYY-MM-DD' : _day(value),
                onChanged: (date) {
                  if (date != value) onSave(date);
                },
                style: RefractionDatePickerStyle(
                  height: _valueHeight(context),
                  padding: _valuePadding,
                  borderColor: colors.background,
                  hoverBorderColor: colors.border,
                  placeholderColor: colors.mutedForeground,
                  textStyle: value == null ? null : _valueStyle,
                ),
              ),
            ),
    );
  }
}

/// A fact in words: a press turns the value into a field where it stands.
class _TextFact extends StatefulWidget {
  const _TextFact({
    required this.label,
    required this.value,
    required this.add,
    required this.onSave,
  });

  final String label;
  final String value;
  final String add;

  /// Null when nobody can change the fact here.
  final ValueChanged<String>? onSave;

  @override
  State<_TextFact> createState() => _TextFactState();
}

class _TextFactState extends State<_TextFact> {
  final _opener = FocusNode(debugLabel: 'Fact');
  bool _editing = false;

  @override
  void dispose() {
    _opener.dispose();
    super.dispose();
  }

  void _save(String text) {
    final next = text.trim();
    if (next != widget.value) widget.onSave?.call(next);
  }

  /// The keyboard goes back to the value, unless the person has already gone
  /// elsewhere.
  void _close({required bool returnFocus}) {
    setState(() => _editing = false);
    if (returnFocus) _opener.requestFocus();
  }

  @override
  Widget build(BuildContext context) => _Fact(
    label: widget.label,
    child: widget.onSave == null
        ? _Value(widget.value)
        : _editing
        ? _FactEditor(value: widget.value, onSave: _save, onClose: _close)
        : _ValueButton(
            text: widget.value,
            add: widget.add,
            icon: Icons.edit_outlined,
            focusNode: _opener,
            onPressed: () => setState(() => _editing = true),
          ),
  );
}

/// The field, with Save and Cancel over the page under it. Enter and leaving
/// the field save too; Escape cancels.
class _FactEditor extends StatefulWidget {
  const _FactEditor({
    required this.value,
    required this.onSave,
    required this.onClose,
  });

  final String value;
  final ValueChanged<String> onSave;
  final void Function({required bool returnFocus}) onClose;

  @override
  State<_FactEditor> createState() => _FactEditorState();
}

class _FactEditorState extends State<_FactEditor> {
  late final _text = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.value,
      selection: TextSelection.collapsed(offset: widget.value.length),
    ),
  );
  final _field = FocusNode(debugLabel: 'Fact editor');
  final _buttons = OverlayPortalController();
  final _link = LayerLink();
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _field.requestFocus();
    _buttons.show();
  }

  @override
  void dispose() {
    _text.dispose();
    _field.dispose();
    super.dispose();
  }

  /// Once: closing takes the focus away, which would save a second time.
  void _finish({required bool save, required bool returnFocus}) {
    if (_done || !mounted) return;
    _done = true;
    if (save) widget.onSave(_text.text);
    widget.onClose(returnFocus: returnFocus);
  }

  void _saveAndReturn() => _finish(save: true, returnFocus: true);
  void _cancel() => _finish(save: false, returnFocus: true);

  @override
  Widget build(BuildContext context) => Actions(
    actions: {
      // Only the field closes, not the sheet or dialog the page may be in.
      DismissIntent: CallbackAction<DismissIntent>(onInvoke: (_) => _cancel()),
    },
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (inside) {
        if (!inside) _finish(save: true, returnFocus: false);
      },
      // A tap elsewhere leaves the field, also where the system would keep the
      // keyboard up.
      child: TextFieldTapRegion(
        onTapOutside: (_) => _finish(save: true, returnFocus: false),
        child: _Outdent(
          child: CompositedTransformTarget(
            link: _link,
            child: OverlayPortal(
              controller: _buttons,
              overlayChildBuilder: _saveOrCancel,
              child: RefractionInput(
                controller: _text,
                focusNode: _field,
                onSubmitted: (_) => _saveAndReturn(),
                style: RefractionInputStyle(
                  height: _valueHeight(context),
                  padding: _valuePadding,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _saveOrCancel(BuildContext context) {
    final theme = context.refractionTheme;
    final direction = Directionality.of(context);
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor: AlignmentDirectional.bottomStart.resolve(direction),
        followerAnchor: AlignmentDirectional.topStart.resolve(direction),
        offset: const Offset(0, 4),
        child: TextFieldTapRegion(
          child: RefractionCard(
            padding: const EdgeInsets.all(4),
            style: RefractionCardStyle(
              background: theme.colors.popover,
              foreground: theme.colors.popoverForeground,
              borderRadius: BorderRadius.circular(theme.radiusMd),
              shadow: theme.elevationMd,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                RefractionButton(
                  size: RefractionButtonSize.sm,
                  variant: RefractionButtonVariant.secondary,
                  onPressed: _saveAndReturn,
                  child: const Text('Save'),
                ),
                RefractionButton(
                  size: RefractionButtonSize.sm,
                  variant: RefractionButtonVariant.ghost,
                  onPressed: _cancel,
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------- Items ----------------------------------

class _Items extends StatelessWidget {
  const _Items({
    required this.order,
    required this.compact,
    required this.onAdd,
  });

  static const _edge = EdgeInsets.fromLTRB(20, 0, 20, 20);

  final _Order order;

  /// Whether the quantity and the price move under the name.
  final bool compact;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => _ItemsCard(
    children: order.lines.isEmpty
        ? [
            Padding(
              padding: _edge,
              child: RefractionEmptyState(
                icon: const Icon(Icons.inventory_2_outlined),
                title: const Text('No items yet'),
                description: const Text(
                  'Add what the customer wants. The order can be packed once '
                  'it has an item.',
                ),
                actions: [
                  RefractionButton(
                    onPressed: onAdd,
                    child: const Text('Add items'),
                  ),
                ],
              ),
            ),
          ]
        : [
            _table(context),
            Padding(
              padding: _edge.copyWith(top: 16),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: _sums(context),
                ),
              ),
            ),
          ],
  );

  Widget _table(BuildContext context) => RefractionTable(
    semanticLabel: 'Items',
    // The name takes the room the numbers leave, and wraps in it.
    fixed: true,
    style: const RefractionTableStyle(
      cellPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    ),
    columns: [
      const RefractionTableColumn(label: 'Item'),
      if (!compact) ...const [_number, _price],
      const RefractionTableColumn(
        label: 'Total',
        align: RefractionTableAlign.end,
        numeric: true,
        width: IntrinsicColumnWidth(),
      ),
    ],
    rows: [
      for (final line in order.lines)
        RefractionTableRow(
          key: ValueKey(line.sku),
          cells: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.name, style: _valueStyle),
                Text(
                  compact
                      ? '${line.sku} · ${line.quantity} × ${_money(line.price)}'
                      : line.sku,
                  style: _mutedStyle(context),
                ),
              ],
            ),
            if (!compact) ...[
              Text('${line.quantity}'),
              Text(_money(line.price)),
            ],
            Text(_money(line.total)),
          ],
        ),
    ],
  );

  static const _number = RefractionTableColumn(
    label: 'Quantity',
    align: RefractionTableAlign.end,
    numeric: true,
    width: IntrinsicColumnWidth(),
  );

  static const _price = RefractionTableColumn(
    label: 'Price',
    align: RefractionTableAlign.end,
    numeric: true,
    width: IntrinsicColumnWidth(),
  );

  Widget _sums(BuildContext context) {
    Widget sum(String label, int cents, {bool isTotal = false}) =>
        MergeSemantics(
          child: Row(
            spacing: 24,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: isTotal ? null : _mutedStyle(context),
                ),
              ),
              Text(
                _money(cents),
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        );
    return Column(
      spacing: 8,
      children: [
        sum('Items', order.itemsCost),
        sum('Delivery', order.deliveryCost),
        sum('Sales tax, 8%', order.tax),
        DefaultTextStyle.merge(
          style: const TextStyle(fontWeight: FontWeight.w600),
          child: sum('Total', order.total, isTotal: true),
        ),
      ],
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => RefractionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RefractionCardHeader(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: RefractionCardTitle('Items', style: _headingStyle(context)),
        ),
        ...children,
      ],
    ),
  );
}

// -------------------------------- Activity ---------------------------------

class _Activity extends StatefulWidget {
  const _Activity({super.key, required this.history, required this.onNote});

  final List<RefractionTimelineItemData> history;
  final ValueChanged<String> onNote;

  @override
  State<_Activity> createState() => _ActivityState();
}

class _ActivityState extends State<_Activity> {
  final _text = TextEditingController();
  final _field = FocusNode(debugLabel: 'Note for the team');
  bool _missing = false;

  @override
  void dispose() {
    _text.dispose();
    _field.dispose();
    super.dispose();
  }

  void _add() {
    final note = _text.text.trim();
    setState(() => _missing = note.isEmpty);
    if (note.isEmpty) return _field.requestFocus();
    _text.clear();
    widget.onNote(note);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionColors;
    return _Section(
      title: 'Activity',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RefractionField(
            label: 'Note for the team',
            hint: 'The customer does not see it.',
            error: _missing ? 'Write the note first.' : null,
            child: RefractionTextarea(
              controller: _text,
              focusNode: _field,
              minLines: 2,
              maxLines: 8,
              style: _missing
                  ? RefractionTextareaStyle(borderColor: colors.destructiveText)
                  : null,
              onChanged: (_) {
                if (_missing) setState(() => _missing = false);
              },
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: RefractionButton(
              size: RefractionButtonSize.sm,
              variant: RefractionButtonVariant.outline,
              onPressed: _add,
              child: const Text('Add note'),
            ),
          ),
          const SizedBox(height: 24),
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: 'History, newest first',
            child: RefractionTimeline(items: widget.history),
          ),
        ],
      ),
    );
  }
}

// --------------------------- Contact and related ---------------------------

class _Contact extends StatelessWidget {
  const _Contact();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        spacing: 12,
        children: [
          // The name is written beside it, so a screen reader skips it.
          const ExcludeSemantics(child: RefractionAvatar(fallbackText: 'MO')),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Miriam Okafor', style: _valueStyle),
                Text('Practice manager', style: _mutedStyle(context)),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      const _Link(
        'miriam@harborstreet.example',
        to: 'mailto:miriam@harborstreet.example',
      ),
      const _Link('(555) 010-0142', to: 'tel:+15550100142'),
      const SizedBox(height: 8),
      Text(
        '18 Harbor Street, side entrance\nWestmere',
        style: _mutedStyle(context),
      ),
    ],
  );
}

const _invoice = (
  name: 'Invoice 20931',
  about: 'Sent May 4, 2026',
  to: '/invoices/20931',
);

const _earlierOrders = [
  (name: 'Order 10377', about: 'Shipped Mar 12, 2026', to: '/orders/10377'),
  (name: 'Order 10291', about: 'Shipped Jan 20, 2026', to: '/orders/10291'),
];

class _Related extends StatelessWidget {
  const _Related({required this.invoiced});

  final bool invoiced;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      for (final item in [if (invoiced) _invoice, ..._earlierOrders])
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Link(item.name, to: item.to),
            Text(item.about, style: _mutedStyle(context)),
          ],
        ),
    ],
  );
}

class _Link extends StatelessWidget {
  const _Link(this.text, {required this.to, this.inline = false});

  final String text;
  final String to;

  /// Whether it stands in a line of text, which then stays as low as it is.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionColors;
    return _Pressable(
      isLink: true,
      onPressed: () => _open(to),
      builder: (context, active) => Container(
        constraints: BoxConstraints(
          minHeight: !inline && _isTouch(context) ? 44 : 0,
        ),
        padding: EdgeInsets.symmetric(vertical: inline ? 0 : 2),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            text,
            style: _valueStyle.copyWith(
              color: colors.foreground,
              decoration: TextDecoration.underline,
              decorationColor: active ? colors.foreground : colors.border,
            ),
          ),
        ),
      ),
    );
  }
}

/// An area that a tap, Enter or Space presses. [builder] is told whether the
/// pointer or the keyboard is on it.
class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.onPressed,
    required this.builder,
    this.isLink = false,
    this.hint,
    this.focusNode,
  });

  final VoidCallback onPressed;
  final Widget Function(BuildContext context, bool active) builder;
  final bool isLink;
  final String? hint;
  final FocusNode? focusNode;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Semantics(
      container: true,
      link: widget.isLink,
      button: !widget.isLink,
      hint: widget.hint,
      child: FocusableActionDetector(
        focusNode: widget.focusNode,
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (on) => setState(() => _hovered = on),
        onShowFocusHighlight: (on) => setState(() => _focused = on),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onPressed(),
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
                      strokeAlign: BorderSide.strokeAlignOutside,
                    ),
                    borderRadius: BorderRadius.circular(theme.radiusSm),
                  )
                : null,
            child: widget.builder(context, _hovered || _focused),
          ),
        ),
      ),
    );
  }
}

// --------------------------------- Loading ---------------------------------

/// The page with its headings and labels but without its values, so that
/// nothing jumps when they arrive.
class _Loading extends StatelessWidget {
  const _Loading({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: 'Loading order 10482',
    child: ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 24,
          children: [
            _KeyFacts(
              width: width,
              children: [
                for (final label in [
                  'Ship by',
                  'Delivery',
                  'Assigned to',
                  'Total',
                ])
                  _LoadingFact(label),
              ],
            ),
            _Regions(
              width: width,
              main: const _ItemsCard(
                children: [
                  Padding(
                    padding: _Items._edge,
                    child: _Bars([240, 120, 200, 120, 220, 120, 480, 480, 480]),
                  ),
                ],
              ),
              side: _Side(
                width: width,
                details: const _Bars([144, 192, 128, 160]),
                contact: const _Bars([144, 192, 128, 160]),
                related: const _Bars([144, 192, 128, 160]),
              ),
              activity: const _Section(
                title: 'Activity',
                child: _Bars([128, 256, 128, 224]),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LoadingFact extends StatelessWidget {
  const _LoadingFact(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => _Fact(
    label: label,
    child: RefractionFieldControl(
      child: Container(
        height: _valueHeight(context),
        alignment: AlignmentDirectional.centerStart,
        child: const _Bar(112),
      ),
    ),
  );
}

/// A grey line in place of a text, never wider than the room there is.
class _Bar extends StatelessWidget {
  const _Bar(this.width);

  final double width;

  @override
  Widget build(BuildContext context) =>
      RefractionSkeleton(shape: SkeletonShape.text, width: width);
}

class _Bars extends StatelessWidget {
  const _Bars(this.widths);

  final List<double> widths;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [for (final width in widths) _Bar(width)],
  );
}

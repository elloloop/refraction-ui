import 'package:flutter/material.dart' show Icons, Material;
import 'package:flutter/widgets.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the sample shows. `empty` is a trial that has never paid. `error` is a
/// payment that failed, and a list of invoices that did not load: the two
/// things that go wrong here, each said in its own place.
enum PlansAndBillingState { ready, loading, empty, error }

/// Plan, usage, card and invoices of one workspace.
class PlansAndBillingLayout extends StatelessWidget {
  const PlansAndBillingLayout({
    super.key,
    this.state = PlansAndBillingState.ready,
  });

  final PlansAndBillingState state;

  @override
  Widget build(BuildContext context) =>
      // Another state starts the sample again.
      _Screen(key: ValueKey(state), state: state);
}

// ---------------------------------------------------------------------------
// Sample data. Amounts are in cents and include tax.
// ---------------------------------------------------------------------------

enum _Plan {
  basic(
    'Basic',
    price: 600,
    storage: 20,
    projects: 10,
    extras: ['Comments and sharing'],
  ),
  team(
    'Team',
    price: 1200,
    storage: 100,
    projects: 25,
    extras: ['Shared templates'],
  ),
  business(
    'Business',
    price: 2400,
    storage: 1000,
    projects: null,
    extras: ['Single sign-on', 'Audit log'],
  );

  const _Plan(
    this.title, {
    required this.price,
    required this.storage,
    required this.projects,
    required this.extras,
  });

  final String title;

  /// Per seat and month. A year costs ten of them.
  final int price;

  /// GB.
  final int storage;

  /// Active projects; null is no limit.
  final int? projects;

  /// What it has on top of the plan before it.
  final List<String> extras;

  List<String> get features => [
    '${_storage(storage)} of storage',
    _projects(projects),
    if (index > 0) 'Everything in ${values[index - 1].title}',
    ...extras,
  ];
}

enum _Interval {
  month('month', 'monthly', 1),
  year('year', 'yearly', 10);

  const _Interval(this.noun, this.adverb, this.months);

  final String noun;
  final String adverb;

  /// How many months it costs.
  final int months;
}

class _Choice {
  const _Choice(this.plan, this.interval, this.seats);

  final _Plan plan;
  final _Interval interval;
  final int seats;

  int get perSeat => plan.price * interval.months;
  int get total => perSeat * seats;
}

class _Subscription {
  const _Subscription(this.choice, {required this.renews, required this.left});

  final _Choice choice;
  final String renews;

  /// The part of the paid period that is still to come, 0 to 1.
  final double left;
}

class _PaymentCard {
  const _PaymentCard(this.last4, this.expires);

  final String last4;
  final String expires;
}

class _Invoice {
  const _Invoice(
    this.number,
    this.date,
    this.about,
    this.amount, {
    this.paid = true,
  });

  final int number;
  final String date;
  final String about;
  final int amount;
  final bool paid;

  String get id => 'INV-$number';

  _Invoice withPaid(bool paid) =>
      _Invoice(number, date, about, amount, paid: paid);
}

typedef _UsageNow = ({int members, int storage, int projects});

const _today = '15 February 2027';
const _oneMonthOn = '15 March 2027';
const _oneYearOn = '15 February 2028';
const _billingEmail = 'accounts@harbourstreet.example';
const _maxSeats = 500;
const _trialSeats = 10;

const _currentSubscription = _Subscription(
  _Choice(_Plan.team, _Interval.month, 8),
  renews: '1 March 2027',
  left: 14 / 28,
);
const _currentCard = _PaymentCard('4242', '08/2028');
const _sampleCard = _PaymentCard('1881', '11/2029');

const _pastInvoices = [
  _Invoice(1042, '1 February 2027', 'Team, 8 seats, February', 9600),
  _Invoice(1037, '12 January 2027', '1 more seat, 12 to 31 January', 774),
  _Invoice(1031, '1 January 2027', 'Team, 7 seats, January', 8400),
  _Invoice(1019, '1 December 2026', 'Team, 7 seats, December', 8400),
  _Invoice(1008, '1 November 2026', 'Team, 7 seats, November', 8400),
  _Invoice(1001, '1 October 2026', 'Team, 5 seats, October', 6000),
];

const _UsageNow _usageNow = (members: 7, storage: 64, projects: 22);
const _UsageNow _usageInTrial = (members: 2, storage: 3, projects: 1);

// ---------------------------------------------------------------------------
// What a change costs
// ---------------------------------------------------------------------------

class _Quote {
  const _Quote({
    required this.now,
    required this.today,
    required this.why,
    required this.from,
    required this.total,
  });

  /// Whether the change starts at once, or when the paid period ends.
  final bool now;
  final int today;
  final String why;

  /// The date of the next full charge, and what it is from then on.
  final String from;
  final int total;
}

/// More starts now and costs the difference for the days left. Less starts at
/// the renewal, because those days are paid. Work this out on your server and
/// send the result here: the amount shown must be the amount charged.
_Quote _quoteFor(_Subscription? current, _Choice next) {
  final total = next.total;
  if (current == null) {
    return _Quote(
      now: true,
      today: total,
      why: 'The first ${next.interval.noun}',
      from: next.interval == _Interval.year ? _oneYearOn : _oneMonthOn,
      total: total,
    );
  }
  final _Subscription(:choice, :renews, :left) = current;
  final less =
      next.plan.index < choice.plan.index ||
      next.seats < choice.seats ||
      next.interval.index < choice.interval.index;
  if (less) {
    return _Quote(
      now: false,
      today: 0,
      why: 'You have paid until $renews',
      from: renews,
      total: total,
    );
  }
  if (choice.interval == next.interval) {
    return _Quote(
      now: true,
      today: ((total - choice.total) * left).round(),
      why: 'The difference in price until $renews',
      from: renews,
      total: total,
    );
  }
  final unused = (choice.total * left).round();
  return _Quote(
    now: true,
    today: total - unused,
    why:
        '${_money(total)} for the year, less ${_money(unused)} for the days '
        'left on monthly billing',
    from: _oneYearOn,
    total: total,
  );
}

/// What people notice after a change of plan, with their own numbers in it.
List<String> _changes(_Plan? from, _Plan to, _UsageNow usage) {
  if (from == null) return to.features;
  if (from == to) return const [];
  final room = _storage(to.storage);
  final projects = to.projects;
  if (to.index > from.index) {
    return [
      '$room of storage instead of ${_storage(from.storage)}',
      '${_projects(projects)} instead of ${from.projects}',
      for (final plan in _Plan.values.sublist(from.index + 1, to.index + 1))
        ...plan.extras,
    ];
  }
  return [
    usage.storage > to.storage
        ? 'You use ${_storage(usage.storage)} and ${to.title} includes $room. '
              'Every file stays and can be opened. New uploads wait until you '
              'are under $room.'
        : '$room of storage instead of ${_storage(from.storage)}',
    projects != null && usage.projects > projects
        ? 'You have ${usage.projects} active projects and ${to.title} includes '
              '$projects. All of them stay open. You can start a new one when '
              'you are under $projects.'
        : '${_projects(projects)} instead of ${from.projects ?? 'any number'}',
    for (final plan in _Plan.values.sublist(to.index + 1, from.index + 1))
      for (final extra in plan.extras) 'No ${extra.toLowerCase()}',
  ];
}

// ---------------------------------------------------------------------------
// Words
// ---------------------------------------------------------------------------

String _money(int cents) {
  final dollars = '${cents ~/ 100}'.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  return '\$$dollars.${'${cents % 100}'.padLeft(2, '0')}';
}

/// A list price, which is always in whole dollars.
String _price(int cents) => _money(cents).split('.').first;

String _count(int amount, String word) =>
    '$amount $word${amount == 1 ? '' : 's'}';

String _storage(int gb) => gb >= 1000 ? '${gb ~/ 1000} TB' : '$gb GB';

String _projects(int? limit) =>
    limit == null ? 'Any number of active projects' : '$limit active projects';

/// Stands in for a request to your server.
Future<void> _request() =>
    Future<void>.delayed(const Duration(milliseconds: 500));

// ---------------------------------------------------------------------------
// The screen
// ---------------------------------------------------------------------------

enum _ListStatus { ready, loading, failed }

class _Screen extends StatefulWidget {
  const _Screen({super.key, required this.state});

  final PlansAndBillingState state;

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  final _scroll = ScrollController();
  final _seats = TextEditingController();
  final _seatsFocus = FocusNode();

  late final bool _trial = widget.state == PlansAndBillingState.empty;
  late final _UsageNow _usage = _trial ? _usageInTrial : _usageNow;

  late _Subscription? _subscription = _trial ? null : _currentSubscription;
  late _PaymentCard? _card = _trial ? null : _currentCard;
  late List<_Invoice> _invoices = switch (widget.state) {
    PlansAndBillingState.empty => const [],
    PlansAndBillingState.error => [
      _pastInvoices.first.withPaid(false),
      ..._pastInvoices.skip(1),
    ],
    _ => _pastInvoices,
  };
  late _ListStatus _invoicesStatus = widget.state == PlansAndBillingState.error
      ? _ListStatus.failed
      : _ListStatus.ready;

  _Choice? _scheduled;
  bool _ending = false;
  bool _retrying = false;
  bool _retried = false;

  /// Give the plans their own route in your app, so that links to them work.
  bool _comparing = false;
  String? _notice;

  _Invoice? get _unpaid =>
      _invoices.where((invoice) => !invoice.paid).firstOrNull;

  @override
  void dispose() {
    _scroll.dispose();
    _seats.dispose();
    _seatsFocus.dispose();
    super.dispose();
  }

  void _compare(bool comparing) {
    setState(() {
      _comparing = comparing;
      _notice = null;
    });
    _toTop();
  }

  /// Says what was done, at the top of the page.
  void _done(String notice, VoidCallback change) {
    setState(() {
      change();
      _comparing = false;
      _notice = notice;
    });
    _toTop();
  }

  void _toTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// Whether the button that confirms was pressed, and its request is done.
  Future<bool> _ask({
    required String title,
    required List<Widget> content,
    required Widget confirm,
    String cancel = 'Cancel',
  }) async {
    final confirmed = await RefractionDialog.show<bool>(
      context: context,
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: content,
        ),
      ),
      actions: [
        Builder(
          builder: (context) => RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () => Navigator.maybePop(context),
            child: Text(cancel),
          ),
        ),
        confirm,
      ],
    );
    return mounted && (confirmed ?? false);
  }

  Future<void> _choosePlan(_Choice next) async {
    final current = _subscription;
    final quote = _quoteFor(current, next);
    final changes = _changes(current?.choice.plan, next.plan, _usage);
    final target = current?.choice.plan == next.plan
        ? '${next.interval.adverb} billing'
        : next.plan.title;
    final confirmed = await _ask(
      title: current == null
          ? 'Start ${next.plan.title}?'
          : 'Switch to $target?',
      content: [
        Text('${_count(next.seats, 'seat')}, billed ${next.interval.adverb}.'),
        _CostSummary(quote: quote, interval: next.interval, card: _card),
        if (changes.isNotEmpty)
          _Bullets(
            title: current == null
                ? '${next.plan.title} includes'
                : quote.now
                ? 'What changes now'
                : 'What changes on ${quote.from}',
            items: changes,
          ),
        if (_scheduled case final scheduled?) _Replaces(scheduled),
        if (_card == null) const _CardForm(),
      ],
      confirm: _ConfirmButton(
        quote.now
            ? 'Pay ${_money(quote.today)} and '
                  '${current == null ? 'start' : 'switch'}'
            : 'Switch on ${quote.from}',
      ),
    );
    if (confirmed) _apply(next, quote);
  }

  Future<void> _changeSeats() async {
    final current = _subscription!;
    final choice = current.choice;
    final lowest = _usage.members;
    _seats.text = '${choice.seats}';

    _Choice next() =>
        _Choice(choice.plan, choice.interval, int.parse(_seats.text));
    String? problem() => switch (int.tryParse(_seats.text)) {
      null => 'Enter a whole number.',
      final seats when seats < lowest =>
        '${_count(lowest, 'member')} use a seat, so $lowest is the lowest. '
            'Remove a member to go lower.',
      final seats when seats > _maxSeats =>
        '$_maxSeats seats is the most you can buy here. Write to support for '
            'more.',
      _ => null,
    };

    final confirmed = await _ask(
      title: 'Change seats',
      content: [
        Text(
          '${_price(choice.perSeat)} per seat a ${choice.interval.noun} on '
          '${choice.plan.title}.',
        ),
        ListenableBuilder(
          listenable: _seats,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              _SeatsField(
                controller: _seats,
                focusNode: _seatsFocus,
                lowest: lowest,
                problem: problem(),
              ),
              if (problem() == null && next().seats != choice.seats) ...[
                _CostSummary(
                  quote: _quoteFor(current, next()),
                  interval: choice.interval,
                  card: _card,
                ),
                if (_scheduled case final scheduled?) _Replaces(scheduled),
              ],
            ],
          ),
        ),
      ],
      confirm: ListenableBuilder(
        listenable: _seats,
        builder: (context, _) {
          if (problem() != null) {
            return RefractionButton(
              onPressed: _seatsFocus.requestFocus,
              child: const Text('Change seats'),
            );
          }
          final more = next().seats - choice.seats;
          if (more == 0) {
            return RefractionButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Keep ${_count(choice.seats, 'seat')}'),
            );
          }
          final quote = _quoteFor(current, next());
          return _ConfirmButton(
            quote.now
                ? 'Pay ${_money(quote.today)} and add ${_count(more, 'seat')}'
                : 'Remove ${_count(-more, 'seat')} on ${quote.from}',
          );
        },
      ),
    );
    if (confirmed) _apply(next(), _quoteFor(current, next()));
  }

  void _apply(_Choice next, _Quote quote) {
    final what = '${next.plan.title} with ${_count(next.seats, 'seat')}';
    if (!quote.now) {
      _done(
        '$what starts on ${quote.from}, for ${_money(quote.total)} a '
        '${next.interval.noun}. Nothing changes and nothing is charged before '
        'then.',
        () => _scheduled = next,
      );
      return;
    }
    final current = _subscription;
    final payWith = _card ?? _sampleCard;
    _done(
      'You are on $what. ${_money(quote.today)} was charged to the card ending '
      'in ${payWith.last4}.',
      () {
        _scheduled = null;
        _card = payWith;
        _subscription = _Subscription(
          next,
          renews: quote.from,
          left: current != null && current.choice.interval == next.interval
              ? current.left
              : 1,
        );
        _invoices = [
          _Invoice(
            (_invoices.firstOrNull?.number ?? 1000) + 1,
            _today,
            '${next.plan.title}, ${_count(next.seats, 'seat')}, from $_today',
            quote.today,
          ),
          ..._invoices,
        ];
      },
    );
  }

  Future<void> _changeCard() async {
    final unpaid = _unpaid;
    final confirmed = await _ask(
      title: 'Change card',
      content: [
        Text(
          unpaid == null
              ? 'The new card is used from the next charge on. Nothing is '
                    'charged today.'
              : 'The ${_money(unpaid.amount)} for February is charged to the '
                    'new card when you save it.',
        ),
        const _CardForm(),
      ],
      confirm: _ConfirmButton(
        unpaid == null
            ? 'Save card'
            : 'Save card and pay ${_money(unpaid.amount)}',
      ),
    );
    if (!confirmed) return;
    final last4 = _sampleCard.last4;
    _done(
      unpaid == null
          ? 'Your next charges go to the card ending in $last4. Nothing was '
                'charged today.'
          : 'The February invoice is paid. ${_money(unpaid.amount)} was '
                'charged to the card ending in $last4.',
      () {
        _card = _sampleCard;
        _retried = false;
        _invoices = [for (final invoice in _invoices) invoice.withPaid(true)];
      },
    );
  }

  Future<void> _retryCard() async {
    setState(() => _retrying = true);
    await _request();
    if (!mounted) return;
    setState(() {
      _retrying = false;
      _retried = true;
    });
  }

  Future<void> _cancelPlan() async {
    final _Subscription(:choice, :renews) = _subscription!;
    final name = choice.plan.title;
    final unpaid = _unpaid;
    final confirmed = await _ask(
      title: 'Cancel $name?',
      cancel: 'Keep $name',
      content: [
        Text(
          'Everything works as now until $renews, and you can resume the plan '
          'until then.',
        ),
        _Bullets(
          items: [
            'After $renews everyone can still open and download files, but '
                'not add or change them.',
            'Files are kept for 90 days after that, then deleted.',
            unpaid == null
                ? 'Nothing more is charged. What you have paid until $renews '
                      'is not refunded.'
                : 'The ${_money(unpaid.amount)} for February is still to be '
                      'paid. Nothing is charged after it.',
          ],
        ),
      ],
      confirm: const _ConfirmButton('Cancel plan'),
    );
    if (!confirmed) return;
    _done('$name ends on $renews. You can resume it until then.', () {
      _scheduled = null;
      _ending = true;
    });
  }

  void _resume() {
    final _Subscription(:choice, :renews) = _subscription!;
    _done(
      '${choice.plan.title} carries on. The next charge is '
      '${_money(choice.total)} on $renews.',
      () => _ending = false,
    );
  }

  void _undoScheduled() {
    final choice = _subscription!.choice;
    _done(
      'You stay on ${choice.plan.title} with ${_count(choice.seats, 'seat')}.',
      () => _scheduled = null,
    );
  }

  /// "Keep Team" also takes back a move to another plan that is waiting.
  void _keepPlan() {
    final choice = _subscription!.choice;
    final scheduled = _scheduled;
    if (scheduled != null &&
        (scheduled.plan != choice.plan ||
            scheduled.interval != choice.interval)) {
      _undoScheduled();
    } else {
      _compare(false);
    }
  }

  Future<void> _loadInvoices() async {
    setState(() => _invoicesStatus = _ListStatus.loading);
    await _request();
    if (mounted) setState(() => _invoicesStatus = _ListStatus.ready);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return PopScope(
      canPop: !_comparing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _compare(false);
      },
      child: Material(
        color: theme.colors.background,
        child: DefaultTextStyle(
          style: theme.resolvedTypography.body.copyWith(
            color: theme.colors.foreground,
          ),
          // The width of this area, not of the window: there may be a side
          // navigation beside it.
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsets.symmetric(
                  horizontal: width >= 1024
                      ? 32
                      : width >= 672
                      ? 24
                      : 16,
                  vertical: 24,
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 32,
                      children: _comparing
                          ? _plans(sideBySide: width >= 768)
                          : _overview(
                              sideBySide: width >= 768,
                              columns: width >= 672,
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _plans({required bool sideBySide}) => [
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        RefractionButton(
          variant: RefractionButtonVariant.outline,
          size: RefractionButtonSize.sm,
          onPressed: () => _compare(false),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(Icons.arrow_back, size: 16),
              Flexible(child: Text('Plan and billing')),
            ],
          ),
        ),
        RefractionPageHeader(
          title: Text(_subscription == null ? 'Choose a plan' : 'Change plan'),
          description: const Text(
            'You see what a change costs, and confirm it, before anything is '
            'charged.',
          ),
        ),
      ],
    ),
    _PlanChoice(
      current: _subscription?.choice,
      seats: _subscription?.choice.seats ?? _usage.members,
      sideBySide: sideBySide,
      onKeep: _keepPlan,
      onChoose: _choosePlan,
    ),
  ];

  List<Widget> _overview({required bool sideBySide, required bool columns}) {
    const header = RefractionPageHeader(
      title: Text('Plan and billing'),
      description: Text(
        'Harbour Street Architects. Amounts are in US dollars and include tax.',
      ),
    );
    if (widget.state == PlansAndBillingState.loading) {
      return [header, ..._loading(sideBySide: sideBySide, columns: columns)];
    }
    final subscription = _subscription;
    final unpaid = _unpaid;
    final waits = unpaid != null && !_ending;
    return [
      header,
      if (_notice case final notice?)
        Semantics(
          liveRegion: true,
          child: RefractionCallout(
            variant: RefractionCalloutVariant.success,
            description: notice,
          ),
        ),
      if (unpaid != null)
        _FailedPayment(
          amount: unpaid.amount,
          card: _card!,
          retried: _retried,
          retrying: _retrying,
          onChangeCard: _changeCard,
          onRetry: _retryCard,
        ),
      _Pair(
        sideBySide: sideBySide,
        first: _PlanCard(
          subscription: subscription,
          scheduled: _scheduled,
          ending: _ending,
          unpaid: unpaid != null,
          onChange: () => _compare(true),
          onResume: _resume,
          onUndo: _undoScheduled,
        ),
        second: _NextCharge(
          subscription: subscription,
          scheduled: _scheduled,
          ending: _ending,
          unpaid: unpaid,
          card: _card,
          onChangeCard: _changeCard,
        ),
      ),
      _Section(
        title: 'Usage',
        child: _Meters(
          columns: columns,
          children: [
            _Meter(
              label: 'Seats',
              used: _usage.members,
              limit: subscription?.choice.seats ?? _trialSeats,
              left: (left) => left == 0
                  ? 'All seats are taken'
                  : '${_count(left, 'seat')} free',
              child: subscription == null || _ending
                  ? null
                  : _WithReason(
                      reason: waits
                          ? 'You can change seats once the February invoice is '
                                'paid.'
                          : null,
                      child: RefractionButton(
                        variant: RefractionButtonVariant.outline,
                        size: RefractionButtonSize.sm,
                        onPressed: waits ? null : _changeSeats,
                        child: const Text('Change seats'),
                      ),
                    ),
            ),
            _Meter(
              label: 'Storage',
              used: _usage.storage,
              limit: (subscription?.choice.plan ?? _Plan.team).storage,
              format: _storage,
              left: (left) => '${_storage(left)} left',
              warn: true,
            ),
            _Meter(
              label: 'Active projects',
              used: _usage.projects,
              limit: (subscription?.choice.plan ?? _Plan.team).projects,
              left: (left) => '${_count(left, 'project')} left',
              warn: true,
            ),
          ],
        ),
      ),
      _Invoices(
        invoices: _invoices,
        status: _invoicesStatus,
        columns: columns,
        onRetry: _loadInvoices,
      ),
      if (subscription != null && !_ending)
        _CancelSection(
          subscription: subscription,
          sideBySide: columns,
          onCancel: _cancelPlan,
        ),
    ];
  }

  /// The headings and the shapes of what is coming, so that little moves when
  /// it arrives.
  List<Widget> _loading({required bool sideBySide, required bool columns}) => [
    Semantics(
      liveRegion: true,
      label: 'Loading your plan and invoices',
      child: _Pair(
        sideBySide: sideBySide,
        first: const _AmountCard(
          label: 'Current plan',
          amount: _Bone(width: 96, height: 28),
          text: _Bone(width: 240),
          bottom: _Bone(width: 120, height: 40),
        ),
        second: const _AmountCard(
          label: 'Next charge',
          amount: _Bone(width: 96, height: 28),
          text: _Bone(width: 200),
          bottom: _Bone(height: 40),
        ),
      ),
    ),
    _Section(
      title: 'Usage',
      child: _Meters(
        columns: columns,
        children: [
          for (final label in ['Seats', 'Storage', 'Active projects'])
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                _Heading(label, level: 3),
                const _Bone(height: 6),
                const _Bone(width: 96),
              ],
            ),
        ],
      ),
    ),
    _Invoices(
      invoices: const [],
      status: _ListStatus.loading,
      columns: columns,
      onRetry: _loadInvoices,
    ),
  ];
}

// ---------------------------------------------------------------------------
// Overview
// ---------------------------------------------------------------------------

class _FailedPayment extends StatelessWidget {
  const _FailedPayment({
    required this.amount,
    required this.card,
    required this.retried,
    required this.retrying,
    required this.onChangeCard,
    required this.onRetry,
  });

  final int amount;
  final _PaymentCard card;
  final bool retried;
  final bool retrying;
  final VoidCallback onChangeCard;
  final VoidCallback onRetry;

  String get _declined => retried
      ? 'The bank declined the card ending in ${card.last4} again. Use another '
            'card, or ask your bank why.'
      : 'The bank declined the card ending in ${card.last4} for '
            '${_money(amount)}. We try it again on 18 February 2027.';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Semantics(
        liveRegion: true,
        child: RefractionAlert(
          variant: RefractionAlertVariant.destructive,
          title: 'Your February payment did not go through',
          description:
              '$_declined If the invoice is still unpaid on 22 February 2027, '
              'the workspace becomes read-only. Nothing is deleted.',
        ),
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          RefractionButton(
            onPressed: retrying ? null : onChangeCard,
            child: const Text('Change card'),
          ),
          RefractionButton(
            variant: RefractionButtonVariant.outline,
            isLoading: retrying,
            onPressed: onRetry,
            child: const Text('Try this card again'),
          ),
        ],
      ),
    ],
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.subscription,
    required this.scheduled,
    required this.ending,
    required this.unpaid,
    required this.onChange,
    required this.onResume,
    required this.onUndo,
  });

  final _Subscription? subscription;
  final _Choice? scheduled;
  final bool ending;
  final bool unpaid;
  final VoidCallback onChange;
  final VoidCallback onResume;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final subscription = this.subscription;
    final scheduled = this.scheduled;
    final choice = subscription?.choice;
    final text = subscription == null || choice == null
        ? 'Free until 28 February 2027. After that the workspace is read-only '
              'until you choose a plan. You are not charged unless you do.'
        : ending
        ? 'Ends on ${subscription.renews}. You can resume it until then.'
        : '${_count(choice.seats, 'seat')} at ${_price(choice.perSeat)} a '
              '${choice.interval.noun}. Renews on ${subscription.renews}.';
    // With an unpaid invoice the main action is in the message at the top.
    final variant = unpaid
        ? RefractionButtonVariant.outline
        : RefractionButtonVariant.primary;
    return _AmountCard(
      label: 'Current plan',
      amount: Text(choice?.plan.title ?? 'Team trial'),
      text: Text(text),
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (subscription != null && scheduled != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: context.refractionColors.muted,
                borderRadius: BorderRadius.circular(
                  context.refractionTheme.radiusMd,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    'Changes to ${scheduled.plan.title} with '
                    '${_count(scheduled.seats, 'seat')}, billed '
                    '${scheduled.interval.adverb}, on ${subscription.renews}.',
                  ),
                  RefractionButton(
                    variant: RefractionButtonVariant.outline,
                    size: RefractionButtonSize.sm,
                    onPressed: onUndo,
                    child: const Text('Undo this change'),
                  ),
                ],
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ending
                ? RefractionButton(
                    variant: variant,
                    onPressed: onResume,
                    child: const Text('Resume plan'),
                  )
                : _WithReason(
                    reason: unpaid
                        ? 'You can change plan once the February invoice is '
                              'paid.'
                        : null,
                    child: RefractionButton(
                      variant: variant,
                      onPressed: unpaid ? null : onChange,
                      child: Text(
                        subscription == null ? 'Choose a plan' : 'Change plan',
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _NextCharge extends StatelessWidget {
  const _NextCharge({
    required this.subscription,
    required this.scheduled,
    required this.ending,
    required this.unpaid,
    required this.card,
    required this.onChangeCard,
  });

  final _Subscription? subscription;
  final _Choice? scheduled;
  final bool ending;
  final _Invoice? unpaid;
  final _PaymentCard? card;
  final VoidCallback onChangeCard;

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionColors;
    final subscription = this.subscription;
    final next = ending ? null : scheduled ?? subscription?.choice;
    final amount = unpaid?.amount ?? next?.total;
    final text = switch ((unpaid, subscription, next)) {
      (_, null, _) => 'The trial needs no card.',
      (null, _, null) => 'Your plan ends and is not renewed.',
      (null, final subscription?, final next?) =>
        'On ${subscription.renews}, for ${_count(next.seats, 'seat')} on '
            '${next.plan.title}.',
      (_, _, null) =>
        'On 18 February 2027, for the February invoice. Nothing after that.',
      (_, final subscription?, final next?) =>
        'On 18 February 2027, for the February invoice. Then '
            '${_money(next.total)} on ${subscription.renews}.',
    };
    return _AmountCard(
      label: 'Next charge',
      amount: Text(amount == null ? 'Nothing due' : _money(amount)),
      text: Text(text),
      bottom: card == null
          ? null
          : Container(
              padding: const EdgeInsets.only(top: 16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.borderSubtle)),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 12,
                children: [
                  Text.rich(
                    TextSpan(
                      text: 'Card ending in ${card!.last4}\n',
                      children: [
                        TextSpan(
                          text: 'Expires ${card!.expires}',
                          style: TextStyle(color: colors.mutedForeground),
                        ),
                      ],
                    ),
                  ),
                  // With an unpaid invoice this is the main action, in the
                  // message at the top.
                  if (unpaid == null)
                    RefractionButton(
                      variant: RefractionButtonVariant.outline,
                      size: RefractionButtonSize.sm,
                      onPressed: onChangeCard,
                      child: const Text('Change card'),
                    ),
                ],
              ),
            ),
    );
  }
}

/// A card that answers one question: what it is, the answer, and what to know.
class _AmountCard extends StatelessWidget {
  const _AmountCard({
    required this.label,
    required this.amount,
    required this.text,
    this.bottom,
  });

  final String label;
  final Widget amount;
  final Widget text;

  /// Stands at the bottom, also when the card beside this one is higher.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionColors;
    final type = context.refractionTheme.resolvedTypography;
    return RefractionCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              _Heading(label, level: 2, small: true),
              DefaultTextStyle.merge(style: type.headline, child: amount),
              DefaultTextStyle.merge(
                style: TextStyle(color: colors.mutedForeground),
                child: text,
              ),
            ],
          ),
          if (bottom != null)
            Padding(padding: const EdgeInsets.only(top: 20), child: bottom),
        ],
      ),
    );
  }
}

class _Meters extends StatelessWidget {
  const _Meters({required this.columns, required this.children});

  final bool columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => RefractionCard(
    padding: const EdgeInsets.all(24),
    child: columns
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 32,
            children: [for (final child in children) Expanded(child: child)],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 32,
            children: children,
          ),
  );
}

class _Meter extends StatelessWidget {
  const _Meter({
    required this.label,
    required this.used,
    required this.limit,
    required this.left,
    this.format = _plain,
    this.warn = false,
    this.child,
  });

  final String label;
  final int used;

  /// Null is no limit.
  final int? limit;

  /// Says how much is left.
  final String Function(int left) left;
  final String Function(int amount) format;

  /// Says so from four fifths of the limit on.
  final bool warn;
  final Widget? child;

  static String _plain(int amount) => '$amount';

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionColors;
    final limit = this.limit;
    final near = warn && limit != null && used >= limit * 0.8;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            _Heading(label, level: 3),
            Text(
              limit == null
                  ? format(used)
                  : '${format(used)} of ${format(limit)}',
            ),
          ],
        ),
        if (limit != null)
          // The text above says the same.
          ExcludeSemantics(
            child: RefractionProgressDisplay(
              value: used / limit,
              max: 1,
              color: near ? colors.warning : null,
              style: const RefractionProgressDisplayStyle(height: 6),
            ),
          ),
        Text(
          limit == null
              ? 'No limit on Business'
              : near
              ? 'Nearly full: ${left(limit - used)}'
              : left(limit - used),
          style: TextStyle(
            color: near ? colors.warningText : colors.mutedForeground,
          ),
        ),
        if (child != null)
          Align(alignment: AlignmentDirectional.centerStart, child: child),
      ],
    );
  }
}

class _Invoices extends StatelessWidget {
  const _Invoices({
    required this.invoices,
    required this.status,
    required this.columns,
    required this.onRetry,
  });

  final List<_Invoice> invoices;
  final _ListStatus status;

  /// A phone has no room for every column. What two of them say is under the
  /// date and the amount there.
  final bool columns;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => _Section(
    title: 'Invoices',
    description: 'We email each one to $_billingEmail.',
    child: switch (status) {
      _ListStatus.failed => Semantics(
        liveRegion: true,
        child: RefractionEmptyState(
          bordered: true,
          tone: RefractionEmptyStateTone.danger,
          icon: const Icon(Icons.error_outline),
          title: const Text('Invoices could not be loaded'),
          description: const Text(
            'Check your connection and try again. Your plan and your payments '
            'are not affected.',
          ),
          actions: [
            RefractionButton(
              variant: RefractionButtonVariant.outline,
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
      _ListStatus.ready when invoices.isEmpty => const RefractionEmptyState(
        bordered: true,
        icon: Icon(Icons.receipt_long_outlined),
        title: Text('No invoices yet'),
        description: Text('Each payment gets one, and you can open it here.'),
      ),
      _ => RefractionCard(child: _table(context)),
    },
  );

  Widget _table(BuildContext context) {
    final muted = TextStyle(color: context.refractionColors.mutedForeground);
    return RefractionTable(
      semanticLabel: 'Invoices',
      fixed: true,
      columns: [
        const RefractionTableColumn(label: 'Date', width: FlexColumnWidth(3)),
        if (columns)
          const RefractionTableColumn(label: 'For', width: FlexColumnWidth(4)),
        const RefractionTableColumn(
          label: 'Amount',
          align: RefractionTableAlign.end,
          numeric: true,
          width: FixedColumnWidth(116),
        ),
        if (columns)
          const RefractionTableColumn(
            label: 'Status',
            width: FixedColumnWidth(116),
          ),
        const RefractionTableColumn(
          label: 'Open',
          header: SizedBox.shrink(),
          align: RefractionTableAlign.end,
          width: FixedColumnWidth(68),
        ),
      ],
      rows: [
        if (status == _ListStatus.loading)
          for (var row = 0; row < 6; row++)
            RefractionTableRow(
              cells: [
                const SizedBox(height: 44, child: Center(child: _Bone())),
                if (columns) const _Bone(),
                const _Bone(width: 56),
                if (columns) const _Bone(width: 48),
                const SizedBox.shrink(),
              ],
            )
        else
          for (final invoice in invoices)
            RefractionTableRow(
              key: ValueKey(invoice.number),
              cells: [
                Text.rich(
                  TextSpan(
                    text: invoice.date,
                    children: [
                      TextSpan(
                        text:
                            '\n${invoice.id}'
                            '${columns ? '' : '\n${invoice.about}'}',
                        style: muted,
                      ),
                    ],
                  ),
                ),
                if (columns) Text(invoice.about),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 4,
                  children: [
                    Text(_money(invoice.amount)),
                    if (!columns) _InvoiceStatus(invoice),
                  ],
                ),
                if (columns) _InvoiceStatus(invoice),
                RefractionIconButton(
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: 'Open ${invoice.id}',
                  onPressed: () => _open(context, invoice),
                ),
              ],
            ),
      ],
    );
  }

  /// Open the PDF from your server here, or hand it to the system to share.
  void _open(BuildContext context, _Invoice invoice) {
    RefractionDialog.show<void>(
      context: context,
      title: Text('Invoice ${invoice.id}'),
      content: SingleChildScrollView(
        child: _Facts([
          (label: 'Date', value: invoice.date, note: null),
          (label: 'For', value: invoice.about, note: null),
          (
            label: 'Amount',
            value: _money(invoice.amount),
            note: 'Tax included',
          ),
          (
            label: 'Status',
            value: invoice.paid ? 'Paid' : 'Unpaid',
            note: null,
          ),
        ]),
      ),
    );
  }
}

class _InvoiceStatus extends StatelessWidget {
  const _InvoiceStatus(this.invoice);

  final _Invoice invoice;

  @override
  Widget build(BuildContext context) => RefractionBadge(
    variant: invoice.paid
        ? RefractionBadgeVariant.secondary
        : RefractionBadgeVariant.destructive,
    child: Text(invoice.paid ? 'Paid' : 'Unpaid'),
  );
}

class _CancelSection extends StatelessWidget {
  const _CancelSection({
    required this.subscription,
    required this.sideBySide,
    required this.onCancel,
  });

  final _Subscription subscription;
  final bool sideBySide;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        const _Heading('Cancel plan', level: 2),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            '${subscription.choice.plan.title} stays on until '
            '${subscription.renews}. After that the workspace is read-only, '
            'and your files are kept for 90 days.',
            style: TextStyle(color: context.refractionColors.mutedForeground),
          ),
        ),
      ],
    );
    final button = RefractionButton(
      variant: RefractionButtonVariant.outline,
      onPressed: onCancel,
      child: const Text('Cancel plan'),
    );
    return Container(
      padding: const EdgeInsets.only(top: 32),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: context.refractionColors.borderSubtle),
        ),
      ),
      child: sideBySide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 32,
              children: [
                Expanded(child: text),
                button,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [text, button],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Comparing plans
// ---------------------------------------------------------------------------

class _PlanChoice extends StatefulWidget {
  const _PlanChoice({
    required this.current,
    required this.seats,
    required this.sideBySide,
    required this.onKeep,
    required this.onChoose,
  });

  /// Null in a trial.
  final _Choice? current;
  final int seats;
  final bool sideBySide;
  final VoidCallback onKeep;
  final ValueChanged<_Choice> onChoose;

  @override
  State<_PlanChoice> createState() => _PlanChoiceState();
}

class _PlanChoiceState extends State<_PlanChoice> {
  late _Interval _interval = widget.current?.interval ?? _Interval.month;

  Widget _card(_Plan plan) {
    final current = widget.current;
    final choice = _Choice(plan, _interval, widget.seats);
    final mine = current?.plan == plan;
    final same = mine && current?.interval == _interval;
    return RefractionPricingCard(
      name: plan.title,
      badge: mine ? 'Your plan' : null,
      featured: mine,
      price: _price(choice.perSeat),
      period: 'per seat a ${_interval.noun}',
      description:
          '${_money(choice.total)} a ${_interval.noun} for your '
          '${_count(choice.seats, 'seat')}',
      features: plan.features,
      ctaVariant: RefractionPricingCtaVariant.outline,
      cta: current == null
          ? 'Choose ${plan.title}'
          : same
          ? 'Keep ${plan.title}'
          : mine
          ? 'Switch to ${_interval.adverb}'
          : 'Switch to ${plan.title}',
      onCtaPressed: same ? widget.onKeep : () => widget.onChoose(choice),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            Semantics(
              label: 'Billing period',
              container: true,
              explicitChildNodes: true,
              child: RefractionSegmentedControl<_Interval>(
                value: _interval,
                onChanged: (value) => setState(() => _interval = value),
                items: const [
                  RefractionSegmentedControlItem(
                    value: _Interval.month,
                    label: 'Monthly',
                  ),
                  RefractionSegmentedControlItem(
                    value: _Interval.year,
                    label: 'Yearly',
                  ),
                ],
              ),
            ),
            Text(
              'A year costs as much as 10 months.',
              style: TextStyle(color: context.refractionColors.mutedForeground),
            ),
          ],
        ),
        if (widget.sideBySide)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                for (final plan in _Plan.values) Expanded(child: _card(plan)),
              ],
            ),
          )
        else
          for (final plan in _Plan.values) _card(plan),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// In the dialogs
// ---------------------------------------------------------------------------

/// Sends the request, then closes the dialog with `true`. The dialog stays
/// open until the server has answered.
class _ConfirmButton extends StatefulWidget {
  const _ConfirmButton(this.label);

  final String label;

  @override
  State<_ConfirmButton> createState() => _ConfirmButtonState();
}

class _ConfirmButtonState extends State<_ConfirmButton> {
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    await _request();
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: RefractionButton(
      isLoading: _busy,
      onPressed: _confirm,
      child: Text(widget.label),
    ),
  );
}

class _SeatsField extends StatelessWidget {
  const _SeatsField({
    required this.controller,
    required this.focusNode,
    required this.lowest,
    required this.problem,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final int lowest;
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final seats = int.tryParse(controller.text);
    return RefractionField(
      label: 'Seats',
      hint: problem ?? '${_count(lowest, 'member')} use one now.',
      style: problem == null
          ? null
          : RefractionFieldStyle(
              hintStyle: TextStyle(
                color: context.refractionColors.destructiveText,
              ),
            ),
      child: Row(
        spacing: 8,
        children: [
          RefractionIconButton(
            variant: RefractionButtonVariant.outline,
            icon: const Icon(Icons.remove),
            label: 'One seat fewer',
            showTooltip: false,
            onPressed: seats == null || seats <= lowest
                ? null
                : () => controller.text = '${seats - 1}',
          ),
          SizedBox(
            width: 96,
            child: RefractionInput(
              controller: controller,
              focusNode: focusNode,
              validationState: problem == null
                  ? null
                  : RefractionInputValidationState.invalid,
            ),
          ),
          RefractionIconButton(
            variant: RefractionButtonVariant.outline,
            icon: const Icon(Icons.add),
            label: 'One seat more',
            showTooltip: false,
            onPressed: seats == null || seats >= _maxSeats
                ? null
                : () => controller.text = '${seats + 1}',
          ),
        ],
      ),
    );
  }
}

/// Today, from when on, and with what: the three things to know before saying
/// yes.
class _CostSummary extends StatelessWidget {
  const _CostSummary({
    required this.quote,
    required this.interval,
    required this.card,
  });

  final _Quote quote;
  final _Interval interval;
  final _PaymentCard? card;

  @override
  Widget build(BuildContext context) => _Facts([
    (label: 'Today', value: _money(quote.today), note: quote.why),
    (
      label: 'From ${quote.from}',
      value: '${_money(quote.total)} a ${interval.noun}',
      note: null,
    ),
    if (card != null)
      (label: 'Paid with', value: 'Card ending in ${card!.last4}', note: null),
  ]);
}

class _Facts extends StatelessWidget {
  const _Facts(this.facts);

  final List<({String label, String value, String? note})> facts;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final line = BorderSide(color: theme.colors.borderSubtle);
    return Container(
      decoration: BoxDecoration(
        border: Border.fromBorderSide(line),
        borderRadius: BorderRadius.circular(theme.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, fact) in facts.indexed)
            MergeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: index == 0
                    ? null
                    : BoxDecoration(border: Border(top: line)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 2,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 16,
                      children: [
                        Text(fact.label),
                        Text(
                          fact.value,
                          style: TextStyle(
                            color: theme.colors.foreground,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (fact.note case final note?) Text(note),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets({this.title, required this.items});

  final String? title;
  final List<String> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      if (title case final title?) _Heading(title, level: 3),
      for (final item in items)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            const ExcludeSemantics(child: Text('•')),
            Expanded(child: Text(item)),
          ],
        ),
    ],
  );
}

class _Replaces extends StatelessWidget {
  const _Replaces(this.scheduled);

  final _Choice scheduled;

  @override
  Widget build(BuildContext context) => Text(
    'This replaces the change to ${scheduled.plan.title} with '
    '${_count(scheduled.seats, 'seat')} that you planned.',
  );
}

/// The payment provider's own card form goes here: no card number reaches your
/// app.
class _CardForm extends StatelessWidget {
  const _CardForm();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colors.muted,
        borderRadius: BorderRadius.circular(theme.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          const _Heading('Card form of your payment provider', level: 3),
          Text(
            'This is a sample, so there is nothing to type. It uses a test '
            'card ending in ${_sampleCard.last4}.',
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small parts
// ---------------------------------------------------------------------------

class _Section extends StatelessWidget {
  const _Section({required this.title, this.description, required this.child});

  final String title;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          _Heading(title, level: 2),
          if (description case final description?)
            Text(
              description,
              style: TextStyle(color: context.refractionColors.mutedForeground),
            ),
        ],
      ),
      child,
    ],
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {required this.level, this.small = false});

  final String text;
  final int level;

  /// The label of a card, whose large text is the answer below it.
  final bool small;

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionColors;
    final type = context.refractionTheme.resolvedTypography;
    return Semantics(
      header: true,
      headingLevel: level,
      child: Text(
        text,
        style: small
            ? type.label.copyWith(color: colors.mutedForeground)
            : (level == 2 ? type.title : type.label).copyWith(
                color: colors.foreground,
              ),
      ),
    );
  }
}

/// Two cards, 3 to 2 in width and equally high, or one above the other.
class _Pair extends StatelessWidget {
  const _Pair({
    required this.sideBySide,
    required this.first,
    required this.second,
  });

  final bool sideBySide;
  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => sideBySide
      ? IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              Expanded(flex: 3, child: first),
              Expanded(flex: 2, child: second),
            ],
          ),
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [first, second],
        );
}

/// A control with the reason why it cannot be used now.
class _WithReason extends StatelessWidget {
  const _WithReason({required this.reason, required this.child});

  final String? reason;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      child,
      if (reason case final reason?)
        Text(
          reason,
          style: TextStyle(color: context.refractionColors.mutedForeground),
        ),
    ],
  );
}

/// The shape of a line of text, or of a button, that is still loading.
class _Bone extends StatelessWidget {
  const _Bone({this.width, this.height = 16});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) =>
      RefractionSkeleton(width: width, height: height);
}

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the screen has to show.
enum DashboardLayoutState {
  /// All figures are there.
  ready,

  /// The figures are on their way.
  loading,

  /// Nothing has been sold yet, ever.
  empty,

  /// Sales did not load; everything else did.
  error,
}

/// An overview of a small shop: is it going well, and what needs me now?
class DashboardLayout extends StatefulWidget {
  /// What the screen has to show.
  final DashboardLayoutState state;

  /// Called with the address of the page a person wants to open.
  final ValueChanged<String>? onOpen;

  /// Creates the screen.
  const DashboardLayout({
    super.key,
    this.state = DashboardLayoutState.ready,
    this.onOpen,
  });

  @override
  State<DashboardLayout> createState() => _DashboardLayoutState();
}

class _DashboardLayoutState extends State<DashboardLayout> {
  _Period _period = _periods[1];
  late bool _salesFailed = widget.state == DashboardLayoutState.error;

  @override
  void didUpdateWidget(DashboardLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state) {
      _salesFailed = widget.state == DashboardLayoutState.error;
    }
  }

  void _open(String address) => widget.onOpen?.call(address);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Scaffold(
      backgroundColor: theme.colors.background,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final phone = constraints.maxWidth < 768;
            return RefractionAppShell(
              leftSidebarWidth: 224,
              leftSidebar: phone
                  ? null
                  : RefractionSidebar(
                      currentPath: '/overview',
                      onNavigate: _open,
                      sections: [
                        SidebarSection(
                          title: 'Juniper Lane',
                          items: [
                            for (final (label, href, icon) in _areas)
                              SidebarItem(
                                label: label,
                                href: href,
                                icon: Icon(icon),
                              ),
                          ],
                        ),
                      ],
                    ),
              footer: phone
                  ? RefractionBottomNav(
                      currentPath: '/overview',
                      onNavigate: _open,
                      tabs: [
                        for (final (label, href, icon) in _areas)
                          NavTab(label: label, href: href, icon: Icon(icon)),
                      ],
                    )
                  : null,
              content: SingleChildScrollView(
                padding: EdgeInsets.all(phone ? 16 : 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1088),
                    child: LayoutBuilder(
                      builder: (context, constraints) =>
                          _page(constraints.maxWidth, phone: phone),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _page(double width, {required bool phone}) {
    if (widget.state == DashboardLayoutState.empty) return _noOrdersYet();

    final loading = widget.state == DashboardLayoutState.loading;
    final attention = _attention(loading: loading);
    final chart = _chart(loading: loading);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        RefractionPageHeader(
          title: const Text('Overview'),
          description: Semantics(
            liveRegion: true,
            child: Text(
              '${_period.range}, compared with ${_period.rangeBefore}. '
              'Whole days only, updated today at 06:00.',
            ),
          ),
          actions: [
            RefractionSegmentedControl<_Period>(
              value: _period,
              // In a product the period belongs in the route, so that a link
              // or a restart keeps it.
              onChanged: (period) => setState(() => _period = period),
              items: [
                for (final period in _periods)
                  RefractionSegmentedControlItem(
                    value: period,
                    label: period.name,
                  ),
              ],
            ),
          ],
        ),
        _keyNumbers(columns: width < 640 ? 2 : 4, loading: loading),
        if (width >= 960)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 24,
            children: [
              Expanded(flex: 2, child: chart),
              Expanded(child: attention),
            ],
          )
        else ...[
          // What needs a person comes before the chart on a phone.
          attention,
          chart,
        ],
        _latestOrders(loading: loading),
      ],
    );
  }

  Widget _keyNumbers({required int columns, required bool loading}) {
    final figures = _figuresOf(_period);
    return Column(
      spacing: 12,
      children: [
        for (var start = 0; start < figures.length; start += columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                for (final figure in figures.skip(start).take(columns))
                  Expanded(
                    child: _KeyNumber(
                      figure: figure,
                      loading: loading,
                      missing: _salesFailed && figure.needsSales,
                      onPressed: () => _open(figure.href),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _attention({required bool loading}) => _Panel(
    title: 'Needs attention',
    description: const RefractionCardDescription(
      'Open now, whatever the period.',
    ),
    child: loading
        ? const _LoadingRows(4)
        : _Rows(
            label: 'Needs attention',
            children: [
              for (final (title, consequence, href) in _needsAttention)
                RefractionActionListItem(
                  title: Text(title),
                  description: Text(consequence),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onPressed: () => _open(href),
                ),
            ],
          ),
  );

  Widget _chart({required bool loading}) {
    final colors = context.refractionColors;
    return _Panel(
      title: 'Net sales by ${_period.step}',
      description: loading
          ? const RefractionSkeleton(shape: SkeletonShape.text, width: 240)
          : _salesFailed
          ? null
          : RefractionCardDescription(_chartSentence(_period)),
      action: 'Sales report',
      onAction: () => _open('/sales?period=${_period.id}'),
      child: RefractionCardContent(
        child: loading
            ? const RefractionSkeleton(height: 310)
            : _salesFailed
            ? RefractionEmptyState(
                tone: RefractionEmptyStateTone.danger,
                icon: const Icon(Icons.warning_amber),
                title: const Text('Sales could not be loaded'),
                description: const Text(
                  'Everything else on this page is up to date.',
                ),
                actions: [
                  RefractionButton(
                    variant: RefractionButtonVariant.outline,
                    onPressed: () => setState(() => _salesFailed = false),
                    child: const Text('Try again'),
                  ),
                ],
              )
            : RefractionSeriesLineChart(
                height: 280,
                semanticLabel:
                    'Net sales by ${_period.step}, ${_period.range} and '
                    '${_period.rangeBefore}',
                labels: _period.labels,
                formatValue: _pounds,
                series: [
                  RefractionLineSeries(
                    name: _period.range,
                    data: _period.sales,
                  ),
                  RefractionLineSeries(
                    name: _period.rangeBefore,
                    data: _period.salesBefore,
                    color: colors.mutedForeground,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _latestOrders({required bool loading}) => _Panel(
    title: 'Latest orders',
    action: 'See all ${_grouped(_period.orders)} orders',
    onAction: () => _open('/orders?period=${_period.id}'),
    child: loading
        ? const _LoadingRows(5)
        : _Rows(
            label: 'Latest orders',
            children: [
              for (final order in _orders)
                RefractionActionListItem(
                  title: Text(order.customer),
                  description: Text('Order ${order.id}, ${order.placed}'),
                  trailing: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 4,
                    children: [
                      Text(
                        _poundsAndPence(order.total),
                        style: context.refractionTheme.resolvedTypography.body
                            .copyWith(
                              color: context.refractionColors.foreground,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                      RefractionStatusBadge(
                        label: order.status,
                        variant: RefractionBadgeVariant.secondary,
                        dotColor: order.status == 'Refund asked'
                            ? context.refractionColors.warningText
                            : null,
                      ),
                    ],
                  ),
                  onPressed: () => _open('/orders/${order.id}'),
                ),
            ],
          ),
  );

  /// Before the first order there is nothing to compare: one step forward, not
  /// a page of zeros.
  Widget _noOrdersYet() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 24,
    children: [
      const RefractionPageHeader(title: Text('Overview')),
      RefractionEmptyState(
        bordered: true,
        icon: const Icon(Icons.shopping_bag_outlined),
        title: const Text('No orders yet'),
        description: const Text(
          'Sales, orders and anything that needs you show here from the first '
          'order on. To get one, the shop needs something to sell.',
        ),
        actions: [
          RefractionButton(
            onPressed: () => _open('/products/new'),
            child: const Text('Add a product'),
          ),
        ],
      ),
    ],
  );
}

/// One figure, how far it moved, and the way to the page that explains it.
class _KeyNumber extends StatelessWidget {
  final _Figure figure;
  final bool loading;
  final bool missing;
  final VoidCallback onPressed;

  const _KeyNumber({
    required this.figure,
    required this.loading,
    required this.missing,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final caption = type.caption.copyWith(color: colors.mutedForeground);

    return RefractionCard(
      child: MergeSemantics(
        child: Semantics(
          link: true,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(theme.radiusLg),
              focusColor: colors.accent,
              hoverColor: colors.muted,
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      figure.label,
                      style: type.body.copyWith(color: colors.mutedForeground),
                    ),
                    if (loading) ...const [
                      RefractionSkeleton(width: 88, height: 30),
                      RefractionSkeleton(shape: SkeletonShape.text, width: 112),
                    ] else ...[
                      Text(
                        missing ? '–' : figure.format(figure.now),
                        style: type.headline.copyWith(
                          color: colors.cardForeground,
                          fontSize: 24,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (missing)
                        Text('Could not be loaded', style: caption)
                      else
                        Text.rich(_change(colors), style: caption),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// How far the figure moved, in words. Under 30 of something a percentage
  /// exaggerates, so it says how many.
  TextSpan _change(RefractionColors colors) {
    final _Figure(:now, :before, :counted, :moreIsBetter) = figure;
    final few = counted && before < 30;
    final amount = few
        ? (now - before).round()
        : ((now - before) / before * 100).round();
    if (amount == 0) return const TextSpan(text: 'Same as before');
    final up = amount > 0;
    return TextSpan(
      children: [
        TextSpan(
          text: '${up ? 'Up' : 'Down'} ${amount.abs()}${few ? '' : '%'}',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: up == moreIsBetter
                ? colors.successText
                : colors.destructiveText,
          ),
        ),
        TextSpan(text: ' from ${figure.format(before)}'),
      ],
    );
  }
}

/// A card with a heading, a sentence and the way to the full page.
class _Panel extends StatelessWidget {
  final String title;
  final Widget? description;
  final String? action;
  final VoidCallback? onAction;
  final Widget child;

  const _Panel({
    required this.title,
    required this.child,
    this.description,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) => RefractionCard(
    style: const RefractionCardStyle(titleStyle: TextStyle(fontSize: 16)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RefractionCardHeader(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                children: [
                  RefractionCardTitle(title),
                  if (action case final action?)
                    IntrinsicWidth(
                      child: RefractionButton(
                        variant: RefractionButtonVariant.link,
                        size: RefractionButtonSize.sm,
                        style: const RefractionButtonStyle(
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: onAction,
                        child: Text(action),
                      ),
                    ),
                ],
              ),
              if (description case final description?)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: description,
                ),
            ],
          ),
        ),
        child,
      ],
    ),
  );
}

/// Rows from edge to edge of a [_Panel], their text in line with its heading.
class _Rows extends StatelessWidget {
  final String label;
  final List<Widget> children;

  const _Rows({required this.label, required this.children});

  @override
  Widget build(BuildContext context) => RefractionActionList(
    semanticLabel: label,
    style: RefractionActionListStyle(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(context.refractionTheme.radiusLg),
      ),
    ),
    children: children,
  );
}

/// Rows that are still loading, about as high as the ones to come.
class _LoadingRows extends StatelessWidget {
  final int count;

  const _LoadingRows(this.count);

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < count; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  RefractionSkeleton(shape: SkeletonShape.text, width: 128),
                  RefractionSkeleton(shape: SkeletonShape.text, width: 192),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- Sample data

class _Period {
  final String id;
  final String name;
  final String range;

  /// The period before it: as long, and starting on the same weekday.
  final String rangeBefore;
  final String step;
  final List<String> labels;
  final List<double> sales;
  final List<double> salesBefore;
  final int orders;
  final int ordersBefore;
  final int returns;
  final int returnsBefore;

  const _Period({
    required this.id,
    required this.name,
    required this.range,
    required this.rangeBefore,
    required this.step,
    required this.labels,
    required this.sales,
    required this.salesBefore,
    required this.orders,
    required this.ordersBefore,
    required this.returns,
    required this.returnsBefore,
  });
}

const List<double> _sales = [
  ...[720, 767, 1168, 1069, 720, 680, 770],
  ...[812, 787, 1126, 995, 715, 651, 724],
  ...[814, 821, 1219, 1059, 660, 656, 753],
  ...[873, 931, 1380, 1212, 770, 776, 858],
];
const List<double> _salesBefore = [
  ...[710, 736, 1041, 1016, 640, 596, 708],
  ...[775, 736, 1160, 934, 616, 665, 646],
  ...[695, 712, 975, 981, 674, 630, 704],
  ...[685, 815, 1087, 945, 697, 581, 738],
];

final _periods = [
  _Period(
    id: '7d',
    name: '7 days',
    range: '18 to 24 June',
    rangeBefore: '11 to 17 June',
    step: 'day',
    labels: const [
      ...['Thu 18', 'Fri 19', 'Sat 20', 'Sun 21'],
      ...['Mon 22', 'Tue 23', 'Wed 24'],
    ],
    sales: _sales.sublist(21),
    salesBefore: _sales.sublist(14, 21),
    orders: 131,
    ordersBefore: 114,
    returns: 9,
    returnsBefore: 5,
  ),
  _Period(
    id: '4w',
    name: '4 weeks',
    range: '28 May to 24 June',
    rangeBefore: '30 April to 27 May',
    step: 'day',
    labels: [
      for (var day = 28; day <= 31; day++) '$day May',
      for (var day = 1; day <= 24; day++) '$day June',
    ],
    sales: _sales,
    salesBefore: _salesBefore,
    orders: 474,
    ordersBefore: 436,
    returns: 26,
    returnsBefore: 21,
  ),
  const _Period(
    id: '12w',
    name: '12 weeks',
    range: '2 April to 24 June',
    rangeBefore: '8 January to 1 April',
    step: 'week',
    labels: [
      ...['2 April', '9 April', '16 April', '23 April', '30 April', '7 May'],
      ...['14 May', '21 May', '28 May', '4 June', '11 June', '18 June'],
    ],
    sales: [
      ...[4712, 4988, 5120, 5236, 5447, 5532],
      ...[5371, 5548, 5894, 5810, 5982, 6800],
    ],
    salesBefore: [
      ...[4120, 4035, 4210, 4388, 5012, 5240],
      ...[4390, 4415, 4530, 4682, 4905, 4876],
    ],
    orders: 1291,
    ordersBefore: 1094,
    returns: 63,
    returnsBefore: 58,
  ),
];

/// What needs a person now, the costliest to leave first.
const _needsAttention = [
  (
    '3 orders are past their dispatch date',
    'The oldest was promised for 22 June.',
    '/orders?show=late',
  ),
  (
    'The June payout is on hold',
    'Confirm the new bank account by 30 June.',
    '/payouts',
  ),
  (
    'A refund of £64 waits for your approval',
    'Order 4796, asked for on 23 June.',
    '/orders/4796',
  ),
  (
    'The olive serving bowl is out of stock',
    '14 were sold in the 7 days before.',
    '/products/olive-serving-bowl',
  ),
];

const _orders = [
  (
    id: 4821,
    customer: 'Amara Diallo',
    placed: '24 June, 21:14',
    status: 'Paid',
    total: 86.0,
  ),
  (
    id: 4820,
    customer: 'Jonas Lindqvist',
    placed: '24 June, 19:52',
    status: 'Refund asked',
    total: 42.5,
  ),
  (
    id: 4819,
    customer: 'Mei Tanaka',
    placed: '24 June, 18:07',
    status: 'Sent',
    total: 128.0,
  ),
  (
    id: 4818,
    customer: 'Rosa Campbell',
    placed: '24 June, 16:33',
    status: 'Sent',
    total: 31.0,
  ),
  (
    id: 4817,
    customer: 'Theo Marsh',
    placed: '24 June, 15:20',
    status: 'Sent',
    total: 57.25,
  ),
];

const _areas = [
  ('Overview', '/overview', Icons.bar_chart),
  ('Orders', '/orders', Icons.shopping_bag_outlined),
  ('Products', '/products', Icons.inventory_2_outlined),
  ('Customers', '/customers', Icons.people_outline),
  ('Payouts', '/payouts', Icons.account_balance_outlined),
];

// -------------------------------------------------------------------- Figures

class _Figure {
  final String label;

  /// The page that explains the figure.
  final String href;
  final double now;
  final double before;
  final String Function(double) format;

  /// Whether it is a number of things.
  final bool counted;

  /// Which way is good news. It decides the colour.
  final bool moreIsBetter;

  /// Worked out from sales, so it is missing when they are.
  final bool needsSales;

  const _Figure({
    required this.label,
    required this.href,
    required this.now,
    required this.before,
    required this.format,
    this.counted = false,
    this.moreIsBetter = true,
    this.needsSales = false,
  });
}

List<_Figure> _figuresOf(_Period period) {
  final sales = _sum(period.sales);
  final salesBefore = _sum(period.salesBefore);
  final query = '?period=${period.id}';
  return [
    _Figure(
      label: 'Net sales',
      href: '/sales$query',
      now: sales,
      before: salesBefore,
      format: _pounds,
      needsSales: true,
    ),
    _Figure(
      label: 'Orders',
      href: '/orders$query',
      now: period.orders.toDouble(),
      before: period.ordersBefore.toDouble(),
      format: _grouped,
      counted: true,
    ),
    _Figure(
      label: 'Average order',
      href: '/sales/average-order$query',
      now: sales / period.orders,
      before: salesBefore / period.ordersBefore,
      format: _poundsAndPence,
      needsSales: true,
    ),
    _Figure(
      label: 'Returns',
      href: '/returns$query',
      now: period.returns.toDouble(),
      before: period.returnsBefore.toDouble(),
      format: _grouped,
      counted: true,
      moreIsBetter: false,
    ),
  ];
}

double _sum(List<double> values) => values.reduce((a, b) => a + b);

/// A whole number with its thousands apart: 1,291.
String _grouped(num value) => value.round().toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (match) => '${match[1]},',
);

String _pounds(double value) => '£${_grouped(value)}';

String _poundsAndPence(double value) => '£${value.toStringAsFixed(2)}';

/// The chart in a sentence, for people who do not read it off the lines.
String _chartSentence(_Period period) {
  final _Period(:sales, :salesBefore, :labels, :step) = period;
  var ahead = 0;
  var top = 0;
  for (var i = 0; i < sales.length; i++) {
    if (sales[i] > salesBefore[i]) ahead++;
    if (sales[i] > sales[top]) top = i;
  }
  final best = step == 'week' ? 'the week of ${labels[top]}' : labels[top];
  return 'Ahead of the period before on $ahead of ${sales.length} ${step}s. '
      'Best: $best, ${_pounds(sales[top])}.';
}

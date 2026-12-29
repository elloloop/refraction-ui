import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// Where the page starts.
enum LandingPageLayoutState {
  /// Nobody has signed up yet.
  ready,

  /// A sign-up did not go through.
  error,
}

/// What a visitor starts with.
enum LandingPagePlan {
  /// Free, for one kiln.
  oneKiln,

  /// Paid, for up to five kilns.
  studio,
}

/// The public page of a product: what it is, for whom, and how to start.
class LandingPageLayout extends StatefulWidget {
  /// Where the page starts.
  final LandingPageLayoutState state;

  /// Creates the studio and sends the link. Throw to show the error.
  final Future<void> Function(String email, LandingPagePlan plan)? onStart;

  /// Called with the address of a link that leaves this page.
  final ValueChanged<String>? onOpen;

  /// Creates the page.
  const LandingPageLayout({
    super.key,
    this.state = LandingPageLayoutState.ready,
    this.onStart,
    this.onOpen,
  });

  @override
  State<LandingPageLayout> createState() => _LandingPageLayoutState();
}

// ---------------------------------------------------------------------------
// Words and data
// ---------------------------------------------------------------------------

const _product = 'Kilnday';
const _contact = 'hello@kilnday.example';

/// The main action has the same words in the bar, at the top, on the free plan
/// and at the end.
const _mainAction = 'Start free';

const _how = '#how';
const _price = '#price';
const _questionsHref = '#questions';
const _navLinks = [
  NavLink(label: 'How it works', href: _how),
  NavLink(label: 'Price', href: _price),
  NavLink(label: 'Questions', href: _questionsHref),
];

enum _Billing { monthly, yearly }

const _studioMonthly = 18;
const _monthsPaidInAYear = 10;
const _studioYearly = _studioMonthly * _monthsPaidInAYear;

typedef _Price = ({String price, String period, String note});

const _studioPrice = <_Billing, _Price>{
  _Billing.monthly: (
    price: '£$_studioMonthly',
    period: 'a month',
    note: 'Billed monthly. Stop any month.',
  ),
  _Billing.yearly: (
    price: '£$_studioYearly',
    period: 'a year',
    note: '£${_studioYearly ~/ 12} a month, billed once. Two months free.',
  ),
};

enum _Shape {
  plate(6),
  bowl(17),
  mug(16),
  cup(13),
  vase(28),
  teapot(20);

  const _Shape(this.height);

  final double height;
}

/// In the kiln, a colour says whose piece it is.
enum _Owner {
  amara('Amara', 7),
  ines('Ines', 2),
  joel('Joel', 5),
  priya('Priya', 3),
  tomas('Tomas', 1);

  const _Owner(this.label, this.category);

  final String label;
  final int category;
}

class _Piece {
  final String name;
  final _Owner owner;
  final _Shape shape;

  /// The share of one shelf it needs, in per cent.
  final int space;

  /// How many stand side by side in that space.
  final int count;

  /// What its maker is told once it is in the load.
  final String message;

  const _Piece(
    this.name,
    this.owner,
    this.shape,
    this.space, {
    this.count = 1,
    this.message = '',
  });
}

const _fullShelf = 100;

/// From here a firing is worth the electricity.
const _readyAt = 90;

const _inKiln = [
  [
    _Piece('Dinner plate', _Owner.amara, _Shape.plate, 44),
    _Piece('Soup bowl', _Owner.tomas, _Shape.bowl, 30),
  ],
  [_Piece('Three mugs', _Owner.ines, _Shape.mug, 48, count: 3)],
  [
    _Piece('Bud vase', _Owner.amara, _Shape.vase, 20),
    _Piece('Salad bowl', _Owner.joel, _Shape.bowl, 34),
  ],
];

const _onTheRack = [
  _Piece(
    'Serving bowl',
    _Owner.joel,
    _Shape.bowl,
    40,
    message:
        'Your serving bowl is in Thursday’s glaze firing. '
        'Collect it from Saturday, 10:00.',
  ),
  _Piece(
    'Three small cups',
    _Owner.ines,
    _Shape.cup,
    39,
    count: 3,
    message:
        'Your three small cups are in Thursday’s glaze firing. '
        'Collect them from Saturday, 10:00.',
  ),
  _Piece(
    'Teapot',
    _Owner.priya,
    _Shape.teapot,
    24,
    message:
        'Your teapot is in Thursday’s glaze firing. '
        'Collect it from Saturday, 10:00.',
  ),
];

const _tooTall = _Piece('Floor vase', _Owner.tomas, _Shape.vase, 22);

const _mugJourney = [
  RefractionTimelineItemData(
    id: 'logged',
    time: 'Monday, 18:20',
    title: 'Logged at the rack',
    description: 'Three mugs, stoneware, clear glaze',
    status: RefractionTimelineItemStatus.done,
  ),
  RefractionTimelineItemData(
    id: 'bisque',
    time: 'Tuesday, 21:00',
    title: 'Bisque fired',
    description: 'Message sent: ready to glaze',
    status: RefractionTimelineItemStatus.done,
  ),
  RefractionTimelineItemData(
    id: 'glaze',
    time: 'Thursday, 21:00',
    title: 'In the glaze firing',
    description: 'Middle shelf, large kiln',
    status: RefractionTimelineItemStatus.current,
  ),
  RefractionTimelineItemData(
    id: 'collect',
    time: 'Saturday, from 10:00',
    title: 'Ready to collect',
    description: 'Shelf B, by the sink',
    status: RefractionTimelineItemStatus.upcoming,
  ),
];

typedef _Firing = ({String name, int full});

const _firingsAskedFor = <_Firing>[
  (name: 'Monday, bisque', full: 52),
  (name: 'Wednesday, bisque', full: 41),
  (name: 'Thursday, glaze', full: 59),
  (name: 'Friday, glaze', full: 34),
];
const _firingsPlanned = <_Firing>[
  (name: 'Tuesday, bisque', full: 93),
  (name: 'Thursday, glaze', full: 93),
];
const _kwhPerFiring = 62;
const _pencePerKwh = 27;

const _pencePerShelf = 800;
const _inesFirings = [
  (piece: 'Three mugs, bisque', space: 48),
  (piece: 'Three mugs, glaze', space: 48),
  (piece: 'Three small cups, bisque', space: 39),
  (piece: 'Three small cups, glaze', space: 39),
];

const _steps = [
  (
    'Enter your kilns',
    'Give each kiln its shelves, their width and the height between them. '
        'You do this once.',
  ),
  (
    'Members log their pieces',
    'A printed code by the rack opens a short form on any phone: size, clay, '
        'glaze. No app and no account.',
  ),
  (
    'Load, fire, tick off',
    'Load by the shelf plan and start the kiln as you do today. Tick the '
        'firing off and every maker gets a message.',
  ),
];

const _questions = [
  (
    'Does Kilnday switch the kiln on or off?',
    'No. It plans the load and keeps the record. You start the kiln on its '
        'own controller, as you do today.',
  ),
  (
    'What about members without a smartphone?',
    'Anyone in the studio can log a piece for them on a shared tablet or '
        'computer. Their messages arrive as plain texts.',
  ),
  (
    'Which kilns does it work with?',
    'Any kiln with shelves: top loaders, front loaders and test kilns, '
        'electric or gas. You enter the sizes, and nothing is connected to '
        'the kiln.',
  ),
  (
    'Can we take our records with us?',
    'Yes, on both plans. Pieces, firings and bills each download as one '
        'spreadsheet file.',
  ),
  (
    'What happens if we stop paying for Studio?',
    'You move to the One kiln plan when the paid time ends. Your records '
        'stay, and you choose the kiln that keeps its plan.',
  ),
];

// ---------------------------------------------------------------------------
// Sums
// ---------------------------------------------------------------------------

int _spaceOf(Iterable<_Piece> shelf) =>
    shelf.fold(0, (sum, piece) => sum + piece.space);

String _pounds(int pence) => '£${(pence / 100).toStringAsFixed(2)}';

int _shelfFee(int space) => (_pencePerShelf * space / _fullShelf).round();

/// Each piece goes on the fullest shelf that still takes it, which keeps the
/// widest gap for the next one.
List<List<_Piece>> _loadKiln(List<_Piece> added) {
  final shelves = [
    for (final shelf in _inKiln) [...shelf],
  ];
  for (final piece in added) {
    final fitting =
        shelves
            .where((shelf) => _spaceOf(shelf) + piece.space <= _fullShelf)
            .toList()
          ..sort((a, b) => _spaceOf(b) - _spaceOf(a));
    fitting.firstOrNull?.add(piece);
  }
  return shelves;
}

// ---------------------------------------------------------------------------
// The page
// ---------------------------------------------------------------------------

const _contentWidth = 1104.0;
const _wideFrom = 1024.0;
const _barHeight = 56.0;

/// High enough for a finger.
const _touchHeight = 44.0;
const _formWidth = 512.0;

enum _FormPlace { top, end }

enum _StartStatus { idle, invalid, sending, failed, sent }

final _looksLikeEmail = RegExp(r'^\S+@\S+\.\S+$');

class _LandingPageLayoutState extends State<LandingPageLayout> {
  final _email = TextEditingController();
  final _fields = {for (final place in _FormPlace.values) place: FocusNode()};
  final _forms = {for (final place in _FormPlace.values) place: GlobalKey()};
  final _sections = {
    for (final link in _navLinks) link.href: GlobalKey(debugLabel: link.href),
  };
  var _plan = LandingPagePlan.oneKiln;
  var _billing = _Billing.monthly;
  var _place = _FormPlace.top;
  late _StartStatus _status;

  @override
  void initState() {
    super.initState();
    _begin();
  }

  @override
  void didUpdateWidget(LandingPageLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state) _begin();
  }

  void _begin() {
    final failed = widget.state == LandingPageLayoutState.error;
    _email.text = failed ? 'studio@wrenstreet.example' : '';
    _place = _FormPlace.top;
    _status = failed ? _StartStatus.failed : _StartStatus.idle;
  }

  @override
  void dispose() {
    _email.dispose();
    for (final node in _fields.values) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _start(_FormPlace place) async {
    if (_status == _StartStatus.sending) return;
    final email = _email.text.trim();
    if (!_looksLikeEmail.hasMatch(email)) {
      setState(() {
        _place = place;
        _status = _StartStatus.invalid;
      });
      _fields[place]!.requestFocus();
      return;
    }
    setState(() {
      _place = place;
      _status = _StartStatus.sending;
    });
    var result = _StartStatus.sent;
    try {
      await widget.onStart?.call(email, _plan);
    } on Object {
      result = _StartStatus.failed;
    }
    if (mounted) setState(() => _status = result);
  }

  void _goToStart(LandingPagePlan plan) {
    setState(() => _plan = plan);
    _reveal(_forms[_FormPlace.top]!);
    // After signing up there is a message in place of the field.
    if (_status != _StartStatus.sent) _fields[_FormPlace.top]!.requestFocus();
  }

  void _reveal(GlobalKey key) {
    final theme = context.refractionTheme;
    Scrollable.ensureVisible(
      key.currentContext!,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : theme.motionDuration,
      curve: theme.motionCurve,
    );
  }

  void _navigate(String href) {
    final section = _sections[href];
    section == null ? widget.onOpen?.call(href) : _reveal(section);
  }

  String get _note {
    final studio = _studioPrice[_billing]!;
    return _plan == LandingPagePlan.oneKiln
        ? 'Free for one kiln. No card needed.'
        : 'Studio plan: 30 days free, then ${studio.price} ${studio.period}. '
              'No card needed.';
  }

  Widget _form(_FormPlace place) => ConstrainedBox(
    key: _forms[place],
    constraints: const BoxConstraints(maxWidth: _formWidth),
    child: _StartForm(
      // Both forms confirm, but a problem is said only where the visitor is.
      status: _status == _StartStatus.sent || _place == place
          ? _status
          : _StartStatus.idle,
      email: _email,
      focusNode: _fields[place]!,
      note: _note,
      onChanged: () => setState(() => _status = _StartStatus.idle),
      onSubmit: () => _start(place),
      onReset: () => setState(() {
        _place = place;
        _status = _StartStatus.idle;
      }),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= _wideFrom;
    final edge = width < 640 ? theme.spacingLg : theme.spacingXl;
    // The bar and every section keep one left edge.
    final side = math.max(edge, (width - _contentWidth) / 2);
    final room = wide ? 96.0 : 64.0;

    Widget section(Widget child, {String? href, bool tinted = false}) =>
        Container(
          key: _sections[href],
          width: double.infinity,
          decoration: BoxDecoration(
            color: tinted ? colors.surfaceSubtle : null,
            border: Border(top: BorderSide(color: colors.border)),
          ),
          padding: EdgeInsets.symmetric(horizontal: side, vertical: room),
          child: child,
        );

    return Scaffold(
      backgroundColor: colors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(_barHeight),
        // The bar has one line, so its text cannot grow as far as the page's.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: RefractionNavbar(
            style: RefractionNavbarStyle(
              padding: EdgeInsets.symmetric(horizontal: side),
            ),
            logo: const _Wordmark(),
            links: _navLinks,
            // The page is in the order of the links, and the footer has them too.
            hideMenu: true,
            onNavigate: _navigate,
            actions: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: theme.spacingSm,
              children: [
                RefractionButton(
                  variant: RefractionButtonVariant.ghost,
                  style: _barButton,
                  onPressed: () => _navigate('/sign-in'),
                  child: const Text('Sign in'),
                ),
                // Outlined: the filled button of this first screen is the one in
                // the form.
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  style: _barButton,
                  onPressed: () => _goToStart(LandingPagePlan.oneKiln),
                  child: const Text(_mainAction),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(side, wide ? 64 : 40, side, room),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Split(
                    wide: wide,
                    flex: const (7, 5),
                    align: CrossAxisAlignment.end,
                    first: _Headline(
                      'The firing plan for shared pottery studios',
                      wide: wide,
                    ),
                    second: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Members log their pots. $_product works out the '
                          'shelf and the day, and tells each maker when to '
                          'collect.',
                          style: theme.resolvedTypography.body.copyWith(
                            fontSize: 18,
                            color: colors.mutedForeground,
                          ),
                        ),
                        SizedBox(height: theme.spacingXl),
                        _form(_FormPlace.top),
                      ],
                    ),
                  ),
                  SizedBox(height: wide ? 56 : 40),
                  _FiringPlanDemo(wide: wide),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(side, 0, side, room),
              child: _Reasons(wide: wide),
            ),
            section(
              href: _how,
              tinted: true,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const RefractionSectionHead(
                    align: RefractionSectionHeadAlign.left,
                    title: Text('How it works'),
                    lede: Text(
                      'Three steps, and the first one you do only once.',
                    ),
                  ),
                  SizedBox(height: wide ? 48 : 32),
                  RefractionNumberedSteps(
                    columns: 3,
                    style: const RefractionNumberedStepsStyle(
                      minCardWidth: 256,
                    ),
                    items: [
                      for (final (title, body) in _steps)
                        RefractionNumberedStepItem(
                          title: Text(title),
                          body: Text(body),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            section(
              href: _price,
              _Split(
                wide: wide,
                first: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const RefractionSectionHead(
                      align: RefractionSectionHeadAlign.left,
                      title: Text('One price for the whole studio'),
                      lede: Text('Members never pay for $_product.'),
                    ),
                    SizedBox(height: theme.spacingXl),
                    RefractionSegmentedControl<_Billing>(
                      style: RefractionSegmentedControlStyle(
                        segmentHeight: width < 640 ? _touchHeight : null,
                      ),
                      value: _billing,
                      onChanged: (next) => setState(() => _billing = next),
                      items: const [
                        RefractionSegmentedControlItem(
                          value: _Billing.monthly,
                          label: 'Monthly',
                        ),
                        RefractionSegmentedControlItem(
                          value: _Billing.yearly,
                          label: 'Yearly, two months free',
                        ),
                      ],
                    ),
                  ],
                ),
                second: _Plans(
                  sideBySide: width >= 640,
                  studio: _studioPrice[_billing]!,
                  onChoose: _goToStart,
                  onContact: () => _navigate('mailto:$_contact'),
                ),
              ),
            ),
            section(
              href: _questionsHref,
              _Split(
                wide: wide,
                first: const RefractionSectionHead(
                  align: RefractionSectionHeadAlign.left,
                  title: Text('Questions studios ask'),
                  lede: Text('Yours is not here? Write to $_contact.'),
                ),
                second: RefractionAccordion(
                  children: [
                    for (final (question, answer) in _questions)
                      RefractionAccordionItem(
                        title: Text(question),
                        content: ConstrainedBox(
                          // 80 letters a line at most.
                          constraints: const BoxConstraints(maxWidth: 448),
                          child: Text(answer),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            section(
              tinted: true,
              _Split(
                wide: wide,
                flex: const (7, 5),
                align: CrossAxisAlignment.end,
                first: const RefractionSectionHead(
                  align: RefractionSectionHeadAlign.left,
                  title: Text('Plan your next firing before the kiln is cold'),
                ),
                second: _form(_FormPlace.end),
              ),
            ),
            RefractionFooter(
              copyright: '© $_product',
              onNavigate: _navigate,
              style: RefractionFooterStyle(
                maxWidth: _contentWidth,
                padding: EdgeInsets.symmetric(horizontal: edge, vertical: 48),
              ),
              columns: [
                FooterColumn(
                  title: 'Product',
                  links: [
                    for (final link in _navLinks)
                      FooterLink(label: link.label, href: link.href),
                  ],
                ),
                const FooterColumn(
                  title: 'Contact',
                  links: [
                    FooterLink(label: _contact, href: 'mailto:$_contact'),
                  ],
                ),
                const FooterColumn(
                  title: 'Legal',
                  links: [
                    FooterLink(label: 'Privacy', href: '/privacy'),
                    FooterLink(label: 'Terms', href: '/terms'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Narrow enough for two beside the name on a phone.
  static const _barButton = RefractionButtonStyle(
    height: _touchHeight,
    padding: EdgeInsets.symmetric(horizontal: 12),
  );
}

/// The words on the left and what they talk about on the right. On a narrow
/// screen, one above the other.
class _Split extends StatelessWidget {
  final bool wide;
  final Widget first;
  final Widget second;
  final (int, int) flex;
  final CrossAxisAlignment align;

  const _Split({
    required this.wide,
    required this.first,
    required this.second,
    this.flex = const (4, 7),
    this.align = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 32,
        children: [
          first,
          SizedBox(width: double.infinity, child: second),
        ],
      );
    }
    return Row(
      crossAxisAlignment: align,
      spacing: 64,
      children: [
        Expanded(flex: flex.$1, child: first),
        Expanded(flex: flex.$2, child: second),
      ],
    );
  }
}

/// The one level 1 heading of the page.
class _Headline extends StatelessWidget {
  final String text;
  final bool wide;

  const _Headline(this.text, {required this.wide});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Semantics(
      header: true,
      headingLevel: 1,
      child: Text(
        text,
        style: theme.resolvedTypography.display.copyWith(
          fontSize: wide ? 60 : 40,
          height: 1.06,
          color: theme.colors.foreground,
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: theme.spacingSm,
      children: [
        CustomPaint(
          size: const Size.square(22),
          painter: _KilnMarkPainter(theme.colors.primaryText),
        ),
        Text(
          _product,
          style: theme.resolvedTypography.title.copyWith(
            fontSize: 18,
            color: theme.colors.foreground,
          ),
        ),
      ],
    );
  }
}

/// An arch with a door: a kiln from the front.
class _KilnMarkPainter extends CustomPainter {
  final Color color;

  const _KilnMarkPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final mark = Path()
      ..moveTo(5, 21)
      ..lineTo(5, 11)
      ..arcToPoint(const Offset(19, 11), radius: const Radius.circular(7))
      ..lineTo(19, 21)
      ..lineTo(15, 21)
      ..lineTo(15, 14)
      ..arcToPoint(
        const Offset(9, 14),
        radius: const Radius.circular(3),
        clockwise: false,
      )
      ..lineTo(9, 21)
      ..close();
    canvas.drawPath(mark, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_KilnMarkPainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// The main action
// ---------------------------------------------------------------------------

class _StartForm extends StatelessWidget {
  final _StartStatus status;
  final TextEditingController email;
  final FocusNode focusNode;
  final String note;
  final VoidCallback onChanged;
  final VoidCallback onSubmit;
  final VoidCallback onReset;

  const _StartForm({
    required this.status,
    required this.email,
    required this.focusNode,
    required this.note,
    required this.onChanged,
    required this.onSubmit,
    required this.onReset,
  });

  static const _problems = {
    _StartStatus.invalid: 'Enter an email address, such as you@studio.example.',
    _StartStatus.failed:
        'Your studio was not created, because our server did not answer. '
        'Your email is still here. Try again.',
  };

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final body = theme.resolvedTypography.body;

    if (status == _StartStatus.sent) {
      return Semantics(
        liveRegion: true,
        container: true,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(theme.spacingLg),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(theme.radiusLg),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Check your email',
                style: body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.cardForeground,
                ),
              ),
              SizedBox(height: theme.spacingXs),
              Text(
                'We sent a link to ${email.text.trim()}. It opens your studio '
                'and works for one hour.',
                style: body.copyWith(color: colors.mutedForeground),
              ),
              SizedBox(height: theme.spacingMd),
              RefractionButton(
                variant: RefractionButtonVariant.outline,
                onPressed: onReset,
                child: const Text('Use another email'),
              ),
            ],
          ),
        ),
      );
    }

    final problem = _problems[status];
    final field = RefractionField(
      label: 'Email',
      child: RefractionInput(
        controller: email,
        focusNode: focusNode,
        placeholder: 'you@studio.example',
        leadingIcon: const Icon(Icons.mail_outline),
        validationState: status == _StartStatus.invalid
            ? RefractionInputValidationState.invalid
            : null,
        onChanged: (_) => onChanged(),
        onSubmitted: (_) => onSubmit(),
        style: const RefractionInputStyle(height: _touchHeight),
      ),
    );
    final button = RefractionButton(
      size: RefractionButtonSize.lg,
      isLoading: status == _StartStatus.sending,
      onPressed: onSubmit,
      style: const RefractionButtonStyle(height: _touchHeight),
      child: Text(status == _StartStatus.failed ? 'Try again' : _mainAction),
    );

    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacingSm,
        children: [
          if (constraints.maxWidth >= 400)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: theme.spacingMd,
              children: [
                Expanded(child: field),
                button,
              ],
            )
          else ...[
            field,
            SizedBox(height: theme.spacingXs),
            button,
          ],
          Semantics(
            liveRegion: problem != null,
            child: Text(
              problem ?? note,
              style: body.copyWith(
                color: problem == null
                    ? colors.mutedForeground
                    : colors.destructiveText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The product, drawn and working
// ---------------------------------------------------------------------------

/// The product itself. It holds no server data, so a visitor can use it before
/// signing up.
class _FiringPlanDemo extends StatefulWidget {
  final bool wide;

  const _FiringPlanDemo({required this.wide});

  @override
  State<_FiringPlanDemo> createState() => _FiringPlanDemoState();
}

class _FiringPlanDemoState extends State<_FiringPlanDemo> {
  final _added = <_Piece>[];

  void _toggle(_Piece piece) => setState(() {
    if (!_added.remove(piece)) _added.add(piece);
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final quiet = type.body.copyWith(color: colors.mutedForeground);
    final strong = type.body.copyWith(
      fontWeight: FontWeight.w600,
      color: colors.cardForeground,
    );
    final shelves = _loadKiln(_added);
    final fill =
        shelves.map(_spaceOf).reduce((a, b) => a + b) /
        (_fullShelf * shelves.length);
    final percent = (fill * 100).round();
    final ready = percent >= _readyAt;
    final latest = _added.lastOrNull;
    final line = BorderSide(color: colors.border);
    final padding = EdgeInsets.all(widget.wide ? 32 : 20);

    final kiln = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        border: BorderDirectional(
          end: widget.wide ? BorderSide(color: colors.border) : BorderSide.none,
          bottom: widget.wide
              ? BorderSide.none
              : BorderSide(color: colors.border),
        ),
      ),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 384),
        child: _Kiln(shelves: shelves, ready: ready),
      ),
    );

    final plan = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Wren Street Pottery, large kiln', style: quiet),
          SizedBox(height: theme.spacingXs),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: theme.spacingMd,
            runSpacing: theme.spacingSm,
            children: [
              Semantics(
                header: true,
                headingLevel: 2,
                child: Text(
                  'Thursday’s glaze firing',
                  style: type.title.copyWith(color: colors.cardForeground),
                ),
              ),
              RefractionStatusBadge(
                label: ready ? 'Ready to fire' : 'Filling up',
                dotColor: ready ? colors.success : colors.mutedForeground,
              ),
            ],
          ),
          SizedBox(height: theme.spacingLg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: quiet,
                    children: [
                      TextSpan(
                        text: '$percent%',
                        style: type.headline.copyWith(
                          color: colors.cardForeground,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const TextSpan(text: ' full'),
                    ],
                  ),
                ),
              ),
              Text('Worth firing from $_readyAt%', style: quiet),
            ],
          ),
          SizedBox(height: theme.spacingSm),
          MergeSemantics(
            child: Semantics(
              label: 'How full the kiln is',
              child: RefractionProgressDisplay(value: fill, max: 1),
            ),
          ),
          SizedBox(height: theme.spacingXl),
          Semantics(
            header: true,
            headingLevel: 3,
            child: Text('Waiting on the rack', style: strong),
          ),
          Text('Put a piece in. $_product finds its shelf.', style: quiet),
          SizedBox(height: theme.spacingSm),
          DecoratedBox(
            decoration: BoxDecoration(border: Border(top: line)),
            child: Column(
              children: [
                for (final piece in _onTheRack)
                  _RackRow(
                    piece: piece,
                    detail: '${piece.owner.label}, ${piece.space}% of a shelf',
                    trailing: _rackButton(piece),
                  ),
                _RackRow(
                  piece: _tooTall,
                  detail: '${_tooTall.owner.label}, too tall for this kiln',
                  // Large text goes to a second line here.
                  trailing: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: Text(
                      'Moved to Saturday',
                      textAlign: TextAlign.end,
                      style: quiet,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: theme.spacingXl),
          Semantics(
            liveRegion: true,
            container: true,
            child: Container(
              constraints: const BoxConstraints(minHeight: 96),
              padding: EdgeInsets.all(theme.spacingLg),
              decoration: BoxDecoration(
                color: colors.muted,
                borderRadius: BorderRadius.circular(theme.radiusMd),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: theme.spacingXs,
                children: [
                  Text(
                    latest == null
                        ? 'Nobody has to ask'
                        : 'Message to ${latest.owner.label}',
                    style: strong,
                  ),
                  Text(
                    latest?.message ??
                        'When a piece goes in, its maker gets a message with '
                            'the day to collect it.',
                    style: quiet,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(theme.radiusLg),
        border: Border.all(color: colors.border),
        boxShadow: theme.elevationMd,
      ),
      child: widget.wide
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 5, child: kiln),
                  Expanded(flex: 6, child: plan),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [kiln, plan],
            ),
    );
  }

  Widget _rackButton(_Piece piece) {
    final isIn = _added.contains(piece);
    final action = isIn ? 'Take out' : 'Put in';
    return RefractionButton(
      variant: isIn
          ? RefractionButtonVariant.ghost
          : RefractionButtonVariant.outline,
      semanticLabel: '$action: ${piece.name}',
      style: const RefractionButtonStyle(
        height: _touchHeight,
        padding: EdgeInsets.symmetric(horizontal: 12),
      ),
      onPressed: () => _toggle(piece),
      child: Text(action),
    );
  }
}

class _RackRow extends StatelessWidget {
  final _Piece piece;
  final String detail;
  final Widget trailing;

  const _RackRow({
    required this.piece,
    required this.detail,
    required this.trailing,
  });

  /// Every row has the same scale, so a bowl looks wider than a teapot here
  /// too.
  static const _scale = 1.3;
  static const _box = Size(44 * _scale, 30 * _scale);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final body = theme.resolvedTypography.body;
    return Container(
      padding: EdgeInsets.symmetric(vertical: theme.spacingSm),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Row(
        spacing: theme.spacingMd,
        children: [
          SizedBox.fromSize(
            size: _box,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: _PieceDrawing(piece: piece, scale: _scale),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  piece.name,
                  style: body.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.cardForeground,
                  ),
                ),
                Text(
                  detail,
                  style: body.copyWith(color: colors.mutedForeground),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

/// The pots of one piece, side by side in its space.
class _PieceDrawing extends StatelessWidget {
  final _Piece piece;
  final double scale;

  const _PieceDrawing({required this.piece, this.scale = 1});

  @override
  Widget build(BuildContext context) {
    final color = RefractionCategoryColors.of(
      context,
      piece.owner.category,
    ).dot;
    return CustomPaint(
      size: Size(piece.space * scale, piece.shape.height * scale),
      painter: _PotPainter(piece, color),
    );
  }
}

class _PotPainter extends CustomPainter {
  final _Piece piece;
  final Color color;

  const _PotPainter(this.piece, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / piece.space);
    // From here, every pot stands on y = 0.
    canvas.translate(0, piece.shape.height);
    final width = piece.space / piece.count;
    for (var index = 0; index < piece.count; index++) {
      _pot(canvas, piece.shape, width);
      canvas.translate(width, 0);
    }
  }

  void _pot(Canvas canvas, _Shape shape, double w) {
    final h = shape.height;
    final fill = Paint()..color = color;
    Paint line(double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;

    switch (shape) {
      case _Shape.plate || _Shape.bowl:
        canvas.drawPath(
          Path()
            ..moveTo(0, -h)
            ..lineTo(w, -h)
            ..cubicTo(w, -h * 0.4, w * 0.76, -2, w * 0.68, -2)
            ..lineTo(w * 0.68, 0)
            ..lineTo(w * 0.32, 0)
            ..lineTo(w * 0.32, -2)
            ..cubicTo(w * 0.24, -2, 0, -h * 0.4, 0, -h)
            ..close(),
          fill,
        );
      case _Shape.mug:
        final body = w * 0.7;
        canvas
          ..drawRRect(
            RRect.fromLTRBAndCorners(
              0,
              -h,
              body,
              0,
              bottomLeft: const Radius.circular(2),
              bottomRight: const Radius.circular(2),
            ),
            fill,
          )
          ..drawPath(
            Path()
              ..moveTo(body, -h * 0.78)
              ..cubicTo(
                w * 1.02,
                -h * 0.84,
                w * 1.02,
                -h * 0.2,
                body,
                -h * 0.26,
              ),
            line(1.8),
          );
      case _Shape.cup:
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.06, -h)
            ..lineTo(w * 0.94, -h)
            ..lineTo(w * 0.8, 0)
            ..lineTo(w * 0.2, 0)
            ..close(),
          fill,
        );
      case _Shape.vase:
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.3, -h)
            ..lineTo(w * 0.7, -h)
            ..cubicTo(w * 0.58, -h * 0.74, w, -h * 0.62, w, -h * 0.34)
            ..cubicTo(w, -h * 0.12, w * 0.8, 0, w * 0.72, 0)
            ..lineTo(w * 0.28, 0)
            ..cubicTo(w * 0.2, 0, 0, -h * 0.12, 0, -h * 0.34)
            ..cubicTo(0, -h * 0.62, w * 0.42, -h * 0.74, w * 0.3, -h)
            ..close(),
          fill,
        );
      case _Shape.teapot:
        canvas
          ..drawOval(
            Rect.fromCenter(
              center: Offset(w * 0.5, -h * 0.42),
              width: w * 0.6,
              height: h * 0.84,
            ),
            fill,
          )
          ..drawCircle(Offset(w * 0.5, -h * 0.92), h * 0.08, fill)
          ..drawPath(
            Path()
              ..moveTo(w * 0.74, -h * 0.3)
              ..quadraticBezierTo(w * 0.88, -h * 0.36, w * 0.95, -h * 0.76)
              ..moveTo(w * 0.25, -h * 0.68)
              ..cubicTo(
                w * 0.02,
                -h * 0.8,
                w * 0.02,
                -h * 0.12,
                w * 0.25,
                -h * 0.2,
              ),
            line(2),
          );
    }
  }

  @override
  bool shouldRepaint(_PotPainter old) =>
      old.piece != piece || old.color != color;
}

const _shelfLeft = 16.0;
const _shelfGap = 36.0;
const _chamberTop = 16.0;
const _kilnSize = Size(132, 134);

/// The open kiln, with every piece on its shelf.
class _Kiln extends StatelessWidget {
  final List<List<_Piece>> shelves;
  final bool ready;

  const _Kiln({required this.shelves, required this.ready});

  String get _description {
    const names = ['Top', 'Middle', 'Bottom'];
    return [
      'The open kiln.',
      for (final (index, shelf) in shelves.indexed)
        '${names[index]} shelf: '
            '${[for (final piece in shelf) '${piece.owner.label}, ${piece.name.toLowerCase()}'].join('; ')}.',
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return Semantics(
      image: true,
      label: _description,
      child: AspectRatio(
        aspectRatio: _kilnSize.aspectRatio,
        child: FittedBox(
          child: SizedBox.fromSize(
            size: _kilnSize,
            child: CustomPaint(
              painter: _KilnPainter(
                shelves: shelves.length,
                body: colors.muted,
                line: colors.border,
                metal: colors.mutedForeground,
                chamber: colors.background,
                coil: ready ? colors.warning : colors.border,
              ),
              child: Stack(
                children: [
                  for (final (index, shelf) in shelves.indexed)
                    ..._pieces(context, theme, index, shelf),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Iterable<Widget> _pieces(
    BuildContext context,
    RefractionThemeData theme,
    int index,
    List<_Piece> shelf,
  ) sync* {
    final floor = _chamberTop + _shelfGap * (index + 1);
    // Pieces must not touch while the glaze melts, so the free room is shared
    // out between them.
    final gap = (_fullShelf - _spaceOf(shelf)) / (shelf.length + 1);
    var left = _shelfLeft + gap;
    for (final piece in shelf) {
      yield AnimatedPositioned(
        key: ValueKey(piece.name),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : theme.motionDuration,
        curve: theme.motionCurve,
        left: left,
        top: floor - piece.shape.height,
        child: _PieceDrawing(piece: piece),
      );
      left += piece.space + gap;
    }
  }
}

class _KilnPainter extends CustomPainter {
  final int shelves;
  final Color body;
  final Color line;
  final Color metal;
  final Color chamber;
  final Color coil;

  const _KilnPainter({
    required this.shelves,
    required this.body,
    required this.line,
    required this.metal,
    required this.chamber,
    required this.coil,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final metalPaint = Paint()..color = metal;
    void box(Rect rect, double radius) {
      final rounded = RRect.fromRectAndRadius(rect, Radius.circular(radius));
      canvas
        ..drawRRect(rounded, Paint()..color = body)
        ..drawRRect(
          rounded,
          Paint()
            ..color = line
            ..style = PaintingStyle.stroke,
        );
    }

    canvas
      ..drawRect(const Rect.fromLTWH(16, 129, 12, 5), metalPaint)
      ..drawRect(const Rect.fromLTWH(104, 129, 12, 5), metalPaint)
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(56, 1, 20, 4),
          const Radius.circular(1),
        ),
        metalPaint,
      );
    box(const Rect.fromLTWH(1, 4, 130, 9), 3);
    box(const Rect.fromLTWH(4, 12, 124, 118), 4);
    canvas.drawRect(
      Rect.fromLTWH(12, _chamberTop, 108, _shelfGap * shelves + 2),
      Paint()..color = chamber,
    );

    final coilPaint = Paint()
      ..color = coil
      ..strokeWidth = 1.6;
    const coilStep = 4.0;
    for (var index = 0; index < shelves; index++) {
      final floor = _chamberTop + _shelfGap * (index + 1);
      canvas.drawRect(Rect.fromLTWH(12, floor, 108, 2), metalPaint);
      for (var y = floor - 28; y < floor - 6; y += coilStep) {
        for (final x in const [8.0, 124.0]) {
          canvas.drawLine(Offset(x, y), Offset(x, y + 1.6), coilPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_KilnPainter old) =>
      old.shelves != shelves ||
      old.body != body ||
      old.line != line ||
      old.metal != metal ||
      old.chamber != chamber ||
      old.coil != coil;
}

// ---------------------------------------------------------------------------
// Reasons, each with its proof
// ---------------------------------------------------------------------------

class _Reasons extends StatelessWidget {
  final bool wide;

  const _Reasons({required this.wide});

  static const _all = [
    (
      'Members stop asking when',
      'Every piece has a page that shows its stage and the day to collect it. '
          'Its maker gets a message when it goes in and another when it is '
          'out.',
      RefractionTimeline(items: _mugJourney),
    ),
    (
      'Kilns go in full',
      'When two half-empty firings can share a day, $_product joins them and '
          'tells the members whose day moves. You can say no.',
      _FullerFirings(),
    ),
    (
      'Fees add themselves up',
      'Each piece is charged for the shelf it used. Members see every line, '
          'so nobody argues about the total at the end of the month.',
      _MemberBill(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final room = wide ? 56.0 : 40.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const RefractionSectionHead(
          align: RefractionSectionHeadAlign.left,
          title: Text('What changes in the studio'),
        ),
        SizedBox(height: wide ? 48 : 32),
        for (final (index, (title, body, proof)) in _all.indexed)
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.border)),
            ),
            padding: EdgeInsets.only(
              top: room,
              bottom: index == _all.length - 1 ? 0 : room,
            ),
            child: _Split(
              wide: wide,
              first: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: theme.spacingSm,
                children: [
                  Semantics(
                    header: true,
                    headingLevel: 3,
                    child: Text(
                      title,
                      style: type.title.copyWith(color: colors.foreground),
                    ),
                  ),
                  Text(
                    body,
                    style: type.body.copyWith(
                      fontSize: 16,
                      color: colors.mutedForeground,
                    ),
                  ),
                ],
              ),
              second: proof,
            ),
          ),
      ],
    );
  }
}

class _FullerFirings extends StatelessWidget {
  const _FullerFirings();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final body = theme.resolvedTypography.body;
    final quiet = body.copyWith(color: colors.mutedForeground);
    final saved = _firingsAskedFor.length - _firingsPlanned.length;

    Widget bars(String title, List<_Firing> firings) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacingMd,
      children: [
        Text(
          title,
          style: body.copyWith(
            fontWeight: FontWeight.w500,
            color: colors.foreground,
          ),
        ),
        for (final firing in firings)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: theme.spacingXs,
            children: [
              Row(
                children: [
                  Expanded(child: Text(firing.name, style: quiet)),
                  Text(
                    '${firing.full}%',
                    style: body.copyWith(
                      color: colors.foreground,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              ExcludeSemantics(
                child: RefractionProgressDisplay(value: firing.full.toDouble()),
              ),
            ],
          ),
      ],
    );

    final asked = bars(
      'As members asked: ${_firingsAskedFor.length} firings',
      _firingsAskedFor,
    );
    final planned = bars(
      'As $_product plans it: ${_firingsPlanned.length} firings',
      _firingsPlanned,
    );

    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacingXl,
        children: [
          if (constraints.maxWidth >= 480)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 32,
              children: [
                Expanded(child: asked),
                Expanded(child: planned),
              ],
            )
          else ...[
            asked,
            planned,
          ],
          Text.rich(
            TextSpan(
              style: quiet,
              children: [
                TextSpan(
                  text:
                      'The same pots. $saved firings fewer, at $_kwhPerFiring '
                      'kWh each and ${_pencePerKwh}p per kWh: ',
                ),
                TextSpan(
                  text:
                      '${_pounds(saved * _kwhPerFiring * _pencePerKwh)} saved '
                      'that week.',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colors.foreground,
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

class _MemberBill extends StatelessWidget {
  const _MemberBill();

  @override
  Widget build(BuildContext context) {
    const strong = TextStyle(fontWeight: FontWeight.w600);
    final fees = [for (final line in _inesFirings) _shelfFee(line.space)];
    return RefractionTable(
      semanticLabel: 'What Ines pays this month',
      caption:
          'A full shelf costs ${_pounds(_pencePerShelf)} at this studio. '
          'You set the price.',
      columns: const [
        RefractionTableColumn(
          label: 'Ines, this month',
          width: FlexColumnWidth(),
        ),
        RefractionTableColumn(
          label: 'Shelf',
          align: RefractionTableAlign.end,
          numeric: true,
        ),
        RefractionTableColumn(
          label: 'Fee',
          align: RefractionTableAlign.end,
          numeric: true,
        ),
      ],
      rows: [
        for (final (index, line) in _inesFirings.indexed)
          RefractionTableRow(
            cells: [
              Text(line.piece),
              Text('${line.space}%'),
              Text(_pounds(fees[index])),
            ],
          ),
        RefractionTableRow(
          cells: [
            const Text('To pay', style: strong),
            const SizedBox.shrink(),
            Text(_pounds(fees.reduce((a, b) => a + b)), style: strong),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Price
// ---------------------------------------------------------------------------

class _Plans extends StatelessWidget {
  final bool sideBySide;
  final _Price studio;
  final ValueChanged<LandingPagePlan> onChoose;
  final VoidCallback onContact;

  const _Plans({
    required this.sideBySide,
    required this.studio,
    required this.onChoose,
    required this.onContact,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final quiet = theme.resolvedTypography.body.copyWith(
      color: theme.colors.mutedForeground,
    );
    const style = RefractionPricingCardStyle(
      ctaStyle: RefractionButtonStyle(height: _touchHeight),
    );
    final cards = [
      RefractionPricingCard(
        style: style,
        name: 'One kiln',
        price: '£0',
        period: 'for good',
        description: 'For a studio with a single kiln.',
        features: const [
          '1 kiln',
          'Up to 25 members',
          'Shelf plans and messages',
          'Records as a spreadsheet',
        ],
        cta: _mainAction,
        onCtaPressed: () => onChoose(LandingPagePlan.oneKiln),
      ),
      RefractionPricingCard(
        style: style,
        name: 'Studio',
        price: studio.price,
        period: studio.period,
        description: studio.note,
        features: const [
          'Up to 5 kilns',
          'Any number of members',
          'Everything in One kiln',
          'Fees and monthly bills',
        ],
        cta: 'Try Studio for 30 days',
        ctaVariant: RefractionPricingCtaVariant.outline,
        onCtaPressed: () => onChoose(LandingPagePlan.studio),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        if (sideBySide)
          // Both cards are as high as the higher one.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [for (final card in cards) Expanded(child: card)],
            ),
          )
        else
          ...cards,
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: theme.spacingXs,
          children: [
            Text('More than 5 kilns, or a school? Write to', style: quiet),
            RefractionButton(
              variant: RefractionButtonVariant.link,
              style: const RefractionButtonStyle(padding: EdgeInsets.zero),
              onPressed: onContact,
              child: const Text(_contact),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart' show DropdownMenuItem, Icons, Scaffold;
import 'package:flutter/widgets.dart';
import 'package:refraction_ui/refraction_ui.dart';

// ---------------------------------------------------------------------------
// Sample data. Replace it with the order this person opened.
// ---------------------------------------------------------------------------

const _order = (
  number: '40718',
  email: 'sam.okafor@example.com',
  card: 'card ending 4402',
  address: '14 Linden Row, Flat 3',
  returnBy: '8 April',
);

const _orderItems = [
  _Item('backpack', 'Trail backpack, 28 L', 'Moss green', 8400),
  _Item('mugs', 'Enamel mugs, set of 2', 'White with blue rim', 2200),
  _Item('socks', 'Wool socks', 'Size M', 1600),
  _Item(
    'gift-card',
    'Gift card',
    'Gift cards can’t be returned',
    2500,
    locked: true,
  ),
];

const _returnNumber = 'R-20418';
const _postageCents = 450;
const _pickupSlots = [
  'Tuesday 17 March, 9:00 to 13:00',
  'Tuesday 17 March, 13:00 to 17:00',
  'Thursday 19 March, 9:00 to 13:00',
];

class _Item {
  final String id;
  final String name;
  final String detail;
  final int cents;
  final bool locked;

  const _Item(
    this.id,
    this.name,
    this.detail,
    this.cents, {
    this.locked = false,
  });
}

String _money(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';
String _count(int items) => items == 1 ? '1 item' : '$items items';

/// Stands in for the request that books the return.
Future<void> _bookReturn() =>
    Future<void>.delayed(const Duration(milliseconds: 900));

/// Stands in for opening the person's orders.
void _openOrders() {}

/// Stands in for opening the return label.
void _openLabel() {}

/// Stands in for the form that reports a broken item.
void _reportBroken() {}

// ---------------------------------------------------------------------------
// The steps and their choices
// ---------------------------------------------------------------------------

enum _Step {
  items(
    'Items',
    'What are you sending back?',
    'Choose everything that goes in the same parcel.',
  ),
  reason(
    'Reason',
    'What is the reason for the return?',
    'It decides what we can offer you in the next step.',
  ),
  offer(
    'What you get',
    'What would you like instead?',
    'These are the choices for the items and the reason you gave.',
  ),
  handover(
    'Hand-over',
    'How will you send the parcel?',
    'We email you the label either way.',
  ),
  review(
    'Review',
    'Check your return',
    'Nothing is booked until you press the button below.',
  );

  final String label;
  final String title;
  final String help;

  const _Step(this.label, this.title, this.help);
}

enum _Reason {
  damaged('It arrived damaged or faulty', 'Damaged or faulty', ourFault: true),
  wrong('It is not what I ordered', 'Not what I ordered', ourFault: true),
  unsuitable('It does not fit or suit me', 'Does not suit me'),
  unneeded('I no longer need it', 'No longer needed');

  final String label;
  final String short;
  final bool ourFault;

  const _Reason(this.label, this.short, {this.ourFault = false});
}

enum _Handover {
  dropOff(
    'Drop it off at a parcel shop',
    'Any shop, until 28 March. No appointment.',
    'Drop-off',
  ),
  pickup('Have it picked up', 'From 14 Linden Row, Flat 3. Free.', 'Pickup');

  final String label;
  final String detail;
  final String short;

  const _Handover(this.label, this.detail, this.short);
}

enum _OfferKind { replacement, refund, credit }

typedef _Offer = ({
  _OfferKind kind,
  String label,
  String short,
  String detail,
  int value,
  int postage,
});

enum _Field { items, reason, damage, offer, handover, slot, phone }

// ---------------------------------------------------------------------------
// The screen
// ---------------------------------------------------------------------------

/// What [StepByStepLayout] shows. [error]: booking has just failed, on the
/// review step.
enum StepByStepState { ready, loading, empty, error }

/// A task of 3 to 6 steps in which a later step depends on an earlier one:
/// returning items from an order.
class StepByStepLayout extends StatelessWidget {
  final StepByStepState state;

  const StepByStepLayout({super.key, this.state = StepByStepState.ready});

  @override
  Widget build(BuildContext context) => switch (state) {
    StepByStepState.loading => const _Loading(),
    StepByStepState.empty => _Frame(
      child: _Message(
        icon: Icons.inventory_2_outlined,
        title: 'Nothing on this order can be returned',
        text:
            'The 30 days to return order ${_order.number} ended on '
            '${_order.returnBy}. A broken item is still covered by the 2-year '
            'guarantee.',
        actions: const [
          RefractionButton(
            onPressed: _reportBroken,
            child: Text('Report a broken item'),
          ),
          RefractionButton(
            onPressed: _openOrders,
            variant: RefractionButtonVariant.outline,
            child: Text('Back to your orders'),
          ),
        ],
      ),
    ),
    StepByStepState.ready || StepByStepState.error => _ReturnItems(
      key: ValueKey(state),
      failed: state == StepByStepState.error,
    ),
  };
}

enum _View { steps, saved, booked }

class _ReturnItems extends StatefulWidget {
  /// Opens at the review, right after booking has failed.
  final bool failed;

  const _ReturnItems({super.key, required this.failed});

  @override
  State<_ReturnItems> createState() => _ReturnItemsState();
}

class _ReturnItemsState extends State<_ReturnItems> {
  _View _view = _View.steps;
  int _step = 0;
  int _reached = 0;

  // The answers. They live above the steps, so going back loses none.
  Set<String> _items = {};
  _Reason? _reason;
  final _damage = TextEditingController();
  _OfferKind? _offer;
  _Handover? _handover;
  String? _slot;
  final _phone = TextEditingController();

  Map<_Field, String> _errors = {};
  bool _offerLost = false;
  bool _booking = false;
  bool _failed = false;

  final _damageFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _firstError = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (!widget.failed) return;
    _step = _reached = _Step.review.index;
    _items = {'backpack', 'mugs'};
    _reason = _Reason.unsuitable;
    _offer = _OfferKind.refund;
    _handover = _Handover.pickup;
    _slot = _pickupSlots.first;
    _phone.text = '555 010 4477';
    _failed = true;
  }

  @override
  void dispose() {
    _damage.dispose();
    _phone.dispose();
    _damageFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  List<_Item> get _chosenItems => [
    for (final item in _orderItems)
      if (_items.contains(item.id)) item,
  ];

  /// What can be offered depends on the items and on the reason: this is why
  /// it is a step of its own.
  List<_Offer> get _offers {
    final value = _chosenItems.fold(0, (sum, item) => sum + item.cents);
    final ourFault = _reason?.ourFault ?? false;
    final postage = ourFault ? 0 : _postageCents;
    return [
      if (ourFault)
        (
          kind: _OfferKind.replacement,
          label: 'Send me the same again',
          short: 'Replacement',
          detail:
              'It leaves on the day your parcel is scanned. You pay nothing.',
          value: 0,
          postage: 0,
        ),
      (
        kind: _OfferKind.refund,
        label: 'Refund to my card',
        short: 'Refund to card',
        detail: ourFault
            ? '${_money(value)} to the ${_order.card}. We pay the return '
                  'postage.'
            : '${_money(value - postage)} to the ${_order.card}, after '
                  '${_money(postage)} for return postage.',
        value: value,
        postage: postage,
      ),
      (
        kind: _OfferKind.credit,
        label: 'Store credit',
        short: 'Store credit',
        detail:
            '${_money(value)} to spend on your next order. We pay the return '
            'postage.',
        value: value,
        postage: 0,
      ),
    ];
  }

  _Offer? get _chosenOffer =>
      _offers.where((offer) => offer.kind == _offer).firstOrNull;

  /// What is still missing in one step. The words say what to do.
  Map<_Field, String> _check(int step) => switch (_Step.values[step]) {
    _Step.items => {
      if (_items.isEmpty) _Field.items: 'Choose at least one item.',
    },
    _Step.reason => {
      if (_reason == null) _Field.reason: 'Choose the reason that fits best.',
      if (_reason == _Reason.damaged && _damage.text.trim().isEmpty)
        _Field.damage: 'Say what is wrong with it. One sentence is enough.',
    },
    _Step.offer => {
      if (_offer == null) _Field.offer: 'Choose what you would like instead.',
    },
    _Step.handover => {
      if (_handover == null)
        _Field.handover: 'Choose how you will send the parcel.',
      if (_handover == _Handover.pickup) ...{
        if (_slot == null) _Field.slot: 'Choose a time for the pickup.',
        if (_phone.text.replaceAll(RegExp(r'\D'), '').length < 8)
          _Field.phone: 'Enter a phone number with at least 8 digits.',
      },
    },
    _Step.review => {},
  };

  bool _isDone(int step) => _check(step).isEmpty;

  /// The furthest step that can be opened: no step before it is unanswered.
  int get _reachable {
    for (var i = 0; i < _reached; i++) {
      if (!_isDone(i)) return i;
    }
    return _reached;
  }

  bool get _cameFromReview =>
      _reached == _Step.review.index && _step != _Step.review.index;

  /// Someone who changes one answer from the review goes straight back to it,
  /// unless the change has opened another question.
  int get _next {
    if (!_cameFromReview) return _step + 1;
    for (var i = 0; i < _Step.review.index; i++) {
      if (i != _step && !_isDone(i)) return i;
    }
    return _Step.review.index;
  }

  /// The answer in a few words, for the list of steps.
  String? _shortAnswer(_Step step) => switch (step) {
    _Step.items => _count(_items.length),
    _Step.reason => _reason?.short,
    _Step.offer => _chosenOffer?.short,
    _Step.handover => _handover?.short,
    _Step.review => null,
  };

  void _go(int step) => setState(() {
    _view = _View.steps;
    _step = step;
    if (step > _reached) _reached = step;
    _errors = {};
    _failed = false;
  });

  /// Send the draft to your server from here too, so that closing the app
  /// loses nothing.
  void _answer(_Field field, VoidCallback change) => setState(() {
    change();
    _errors.remove(field);
    if (field == _Field.offer) _offerLost = false;
    if (_offer != null && _chosenOffer == null) {
      _offer = null;
      _offerLost = true;
    }
  });

  Future<void> _continue() async {
    if (_booking) return;
    final found = _check(_step);
    if (found.isNotEmpty) {
      setState(() => _errors = found);
      final field = switch (found.keys.first) {
        _Field.damage => _damageFocus,
        _Field.phone => _phoneFocus,
        _ => null,
      };
      if (field != null) return field.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final error = _firstError.currentContext;
        if (error != null) Scrollable.ensureVisible(error, alignment: 0.5);
      });
      return;
    }
    if (_step != _Step.review.index) return _go(_next);
    setState(() {
      _booking = true;
      _failed = false;
    });
    try {
      await _bookReturn();
      if (mounted) setState(() => _view = _View.booked);
    } on Exception {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _booking = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // The system's Back goes one step back, and leaves only from the first.
    canPop: _view != _View.steps || (_step == 0 && !_booking),
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !_booking) _go(_step - 1);
    },
    child: switch (_view) {
      _View.steps => _steps(context),
      _View.saved => _Frame(
        child: _Message(
          icon: Icons.bookmark_border,
          title: 'Your return is saved',
          text:
              'You are at step ${_step + 1} of ${_Step.values.length}, '
              '${_Step.values[_step].label}. Nothing is booked yet. You can '
              'finish it from order ${_order.number} until ${_order.returnBy}.',
          actions: [
            RefractionButton(
              onPressed: () => _go(_step),
              child: const Text('Continue your return'),
            ),
            const RefractionButton(
              onPressed: _openOrders,
              variant: RefractionButtonVariant.outline,
              child: Text('Back to your orders'),
            ),
          ],
        ),
      ),
      _View.booked => _Frame(child: _booked(context)),
    },
  );

  Widget _steps(BuildContext context) {
    final data = context.refractionTheme;
    final width = MediaQuery.sizeOf(context).width;
    final phone = width < _phoneWidth;
    final wide = width >= _railWidth;
    final step = _Step.values[_step];

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!wide) ...[
          _progress(context, step),
          SizedBox(height: data.spacingXl),
        ],
        _Heading(step.title),
        SizedBox(height: data.spacingSm),
        _Muted(step.help),
        SizedBox(height: data.spacingXl),
        switch (step) {
          _Step.items => _itemsStep(context),
          _Step.reason => _reasonStep(context),
          _Step.offer => _offerStep(context),
          _Step.handover => _handoverStep(context),
          _Step.review => _reviewStep(context),
        },
        SizedBox(height: data.spacingXl),
        const RefractionSeparator(),
        SizedBox(height: data.spacingXl),
        _footer(context, phone: phone),
      ],
    );

    return _Frame(
      action: RefractionButton(
        onPressed: _booking ? null : () => setState(() => _view = _View.saved),
        variant: RefractionButtonVariant.ghost,
        size: RefractionButtonSize.sm,
        child: const Text('Save and exit'),
      ),
      child: SingleChildScrollView(
        // A new step starts at its top.
        key: ValueKey(_step),
        padding: EdgeInsets.symmetric(
          horizontal: phone ? data.spacingLg : data.spacingXl,
          vertical: wide ? data.spacingXl * 2 : data.spacingXl,
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: wide
              ? SizedBox(
                  width: _pageWidth,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 224, child: _rail()),
                      const SizedBox(width: 64),
                      Expanded(child: content),
                    ],
                  ),
                )
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _textWidth),
                  child: content,
                ),
        ),
      ),
    );
  }

  Widget _rail() => Semantics(
    container: true,
    explicitChildNodes: true,
    label: 'Steps',
    child: RefractionSteps(
      currentStep: _step,
      onStepTap: _booking
          ? null
          : (index) {
              if (index != _step && index <= _reachable) _go(index);
            },
      steps: [
        for (final step in _Step.values)
          if (step.index != _step &&
              step.index < _reached &&
              _isDone(step.index))
            RefractionStepItem(
              title: Text(step.label),
              description: Text(_shortAnswer(step)!),
              indicator: const Icon(Icons.check, semanticLabel: 'Done'),
            )
          else
            RefractionStepItem(title: Text(step.label)),
      ],
    ),
  );

  Widget _progress(BuildContext context, _Step step) {
    final data = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: data.spacingSm,
      children: [
        Text.rich(
          TextSpan(
            text: 'Step ${_step + 1} of ${_Step.values.length}',
            style: TextStyle(color: data.colors.mutedForeground),
            children: [
              TextSpan(
                text: ' · ${step.label}',
                style: TextStyle(color: data.colors.foreground),
              ),
            ],
          ),
        ),
        // The line above says the same in words.
        ExcludeSemantics(
          child: RefractionProgressDisplay(
            value: _step + 1.0,
            max: _Step.values.length.toDouble(),
            style: const RefractionProgressDisplayStyle(height: 4),
          ),
        ),
      ],
    );
  }

  Widget _footer(BuildContext context, {required bool phone}) {
    final data = context.refractionTheme;
    final review = _step == _Step.review.index;
    final next = RefractionButton(
      onPressed: _continue,
      size: RefractionButtonSize.lg,
      isLoading: _booking,
      semanticLabel: _booking ? 'Booking the return' : null,
      child: Text(
        review
            ? (_failed ? 'Try again' : 'Book the return')
            : _cameFromReview && _next == _Step.review.index
            ? 'Save and review'
            : 'Continue',
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: data.spacingMd,
      children: [
        if (_failed)
          Semantics(
            liveRegion: true,
            child: const RefractionCallout(
              variant: RefractionCalloutVariant.destructive,
              title: 'We couldn’t book the return',
              description:
                  'Nothing was sent and your answers are saved. Check your '
                  'connection, then try again.',
            ),
          ),
        Row(
          spacing: data.spacingMd,
          children: [
            if (_step > 0)
              RefractionButton(
                onPressed: _booking ? null : () => _go(_step - 1),
                variant: RefractionButtonVariant.outline,
                size: RefractionButtonSize.lg,
                child: const Text('Back'),
              ),
            if (phone) Expanded(child: next) else ...[const Spacer(), next],
          ],
        ),
      ],
    );
  }

  /// The message of a field, when it has one.
  Widget _error(BuildContext context, _Field field) {
    final message = _errors[field];
    if (message == null) return const SizedBox.shrink();
    final data = context.refractionTheme;
    return Padding(
      key: field == _errors.keys.first ? _firstError : null,
      padding: EdgeInsets.only(top: data.spacingSm),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: TextStyle(color: data.colors.destructiveText),
        ),
      ),
    );
  }

  Widget _itemsStep(BuildContext context) {
    final data = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const RefractionSeparator(),
        for (final item in _orderItems) ...[
          Padding(
            padding: EdgeInsets.symmetric(vertical: data.spacingMd),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: data.spacingLg,
              children: [
                Expanded(
                  child: RefractionField(
                    layout: RefractionFieldLayout.inline,
                    label: item.name,
                    hint: item.detail,
                    child: RefractionCheckbox(
                      value: _items.contains(item.id),
                      disabled: item.locked,
                      onChanged: (on) => _answer(
                        _Field.items,
                        () => on ?? false
                            ? _items.add(item.id)
                            : _items.remove(item.id),
                      ),
                    ),
                  ),
                ),
                Text(_money(item.cents), style: _figures),
              ],
            ),
          ),
          const RefractionSeparator(),
        ],
        _error(context, _Field.items),
      ],
    );
  }

  Widget _reasonStep(BuildContext context) {
    final data = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RefractionRadioGroup<_Reason>(
          // One line of text and this room make a row of 44.
          style: RefractionRadioGroupStyle(itemGap: data.spacingXl),
          groupValue: _reason,
          onChanged: (reason) => _answer(_Field.reason, () => _reason = reason),
          items: [
            for (final reason in _Reason.values)
              RefractionRadioItem(value: reason, label: reason.label),
          ],
        ),
        _error(context, _Field.reason),
        if (_reason == _Reason.damaged) ...[
          SizedBox(height: data.spacingXl),
          RefractionField(
            label: 'What is wrong with it?',
            hint: 'For example: one mug has a chip on the rim.',
            child: RefractionTextarea(
              controller: _damage,
              focusNode: _damageFocus,
              onChanged: (_) => _answer(_Field.damage, () {}),
            ),
          ),
          _error(context, _Field.damage),
        ],
      ],
    );
  }

  Widget _offerStep(BuildContext context) {
    final data = context.refractionTheme;
    final offers = _offers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_offerLost && !(_reason?.ourFault ?? false)) ...[
          const RefractionCallout(
            variant: RefractionCalloutVariant.info,
            description:
                'You had chosen a replacement. We only send one for a damaged '
                'or wrong item, so please choose again.',
          ),
          SizedBox(height: data.spacingXl),
        ],
        RefractionRadioGroup<_OfferKind>(
          style: RefractionRadioGroupStyle(itemGap: data.spacingLg),
          groupValue: _offer,
          onChanged: (offer) => _answer(_Field.offer, () => _offer = offer),
          items: [
            for (final offer in offers)
              RefractionRadioItem(
                value: offer.kind,
                label: offer.label,
                description: offer.detail,
              ),
          ],
        ),
        _error(context, _Field.offer),
      ],
    );
  }

  Widget _handoverStep(BuildContext context) {
    final data = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RefractionRadioGroup<_Handover>(
          style: RefractionRadioGroupStyle(itemGap: data.spacingLg),
          groupValue: _handover,
          onChanged: (handover) =>
              _answer(_Field.handover, () => _handover = handover),
          items: [
            for (final handover in _Handover.values)
              RefractionRadioItem(
                value: handover,
                label: handover.label,
                description: handover.detail,
              ),
          ],
        ),
        _error(context, _Field.handover),
        if (_handover == _Handover.pickup) ...[
          SizedBox(height: data.spacingXl),
          RefractionField(
            label: 'Pickup time',
            child: RefractionSelect<String>(
              value: _slot,
              placeholder: 'Choose a time',
              onChanged: (slot) => _answer(_Field.slot, () => _slot = slot),
              items: [
                for (final slot in _pickupSlots)
                  DropdownMenuItem(value: slot, child: Text(slot)),
              ],
            ),
          ),
          _error(context, _Field.slot),
          SizedBox(height: data.spacingLg),
          RefractionField(
            label: 'Phone number',
            hint: 'The driver calls 30 minutes before arriving.',
            child: RefractionInput(
              controller: _phone,
              focusNode: _phoneFocus,
              validationState: _errors.containsKey(_Field.phone)
                  ? RefractionInputValidationState.invalid
                  : null,
              onChanged: (_) => _answer(_Field.phone, () {}),
              onSubmitted: (_) => _continue(),
            ),
          ),
          _error(context, _Field.phone),
        ],
      ],
    );
  }

  Widget _reviewStep(BuildContext context) {
    final data = context.refractionTheme;
    final offer = _chosenOffer;
    final answers = <(_Step, List<Widget>)>[
      (
        _Step.items,
        [
          for (final item in _chosenItems)
            _Amount(label: item.name, amount: _money(item.cents)),
        ],
      ),
      (
        _Step.reason,
        [
          Text(_reason?.label ?? ''),
          if (_reason == _Reason.damaged) _Muted(_damage.text),
        ],
      ),
      (_Step.offer, [Text(offer?.label ?? '')]),
      (
        _Step.handover,
        [
          Text(_handover?.label ?? ''),
          _Muted(
            _handover == _Handover.pickup
                ? '$_slot, ${_order.address}. Phone ${_phone.text}'
                : _handover?.detail ?? '',
          ),
        ],
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const RefractionSeparator(),
        for (final (step, lines) in answers) ...[
          Padding(
            padding: EdgeInsets.symmetric(vertical: data.spacingMd),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: data.spacingMd,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: data.spacingXs,
                    children: [
                      Semantics(
                        header: true,
                        headingLevel: 2,
                        child: Text(step.label, style: _strong),
                      ),
                      ...lines,
                    ],
                  ),
                ),
                RefractionButton(
                  onPressed: _booking ? null : () => _go(step.index),
                  variant: RefractionButtonVariant.link,
                  size: RefractionButtonSize.sm,
                  child: Text(
                    'Change',
                    semanticsLabel: 'Change ${step.label.toLowerCase()}',
                  ),
                ),
              ],
            ),
          ),
          const RefractionSeparator(),
        ],
        SizedBox(height: data.spacingLg),
        if (offer != null && offer.value > 0) ...[
          _Amount(
            label: _count(_items.length),
            amount: _money(offer.value),
            muted: true,
          ),
          SizedBox(height: data.spacingXs),
          _Amount(
            label: 'Return postage',
            amount: offer.postage == 0 ? 'Free' : '−${_money(offer.postage)}',
            muted: true,
          ),
          SizedBox(height: data.spacingSm),
          DefaultTextStyle.merge(
            style: _strong,
            child: _Amount(
              label: 'You get back',
              amount: _money(offer.value - offer.postage),
            ),
          ),
        ] else
          _Muted(offer?.detail ?? ''),
      ],
    );
  }

  Widget _booked(BuildContext context) {
    final offer = _chosenOffer;
    final amount = offer == null ? '' : _money(offer.value - offer.postage);
    return _Message(
      icon: Icons.check,
      success: true,
      title: 'Your return is booked',
      text:
          'Return number $_returnNumber. We sent the label to '
          '${_order.email}.',
      actions: const [
        RefractionButton(
          onPressed: _openLabel,
          child: Text('Open the return label'),
        ),
        RefractionButton(
          onPressed: _openOrders,
          variant: RefractionButtonVariant.outline,
          child: Text('Back to your orders'),
        ),
      ],
      next: [
        (
          'Pack the ${_count(_items.length)} in one parcel',
          'Any strong box will do. Stick the label on the outside.',
        ),
        if (_handover == _Handover.pickup)
          (
            'Hand it to the driver',
            '$_slot. They call ${_phone.text} 30 minutes before.',
          )
        else
          (
            'Drop it off by 28 March',
            'Any parcel shop takes it. Keep the receipt until we write to '
                'you.',
          ),
        switch (offer?.kind) {
          _OfferKind.replacement => (
            'Get the new parcel',
            'It leaves on the day yours is scanned, and we email you its '
                'tracking link.',
          ),
          _OfferKind.credit => (
            'Spend your $amount credit',
            'It is in your account within 1 working day of the parcel '
                'reaching us.',
          ),
          _ => (
            'Get $amount back',
            'It reaches the ${_order.card} within 5 working days of the '
                'parcel reaching us.',
          ),
        },
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// The parts the views share
// ---------------------------------------------------------------------------

/// Below this the main button takes the room beside "Back".
const double _phoneWidth = 640;

/// From this width the steps are a list beside the question.
const double _railWidth = 1024;

/// The list of steps, the room beside it and the text.
const double _pageWidth = 224 + 64 + _textWidth;
const double _textWidth = 576;

const _strong = TextStyle(fontWeight: FontWeight.w600);
const _figures = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

/// Only the name of the task and the way out: no navigation of the product
/// while a task is open.
class _Frame extends StatelessWidget {
  final Widget? action;
  final Widget child;

  const _Frame({this.action, required this.child});

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    final colors = data.colors;
    final line = BorderSide(color: colors.border, width: data.borderWidth);
    final edge = MediaQuery.sizeOf(context).width < _phoneWidth
        ? data.spacingLg
        : data.spacingXl;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: DefaultTextStyle(
          style: data.resolvedTypography.body.copyWith(
            color: colors.foreground,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(border: Border(bottom: line)),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: _pageWidth + edge * 2,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: edge),
                        child: Row(
                          spacing: data.spacingLg,
                          children: [
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  text: 'Return items',
                                  style: _strong,
                                  children: [
                                    TextSpan(
                                      text: ' · Order ${_order.number}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        color: colors.mutedForeground,
                                      ),
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            ?action,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// The one main heading of a view. A screen reader reads it out when it
/// changes, so that a new step is noticed.
class _Heading extends StatelessWidget {
  final String text;

  const _Heading(this.text);

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    headingLevel: 1,
    liveRegion: true,
    child: Text(
      text,
      style: context.refractionTheme.resolvedTypography.headline.copyWith(
        color: context.refractionTheme.colors.foreground,
      ),
    ),
  );
}

class _Muted extends StatelessWidget {
  final String text;

  const _Muted(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(color: context.refractionTheme.colors.mutedForeground),
  );
}

/// A name and a sum of money at the ends of one line.
class _Amount extends StatelessWidget {
  final String label;
  final String amount;
  final bool muted;

  const _Amount({
    required this.label,
    required this.amount,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
    style: muted
        ? TextStyle(color: context.refractionTheme.colors.mutedForeground)
        : null,
    child: MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: context.refractionTheme.spacingLg,
        children: [
          Expanded(child: Text(label)),
          Text(amount, style: _figures),
        ],
      ),
    ),
  );
}

/// A view beside the steps: nothing to do, saved, or finished.
class _Message extends StatelessWidget {
  final IconData icon;
  final bool success;
  final String title;
  final String text;
  final List<Widget> actions;

  /// What happens next, in order, as a title and a sentence each.
  final List<(String, String)> next;

  const _Message({
    required this.icon,
    required this.title,
    required this.text,
    required this.actions,
    this.success = false,
    this.next = const [],
  });

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    final colors = data.colors;
    final phone = MediaQuery.sizeOf(context).width < _phoneWidth;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: phone ? data.spacingLg : data.spacingXl,
        vertical: phone ? data.spacingXl * 1.5 : data.spacingXl * 2.5,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _textWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: success
                        ? colors.success.withValues(alpha: 0.1)
                        : colors.muted,
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: success
                        ? colors.successText
                        : colors.mutedForeground,
                  ),
                ),
              ),
              SizedBox(height: data.spacingLg),
              _Heading(title),
              SizedBox(height: data.spacingSm),
              _Muted(text),
              SizedBox(height: data.spacingXl),
              if (phone)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: data.spacingMd,
                  children: actions,
                )
              else
                Wrap(
                  spacing: data.spacingMd,
                  runSpacing: data.spacingMd,
                  children: actions,
                ),
              if (next.isNotEmpty) ..._next(context),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _next(BuildContext context) {
    final data = context.refractionTheme;
    return [
      SizedBox(height: data.spacingXl),
      const RefractionSeparator(),
      SizedBox(height: data.spacingXl),
      Semantics(
        header: true,
        headingLevel: 2,
        child: const Text('What happens next', style: _strong),
      ),
      for (final (index, (title, text)) in next.indexed) ...[
        SizedBox(height: data.spacingLg),
        MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: data.spacingMd,
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: data.colors.muted,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('${index + 1}', style: _strong),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: _strong),
                    _Muted(text),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
      SizedBox(height: data.spacingXl),
      const _Muted(
        'You can change or cancel this return from the order until the parcel '
        'is scanned.',
      ),
    ];
  }
}

/// The shape of the first step, while the order and any saved draft load.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= _railWidth;
    final question = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!wide) ...[
          const RefractionSkeleton(width: 128, height: 14),
          SizedBox(height: data.spacingMd),
          const RefractionSkeleton(width: double.infinity, height: 4),
          SizedBox(height: data.spacingXl),
        ],
        const RefractionSkeleton(width: 280, height: 28),
        SizedBox(height: data.spacingMd),
        const RefractionSkeleton(width: 320, height: 14),
        SizedBox(height: data.spacingXl),
        for (final _ in _orderItems) ...[
          const RefractionSkeleton(width: double.infinity, height: 56),
          SizedBox(height: data.spacingSm),
        ],
      ],
    );
    return _Frame(
      child: Semantics(
        header: true,
        headingLevel: 1,
        liveRegion: true,
        label: 'Opening your return',
        child: ExcludeSemantics(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: width < _phoneWidth ? data.spacingLg : data.spacingXl,
              vertical: wide ? data.spacingXl * 2 : data.spacingXl,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: wide ? _pageWidth : _textWidth,
                ),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 224,
                            child: Column(
                              spacing: data.spacingXl + data.spacingSm,
                              children: [
                                for (final _ in _Step.values)
                                  Row(
                                    spacing: data.spacingMd,
                                    children: const [
                                      RefractionSkeleton(
                                        width: 32,
                                        height: 32,
                                        shape: SkeletonShape.circular,
                                      ),
                                      RefractionSkeleton(width: 96, height: 14),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 64),
                          Expanded(child: question),
                        ],
                      )
                    : question,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

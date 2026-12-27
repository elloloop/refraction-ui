import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

// Sample data. Replace it with the object this person edits.

/// The fields in the order of the page, which is the order of the error
/// summary too.
enum FormPageField {
  name('Name'),
  description('Short description (optional)'),
  category('Category'),
  date('Date'),
  start('Starts'),
  length('Length'),
  room('Room'),
  places('Places'),
  price('Price per person'),
  waitingList('Keep a waiting list when it is full'),
  cancellation('Cancellation');

  const FormPageField(this.label);

  final String label;
}

/// What is in the fields. Numbers stay text until they are saved, so nobody's
/// typing is lost.
@immutable
class FormPageValues {
  const FormPageValues({
    this.name = '',
    this.description = '',
    this.category,
    this.date,
    this.start,
    this.length = 120,
    this.room,
    this.places = '',
    this.price = '',
    this.waitingList = true,
    this.cancellation = 'week',
  });

  final String name;
  final String description;
  final String? category;
  final DateTime? date;
  final TimeOfDay? start;

  /// Minutes.
  final int length;
  final String? room;
  final String places;

  /// Dollars a person.
  final String price;
  final bool waitingList;
  final String cancellation;

  FormPageValues copyWith({
    String? name,
    String? description,
    String? category,
    DateTime? date,
    TimeOfDay? Function()? start,
    int? length,
    String? room,
    String? places,
    String? price,
    bool? waitingList,
    String? cancellation,
  }) => FormPageValues(
    name: name ?? this.name,
    description: description ?? this.description,
    category: category ?? this.category,
    date: date ?? this.date,
    start: start == null ? this.start : start(),
    length: length ?? this.length,
    room: room ?? this.room,
    places: places ?? this.places,
    price: price ?? this.price,
    waitingList: waitingList ?? this.waitingList,
    cancellation: cancellation ?? this.cancellation,
  );

  Object? operator [](FormPageField field) => switch (field) {
    FormPageField.name => name,
    FormPageField.description => description,
    FormPageField.category => category,
    FormPageField.date => date,
    FormPageField.start => start,
    FormPageField.length => length,
    FormPageField.room => room,
    FormPageField.places => places,
    FormPageField.price => price,
    FormPageField.waitingList => waitingList,
    FormPageField.cancellation => cancellation,
  };

  /// The fields that differ from [other].
  Set<FormPageField> changedFrom(FormPageValues other) => {
    for (final field in FormPageField.values)
      if (this[field] != other[field]) field,
  };
}

/// One message for each field that keeps the object from being saved.
typedef FormPageErrors = Map<FormPageField, String>;

final _workshop = FormPageValues(
  name: 'First bowls on the wheel',
  description:
      'Center the clay, open it and pull up the walls. You make two bowls. We '
      'glaze and fire them, and you collect them three weeks later.',
  category: 'pottery',
  date: DateTime(2027, 3, 13),
  start: const TimeOfDay(hour: 10, minute: 0),
  length: 150,
  room: 'studio-a',
  places: '12',
  price: '45',
);
const _bookedPeople = 5;

const _categories = {
  'glass': 'Glass',
  'jewelry': 'Jewelry',
  'painting': 'Painting',
  'pottery': 'Pottery',
  'printmaking': 'Printmaking',
  'textiles': 'Textiles',
  'woodwork': 'Woodwork',
};

const _lengths = {
  60: '1 hour',
  90: '1.5 hours',
  120: '2 hours',
  150: '2.5 hours',
  180: '3 hours',
  240: '4 hours',
};

const _rooms = {
  'studio-a': (name: 'Studio A', seats: 12),
  'kiln-room': (name: 'Kiln room', seats: 8),
  'courtyard': (name: 'Courtyard', seats: 20),
};

const _cancellations = {
  'week': 'Free until 7 days before',
  'day': 'Free until 24 hours before',
  'never': 'No refunds',
};

/// Stands in for your server. It answers with no errors when the workshop is
/// saved, and with one message per field when it refuses a value. It throws
/// when the server could not be reached.
Future<FormPageErrors> _sendToServer(FormPageValues values) => Future.delayed(
  const Duration(milliseconds: 900),
  () => {
    if (values.room == 'courtyard' && values.date == DateTime(2027, 3, 13))
      FormPageField.room:
          'Courtyard is taken on March 13. Choose another room or date.',
  },
);

// Rules.

const _nameLimit = 60;
const _descriptionLimit = 300;

/// A change of one of these can make the field right or wrong.
const _dependsOn = {
  FormPageField.room: {
    FormPageField.date,
    FormPageField.start,
    FormPageField.length,
  },
  FormPageField.places: {FormPageField.room},
};

/// What has to change before the workshop can be saved. Each message says what
/// to enter.
FormPageErrors _check(FormPageValues values, int booked) {
  final name = values.name.trim();
  final tooLong = values.description.length - _descriptionLimit;
  final room = _rooms[values.room];
  final placesText = values.places.trim();
  final places = int.tryParse(placesText);
  final price = values.price.trim();

  final placesError = switch (places) {
    _ when placesText.isEmpty => 'Enter how many places there are',
    null || < 1 => 'Enter a whole number, 1 or more',
    _ when places < booked =>
      '$booked people have booked. Enter $booked or more.',
    _ when room != null && places > room.seats =>
      '${room.name} has ${room.seats} seats. Enter ${room.seats} or fewer, or '
          'choose a larger room.',
    _ => null,
  };

  return {
    if (name.isEmpty)
      FormPageField.name: 'Enter a name for the workshop'
    else if (name.length > _nameLimit)
      FormPageField.name: 'Shorten the name to $_nameLimit characters',
    if (tooLong > 0)
      FormPageField.description:
          'Shorten the description by ${_count(tooLong, 'character')}',
    if (values.category == null) FormPageField.category: 'Choose a category',
    if (values.date == null) FormPageField.date: 'Choose a date',
    if (values.start == null) FormPageField.start: 'Choose a start time',
    if (values.room == null) FormPageField.room: 'Choose a room',
    FormPageField.places: ?placesError,
    if (price.isEmpty)
      FormPageField.price: 'Enter a price, or 0 for a free workshop'
    else if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(price))
      FormPageField.price: 'Enter an amount like 45 or 45.50',
  };
}

// Words and numbers. An app with more than one language uses its own
// localizations here.

String _count(int n, String one) => '$n $one${n == 1 ? '' : 's'}';

String _clock(TimeOfDay time) {
  final minute = time.minute.toString().padLeft(2, '0');
  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  return '$hour:$minute ${time.period == DayPeriod.am ? 'AM' : 'PM'}';
}

TimeOfDay _after(TimeOfDay start, int minutes) {
  final end = (start.hour * 60 + start.minute + minutes) % (24 * 60);
  return TimeOfDay(hour: end ~/ 60, minute: end % 60);
}

String _longDate(DateTime date) {
  const days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
}

String _money(double amount) {
  final text = amount.toStringAsFixed(amount == amount.roundToDouble() ? 0 : 2);
  final grouped = text.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))(?<!\.\d*)'),
    (_) => ',',
  );
  return '\$$grouped';
}

/// Which form the screen shows.
enum FormPageLayoutState {
  /// An object that exists.
  ready,

  /// The object is on its way.
  loading,

  /// A new object.
  empty,

  /// The last save has failed, and every change is still there.
  error,
}

/// The fields are at most this wide.
const _formWidth = 576.0;
const _asideWidth = 320.0;
const _asideGap = 48.0;
const _pageWidth = 960.0;

/// From this width the save bar stays at the bottom edge.
const _barWidth = 768.0;

/// From this width the preview is beside the fields.
const _besideWidth = 1024.0;

const _strong = TextStyle(fontWeight: FontWeight.w600);

/// A page to create or edit one object: one column of grouped fields, an error
/// summary that takes the focus, a save bar and a question before unsaved
/// changes are lost.
class FormPageLayout extends StatelessWidget {
  const FormPageLayout({
    super.key,
    this.state = FormPageLayoutState.ready,
    this.onSave = _sendToServer,
    this.onLeave,
  });

  final FormPageLayoutState state;

  /// Saves the values. It answers with the values that were refused, and throws
  /// when nothing was saved.
  final Future<FormPageErrors> Function(FormPageValues values) onSave;

  /// Goes back to where people came from. By default the route is popped.
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) => switch (state) {
    FormPageLayoutState.loading => const _LoadingForm(),
    _ => _WorkshopForm(
      key: ValueKey(state),
      state: state,
      onSave: onSave,
      onLeave: onLeave,
    ),
  };
}

enum _Status { idle, saving, saved, failed }

class _WorkshopForm extends StatefulWidget {
  const _WorkshopForm({
    super.key,
    required this.state,
    required this.onSave,
    required this.onLeave,
  });

  final FormPageLayoutState state;
  final Future<FormPageErrors> Function(FormPageValues values) onSave;
  final VoidCallback? onLeave;

  @override
  State<_WorkshopForm> createState() => _WorkshopFormState();
}

class _WorkshopFormState extends State<_WorkshopForm> {
  late bool _isNew = widget.state == FormPageLayoutState.empty;
  late final int _booked = _isNew ? 0 : _bookedPeople;
  late FormPageValues _saved = _isNew ? const FormPageValues() : _workshop;
  late FormPageValues _values = _saved;
  _Status _status = _Status.idle;
  String _message = '';

  FormPageErrors _errors = const {};

  /// The fields of the error summary. A fixed one stays, so the page keeps
  /// still.
  List<FormPageField> _listed = const [];

  /// Goes up when the changes are thrown away. The time picker may hold text it
  /// could not read, and that goes with them.
  int _discards = 0;

  final _name = TextEditingController();
  final _description = TextEditingController();
  final _places = TextEditingController();
  final _price = TextEditingController();

  /// One around each field. It knows when people leave the field, and it finds
  /// the control inside.
  final _around = {
    for (final field in FormPageField.values)
      field: FocusNode(
        debugLabel: field.name,
        canRequestFocus: false,
        skipTraversal: true,
      ),
  };
  final _summary = FocusNode(debugLabel: 'Error summary');

  @override
  void initState() {
    super.initState();
    if (widget.state == FormPageLayoutState.error) {
      _values = _saved.copyWith(places: '10', price: '48');
      _status = _Status.failed;
    }
    _fillIn();
  }

  @override
  void dispose() {
    for (final controller in [_name, _description, _places, _price]) {
      controller.dispose();
    }
    for (final node in _around.values) {
      node.dispose();
    }
    _summary.dispose();
    super.dispose();
  }

  void _fillIn() {
    _name.text = _values.name;
    _description.text = _values.description;
    _places.text = _values.places;
    _price.text = _values.price;
  }

  int get _changes => _values.changedFrom(_saved).length;

  void _change(FormPageValues next) {
    final changed = next.changedFrom(_values);
    if (changed.isEmpty) return;
    final found = _check(next, _booked);
    setState(() {
      _values = next;
      if (_status != _Status.saving) _status = _Status.idle;
      _errors = {
        for (final field in FormPageField.values)
          // While people type for the first time nothing is wrong yet.
          field: ?switch (_errors[field]) {
            _ when _isRelated(field, changed) => found[field],
            final shown? => changed.contains(field) ? found[field] : shown,
            null => null,
          },
      };
    });
  }

  bool _isRelated(FormPageField field, Set<FormPageField> changed) {
    final value = _values[field];
    return value != null &&
        value != '' &&
        (_dependsOn[field]?.any(changed.contains) ?? false);
  }

  /// A field is checked when people leave it.
  void _onFocusChange(FormPageField field, bool hasFocus) {
    if (hasFocus) return;
    // The time picker reads what was typed at the same moment.
    scheduleMicrotask(() {
      if (!mounted) return;
      final error = _check(_values, _booked)[field];
      if (error == null || error == _errors[field]) return;
      setState(() => _errors = {..._errors, field: error});
    });
  }

  void _show(BuildContext? context) {
    if (context == null) return;
    unawaited(
      Scrollable.ensureVisible(
        context,
        alignment: 0.2,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
      ),
    );
  }

  void _focusField(FormPageField field) {
    final around = _around[field]!;
    around.traversalDescendants.firstOrNull?.requestFocus();
    _show(around.context);
  }

  void _refuse(FormPageErrors errors) {
    setState(() {
      _status = _Status.idle;
      _errors = errors;
      _listed = [
        for (final field in FormPageField.values)
          if (errors.containsKey(field)) field,
      ];
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _summary.requestFocus();
      _show(_summary.context);
    });
  }

  Future<void> _save() async {
    if (_status == _Status.saving) return;
    // A tap on a phone leaves the focus in the field, and the time picker reads
    // what was typed when it loses it.
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.value();
    if (!mounted) return;

    final errors = _check(_values, _booked);
    if (errors.isNotEmpty) return _refuse(errors);

    final sent = _values;
    setState(() => _status = _Status.saving);
    try {
      final refused = await widget.onSave(sent);
      if (!mounted) return;
      if (refused.isNotEmpty) return _refuse(refused);
      setState(() {
        _saved = sent;
        _status = _Status.saved;
        _message =
            '${_isNew ? 'Workshop created' : 'Changes saved'} at '
            '${_clock(TimeOfDay.now())}';
        _errors = const {};
        _listed = const [];
        // Go to the page of the new workshop here. This sample goes on as its
        // edit page.
        _isNew = false;
      });
    } on Object {
      if (mounted) setState(() => _status = _Status.failed);
    }
  }

  Future<void> _leave() async {
    if (_changes > 0) {
      final discard = await RefractionDialog.show<bool>(
        context: context,
        title: const Text('Leave without saving?'),
        content: Text(
          _isNew
              ? 'The workshop is not created yet. What you entered will be '
                    'lost.'
              : 'You have ${_count(_changes, 'unsaved change')}. '
                    '${_changes == 1 ? 'It' : 'They'} will be lost.',
        ),
        actions: [
          Builder(
            builder: (context) => RefractionButton(
              variant: RefractionButtonVariant.outline,
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep editing'),
            ),
          ),
          Builder(
            builder: (context) => RefractionButton(
              variant: RefractionButtonVariant.destructive,
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Discard changes'),
            ),
          ),
        ],
      );
      if (discard != true || !mounted) return;
      setState(() {
        _values = _saved;
        _status = _Status.idle;
        _errors = const {};
        _listed = const [];
        _discards++;
        _fillIn();
      });
      // The route can be popped once it has been built without changes.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
    }
    final onLeave = widget.onLeave;
    if (onLeave != null) return onLeave();
    await Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final booked = _booked > 0
        ? '$_booked people have booked.'
        : 'Nobody has booked yet.';
    return PopScope(
      canPop: _changes == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: _Page(
        isNew: _isNew,
        name: _saved.name,
        description: Text(
          _isNew
              ? 'It opens for booking when you create it.'
              : '${_saved.name}. $booked',
        ),
        onLeave: () => unawaited(_leave()),
        aside: _Preview(values: _values, booked: _booked),
        bar: _saveBar,
        child: KeyedSubtree(key: ValueKey(_discards), child: _fields(context)),
      ),
    );
  }

  /// One field: its label, its control at the width of its answer, and under it
  /// the hint or what is wrong.
  Widget _field(
    FormPageField field,
    Widget child, {
    String? hint,
    double? width,
    RefractionFieldLayout layout = RefractionFieldLayout.stacked,
  }) {
    final error = _errors[field];
    return Focus(
      focusNode: _around[field],
      onFocusChange: (hasFocus) => _onFocusChange(field, hasFocus),
      child: RefractionField(
        label: field.label,
        hint: hint,
        error: error,
        layout: layout,
        child: width == null
            ? child
            : Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(width: width, child: child),
              ),
      ),
    );
  }

  /// One choice out of 2 to 5, all in view.
  Widget _choice(
    FormPageField field, {
    required String? value,
    required List<RefractionRadioItem<String>> items,
    required ValueChanged<String> onChoose,
  }) {
    final data = context.refractionTheme;
    final error = _errors[field];
    return Focus(
      focusNode: _around[field],
      onFocusChange: (hasFocus) => _onFocusChange(field, hasFocus),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: field.label,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: data.spacingSm,
          children: [
            ExcludeSemantics(
              child: Text(
                field.label,
                style: data.resolvedTypography.label.copyWith(
                  color: data.colors.foreground,
                ),
              ),
            ),
            RefractionRadioGroup<String>(
              items: items,
              groupValue: value,
              onChanged: (chosen) {
                if (chosen != null) onChoose(chosen);
              },
            ),
            if (error != null)
              Text(
                error,
                style: data.resolvedTypography.caption.copyWith(
                  color: data.colors.destructiveText,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _fields(BuildContext context) {
    final data = context.refractionTheme;
    final values = _values;
    final start = values.start;

    RefractionInputValidationState? validation(FormPageField field) =>
        _errors.containsKey(field)
        ? RefractionInputValidationState.invalid
        : null;
    Color? border(FormPageField field) =>
        _errors.containsKey(field) ? data.colors.destructiveText : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 40,
      children: [
        if (_listed.isNotEmpty)
          _ErrorSummary(
            focusNode: _summary,
            fields: _listed,
            errors: _errors,
            onOpen: _focusField,
          ),
        _Group(
          title: 'About the workshop',
          children: [
            _field(
              FormPageField.name,
              RefractionInput(
                controller: _name,
                validationState: validation(FormPageField.name),
                onChanged: (text) => _change(_values.copyWith(name: text)),
              ),
              hint: 'People see it in the calendar and on their ticket.',
            ),
            _field(
              FormPageField.description,
              RefractionTextarea(
                controller: _description,
                minLines: 4,
                maxLines: 12,
                style: RefractionTextareaStyle(
                  borderColor: border(FormPageField.description),
                ),
                onChanged: (text) =>
                    _change(_values.copyWith(description: text)),
              ),
              hint:
                  '${values.description.length} of $_descriptionLimit '
                  'characters',
            ),
            _field(
              FormPageField.category,
              RefractionSelect<String>(
                placeholder: 'Choose a category',
                value: values.category,
                style: RefractionSelectStyle(
                  borderColor: border(FormPageField.category),
                ),
                items: [
                  for (final MapEntry(:key, :value) in _categories.entries)
                    DropdownMenuItem(value: key, child: Text(value)),
                ],
                onChanged: (id) => _change(_values.copyWith(category: id)),
              ),
            ),
          ],
        ),
        _Group(
          title: 'When and where',
          description: _booked > 0
              ? 'The $_booked people who booked get an email when you change '
                    'any of these.'
              : null,
          children: [
            _field(
              FormPageField.date,
              RefractionDatePicker(
                format: 'MM/DD/YYYY',
                placeholder: 'Choose a date',
                value: values.date,
                style: RefractionDatePickerStyle(
                  borderColor: border(FormPageField.date),
                ),
                onChanged: (date) => _change(_values.copyWith(date: date)),
              ),
              width: 208,
            ),
            // Two parts of one answer: when it starts and how long it takes.
            Wrap(
              spacing: data.spacingLg,
              runSpacing: data.spacingXl,
              children: [
                SizedBox(
                  width: 144,
                  child: _field(
                    FormPageField.start,
                    RefractionTimePicker(
                      value: start,
                      step: 30,
                      use24HourClock: false,
                      semanticLabel: FormPageField.start.label,
                      style: RefractionTimePickerStyle(
                        borderColor: border(FormPageField.start),
                      ),
                      invalidMessage: (_) => 'Enter a time like 10:00 AM',
                      onChanged: (time) =>
                          _change(_values.copyWith(start: () => time)),
                    ),
                  ),
                ),
                SizedBox(
                  width: 144,
                  child: _field(
                    FormPageField.length,
                    RefractionSelect<int>(
                      value: values.length,
                      items: [
                        for (final MapEntry(:key, :value) in _lengths.entries)
                          DropdownMenuItem(value: key, child: Text(value)),
                      ],
                      onChanged: (length) =>
                          _change(_values.copyWith(length: length)),
                    ),
                    hint: start == null
                        ? null
                        : 'Ends at ${_clock(_after(start, values.length))}',
                  ),
                ),
              ],
            ),
            _choice(
              FormPageField.room,
              value: values.room,
              items: [
                for (final MapEntry(:key, :value) in _rooms.entries)
                  RefractionRadioItem(
                    value: key,
                    label: '${value.name}, ${value.seats} seats',
                  ),
              ],
              onChoose: (room) => _change(_values.copyWith(room: room)),
            ),
          ],
        ),
        _Group(
          title: 'Places and price',
          children: [
            _field(
              FormPageField.places,
              RefractionInput(
                controller: _places,
                validationState: validation(FormPageField.places),
                onChanged: (text) => _change(_values.copyWith(places: text)),
              ),
              hint: _booked > 0 ? '$_booked are booked.' : null,
              width: 96,
            ),
            _field(
              FormPageField.price,
              RefractionInputGroup(
                children: [
                  const RefractionInputGroupAddon(child: Text(r'$')),
                  RefractionInput(
                    controller: _price,
                    validationState: validation(FormPageField.price),
                    onChanged: (text) => _change(_values.copyWith(price: text)),
                  ),
                ],
              ),
              hint: 'Enter 0 for a free workshop.',
              width: 144,
            ),
            _field(
              FormPageField.waitingList,
              RefractionCheckbox(
                value: values.waitingList,
                onChanged: (checked) =>
                    _change(_values.copyWith(waitingList: checked ?? false)),
              ),
              hint:
                  'When somebody cancels, the first person on it gets an '
                  'email.',
              layout: RefractionFieldLayout.inline,
            ),
            _choice(
              FormPageField.cancellation,
              value: values.cancellation,
              items: [
                for (final MapEntry(:key, :value) in _cancellations.entries)
                  RefractionRadioItem(value: key, label: value),
              ],
              onChoose: (id) => _change(_values.copyWith(cancellation: id)),
            ),
          ],
        ),
      ],
    );
  }

  /// The main action, the way out, and how the form stands.
  Widget _saveBar(BuildContext context, {required bool isPhone}) {
    final data = context.refractionTheme;
    final colors = data.colors;
    // A finger needs 44.
    final size = isPhone
        ? RefractionButtonSize.lg
        : RefractionButtonSize.defaultSize;
    final (standing, color) = switch (_status) {
      _Status.saving => ('Saving…', colors.mutedForeground),
      _Status.saved => (_message, colors.mutedForeground),
      _ when _errors.isNotEmpty => (
        '${_count(_errors.length, 'field')} to fix',
        colors.destructiveText,
      ),
      _ when _isNew => (
        _changes > 0 ? 'Not created yet' : '',
        colors.mutedForeground,
      ),
      _ => (
        _changes > 0
            ? _count(_changes, 'unsaved change')
            : 'No unsaved changes',
        colors.mutedForeground,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: data.spacingLg,
      children: [
        if (_status == _Status.failed)
          RefractionAlert(
            variant: RefractionAlertVariant.destructive,
            title: _isNew
                ? 'The workshop was not created'
                : 'The changes were not saved',
            description:
                'Check your connection and try again. Everything you entered '
                'is still here.',
          ),
        Wrap(
          spacing: data.spacingMd,
          runSpacing: data.spacingSm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            RefractionButton(
              size: size,
              isLoading: _status == _Status.saving,
              onPressed: () => unawaited(_save()),
              child: Text(switch (_status) {
                _Status.failed => 'Try again',
                _ => _isNew ? 'Create workshop' : 'Save changes',
              }),
            ),
            RefractionButton(
              size: size,
              variant: RefractionButtonVariant.outline,
              onPressed: () => unawaited(_leave()),
              child: const Text('Cancel'),
            ),
            if (standing.isNotEmpty)
              Semantics(
                // The number of changes is not news on every key.
                liveRegion:
                    _status == _Status.saving || _status == _Status.saved,
                child: Text(standing, style: TextStyle(color: color)),
              ),
          ],
        ),
      ],
    );
  }
}

/// The page around the fields: where people are, what they do here, the preview
/// beside or under the fields, and the save bar.
class _Page extends StatelessWidget {
  const _Page({
    this.isNew = false,
    required this.name,
    required this.description,
    this.onLeave,
    required this.aside,
    this.bar,
    required this.child,
  });

  final bool isNew;
  final String name;
  final Widget description;
  final VoidCallback? onLeave;
  final Widget aside;
  final Widget Function(BuildContext context, {required bool isPhone})? bar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    final colors = data.colors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: DefaultTextStyle(
          style: data.resolvedTypography.body.copyWith(
            color: colors.foreground,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isPhone = width < _barWidth;
              final isBeside = width >= _besideWidth;
              final edge = isPhone ? data.spacingLg : data.spacingXl;
              final side = EdgeInsets.symmetric(
                horizontal: math.max(edge, (width - _pageWidth) / 2),
              );
              final bar = this.bar?.call(context, isPhone: isPhone);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: side.copyWith(top: 24),
                          sliver: SliverToBoxAdapter(child: _header(data)),
                        ),
                        SliverPadding(
                          padding: side.copyWith(bottom: isPhone ? 24 : 48),
                          sliver: isBeside ? _beside() : _under(),
                        ),
                        // Over the page of a phone the bar would hide the field
                        // above the keyboard.
                        if (isPhone && bar != null)
                          SliverPadding(
                            padding: side.copyWith(bottom: 16),
                            sliver: SliverToBoxAdapter(child: bar),
                          ),
                      ],
                    ),
                  ),
                  if (!isPhone && bar != null)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: colors.border,
                            width: data.borderWidth,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: side.copyWith(top: 16, bottom: 16),
                        child: _column(bar),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _header(RefractionThemeData data) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: data.spacingLg,
    children: [
      RefractionBreadcrumbs(
        items: [
          const BreadcrumbItem(label: 'Workshops', href: '/workshops'),
          if (isNew)
            const BreadcrumbItem(label: 'New workshop')
          else ...[
            BreadcrumbItem(label: name, href: '/workshops/first-bowls'),
            const BreadcrumbItem(label: 'Edit'),
          ],
        ],
        onNavigate: (_) => onLeave?.call(),
      ),
      RefractionPageHeader(
        title: Text(isNew ? 'New workshop' : 'Edit workshop'),
        description: description,
      ),
    ],
  );

  static Widget _column(Widget child) => Align(
    alignment: AlignmentDirectional.topStart,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _formWidth),
      child: child,
    ),
  );

  /// Part of both columns, so that the preview keeps it above itself when it
  /// stays in view.
  static const _underHeader = EdgeInsets.only(top: 24);

  Widget _under() => SliverToBoxAdapter(
    child: _column(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 40,
        children: [
          Padding(padding: _underHeader, child: child),
          aside,
        ],
      ),
    ),
  );

  /// The preview stays in view while the fields scroll.
  Widget _beside() => SliverCrossAxisGroup(
    slivers: [
      SliverConstrainedCrossAxis(
        maxExtent: _formWidth,
        sliver: SliverToBoxAdapter(
          child: Padding(padding: _underHeader, child: child),
        ),
      ),
      SliverConstrainedCrossAxis(
        maxExtent: _asideGap + _asideWidth,
        sliver: PinnedHeaderSliver(
          child: Padding(
            padding: _underHeader.add(
              const EdgeInsetsDirectional.only(start: _asideGap),
            ),
            child: aside,
          ),
        ),
      ),
    ],
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.title, this.description, required this.children});

  final String title;
  final String? description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    final description = this.description;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          headingLevel: 2,
          child: Text(title, style: _strong.copyWith(fontSize: 16)),
        ),
        if (description != null)
          Padding(
            padding: EdgeInsets.only(top: data.spacingXs),
            child: Text(
              description,
              style: TextStyle(color: data.colors.mutedForeground),
            ),
          ),
        SizedBox(height: data.spacingLg),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: data.spacingXl,
          children: children,
        ),
      ],
    );
  }
}

/// Every field to fix, each with a way to it. It takes the focus when a save is
/// refused.
class _ErrorSummary extends StatelessWidget {
  const _ErrorSummary({
    required this.focusNode,
    required this.fields,
    required this.errors,
    required this.onOpen,
  });

  final FocusNode focusNode;
  final List<FormPageField> fields;
  final FormPageErrors errors;
  final ValueChanged<FormPageField> onOpen;

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    final colors = data.colors;
    final isFixed = errors.isEmpty;
    final (tone, text) = isFixed
        ? (colors.success, colors.successText)
        : (colors.destructive, colors.destructiveText);
    return Focus(
      focusNode: focusNode,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.08),
            border: Border.all(color: tone.withValues(alpha: 0.25)),
            borderRadius: BorderRadius.circular(data.radiusLg),
          ),
          child: Padding(
            padding: EdgeInsets.all(data.spacingLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: data.spacingXs,
              children: [
                Semantics(
                  header: true,
                  headingLevel: 2,
                  liveRegion: true,
                  child: Text(
                    isFixed
                        ? 'All fixed. Save again.'
                        : 'Fix ${_count(errors.length, 'field')} to save',
                    style: _strong.copyWith(color: text),
                  ),
                ),
                for (final field in fields)
                  if (errors[field] case final error?)
                    _ErrorLink(text: error, onOpen: () => onOpen(field))
                  else
                    Padding(
                      padding: _ErrorLink.paddingOf(context),
                      child: Text(
                        '${field.label.replaceFirst(' (optional)', '')}: fixed',
                        style: TextStyle(color: colors.mutedForeground),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A link button of the library is one line high, and an error may take two.
class _ErrorLink extends StatefulWidget {
  const _ErrorLink({required this.text, required this.onOpen});

  /// On a phone a line and this are 45 high, which is room for a finger.
  static EdgeInsets paddingOf(BuildContext context) => EdgeInsets.symmetric(
    vertical: MediaQuery.sizeOf(context).width < _barWidth ? 12 : 2,
  );

  final String text;
  final VoidCallback onOpen;

  @override
  State<_ErrorLink> createState() => _ErrorLinkState();
}

class _ErrorLinkState extends State<_ErrorLink> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    return Semantics(
      link: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (hasFocus) =>
            setState(() => _hasFocus = hasFocus),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onOpen(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onOpen,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(data.radiusSm),
              boxShadow: [
                if (_hasFocus)
                  BoxShadow(
                    color: data.colors.ring,
                    spreadRadius: 2,
                    blurStyle: BlurStyle.outer,
                  ),
              ],
            ),
            child: Padding(
              padding: _ErrorLink.paddingOf(context),
              child: Text(
                widget.text,
                style: const TextStyle(decoration: TextDecoration.underline),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What people who book will see, and what the numbers come to. It holds no
/// field and no button.
class _Preview extends StatelessWidget {
  const _Preview({required this.values, required this.booked});

  final FormPageValues values;
  final int booked;

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    final muted = TextStyle(color: data.colors.mutedForeground);
    final errors = _check(values, booked);
    final places = errors.containsKey(FormPageField.places)
        ? null
        : int.parse(values.places.trim());
    final price = errors.containsKey(FormPageField.price)
        ? null
        : double.parse(values.price.trim());
    final category = _categories[values.category];
    final name = values.name.trim();
    final date = values.date;
    final start = values.start;
    final time = start == null
        ? 'no time yet'
        : '${_clock(start)} to ${_clock(_after(start, values.length))}';

    return _PreviewCard(
      children: [
        if (category != null)
          RefractionBadge(
            variant: RefractionBadgeVariant.outline,
            child: Text(category),
          ),
        Text(
          name.isEmpty ? 'No name yet' : name,
          style: _strong.copyWith(fontSize: 16),
        ),
        Text(date == null ? 'No date yet' : '${_longDate(date)}, $time'),
        Text(_rooms[values.room]?.name ?? 'No room yet'),
        Text(switch (price) {
          null => 'No price yet',
          0 => 'Free',
          _ => '${_money(price)} a person',
        }),
        if (places != null)
          Text(
            places > booked
                ? '${_count(places - booked, 'place')} left'
                : values.waitingList
                ? 'Full, with a waiting list'
                : 'Full',
            style: muted,
          ),
        if (places != null && price != null && price > 0)
          Padding(
            padding: EdgeInsets.only(top: data.spacingSm),
            child: Text(
              'If every place sells: ${_money(places * price)}',
              style: muted,
            ),
          ),
      ],
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    return RefractionCard(
      padding: EdgeInsets.all(data.spacingXl),
      style: RefractionCardStyle(
        background: data.colors.surfaceSubtle,
        shadow: const [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: data.spacingSm,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: data.spacingSm),
            child: Semantics(
              header: true,
              headingLevel: 2,
              child: const Text('On the booking page', style: _strong),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

/// What is known is real, and each field has its final size.
class _LoadingForm extends StatelessWidget {
  const _LoadingForm();

  static Widget _bar(double height, {double? width}) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: RefractionSkeleton(width: width, height: height),
  );

  static Widget _field(FormPageField field, {double? width, double? height}) =>
      _LoadingField(field: field, width: width, height: height);

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    return Semantics(
      container: true,
      liveRegion: true,
      label: 'Loading the workshop',
      child: _Page(
        name: 'Workshop',
        description: _bar(20, width: 256),
        aside: _PreviewCard(
          children: [_bar(20, width: 160), _bar(16), _bar(16, width: 112)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 40,
          children: [
            _Group(
              title: 'About the workshop',
              children: [
                _field(FormPageField.name),
                _field(FormPageField.description, height: 96),
                _field(FormPageField.category),
              ],
            ),
            _Group(
              title: 'When and where',
              children: [
                _field(FormPageField.date, width: 208),
                Wrap(
                  spacing: data.spacingLg,
                  runSpacing: data.spacingXl,
                  children: [
                    SizedBox(width: 144, child: _field(FormPageField.start)),
                    SizedBox(width: 144, child: _field(FormPageField.length)),
                  ],
                ),
                _field(FormPageField.room, width: 144, height: 84),
              ],
            ),
            _Group(
              title: 'Places and price',
              children: [
                _field(FormPageField.places, width: 96),
                _field(FormPageField.price, width: 144),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingField extends StatelessWidget {
  const _LoadingField({required this.field, this.width, this.height});

  final FormPageField field;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: data.spacingXs,
      children: [
        Text(
          field.label,
          style: data.resolvedTypography.label.copyWith(
            color: data.colors.foreground,
          ),
        ),
        _LoadingForm._bar(height ?? data.controlHeightMd, width: width),
      ],
    );
  }
}

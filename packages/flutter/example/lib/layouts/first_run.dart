import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/* ------------------------------------- Sample data: replace it with yours */

const _account = 'Northside Repairs';
const _you = (name: 'Rosa Whitlock', email: 'rosa@northside.example');

enum _Status {
  fresh('New'),
  waiting('Waiting for approval'),
  inProgress('In progress'),
  ready('Ready to collect');

  const _Status(this.label);

  final String label;

  Color dot(RefractionColors colors) => switch (this) {
    fresh => colors.info,
    waiting => colors.pending,
    inProgress => colors.primary,
    ready => colors.success,
  };
}

class _Job {
  const _Job(this.title, this.customer, [this.status = _Status.fresh]);

  final String title;
  final String customer;
  final _Status status;
}

class _Customer {
  const _Customer(this.name, [this.contact = '']);

  final String name;
  final String contact;
}

const _firstJob = _Job('Touring bike, bent rear wheel', 'Ines Park');

/// They are only drawn. They are never saved, counted or shown to anybody else.
const _sampleJobs = [
  _Job('Road bike, gears slip', 'Elena Marsh', _Status.waiting),
  _Job('City bike, full service', 'Tom Okafor', _Status.inProgress),
  _Job('Cargo bike, flat battery', 'June Sato', _Status.ready),
];

enum _Task {
  job(
    title: 'Create your first job',
    reason: 'Start with the repair that is on your bench now.',
    button: 'New job',
    opens: 'New job',
  ),
  customers(
    title: 'Import your customers',
    reason: 'Paste them from a spreadsheet, all at once.',
    button: 'Import',
    opens: 'Import customers',
  ),
  people(
    title: 'Invite the people you work with',
    reason: 'Everybody sees the same jobs, and what is next.',
    button: 'Invite',
    opens: 'Invite people',
  ),
  notifications(
    title: 'Turn on notifications',
    reason: 'Know at once when a customer approves a price.',
    button: 'Turn on',
    opens: 'Turn on notifications',
  );

  const _Task({
    required this.title,
    required this.reason,
    required this.button,
    required this.opens,
  });

  final String title;
  final String reason;
  final String button;
  final String opens;
}

enum _Area {
  jobs(
    label: 'Jobs',
    icon: Icons.assignment_outlined,
    loading: 'Loading jobs',
    failed: 'Jobs could not be loaded',
  ),
  customers(
    label: 'Customers',
    icon: Icons.contacts_outlined,
    loading: 'Loading customers',
    failed: 'Customers could not be loaded',
  ),
  team(
    label: 'Team',
    icon: Icons.group_outlined,
    loading: 'Loading team',
    failed: 'The team could not be loaded',
  );

  const _Area({
    required this.label,
    required this.icon,
    required this.loading,
    required this.failed,
  });

  final String label;
  final IconData icon;
  final String loading;
  final String failed;
}

/* -------------------------------------------------------------- The screen */

/// What the screen has to show.
enum FirstRunLayoutState {
  /// A few minutes in: the first job is there.
  ready,

  /// The account is on its way.
  loading,

  /// The first second of a new account.
  empty,

  /// The account did not load.
  error,
}

/// The first minutes in a new account: the product itself, with a short list
/// of what is left to set up.
class FirstRunLayout extends StatelessWidget {
  /// What the screen has to show.
  final FirstRunLayoutState state;

  /// Makes the system ask whether the app may send notifications, and says
  /// whether it may. In a product this calls the notifications plugin.
  final Future<bool> Function()? askPermission;

  /// Creates the screen.
  const FirstRunLayout({
    super.key,
    this.state = FirstRunLayoutState.ready,
    this.askPermission,
  });

  @override
  Widget build(BuildContext context) => _FirstRun(
    key: ValueKey(state),
    state: state,
    askPermission: askPermission ?? () async => true,
  );
}

class _FirstRun extends StatefulWidget {
  const _FirstRun({
    super.key,
    required this.state,
    required this.askPermission,
  });

  final FirstRunLayoutState state;
  final Future<bool> Function() askPermission;

  @override
  State<_FirstRun> createState() => _FirstRunState();
}

class _FirstRunState extends State<_FirstRun> {
  late bool _failed = widget.state == FirstRunLayoutState.error;
  late List<_Job> _jobs = [
    if (widget.state != FirstRunLayoutState.empty) _firstJob,
  ];
  _Area _area = _Area.jobs;
  bool _samples = false;
  List<_Customer> _imported = [];
  List<String> _invited = [];
  bool _notified = false;

  /// Save this one for each person: a list that was hidden stays hidden.
  bool _hidden = false;

  bool get _loading => widget.state == FirstRunLayoutState.loading;

  /// A task is done when the account says so. Nobody ticks it.
  Set<_Task> get _done => {
    if (_jobs.isNotEmpty) _Task.job,
    if (_imported.isNotEmpty) _Task.customers,
    if (_invited.isNotEmpty) _Task.people,
    if (_notified) _Task.notifications,
  };

  Future<void> _start(_Task task) => switch (task) {
    _Task.job => _createJob(),
    _Task.customers => _importCustomers(),
    _Task.people => _invite(),
    _Task.notifications => _turnOnNotifications(),
  };

  Future<void> _createJob() async {
    final job = await _ask<_Job>('New job', const _JobForm());
    if (job == null || !mounted) return;
    setState(() => _jobs = [job, ..._jobs]);
  }

  Future<void> _importCustomers() async {
    final found = await _ask<List<_Customer>>(
      'Import customers',
      const _ImportForm(),
    );
    if (found == null || !mounted) return;
    setState(() => _imported = [..._imported, ...found]);
    _say(
      '${_countOf(found.length, 'customer')} imported',
      undo: () => _imported = [
        for (final customer in _imported)
          if (!found.contains(customer)) customer,
      ],
    );
  }

  Future<void> _invite() async {
    final addresses = await _ask<List<String>>(
      'Invite people',
      const _InviteForm(),
    );
    if (addresses == null || !mounted) return;
    setState(() => _invited = {..._invited, ...addresses}.toList());
    _say('${_countOf(addresses.length, 'invitation')} sent');
  }

  Future<void> _turnOnNotifications() async {
    final where = await _ask<_Channel>(
      'Turn on notifications',
      _NotificationsForm(askPermission: widget.askPermission),
    );
    if (where == null || !mounted) return;
    setState(() => _notified = true);
    _say(switch (where) {
      _Channel.device => 'Notifications are on',
      _Channel.email => 'You get an email instead',
    });
  }

  void _hideList() {
    setState(() => _hidden = true);
    if (_done.length < _Task.values.length) {
      _say('Set-up list hidden', undo: () => _hidden = false);
    }
  }

  void _removeSamples() {
    setState(() => _samples = false);
    _say('Sample jobs removed', undo: () => _samples = true);
  }

  /// Opens a dialog that gives back what was filled in, or nothing.
  Future<T?> _ask<T>(String title, Widget form) => RefractionDialog.show<T>(
    context: context,
    title: Text(title),
    content: form,
    // The form has its own, because they change with what is filled in.
    actions: const [],
  );

  void _say(String message, {VoidCallback? undo}) {
    RefractionSnackbar.show(
      context: context,
      message: message,
      actionLabel: undo == null ? null : 'Undo',
      onAction: undo == null
          ? null
          : () {
              if (mounted) setState(undo);
            },
      // Above the bar with the areas on a phone.
      style: RefractionAdaptiveTabNav.isDocked(context)
          ? const RefractionSnackbarStyle(
              margin: EdgeInsets.fromLTRB(16, 16, 16, 88),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final docked = RefractionAdaptiveTabNav.isDocked(context);
    final areas = RefractionAdaptiveTabNav<_Area>(
      semanticLabel: 'Main',
      docked: docked,
      active: _area,
      onSelected: (area) => setState(() => _area = area),
      items: [
        for (final area in _Area.values)
          RefractionAdaptiveTabItem(
            value: area,
            label: area.label,
            icon: Icon(area.icon),
          ),
      ],
    );

    return Scaffold(
      backgroundColor: context.refractionTheme.colors.background,
      bottomNavigationBar: docked ? areas : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(context, docked ? null : areas),
          Expanded(
            child: SingleChildScrollView(
              // Each area starts at its top.
              key: ValueKey(_area),
              child: SafeArea(
                top: false,
                child: _PageWidth(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 24,
                    children: _page(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, Widget? areas) {
    final theme = context.refractionTheme;
    final left = _Task.values.length - _done.length;
    final listed = _area == _Area.jobs && !_hidden;
    final account = Text(
      _account,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.resolvedTypography.label.copyWith(
        color: theme.colors.foreground,
        fontWeight: FontWeight.w600,
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.colors.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: _PageWidth(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Row(
              spacing: 16,
              children: [
                if (areas == null)
                  Expanded(child: account)
                else ...[
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 192),
                    child: account,
                  ),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: areas,
                    ),
                  ),
                ],
                if (!_loading && !_failed && left > 0 && !listed)
                  _SmallButton(
                    text: 'Finish set-up, $left left',
                    onPressed: () => setState(() {
                      _area = _Area.jobs;
                      _hidden = false;
                    }),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _page() {
    final title = Text(_area.label);
    if (_loading) {
      return [
        RefractionPageHeader(title: title),
        _LoadingRows(
          label: _area.loading,
          withList: _area == _Area.jobs && !_hidden,
        ),
      ];
    }
    if (_failed) {
      return [
        RefractionPageHeader(title: title),
        Semantics(
          container: true,
          liveRegion: true,
          child: RefractionEmptyState(
            tone: RefractionEmptyStateTone.danger,
            icon: const Icon(Icons.warning_amber_rounded),
            title: Text(_area.failed),
            description: const Text('Check your connection and try again.'),
            actions: [
              RefractionButton(
                variant: RefractionButtonVariant.outline,
                onPressed: () => setState(() => _failed = false),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ];
    }
    return switch (_area) {
      _Area.jobs => _jobsPage(title),
      _Area.customers => _customersPage(title),
      _Area.team => _teamPage(title),
    };
  }

  List<Widget> _jobsPage(Widget title) {
    final create = RefractionButton(
      onPressed: _createJob,
      child: const Text('New job'),
    );
    final empty = _jobs.isEmpty && !_samples;
    return [
      RefractionPageHeader(title: title, actions: [if (!empty) create]),
      if (!_hidden) _SetUpList(done: _done, onStart: _start, onHide: _hideList),
      if (empty)
        RefractionEmptyState(
          icon: Icon(_Area.jobs.icon),
          title: const Text('No jobs yet'),
          description: const Text(
            'Each repair you take in gets a job here, with its customer, its '
            'price and what happens next.',
          ),
          actions: [
            create,
            RefractionButton(
              variant: RefractionButtonVariant.outline,
              onPressed: () => setState(() => _samples = true),
              child: const Text('Show sample jobs'),
            ),
          ],
        ),
      if (!empty) _allJobs(),
    ];
  }

  /// A card with the same edges as the set-up list above it, and a heading of
  /// its own.
  Widget _allJobs() {
    final theme = context.refractionTheme;
    return RefractionCard(
      // The rows have room of their own at their sides.
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Semantics(
              header: true,
              headingLevel: 2,
              child: Text(
                'All jobs',
                style: theme.resolvedTypography.title.copyWith(fontSize: 16),
              ),
            ),
          ),
          if (_jobs.isNotEmpty) _rows([for (final job in _jobs) _jobRow(job)]),
          if (_samples) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MutedText(
                    '${_sampleJobs.length} samples to look around with. Only '
                    'you see them.',
                  ),
                  _SmallButton(
                    text: 'Remove samples',
                    onPressed: _removeSamples,
                  ),
                ],
              ),
            ),
            _rows([for (final job in _sampleJobs) _jobRow(job, sample: true)]),
          ],
        ],
      ),
    );
  }

  /// Give it `onTap` to open the job.
  Widget _jobRow(_Job job, {bool sample = false}) {
    final customer = job.customer.isEmpty ? 'No customer yet' : job.customer;
    return RefractionListItem(
      title: Text(job.title),
      subtitle: Text(sample ? 'Sample · $customer' : customer),
      trailing: RefractionStatusBadge(
        label: job.status.label,
        dotColor: job.status.dot(context.refractionTheme.colors),
      ),
    );
  }

  List<Widget> _customersPage(Widget title) {
    final button = RefractionButton(
      onPressed: _importCustomers,
      child: const Text('Import customers'),
    );
    // The people named on a job are customers too, once each.
    final known = {for (final customer in _imported) customer.name};
    final customers = [
      ..._imported,
      for (final job in _jobs)
        if (job.customer.isNotEmpty && known.add(job.customer))
          _Customer(job.customer),
    ];
    return [
      RefractionPageHeader(
        title: title,
        actions: [if (customers.isNotEmpty) button],
      ),
      if (customers.isEmpty)
        RefractionEmptyState(
          icon: Icon(_Area.customers.icon),
          title: const Text('No customers yet'),
          description: const Text(
            'How to reach each customer, and everything you have repaired for '
            'them, is kept here.',
          ),
          actions: [button],
        )
      else
        _rows([
          for (final _Customer(:name, :contact) in customers)
            RefractionListItem(
              leading: _Initials(name),
              title: Text(name),
              subtitle: Text(
                contact.isEmpty ? 'No contact details yet' : contact,
              ),
            ),
        ]),
    ];
  }

  List<Widget> _teamPage(Widget title) {
    final button = RefractionButton(
      onPressed: _invite,
      child: const Text('Invite people'),
    );
    return [
      RefractionPageHeader(
        title: title,
        actions: [if (_invited.isNotEmpty) button],
      ),
      if (_invited.isEmpty)
        RefractionEmptyState(
          icon: Icon(_Area.team.icon),
          title: const Text('Only you so far'),
          description: const Text(
            'The people you invite see every job and can change it. You can '
            'remove them at any time.',
          ),
          actions: [button],
        )
      else
        _rows([
          RefractionListItem(
            leading: _Initials(_you.name),
            title: Text('${_you.name} (you)'),
            subtitle: Text(_you.email),
          ),
          for (final address in _invited)
            RefractionListItem(
              leading: _Initials(address),
              title: Text(address),
              trailing: RefractionStatusBadge(
                label: 'Invited',
                dotColor: context.refractionTheme.colors.pending,
              ),
            ),
        ]),
    ];
  }

  Widget _rows(List<Widget> children) => RefractionListItemGroup(
    kind: RefractionListKind.navigation,
    children: children,
  );
}

/* --------------------------------------------------------- The set-up list */

class _SetUpList extends StatelessWidget {
  const _SetUpList({
    required this.done,
    required this.onStart,
    required this.onHide,
  });

  final Set<_Task> done;
  final ValueChanged<_Task> onStart;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final open = [
      for (final task in _Task.values)
        if (!done.contains(task)) task,
    ];
    final wide = MediaQuery.sizeOf(context).width >= 640;

    return RefractionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      header: true,
                      headingLevel: 2,
                      child: Text(
                        open.isEmpty
                            ? '$_account is set up'
                            : 'Set up $_account',
                        style: theme.resolvedTypography.title.copyWith(
                          color: theme.colors.cardForeground,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Semantics(
                      liveRegion: true,
                      child: _MutedText(
                        '${done.length} of ${_Task.values.length} done',
                      ),
                    ),
                  ],
                ),
              ),
              _SmallButton(
                variant: open.isEmpty
                    ? RefractionButtonVariant.outline
                    : RefractionButtonVariant.ghost,
                text: open.isEmpty ? 'Close' : 'Hide',
                onPressed: onHide,
              ),
            ],
          ),
          if (open.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              // The words above say the same.
              child: ExcludeSemantics(
                child: RefractionProgressDisplay(
                  value: done.length.toDouble(),
                  max: _Task.values.length.toDouble(),
                  style: const RefractionProgressDisplayStyle(height: 4),
                ),
              ),
            ),
            for (final task in _Task.values)
              _taskRow(
                theme,
                task,
                // A phone has room for the reason of the next one only.
                withReason: wide || task == open.first,
              ),
          ],
        ],
      ),
    );
  }

  Widget _taskRow(
    RefractionThemeData theme,
    _Task task, {
    required bool withReason,
  }) {
    final colors = theme.colors;
    final isDone = done.contains(task);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: task == _Task.values.first
            ? null
            : Border(top: BorderSide(color: colors.border)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            spacing: 12,
            children: [
              Icon(
                isDone ? Icons.check_circle_outline : Icons.circle_outlined,
                size: 20,
                color: isDone ? colors.successText : colors.mutedForeground,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      semanticsLabel:
                          '${isDone ? 'Done' : 'To do'}: ${task.title}',
                      style: theme.resolvedTypography.body.copyWith(
                        color: isDone
                            ? colors.mutedForeground
                            : colors.cardForeground,
                        fontWeight: isDone ? null : FontWeight.w500,
                      ),
                    ),
                    if (!isDone && withReason) _MutedText(task.reason),
                  ],
                ),
              ),
              if (!isDone)
                _SmallButton(
                  text: task.button,
                  semanticLabel: task.opens,
                  onPressed: () => onStart(task),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// As high as what comes in its place. No count: nobody knows it yet.
class _LoadingRows extends StatelessWidget {
  const _LoadingRows({required this.label, required this.withList});

  final String label;
  final bool withList;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: label,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        if (withList)
          RefractionCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const RefractionSkeleton(width: 224, height: 20),
                for (final _ in _Task.values)
                  const SizedBox(
                    height: 56,
                    child: Row(
                      spacing: 12,
                      children: [
                        RefractionSkeleton(
                          shape: SkeletonShape.circular,
                          width: 20,
                          height: 20,
                        ),
                        RefractionSkeleton(width: 192, height: 14),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final _ in _sampleJobs)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    RefractionSkeleton(width: 176, height: 14),
                    RefractionSkeleton(width: 96, height: 14),
                  ],
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

/* ------------------------------------------------------------- The dialogs */

class _JobForm extends StatefulWidget {
  const _JobForm();

  @override
  State<_JobForm> createState() => _JobFormState();
}

class _JobFormState extends State<_JobForm> {
  final _title = TextEditingController();
  final _customer = TextEditingController();
  final _first = FocusNode();
  bool _submitted = false;

  @override
  void dispose() {
    _title.dispose();
    _customer.dispose();
    _first.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isNotEmpty) {
      return Navigator.of(context).pop(_Job(title, _customer.text.trim()));
    }
    setState(() => _submitted = true);
    _first.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final problem = _submitted && _title.text.trim().isEmpty
        ? 'Enter what you repair'
        : null;
    return _TaskForm(
      description:
          'These two are enough to start. Add the price, photos and notes '
          'later.',
      submit: 'Create job',
      onSubmit: _submit,
      children: [
        RefractionField(
          label: 'Repair',
          error: problem,
          child: RefractionInput(
            controller: _title,
            focusNode: _first,
            placeholder: 'City bike, new brake pads',
            validationState: _validity(problem),
            onChanged: (_) => setState(() {}),
          ),
        ),
        RefractionField(
          label: 'Customer (optional)',
          child: RefractionInput(
            controller: _customer,
            onSubmitted: (_) => _submit(),
          ),
        ),
      ],
    );
  }
}

class _ImportForm extends StatefulWidget {
  const _ImportForm();

  @override
  State<_ImportForm> createState() => _ImportFormState();
}

class _ImportFormState extends State<_ImportForm> {
  final _text = TextEditingController();
  final _field = FocusNode();
  bool _submitted = false;

  @override
  void dispose() {
    _text.dispose();
    _field.dispose();
    super.dispose();
  }

  void _submit() {
    final found = _readCustomers(_text.text);
    if (found.isNotEmpty) return Navigator.of(context).pop(found);
    setState(() => _submitted = true);
    _field.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final count = _readCustomers(_text.text).length;
    final problem = _submitted && count == 0 ? 'Paste at least one name' : null;
    return _TaskForm(
      description:
          'Copy the rows from your spreadsheet and paste them here: the name '
          'first, then an email address or a phone number.',
      submit: count == 0
          ? 'Import customers'
          : 'Import ${_countOf(count, 'customer')}',
      onSubmit: _submit,
      children: [
        RefractionField(
          label: 'Customers',
          hint: count == 0
              ? 'One customer on each line'
              : '${_countOf(count, 'customer')} found',
          error: problem,
          child: RefractionTextarea(
            controller: _text,
            focusNode: _field,
            minLines: 5,
            maxLines: 10,
            placeholder: 'Elena Marsh, elena@example.com',
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }
}

class _InviteForm extends StatefulWidget {
  const _InviteForm();

  @override
  State<_InviteForm> createState() => _InviteFormState();
}

class _InviteFormState extends State<_InviteForm> {
  static final _between = RegExp(r'[\s,;]+');
  static final _address = RegExp(r'^[^@]+@[^@]+\.[^@.]+$');

  final _text = TextEditingController();
  final _field = FocusNode();
  bool _submitted = false;

  @override
  void dispose() {
    _text.dispose();
    _field.dispose();
    super.dispose();
  }

  List<String> get _addresses => {
    for (final address in _text.text.split(_between))
      if (address.isNotEmpty) address,
  }.toList();

  String? get _problem {
    if (_addresses.isEmpty) {
      return 'Enter an email address, like sam@example.com';
    }
    for (final address in _addresses) {
      if (!_address.hasMatch(address)) {
        return 'Write $address as a full address, like sam@example.com';
      }
    }
    return null;
  }

  void _submit() {
    if (_problem == null) return Navigator.of(context).pop(_addresses);
    setState(() => _submitted = true);
    _field.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final problem = _submitted ? _problem : null;
    return _TaskForm(
      description:
          'They get an email with a link. They see every job and can change '
          'it.',
      submit: _addresses.length > 1 ? 'Send invitations' : 'Send invitation',
      onSubmit: _submit,
      children: [
        RefractionField(
          label: 'Email addresses',
          hint: 'Put a comma between two addresses',
          error: problem,
          child: RefractionInput(
            controller: _text,
            focusNode: _field,
            validationState: _validity(problem),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
        ),
      ],
    );
  }
}

/// Where the news about a job goes.
enum _Channel { device, email }

/// Says what the person gets before the system asks, because it asks only once.
class _NotificationsForm extends StatefulWidget {
  const _NotificationsForm({required this.askPermission});

  final Future<bool> Function() askPermission;

  @override
  State<_NotificationsForm> createState() => _NotificationsFormState();
}

class _NotificationsFormState extends State<_NotificationsForm> {
  bool _blocked = false;

  Future<void> _submit() async {
    if (_blocked) return Navigator.of(context).pop(_Channel.email);
    final allowed = await widget.askPermission();
    if (!mounted) return;
    if (allowed) return Navigator.of(context).pop(_Channel.device);
    setState(() => _blocked = true);
  }

  @override
  Widget build(BuildContext context) => _TaskForm(
    description:
        'You get one when a customer approves or declines a price, and for '
        'nothing else.',
    submit: _blocked ? 'Email me instead' : 'Turn on notifications',
    cancel: 'Not now',
    onSubmit: _submit,
    children: [
      if (_blocked)
        Semantics(
          liveRegion: true,
          child: const RefractionCallout(
            variant: RefractionCalloutVariant.warning,
            description:
                'Your phone blocks notifications from this app. You can allow '
                'them in its settings.',
          ),
        )
      else
        Text(
          'Your phone asks next. Choose “Allow”.',
          style: TextStyle(
            color: context.refractionTheme.colors.popoverForeground,
          ),
        ),
    ],
  );
}

/// What each dialog holds under its title.
class _TaskForm extends StatelessWidget {
  const _TaskForm({
    required this.description,
    required this.submit,
    required this.onSubmit,
    required this.children,
    this.cancel = 'Cancel',
  });

  final String description;
  final String submit;
  final String cancel;
  final VoidCallback onSubmit;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Text(description),
        ...children,
        // Where they do not fit beside each other, the main one is on top.
        OverflowBar(
          alignment: MainAxisAlignment.end,
          overflowAlignment: OverflowBarAlignment.end,
          overflowDirection: VerticalDirection.up,
          spacing: 8,
          overflowSpacing: 8,
          children: [
            IntrinsicWidth(
              child: RefractionButton(
                variant: RefractionButtonVariant.outline,
                onPressed: () => Navigator.of(context).pop(),
                child: Text(cancel),
              ),
            ),
            IntrinsicWidth(
              child: RefractionButton(onPressed: onSubmit, child: Text(submit)),
            ),
          ],
        ),
      ],
    ),
  );
}

/* ------------------------------------------------------------- Small parts */

/// The one column of the page: 768 wide at most, with the page's own margins.
class _PageWidth extends StatelessWidget {
  const _PageWidth({required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final margin = MediaQuery.sizeOf(context).width < 640 ? 16.0 : 24.0;
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 768),
        child: Padding(
          padding: padding + EdgeInsets.symmetric(horizontal: margin),
          child: child,
        ),
      ),
    );
  }
}

/// As wide as its text, and high enough for a finger on a phone.
class _SmallButton extends StatelessWidget {
  const _SmallButton({
    required this.text,
    required this.onPressed,
    this.semanticLabel,
    this.variant = RefractionButtonVariant.outline,
  });

  final String text;
  final String? semanticLabel;
  final VoidCallback onPressed;
  final RefractionButtonVariant variant;

  @override
  Widget build(BuildContext context) => IntrinsicWidth(
    child: RefractionButton(
      variant: variant,
      size: RefractionButtonSize.sm,
      style: RefractionAdaptiveTabNav.isDocked(context)
          ? const RefractionButtonStyle(height: 44)
          : null,
      onPressed: onPressed,
      child: Text(text, semanticsLabel: semanticLabel),
    ),
  );
}

class _MutedText extends StatelessWidget {
  const _MutedText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Text(
      text,
      style: theme.resolvedTypography.body.copyWith(
        color: theme.colors.mutedForeground,
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final words = name.split(' ').where((word) => word.isNotEmpty).take(2);
    return ExcludeSemantics(
      child: RefractionAvatar(
        size: 32,
        fallbackText: [for (final word in words) word[0]].join().toUpperCase(),
      ),
    );
  }
}

RefractionInputValidationState? _validity(String? problem) =>
    problem == null ? null : RefractionInputValidationState.invalid;

String _countOf(int count, String noun) =>
    '$count $noun${count == 1 ? '' : 's'}';

/// One customer a line. A spreadsheet puts a tab between two cells, a file a
/// comma.
List<_Customer> _readCustomers(String text) => [
  for (final line in text.split('\n'))
    if (line.split(RegExp('[\t,;]')) case [
      final name,
      ...final rest,
    ] when name.trim().isNotEmpty)
      _Customer(name.trim(), rest.isEmpty ? '' : rest.first.trim()),
];

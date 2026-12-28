import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the area inside the frame has to show.
enum AppFrameState { ready, loading, empty, error }

// ---------------------------------- Data -----------------------------------

/// The one main action of an area.
class _Action {
  const _Action(this.label, this.field, this.placeholder);

  final String label;
  final String field;
  final String placeholder;
}

/// The places of the product. In an app each of them is a route, so that Back
/// and a link work.
enum _Area {
  jobs(
    'Jobs',
    Icons.work_outline,
    empty:
        'Repairs you book show up here, with the day and the person who does '
        'them.',
    action: _Action('New job', 'What needs doing?', 'Replace kitchen tap'),
  ),
  schedule(
    'Schedule',
    Icons.calendar_today_outlined,
    empty: 'A job shows up here once it has a day and a person.',
    action: _Action('New visit', 'Which job is it for?', 'Boiler service'),
  ),
  customers(
    'Customers',
    Icons.home_outlined,
    empty: 'The people and buildings you work for show up here.',
    action: _Action('New customer', 'Name', 'Linden House'),
  ),
  invoices(
    'Invoices',
    Icons.receipt_long_outlined,
    empty: 'What you send shows up here until it is paid, and after.',
    action: _Action('New invoice', 'Who is it for?', 'Linden House'),
  ),
  parts(
    'Parts',
    Icons.inventory_2_outlined,
    empty: 'What you keep in stock shows up here, with how many are left.',
    action: _Action('New part', 'Name of the part', 'Radiator valve, 15 mm'),
  ),

  /// At the foot of the sidebar; on a phone, in the account menu.
  settings(
    'Settings',
    Icons.settings_outlined,
    description: 'For everyone in this workspace.',
  ),

  /// In the account menu.
  account(
    'Your account',
    Icons.person_outline,
    description: 'Only you see and change these.',
  );

  const _Area(
    this.label,
    this.icon, {
    this.description,
    this.empty,
    this.action,
  });

  final String label;
  final IconData icon;

  /// Under the title, where the name does not say enough.
  final String? description;

  /// What shows up here, for an area with nothing in it yet.
  final String? empty;
  final _Action? action;

  /// The areas, the most used first. Up to five fit the bottom bar of a phone.
  static const main = [jobs, schedule, customers, invoices, parts];
}

enum _Workspace {
  maple('Maple Row Repairs', 'MR'),
  oak('Oak Lane Lettings', 'OL');

  const _Workspace(this.label, this.initials);

  final String label;
  final String initials;
}

enum _Status {
  added('New'),
  planned('Planned'),
  active('Active'),
  done('Done'),
  waiting('Waiting'),
  overdue('Overdue');

  const _Status(this.label);

  final String label;

  Color dot(RefractionColors colors) => switch (this) {
    added || active => colors.info,
    planned => colors.neutral,
    done => colors.success,
    waiting => colors.warning,
    overdue => colors.destructive,
  };
}

class _Entry {
  const _Entry(
    this.id,
    this.area,
    this.workspace,
    this.title,
    this.detail, {
    this.meta,
    this.status,
  });

  final String id;
  final _Area area;

  /// Null for what every workspace has.
  final _Workspace? workspace;
  final String title;
  final String detail;
  final String? meta;
  final _Status? status;

  /// Whether it waits for the person who is signed in.
  bool get waits => status == _Status.waiting || status == _Status.overdue;
}

const _entries = [
  _Entry(
    'j1',
    _Area.jobs,
    _Workspace.maple,
    'Boiler service',
    '14 Rowan Court, Priya Nair',
    meta: 'Today 10:30',
    status: _Status.active,
  ),
  _Entry(
    'j2',
    _Area.jobs,
    _Workspace.maple,
    'Leaking gutter',
    '3 Mill Street, no one assigned',
    meta: 'Today 14:00',
    status: _Status.waiting,
  ),
  _Entry(
    'j3',
    _Area.jobs,
    _Workspace.maple,
    'Smoke alarm check',
    'Linden House, flat 6',
    meta: 'Yesterday',
    status: _Status.overdue,
  ),
  _Entry(
    'j4',
    _Area.jobs,
    _Workspace.maple,
    'Rewire kitchen sockets',
    '27 Orchard Way, Lena Fischer',
    meta: 'Tomorrow 09:00',
    status: _Status.planned,
  ),
  _Entry(
    'j5',
    _Area.jobs,
    _Workspace.oak,
    'Change of locks',
    'Canal Road, flat 2',
    meta: 'Friday 11:00',
    status: _Status.planned,
  ),
  _Entry(
    's1',
    _Area.schedule,
    _Workspace.maple,
    'Priya Nair',
    'Boiler service, then two visits',
    meta: '10:30 to 16:00',
    status: _Status.active,
  ),
  _Entry(
    's2',
    _Area.schedule,
    _Workspace.maple,
    'Lena Fischer',
    'Rewire kitchen sockets',
    meta: 'Tomorrow',
    status: _Status.planned,
  ),
  _Entry(
    's3',
    _Area.schedule,
    _Workspace.oak,
    'Tom Okafor',
    'Change of locks',
    meta: 'Friday',
    status: _Status.planned,
  ),
  _Entry(
    'c1',
    _Area.customers,
    _Workspace.maple,
    'Linden House',
    '12 flats, 3 open jobs',
    meta: 'Since 2021',
  ),
  _Entry(
    'c2',
    _Area.customers,
    _Workspace.maple,
    'Rowan Court',
    '8 flats, 1 open job',
    meta: 'Since 2023',
  ),
  _Entry(
    'c3',
    _Area.customers,
    _Workspace.oak,
    'Canal Road',
    '4 flats, 1 open job',
    meta: 'Since 2024',
  ),
  _Entry(
    'i1',
    _Area.invoices,
    _Workspace.maple,
    'Linden House',
    'Invoice 0231, sent 2 December',
    meta: r'$480.00',
    status: _Status.overdue,
  ),
  _Entry(
    'i2',
    _Area.invoices,
    _Workspace.maple,
    'Rowan Court',
    'Invoice 0230, paid 28 November',
    meta: r'$1,215.00',
    status: _Status.done,
  ),
  _Entry(
    'i3',
    _Area.invoices,
    _Workspace.oak,
    'Canal Road',
    'Invoice 0077, paid 1 December',
    meta: r'$160.00',
    status: _Status.done,
  ),
  _Entry(
    'p1',
    _Area.parts,
    _Workspace.maple,
    'Boiler valve, 22 mm',
    'On order, arrives Thursday',
    meta: '0 left',
  ),
  _Entry(
    'p2',
    _Area.parts,
    _Workspace.maple,
    'Kitchen tap, chrome',
    'Shelf B4',
    meta: '6 left',
  ),
  _Entry(
    'p3',
    _Area.parts,
    _Workspace.maple,
    'Smoke alarm, mains',
    'Shelf A1',
    meta: '14 left',
  ),
  _Entry(
    'p4',
    _Area.parts,
    _Workspace.oak,
    'Door cylinder, 35 mm',
    'Office cupboard',
    meta: '3 left',
  ),
  _Entry(
    'x1',
    _Area.settings,
    null,
    'Workspace',
    'Name, logo and opening hours',
  ),
  _Entry('x2', _Area.settings, null, 'Members', '6 people, 1 invited'),
  _Entry(
    'x3',
    _Area.settings,
    null,
    'Plan and billing',
    'Small team, 6 of 10 places used',
  ),
  _Entry('y1', _Area.account, null, 'Profile', 'Name, photo and password'),
  _Entry(
    'y2',
    _Area.account,
    null,
    'Notifications',
    'What you hear about, and where',
  ),
];

class _Notice {
  const _Notice(this.id, this.area, this.text, this.when);

  final String id;
  final _Area area;
  final String text;
  final String when;
}

const _notices = [
  _Notice(
    'n1',
    _Area.jobs,
    'Leaking gutter has no one assigned',
    '5 minutes ago',
  ),
  _Notice('n2', _Area.invoices, 'Invoice 0231 is overdue', '1 hour ago'),
  _Notice(
    'n3',
    _Area.schedule,
    'Priya Nair started Boiler service',
    'Today 10:34',
  ),
];

const _accountName = 'Amara Cole';
const _accountEmail = 'amara@example.com';
const _accountInitials = 'AC';

// --------------------------------- Screen ----------------------------------

/// The frame that every signed-in screen sits in: a sidebar with the areas (on
/// a phone a bottom bar), a bar with search, notifications and the account, and
/// the area itself.
class AppFrameLayout extends StatefulWidget {
  /// Creates the frame, with the first area open.
  const AppFrameLayout({super.key, this.state = AppFrameState.ready});

  /// What the area inside the frame has to show.
  final AppFrameState state;

  @override
  State<AppFrameLayout> createState() => _AppFrameLayoutState();
}

class _AppFrameLayoutState extends State<AppFrameLayout> {
  /// Below it the areas are in a bottom bar and there is no sidebar.
  static const double _phone = 768;

  /// Below it the sidebar starts as a rail of icons.
  static const double _tablet = 1024;

  var _area = _Area.jobs;
  var _workspace = _Workspace.maple;
  late AppFrameState _state;
  late List<_Entry> _all;
  var _unread = {'n1', 'n2'};

  /// The entry that the search led to.
  String? _found;

  /// What the person chose; until then the width of the window decides.
  bool? _collapsed;
  bool _signedOut = false;

  /// Counts the moves from place to place, each of which closes the popover.
  int _moves = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(AppFrameLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state) _load();
  }

  void _load() {
    final empty = widget.state == AppFrameState.empty;
    _state = empty ? AppFrameState.ready : widget.state;
    _all = empty
        ? [
            for (final entry in _entries)
              if (entry.workspace == null) entry,
          ]
        : _entries;
  }

  Iterable<_Entry> get _here => _all.where(
    (entry) => entry.workspace == null || entry.workspace == _workspace,
  );

  void _go(_Area area, {String? found}) => setState(() {
    _area = area;
    _found = found;
    _moves++;
  });

  void _switchTo(_Workspace workspace) => setState(() {
    _workspace = workspace;
    _found = null;
    _moves++;
  });

  List<RefractionCommandDialogGroup> _search(String query) {
    final text = query.trim().toLowerCase();
    bool matches(String words) => words.toLowerCase().contains(text);
    final places = [
      for (final area in _Area.values)
        if (matches(area.label))
          RefractionCommandDialogItem(
            id: area.name,
            label: area.label,
            icon: Icon(area.icon),
          ),
    ];
    final entries = [
      if (text.isNotEmpty)
        for (final entry in _here)
          if (matches(entry.title) || matches(entry.detail))
            RefractionCommandDialogItem(
              id: entry.id,
              label: entry.title,
              description: entry.detail,
              icon: Icon(entry.area.icon),
            ),
    ];
    return [
      if (places.isNotEmpty)
        RefractionCommandDialogGroup(heading: 'Go to', items: places),
      if (entries.isNotEmpty)
        RefractionCommandDialogGroup(
          heading: 'In this workspace',
          items: entries,
        ),
    ];
  }

  void _openResult(RefractionCommandDialogItem item) {
    for (final entry in _here) {
      if (entry.id == item.id) return _go(entry.area, found: entry.id);
    }
    _go(_Area.values.byName(item.id));
  }

  static const _searchWords = RefractionCommandDialogMessages(
    title: 'Search this workspace',
  );

  void _openSearch() => RefractionCommandDialog.show(
    context,
    onSearch: _search,
    onSelected: _openResult,
    messages: _searchWords,
  );

  Future<void> _create(_Action action) async {
    final area = _area;
    final workspace = _workspace;
    final title = await RefractionDialog.show<String>(
      context: context,
      title: Text(action.label),
      content: _CreateForm(area: area, action: action),
      // The form has its own, which know what was typed.
      actions: const [],
    );
    if (title == null || !mounted) return;
    setState(() {
      _all = [
        _Entry(
          'new-${_all.length}',
          area,
          workspace,
          title,
          'Added just now',
          status: _Status.added,
        ),
        ..._all,
      ];
      _state = AppFrameState.ready;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;

    // The frame belongs to signed-in screens only. Your sign-in screen goes
    // here.
    if (_signedOut) {
      return Material(
        color: theme.colors.background,
        textStyle: theme.textStyle,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacingLg,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'You are signed out',
                  style: theme.resolvedTypography.headline.copyWith(
                    color: theme.colors.foreground,
                  ),
                ),
              ),
              RefractionButton(
                onPressed: () => setState(() => _signedOut = false),
                child: const Text('Sign in again'),
              ),
            ],
          ),
        ),
      );
    }

    return RefractionCommandDialog(
      onSearch: _search,
      onSelected: _openResult,
      messages: _searchWords,
      child: Material(
        color: theme.colors.background,
        textStyle: theme.textStyle,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final phone = width < _phone;
            final collapsed = !phone && (_collapsed ?? width < _tablet);
            return RefractionAppShell(
              mobileBreakpoint: _phone,
              leftSidebarWidth: collapsed ? 64 : 256,
              // One place for the areas at every width: no drawer beside the bar.
              leftSidebar: phone
                  ? null
                  : _Sidebar(
                      area: _area,
                      workspace: _workspace,
                      entries: _here,
                      collapsed: collapsed,
                      onArea: _go,
                      onWorkspace: _switchTo,
                    ),
              content: Column(
                children: [
                  _TopBar(
                    start: phone
                        ? Expanded(
                            child: _WorkspaceSwitcher(
                              current: _workspace,
                              onChanged: _switchTo,
                            ),
                          )
                        : RefractionIconButton(
                            icon: const Icon(Icons.view_sidebar_outlined),
                            iconSize: 20,
                            label: collapsed
                                ? 'Expand sidebar'
                                : 'Collapse sidebar',
                            onPressed: () =>
                                setState(() => _collapsed = !collapsed),
                          ),
                    phone: phone,
                    onSearch: _openSearch,
                    end: [
                      _Notifications(
                        key: ValueKey(_moves),
                        unread: _unread,
                        onAllRead: () => setState(() => _unread = {}),
                        onOpen: (notice) {
                          _unread = _unread.difference({notice.id});
                          _go(notice.area);
                        },
                      ),
                      _AccountMenu(
                        onAccount: () => _go(_Area.account),
                        // From a tablet up it is in the sidebar.
                        onSettings: phone ? () => _go(_Area.settings) : null,
                        onSignOut: () => setState(() => _signedOut = true),
                      ),
                    ],
                  ),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      bottom: !phone,
                      child: SingleChildScrollView(
                        // Brings a new area in at its top.
                        key: ValueKey((_workspace, _area)),
                        padding: EdgeInsets.symmetric(
                          horizontal: phone
                              ? 16
                              : width < _tablet
                              ? 24
                              : 32,
                          vertical: 24,
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1152),
                            child: _content(theme),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (phone)
                    RefractionBottomNav(
                      currentPath: _area.name,
                      onNavigate: (path) => _go(_Area.values.byName(path)),
                      tabs: [
                        for (final area in _Area.main)
                          NavTab(
                            label: area.label,
                            href: area.name,
                            icon: Icon(area.icon),
                          ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// The area inside the frame: any other layout goes here.
  Widget _content(RefractionThemeData theme) {
    final rows = [
      for (final entry in _here)
        if (entry.area == _area) entry,
    ];
    final ready = _state == AppFrameState.ready;
    final empty = ready && rows.isEmpty;
    final waiting = ready ? rows.where((entry) => entry.waits).length : 0;
    final description = waiting > 0
        ? '$waiting waiting for you'
        : _area.description;
    final name = _area.label.toLowerCase();
    final action = _area.action;
    final create = [
      if (action != null)
        RefractionButton(
          onPressed: () => _create(action),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacingSm,
            children: [const Icon(Icons.add), Text(action.label)],
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        RefractionPageHeader(
          title: Text(_area.label),
          description: description == null ? null : Text(description),
          // Where there is nothing yet, the action is in the middle instead.
          actions: empty ? const [] : create,
        ),
        switch (_state) {
          AppFrameState.loading => _LoadingRows(name: name),
          AppFrameState.error => Semantics(
            container: true,
            liveRegion: true,
            child: RefractionEmptyState(
              bordered: true,
              tone: RefractionEmptyStateTone.danger,
              icon: const Icon(Icons.warning_amber_outlined),
              title: Text('${_area.label} could not be loaded'),
              description: const Text(
                'The connection was lost. Nothing you saved is gone.',
              ),
              actions: [
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  onPressed: () => setState(() => _state = AppFrameState.ready),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
          _ when empty => RefractionEmptyState(
            bordered: true,
            icon: Icon(_area.icon),
            title: Text('No $name yet'),
            description: switch (_area.empty) {
              null => null,
              final text => Text(text),
            },
            actions: create,
          ),
          _ => _Rows(entries: rows, found: _found),
        },
      ],
    );
  }
}

// -------------------------------- The frame --------------------------------

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.area,
    required this.workspace,
    required this.entries,
    required this.collapsed,
    required this.onArea,
    required this.onWorkspace,
  });

  final _Area area;
  final _Workspace workspace;
  final Iterable<_Entry> entries;
  final bool collapsed;
  final ValueChanged<_Area> onArea;
  final ValueChanged<_Workspace> onWorkspace;

  Widget _item(_Area place) => RefractionNavItem(
    label: place.label,
    icon: Icon(place.icon),
    count: entries.where((entry) => entry.area == place && entry.waits).length,
    countLabel: (count, display) => '$display waiting for you',
    selected: place == area,
    collapsed: collapsed,
    onTap: () => onArea(place),
  );

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final across = collapsed
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.stretch;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(end: BorderSide(color: theme.colors.border)),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            collapsed ? theme.spacingSm : theme.spacingMd,
            6,
            collapsed ? theme.spacingSm : theme.spacingMd,
            theme.spacingMd,
          ),
          child: Column(
            crossAxisAlignment: across,
            spacing: theme.spacingMd,
            children: [
              _WorkspaceSwitcher(
                current: workspace,
                collapsed: collapsed,
                onChanged: onWorkspace,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: across,
                    spacing: 2,
                    children: [for (final area in _Area.main) _item(area)],
                  ),
                ),
              ),
              _item(_Area.settings),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkspaceSwitcher extends StatelessWidget {
  const _WorkspaceSwitcher({
    required this.current,
    required this.onChanged,
    this.collapsed = false,
  });

  final _Workspace current;
  final bool collapsed;
  final ValueChanged<_Workspace> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final mark = RefractionAvatar(
      fallbackText: current.initials,
      size: 32,
      radius: theme.radiusMd,
    );
    return RefractionDropdownMenu(
      width: 232,
      triggerBuilder: (context, toggle) => RefractionButton(
        variant: RefractionButtonVariant.ghost,
        size: collapsed
            ? RefractionButtonSize.icon
            : RefractionButtonSize.defaultSize,
        style: RefractionButtonStyle(
          height: 44,
          padding: collapsed
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 6),
        ),
        semanticLabel: '${current.label}, switch workspace',
        onPressed: toggle,
        child: ExcludeSemantics(
          child: collapsed
              ? mark
              : Row(
                  spacing: theme.spacingSm,
                  children: [
                    mark,
                    Expanded(
                      child: Text(
                        current.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Icon(
                      Icons.unfold_more,
                      color: theme.colors.mutedForeground,
                    ),
                  ],
                ),
        ),
      ),
      items: [
        RefractionDropdownGroup(
          label: 'Workspaces',
          children: [
            for (final workspace in _Workspace.values)
              RefractionDropdownItem(
                // An empty box keeps the names in line.
                icon: workspace == current
                    ? const Icon(Icons.check, semanticLabel: 'Current')
                    : const SizedBox.shrink(),
                label: workspace.label,
                onSelected: () => onChanged(workspace),
              ),
          ],
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.phone,
    required this.start,
    required this.onSearch,
    required this.end,
  });

  final bool phone;
  final Widget start;
  final VoidCallback onSearch;
  final List<Widget> end;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.colors.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 56,
          padding: EdgeInsets.symmetric(
            horizontal: phone ? theme.spacingSm : theme.spacingLg,
          ),
          child: Row(
            spacing: phone ? 0 : theme.spacingMd,
            children: [
              start,
              if (phone)
                RefractionIconButton(
                  icon: const Icon(Icons.search),
                  iconSize: 20,
                  label: 'Search',
                  onPressed: onSearch,
                )
              else
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: _SearchButton(onPressed: onSearch),
                    ),
                  ),
                ),
              ...end,
            ],
          ),
        ),
      ),
    );
  }
}

/// Looks like a search field and opens the palette, as its keys do.
class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return RefractionButton(
      variant: RefractionButtonVariant.outline,
      style: RefractionButtonStyle(
        height: 44,
        foreground: theme.colors.mutedForeground,
        padding: EdgeInsets.symmetric(horizontal: theme.spacingMd),
        textStyle: const TextStyle(fontWeight: FontWeight.w400),
      ),
      semanticLabel: 'Search or jump to a place',
      onPressed: onPressed,
      child: ExcludeSemantics(
        child: Row(
          spacing: theme.spacingSm,
          children: const [
            Icon(Icons.search),
            Expanded(
              child: Text(
                'Search or jump to…',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            RefractionKeycap(
              size: RefractionKeycapSize.sm,
              legend: RefractionKeyLegend('Mod'),
            ),
            RefractionKeycap(
              size: RefractionKeycapSize.sm,
              legend: RefractionKeyLegend('K'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notifications extends StatelessWidget {
  const _Notifications({
    super.key,
    required this.unread,
    required this.onAllRead,
    required this.onOpen,
  });

  final Set<String> unread;
  final VoidCallback onAllRead;
  final ValueChanged<_Notice> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return RefractionPopover(
      style: RefractionPopoverStyle(
        width: 320,
        padding: EdgeInsets.all(theme.spacingSm),
      ),
      trigger: RefractionIconButton(
        icon: Badge(
          isLabelVisible: unread.isNotEmpty,
          label: Text('${unread.length}'),
          backgroundColor: colors.primary,
          textColor: colors.primaryForeground,
          child: const Icon(Icons.notifications_outlined),
        ),
        iconSize: 20,
        label: unread.isEmpty
            ? 'Notifications'
            : 'Notifications, ${unread.length} unread',
        onPressed: () {},
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 40,
              padding: EdgeInsetsDirectional.only(start: theme.spacingMd),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: const Text(
                        'Notifications',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  if (unread.isNotEmpty)
                    RefractionButton(
                      variant: RefractionButtonVariant.ghost,
                      size: RefractionButtonSize.sm,
                      onPressed: onAllRead,
                      child: const Text('Mark all read'),
                    ),
                ],
              ),
            ),
            RefractionListItemGroup(
              kind: RefractionListKind.navigation,
              children: [
                for (final notice in _notices)
                  RefractionListItem(
                    title: Text(notice.text),
                    subtitle: Text(notice.when),
                    emphasized: unread.contains(notice.id),
                    semanticLabel:
                        '${unread.contains(notice.id) ? 'Unread: ' : ''}'
                        '${notice.text}, ${notice.when}',
                    onTap: () => onOpen(notice),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountMenu extends StatelessWidget {
  const _AccountMenu({
    required this.onAccount,
    required this.onSettings,
    required this.onSignOut,
  });

  final VoidCallback onAccount;

  /// Null where settings has another place.
  final VoidCallback? onSettings;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => RefractionDropdownMenu(
    triggerBuilder: (context, toggle) => RefractionButton(
      variant: RefractionButtonVariant.ghost,
      size: RefractionButtonSize.icon,
      style: RefractionButtonStyle(
        height: 44,
        borderRadius: BorderRadius.circular(22),
      ),
      semanticLabel: 'Account of $_accountName',
      onPressed: toggle,
      child: const ExcludeSemantics(
        child: RefractionAvatar(fallbackText: _accountInitials, size: 32),
      ),
    ),
    items: [
      RefractionDropdownGroup(
        label: '$_accountName\n$_accountEmail',
        children: [
          const RefractionDropdownDivider(),
          RefractionDropdownItem(
            label: _Area.account.label,
            onSelected: onAccount,
          ),
          if (onSettings != null)
            RefractionDropdownItem(
              label: _Area.settings.label,
              onSelected: onSettings,
            ),
          RefractionDropdownItem(label: 'Sign out', onSelected: onSignOut),
        ],
      ),
    ],
  );
}

// ---------------- The area inside: any other layout goes here ---------------

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: theme.colors.card,
        border: Border.all(color: theme.colors.border),
        borderRadius: BorderRadius.circular(theme.radiusLg),
      ),
      child: child,
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows({required this.entries, required this.found});

  final List<_Entry> entries;
  final String? found;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final scale = MediaQuery.textScalerOf(context).scale;
    final narrow = MediaQuery.sizeOf(context).width < 640;
    // The time and the status have a column each, as wide in every row, so
    // that both line up.
    final timed = entries.any((entry) => entry.meta != null);
    final marked = entries.any((entry) => entry.status != null);
    final quiet = theme.resolvedTypography.caption.copyWith(
      color: colors.mutedForeground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget columns(_Entry entry) {
      final status = entry.status;
      final time = Text(
        entry.meta ?? '',
        textAlign: TextAlign.end,
        style: quiet,
      );
      final badge = status == null
          ? const SizedBox.shrink()
          : RefractionStatusBadge(
              label: status.label,
              dotColor: status.dot(colors),
            );
      return narrow
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 4,
              children: [if (timed) time, if (marked) badge],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                if (timed) SizedBox(width: scale(112), child: time),
                if (marked)
                  SizedBox(
                    width: scale(96),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: badge,
                    ),
                  ),
              ],
            );
    }

    return _Card(
      child: RefractionListItemGroup(
        kind: RefractionListKind.navigation,
        children: [
          for (final entry in entries)
            RefractionListItem(
              key: ValueKey(entry.id),
              title: Text(entry.title),
              subtitle: Text(entry.detail),
              selected: entry.id == found,
              trailing: columns(entry),
            ),
        ],
      ),
    );
  }
}

class _LoadingRows extends StatelessWidget {
  const _LoadingRows({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: 'Loading $name',
    child: _Card(
      child: Column(
        children: [
          for (final share in const [0.45, 0.6, 0.35, 0.5])
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  for (final (height, width) in [(14.0, share), (12.0, 0.3)])
                    FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: width,
                      child: RefractionSkeleton(height: height),
                    ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

/// Asks for the one thing a new entry cannot do without, and closes the dialog
/// with it.
class _CreateForm extends StatefulWidget {
  const _CreateForm({required this.area, required this.action});

  final _Area area;
  final _Action action;

  @override
  State<_CreateForm> createState() => _CreateFormState();
}

class _CreateFormState extends State<_CreateForm> {
  final _title = TextEditingController();
  final _focus = FocusNode();
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isNotEmpty) return Navigator.of(context).pop(title);
    setState(() => _missing = true);
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return SizedBox(
      width: 400,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacingXl,
          children: [
            Text(
              'It goes to the top of ${widget.area.label}. Add the rest later.',
            ),
            RefractionField(
              label: widget.action.field,
              hint: _missing ? 'Fill this in to save.' : null,
              child: RefractionInput(
                controller: _title,
                focusNode: _focus,
                placeholder: widget.action.placeholder,
                validationState: _missing
                    ? RefractionInputValidationState.invalid
                    : null,
                onChanged: (_) {
                  if (_missing) setState(() => _missing = false);
                },
                onSubmitted: (_) => _save(),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: theme.spacingSm,
              children: [
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                RefractionButton(onPressed: _save, child: const Text('Save')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

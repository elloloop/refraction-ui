import 'package:flutter/material.dart' show DropdownMenuItem, Icons, Scaffold;
import 'package:flutter/widgets.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the settings have to show.
enum SettingsLayoutState { ready, loading, empty, error }

/// What a person is in the workspace. It decides which settings they see.
enum SettingsLayoutRole {
  owner('Owner'),
  admin('Admin'),
  member('Member');

  const SettingsLayoutRole(this.label);

  final String label;

  /// The owner is not in it: a workspace has one, and passes it on.
  static const given = [admin, member];
}

/// Sends a change. Give an error to see the old value come back.
typedef SettingsLayoutSend = Future<void> Function();

/// Stands in for your request.
Future<void> _pretend() => Future.delayed(const Duration(milliseconds: 300));

// The sections: what belongs to one person first, then what everybody shares.

enum _Scope {
  personal('Personal', 'Only for you'),
  workspace('Workspace', 'For everybody in it');

  const _Scope(this.label, this.explanation);

  final String label;
  final String explanation;
}

enum _Section {
  profile(
    _Scope.personal,
    'Profile',
    'How other people see you.',
    Icons.person_outline,
  ),
  preferences(
    _Scope.personal,
    'Preferences',
    'How the app looks and starts for you. Changes are saved at once.',
    Icons.tune,
  ),
  notifications(
    _Scope.personal,
    'Notifications',
    'What we tell you about, and where. Changes are saved at once.',
    Icons.notifications_none,
  ),
  general(
    _Scope.workspace,
    'General',
    'The name and address that everybody sees.',
    Icons.apartment,
  ),
  members(
    _Scope.workspace,
    'Members',
    'Everybody who can open this workspace.',
    Icons.group_outlined,
  ),
  permissions(
    _Scope.workspace,
    'Permissions',
    'What members can do. Changes are saved at once, for everybody.',
    Icons.shield_outlined,
  );

  const _Section(this.scope, this.title, this.description, this.icon);

  final _Scope scope;
  final String title;
  final String description;
  final IconData icon;
}

const _who = ['Owner and admins', 'Everybody'];

/// Settings that are saved as soon as they change: a choice when there are
/// options, and a switch otherwise.
enum _Setting {
  language(
    'Language',
    'English',
    options: ['English', 'Français', 'Português', 'Svenska'],
  ),
  timeZone(
    'Time zone',
    'Lisbon (GMT+0)',
    hint: 'Due dates and reminders use it.',
    options: [
      'Lisbon (GMT+0)',
      'Paris (GMT+1)',
      'Helsinki (GMT+2)',
      'New York (GMT-5)',
    ],
  ),
  weekStart(
    'First day of the week',
    'Monday',
    options: ['Monday', 'Saturday', 'Sunday'],
  ),
  startPage(
    'Start page',
    'My tasks',
    hint: 'What you see after signing in.',
    options: ['My tasks', 'All projects', 'Calendar'],
  ),
  compactLists(
    'Compact lists',
    false,
    hint: 'About 6 more rows fit on a laptop screen.',
  ),
  mentions('Somebody mentions me', true),
  assignments('A task is assigned to me', true),
  weeklySummary(
    'The week is over',
    false,
    hint: 'One email on Friday with what was finished and what is late.',
  ),
  securityAlerts(
    'My account is used on a new device',
    true,
    hint: 'Always on, so that you hear about it if it was not you.',
    locked: true,
  ),
  phone('Send the same notifications to my phone', true),
  quietHours(
    'Quiet hours',
    '20:00 to 08:00',
    hint: 'Nothing makes a sound between these times.',
    options: ['Off', '20:00 to 08:00', '22:00 to 07:00'],
  ),
  createProjects('Create projects', 'Everybody', options: _who),
  invitePeople(
    'Invite people',
    'Owner and admins',
    hint: 'Each person adds a seat to the bill.',
    options: _who,
  ),
  exportData(
    'Export data',
    'Owner and admins',
    hint: 'Every task and file, as one archive.',
    options: _who,
  ),
  shareOutside(
    'Projects can be shared by link',
    true,
    hint: 'Anybody with the link can read the project without signing in.',
  ),
  twoStep(
    'Everybody needs two-step sign-in',
    false,
    hint: 'A code from their phone, besides the password.',
  );

  const _Setting(
    this.label,
    this.initial, {
    this.hint,
    this.options = const [],
    this.locked = false,
  });

  final String label;

  /// A `bool` for a switch, and one of the [options] for a choice.
  final Object initial;
  final String? hint;
  final List<String> options;

  /// It cannot be changed, and the [hint] says why.
  final bool locked;
}

const _groups = <_Section, Map<String, List<_Setting>>>{
  _Section.preferences: {
    'Language and time': [
      _Setting.language,
      _Setting.timeZone,
      _Setting.weekStart,
    ],
    'Screens': [_Setting.startPage, _Setting.compactLists],
  },
  _Section.notifications: {
    'Email me when': [
      _Setting.mentions,
      _Setting.assignments,
      _Setting.weeklySummary,
      _Setting.securityAlerts,
    ],
    'On my phone': [_Setting.phone, _Setting.quietHours],
  },
  _Section.permissions: {
    'Who can': [
      _Setting.createProjects,
      _Setting.invitePeople,
      _Setting.exportData,
    ],
    'Security': [_Setting.shareOutside, _Setting.twoStep],
  },
};

/// Settings that are typed, so they need a Save button.
enum _Typed {
  yourName('Name', 'Ines Moreau'),
  jobTitle(
    'Job title',
    'Studio lead',
    hint: 'Shown beside your name in the list of members.',
  ),
  workspaceName('Name', 'Larkfield Studio'),
  address(
    'Address',
    'larkfield',
    hint:
        'The part before .larkfield.example. Links with the old address stop '
        'working.',
  );

  const _Typed(this.label, this.initial, {this.hint});

  final String label;
  final String initial;
  final String? hint;

  static const profile = [yourName, jobTitle];
  static const workspace = [workspaceName, address];

  static final _address = RegExp(r'^[a-z0-9-]{3,30}$');

  /// What is wrong with [text], if anything is.
  String? problemWith(String text) => switch (this) {
    yourName when text.isEmpty => 'Enter your name.',
    workspaceName when text.isEmpty => 'Enter a name for the workspace.',
    address when !_address.hasMatch(text) =>
      'Use 3 to 30 small letters, numbers or hyphens.',
    _ => null,
  };
}

@immutable
class _Person {
  const _Person(
    this.name,
    this.email, {
    this.role = SettingsLayoutRole.member,
    this.invited = false,
    this.passwordOnly = false,
  });

  final String name;
  final String email;
  final SettingsLayoutRole role;
  final bool invited;

  /// Has no two-step sign-in yet.
  final bool passwordOnly;

  bool get isYou => email == _yourEmail;

  String get initials =>
      name.split(' ').map((word) => word.characters.first).take(2).join();

  _Person withRole(SettingsLayoutRole role) => _Person(
    name,
    email,
    role: role,
    invited: invited,
    passwordOnly: passwordOnly,
  );
}

const _yourEmail = 'ines@larkfield.example';

const _colleagues = [
  _Person(
    'Tomas Lind',
    'tomas@larkfield.example',
    role: SettingsLayoutRole.admin,
  ),
  _Person('Priya Raman', 'priya@larkfield.example'),
  _Person('Owen Hart', 'owen@larkfield.example', passwordOnly: true),
  _Person('Mei Tanaka', 'mei@larkfield.example', passwordOnly: true),
  _Person('sofia@larkfield.example', 'sofia@larkfield.example', invited: true),
];

List<_Person> _peopleFor(SettingsLayoutRole yourRole) => [
  _Person(_Typed.yourName.initial, _yourEmail, role: yourRole),
  // There is always one owner. When it is not you, it is the first colleague.
  for (final (index, person) in _colleagues.indexed)
    index == 0 && yourRole != SettingsLayoutRole.owner
        ? person.withRole(SettingsLayoutRole.owner)
        : person,
];

/// Under this width the list and a section are two screens.
const _phoneWidth = 768.0;

/// Under this width a control goes under its label.
const _narrowRow = 480.0;

const _navigationWidth = 256.0;
const _contentWidth = 720.0;
const _controlWidth = 256.0;
const _roleWidth = 128.0;

/// As wide as the menu's button, so that rows without one line up.
const _menuWidth = 44.0;
const _groupTitleSize = 16.0;
const _groupGap = 32.0;

/// The settings of one person and of the workspace they share.
class SettingsLayout extends StatelessWidget {
  /// Creates the settings.
  const SettingsLayout({
    super.key,
    this.state = SettingsLayoutState.ready,
    this.yourRole = SettingsLayoutRole.owner,
    this.send = _pretend,
    this.onClose,
  });

  final SettingsLayoutState state;
  final SettingsLayoutRole yourRole;
  final SettingsLayoutSend send;

  /// Goes back to the app.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => _Settings(
    // Another state starts over, and keeps nothing typed in the last one.
    key: ValueKey((state, yourRole)),
    layout: this,
  );
}

class _Settings extends StatefulWidget {
  const _Settings({super.key, required this.layout});

  final SettingsLayout layout;

  @override
  State<_Settings> createState() => _SettingsState();
}

class _SettingsState extends State<_Settings> {
  late var _state = widget.layout.state;

  // In an app each section is a route, so that Back and a link work.
  late var _section = _state == SettingsLayoutState.empty
      ? _Section.members
      : _Section.profile;

  /// On a phone the list and the section are two screens.
  late var _listOpen = _state == SettingsLayoutState.ready;
  late var _people = _state == SettingsLayoutState.empty
      ? _peopleFor(widget.layout.yourRole).take(1).toList()
      : _peopleFor(widget.layout.yourRole);
  final _values = {for (final each in _Setting.values) each: each.initial};
  final _saved = {for (final each in _Typed.values) each: each.initial};
  late final _typed = {
    for (final each in _Typed.values)
      each: TextEditingController(text: each.initial)..addListener(_onTyped),
  };
  _Setting? _failed;
  ({String title, String description, String next})? _ended;
  var _unsaved = false;

  @override
  void dispose() {
    for (final controller in _typed.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onTyped() {
    final unsaved = _typed.entries.any(
      (entry) => entry.value.text != _saved[entry.key],
    );
    if (unsaved != _unsaved) setState(() => _unsaved = unsaved);
  }

  SettingsLayoutRole get _role =>
      _people.firstWhere((person) => person.isYou).role;

  List<_Section> get _sections => [
    for (final section in _Section.values)
      if (section.scope == _Scope.personal ||
          _role != SettingsLayoutRole.member)
        section,
  ];

  String get _workspace => _saved[_Typed.workspaceName]!;

  /// What a section is set to, so that a phone's list answers many questions
  /// without opening one.
  String _summary(_Section section) => switch (section) {
    _Section.profile => _saved[_Typed.yourName]!,
    _Section.preferences =>
      '${_values[_Setting.language]}, ${_values[_Setting.startPage]} first',
    _Section.notifications =>
      _values[_Setting.phone] == true ? 'Email and phone' : 'Email only',
    _Section.general => _workspace,
    _Section.members =>
      _people.length == 1 ? 'Only you' : '${_people.length} people',
    _Section.permissions =>
      _values[_Setting.twoStep] == true
          ? 'Two-step sign-in needed'
          : 'Two-step sign-in not needed',
  };

  // ------------------------------ Moving about ------------------------------

  /// Goes somewhere else, and asks first when something typed would be lost.
  Future<void> _leave(VoidCallback go) async {
    if (_unsaved) {
      final discard = await _ask(
        _Question(
          title: 'Leave without saving?',
          text: 'What you changed in ${_section.title} is not saved yet.',
          action: 'Discard changes',
          cancel: 'Keep editing',
          destructive: true,
        ),
      );
      if (discard == null || !mounted) return;
      for (final MapEntry(key: typed, value: text) in _saved.entries) {
        _typed[typed]!.text = text;
      }
    }
    go();
  }

  void _open(_Section section) => _leave(
    () => setState(() {
      _section = section;
      _listOpen = false;
      _failed = null;
    }),
  );

  void _backToList() => _leave(() => setState(() => _listOpen = true));

  void _close() => _leave(() => widget.layout.onClose?.call());

  Future<void> _load() async {
    setState(() => _state = SettingsLayoutState.loading);
    var next = SettingsLayoutState.ready;
    try {
      await widget.layout.send();
    } on Exception {
      next = SettingsLayoutState.error;
    }
    if (mounted) setState(() => _state = next);
  }

  // --------------------------------- Saving ---------------------------------

  Future<void> _change(_Setting setting, Object value) async {
    final shutOut = [
      for (final person in _people)
        if (person.passwordOnly) person.name,
    ];
    // The one switch here that stops other people's work, so it asks.
    if (setting == _Setting.twoStep && value == true && shutOut.isNotEmpty) {
      final sure = await _ask(
        _Question(
          title: 'Require two-step sign-in?',
          text:
              '${shutOut.join(' and ')} have not set it up. They are signed '
              'out now, and set it up the next time they sign in.',
          action: 'Require two-step sign-in',
        ),
      );
      if (sure == null || !mounted) return;
    }

    final before = _values[setting]!;
    setState(() {
      _values[setting] = value;
      _failed = null;
    });
    try {
      await widget.layout.send();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _values[setting] = before;
        _failed = setting;
      });
    }
  }

  void _saveTyped(Map<_Typed, String> typed) {
    _saved.addAll(typed);
    for (final MapEntry(:key, :value) in typed.entries) {
      _typed[key]!.text = value;
    }
    setState(() => _unsaved = false);
  }

  // -------------------------------- Questions -------------------------------

  /// What was chosen, an empty text when there was nothing to choose, or null
  /// when the answer is no.
  Future<String?> _ask(_Question question) => RefractionDialog.show<String>(
    context: context,
    barrierDismissible: false,
    title: Text(question.title),
    content: _QuestionForm(question),
    // The form has its own, which know what was typed.
    actions: const [],
  );

  Future<void> _invite() async {
    final invited = await RefractionDialog.show<List<_Person>>(
      context: context,
      barrierDismissible: false,
      title: Text('Invite people to $_workspace'),
      content: _InviteForm(
        taken: {for (final person in _people) person.email},
        send: widget.layout.send,
      ),
      actions: const [],
    );
    if (invited == null || !mounted) return;
    setState(() {
      _people = [..._people, ...invited];
      _state = SettingsLayoutState.ready;
    });
  }

  void _setRole(_Person person, SettingsLayoutRole role) => setState(() {
    _people = [
      for (final each in _people)
        each.email == person.email ? each.withRole(role) : each,
    ];
  });

  Future<void> _remove(_Person person) async {
    final sure = await _ask(
      _Question(
        title: person.invited
            ? 'Cancel the invitation for ${person.email}?'
            : 'Remove ${person.name}?',
        text: person.invited
            ? 'The link in the email stops working.'
            : '${person.name} is signed out of $_workspace at once. Their '
                  'tasks and files stay.',
        action: person.invited ? 'Cancel invitation' : 'Remove person',
        cancel: person.invited ? 'Keep it' : 'Cancel',
        destructive: true,
        send: widget.layout.send,
      ),
    );
    if (sure == null || !mounted) return;
    setState(() {
      _people = [
        for (final each in _people)
          if (each.email != person.email) each,
      ];
    });
  }

  Future<void> _transfer() async {
    final email = await _ask(
      _Question(
        title: 'Transfer $_workspace?',
        text:
            'The new owner decides about billing and about deleting the '
            'workspace. You become an admin, and only they can make you the '
            'owner again.',
        action: 'Transfer workspace',
        destructive: true,
        options: {
          for (final person in _people)
            if (!person.isYou && !person.invited) person.email: person.name,
        },
        send: widget.layout.send,
      ),
    );
    if (email == null || !mounted) return;
    setState(() {
      _people = [
        for (final person in _people)
          if (person.email == email)
            person.withRole(SettingsLayoutRole.owner)
          else if (person.isYou)
            person.withRole(SettingsLayoutRole.admin)
          else
            person,
      ];
    });
  }

  Future<void> _deleteWorkspace() async {
    final others = _people.length > 1
        ? ' for all ${_people.length} people'
        : '';
    final sure = await _ask(
      _Question(
        title: 'Delete $_workspace?',
        text:
            'Its 14 projects and 1,208 files are deleted$others. Nobody can '
            'bring them back, and neither can we.',
        action: 'Delete workspace',
        destructive: true,
        confirmWith: _workspace,
        send: widget.layout.send,
      ),
    );
    if (sure == null || !mounted) return;
    setState(
      () => _ended = (
        title: '$_workspace is deleted',
        description: 'We sent an email to everybody who was in it.',
        next: 'Go to your workspaces',
      ),
    );
  }

  Future<void> _deleteAccount() async {
    final sure = await _ask(
      _Question(
        title: 'Delete your account?',
        text:
            'You leave $_workspace, and your profile and settings are deleted. '
            'The tasks and files you made stay there.',
        action: 'Delete account',
        destructive: true,
        confirmWith: _yourEmail,
        send: widget.layout.send,
      ),
    );
    if (sure == null || !mounted) return;
    setState(
      () => _ended = (
        title: 'Your account is deleted',
        description: 'You are signed out on every device.',
        next: 'Go to the start page',
      ),
    );
  }

  // --------------------------------- Screen ---------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final phone = _isPhone(context);
    final ended = _ended;
    return PopScope(
      canPop: !_unsaved && (!phone || _listOpen || ended != null),
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        if (phone && !_listOpen) {
          _backToList();
        } else {
          _close();
        }
      },
      child: Scaffold(
        backgroundColor: theme.colors.background,
        body: SafeArea(
          child: DefaultTextStyle(
            style: theme.resolvedTypography.body.copyWith(
              color: theme.colors.foreground,
            ),
            child: ended != null
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(theme.spacingXl),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: RefractionPageHeader(
                          title: Text(ended.title),
                          description: Text(ended.description),
                          actions: [
                            _button(
                              context,
                              ended.next,
                              () => widget.layout.onClose?.call(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : phone
                ? _listOpen
                      ? _navigation(theme, phone: true)
                      : _content(theme, phone: true)
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: _navigationWidth,
                        child: _navigation(theme, phone: false),
                      ),
                      const RefractionSeparator(
                        orientation: RefractionSeparatorOrientation.vertical,
                      ),
                      Expanded(child: _content(theme, phone: false)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _navigation(RefractionThemeData theme, {required bool phone}) {
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    return ListView(
      key: const PageStorageKey('settings-navigation'),
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacingSm,
        vertical: theme.spacingLg,
      ),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: RefractionButton(
            variant: RefractionButtonVariant.ghost,
            style: _touchHeight(context),
            onPressed: _close,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: theme.spacingXs,
              children: [
                const Icon(Icons.chevron_left),
                Flexible(
                  child: Text(
                    _workspace,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacingMd,
            vertical: theme.spacingXs,
          ),
          child: Semantics(
            header: true,
            headingLevel: 1,
            child: Text('Settings', style: type.title),
          ),
        ),
        for (final scope in _Scope.values)
          if (_sections.any((section) => section.scope == scope)) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                theme.spacingMd,
                theme.spacingLg,
                theme.spacingMd,
                theme.spacingSm,
              ),
              child: Text.rich(
                TextSpan(
                  text: scope.label,
                  style: type.caption.copyWith(fontWeight: FontWeight.w600),
                  children: [
                    TextSpan(
                      text: ' · ${scope.explanation}',
                      style: type.caption.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            RefractionListItemGroup(
              kind: RefractionListKind.navigation,
              children: [
                for (final section in _sections)
                  if (section.scope == scope)
                    RefractionListItem(
                      density: phone
                          ? RefractionListItemDensity.comfortable
                          : RefractionListItemDensity.compact,
                      leading: Icon(section.icon, size: 18),
                      title: Text(section.title),
                      subtitle: phone && _state == SettingsLayoutState.ready
                          ? Text(_summary(section))
                          : null,
                      trailing: phone
                          ? Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: colors.mutedForeground,
                            )
                          : null,
                      // On a phone the list is a screen where none is open.
                      selected: !phone && section == _section,
                      onTap: () {
                        if (phone || section != _section) _open(section);
                      },
                    ),
              ],
            ),
          ],
      ],
    );
  }

  Widget _content(RefractionThemeData theme, {required bool phone}) {
    final page = SingleChildScrollView(
      // A new section starts at its top.
      key: ValueKey(_section),
      padding: EdgeInsets.symmetric(
        horizontal: phone ? theme.gutter : theme.spacingXl,
        vertical: theme.spacingXl,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _groupGap,
            children: [
              RefractionPageHeader(
                headingLevel: phone ? 1 : 2,
                kicker: Text(
                  _section.scope == _Scope.personal
                      ? _Scope.personal.label.toUpperCase()
                      : _workspace.toUpperCase(),
                ),
                title: Text(_section.title),
                description: Text(_section.description),
                actions: [
                  if (_section == _Section.members &&
                      _state == SettingsLayoutState.ready &&
                      _people.length > 1)
                    _button(context, 'Invite people', _invite),
                ],
              ),
              ...switch (_state) {
                SettingsLayoutState.loading => [const _LoadingRows()],
                SettingsLayoutState.error => [
                  RefractionEmptyState(
                    bordered: true,
                    tone: RefractionEmptyStateTone.danger,
                    icon: const Icon(Icons.warning_amber),
                    title: const Text('Your settings did not load'),
                    description: const Text(
                      'Nothing was changed. Check your connection, then try '
                      'again.',
                    ),
                    actions: [_button(context, 'Try again', _load)],
                  ),
                ],
                _ => _groupsOf(_section),
              },
            ],
          ),
        ),
      ),
    );
    if (!phone) return page;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.all(theme.spacingXs),
          child: RefractionButton(
            variant: RefractionButtonVariant.ghost,
            style: _touchHeight(context),
            onPressed: _backToList,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: theme.spacingXs,
              children: const [Icon(Icons.chevron_left), Text('Settings')],
            ),
          ),
        ),
        const RefractionSeparator(),
        Expanded(child: page),
      ],
    );
  }

  List<Widget> _groupsOf(_Section section) => switch (section) {
    _Section.profile => [
      _TypedGroup(
        key: ValueKey(section),
        title: 'About you',
        typed: _Typed.profile,
        controllers: _typed,
        send: widget.layout.send,
        onSaved: _saveTyped,
        children: const [
          _Row(
            label: 'Email',
            hint: 'You sign in with it.',
            control: Text(_yourEmail),
          ),
        ],
      ),
      _Group(
        title: 'Delete your account',
        danger: true,
        children: [
          _ActionRow(
            label: 'Account',
            hint: _role == SettingsLayoutRole.owner
                ? 'You own $_workspace. Transfer it to somebody or delete it '
                      'first, under General.'
                : 'Deletes your profile and your settings.',
            action: 'Delete account',
            onAction: _role == SettingsLayoutRole.owner ? null : _deleteAccount,
          ),
        ],
      ),
    ],
    _Section.general => [
      _TypedGroup(
        key: ValueKey(section),
        title: 'Workspace',
        typed: _Typed.workspace,
        controllers: _typed,
        send: widget.layout.send,
        onSaved: _saveTyped,
      ),
      if (_role == SettingsLayoutRole.owner)
        _Group(
          title: 'Transfer or delete',
          danger: true,
          children: [
            _ActionRow(
              label: 'Transfer the workspace',
              hint: _people.length == 1
                  ? 'Invite somebody first, so that there is a person to give '
                        'it to.'
                  : 'Somebody else becomes the owner. You stay as an admin.',
              action: 'Transfer workspace',
              onAction: _people.length == 1 ? null : _transfer,
            ),
            _ActionRow(
              label: 'Delete the workspace',
              hint:
                  'Deletes every project and file, for everybody. It cannot be '
                  'undone.',
              action: 'Delete workspace',
              onAction: _deleteWorkspace,
            ),
          ],
        ),
    ],
    _Section.members => [
      _Members(
        people: _people,
        onRole: _setRole,
        onRemove: _remove,
        send: widget.layout.send,
      ),
      if (_people.length == 1)
        RefractionEmptyState(
          bordered: true,
          icon: const Icon(Icons.group_outlined),
          title: const Text('Nobody else is here yet'),
          description: const Text(
            'People you invite can see every project that is not private. You '
            'can change what they may do under Permissions.',
          ),
          actions: [_button(context, 'Invite people', _invite)],
        ),
    ],
    _ => [
      for (final MapEntry(key: title, value: settings)
          in _groups[section]!.entries)
        _Group(
          title: title,
          children: [
            for (final setting in settings)
              _SettingRow(
                setting: setting,
                value: _values[setting]!,
                failed: _failed == setting,
                onChanged: (value) => _change(setting, value),
              ),
          ],
        ),
    ],
  };
}

bool _isPhone(BuildContext context) =>
    MediaQuery.sizeOf(context).width < _phoneWidth;

/// Tall enough for a finger where fingers are used.
RefractionButtonStyle? _touchHeight(BuildContext context) => _isPhone(context)
    ? RefractionButtonStyle(height: context.refractionTheme.controlHeightLg)
    : null;

RefractionButton _button(
  BuildContext context,
  String label,
  VoidCallback? onPressed, {
  RefractionButtonVariant variant = RefractionButtonVariant.primary,
  bool isLoading = false,
}) => RefractionButton(
  variant: variant,
  style: _touchHeight(context),
  isLoading: isLoading,
  onPressed: onPressed,
  child: Text(label),
);

// ---------------------------------- Rows -----------------------------------

/// Rows that belong together, in one card under their title.
class _Group extends StatelessWidget {
  const _Group({
    required this.title,
    required this.children,
    this.danger = false,
  });

  final String title;
  final List<Widget> children;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final group = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacingMd,
      children: [
        Semantics(
          header: true,
          headingLevel: 3,
          child: Text(
            title,
            style: theme.resolvedTypography.body.copyWith(
              color: theme.colors.foreground,
              fontSize: _groupTitleSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        RefractionCard(
          style: danger
              ? RefractionCardStyle(
                  borderColor: theme.colors.destructive.withValues(alpha: 0.5),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, child) in children.indexed) ...[
                if (index > 0) const RefractionSeparator(),
                child,
              ],
            ],
          ),
        ),
      ],
    );
    // Further from the rest, so that nobody gets there by accident.
    return danger
        ? Padding(
            padding: EdgeInsets.only(top: theme.spacingLg),
            child: group,
          )
        : group;
  }
}

/// Where a control goes in its row.
enum _Place {
  /// 256 wide at the end, and as wide as the row under the label on a phone.
  field,

  /// As wide as its text at the end, and under the label on a phone.
  button,

  /// Always at the end: it is small enough for that on a phone.
  toggle,
}

/// One setting: its name and what it does at the start, its control at the
/// end.
class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.control,
    this.hint,
    this.error,
    this.place = _Place.field,
  });

  final String label;
  final Widget control;
  final String? hint;
  final String? error;

  final _Place place;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final body = theme.resolvedTypography.body;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        // The control says both, so a screen reader need not read them again.
        ExcludeSemantics(
          child: Text(
            label,
            style: body.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (hint != null)
          ExcludeSemantics(
            child: Text(
              hint!,
              style: body.copyWith(color: colors.mutedForeground),
            ),
          ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: body.copyWith(color: colors.destructiveText),
            ),
          ),
      ],
    );
    final named = MergeSemantics(
      child: Semantics(label: label, hint: hint, child: control),
    );
    return Padding(
      padding: EdgeInsets.all(theme.spacingLg),
      child: LayoutBuilder(
        builder: (context, box) =>
            box.maxWidth < _narrowRow && place != _Place.toggle
            ? Column(
                crossAxisAlignment: place == _Place.field
                    ? CrossAxisAlignment.stretch
                    : CrossAxisAlignment.start,
                spacing: theme.spacingMd,
                children: [text, named],
              )
            : Row(
                spacing: theme.spacingXl,
                children: [
                  Expanded(child: text),
                  if (place == _Place.field)
                    SizedBox(width: _controlWidth, child: named)
                  else
                    named,
                ],
              ),
      ),
    );
  }
}

/// A setting that is saved as soon as it changes.
class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.setting,
    required this.value,
    required this.failed,
    required this.onChanged,
  });

  final _Setting setting;
  final Object value;
  final bool failed;
  final ValueChanged<Object> onChanged;

  @override
  Widget build(BuildContext context) {
    final isSwitch = setting.options.isEmpty;
    final row = _Row(
      label: setting.label,
      hint: setting.hint,
      error: failed
          ? 'Not saved: you are offline. Try again when you are back.'
          : null,
      place: isSwitch ? _Place.toggle : _Place.field,
      control: isSwitch
          ? RefractionSwitch(
              value: value == true,
              disabled: setting.locked,
              onChanged: onChanged,
            )
          : RefractionSelect<String>(
              size: _isPhone(context) ? RefractionSelectSize.lg : null,
              value: value as String,
              items: [
                for (final option in setting.options)
                  DropdownMenuItem(value: option, child: Text(option)),
              ],
              onChanged: (option) => onChanged(option!),
            ),
    );
    if (!isSwitch || setting.locked) return row;
    // A switch is small, so the whole row answers to a finger.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => onChanged(value != true),
      child: row,
    );
  }
}

/// A row whose button opens a question. The button is quiet here: only the one
/// that does it is red.
class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.label,
    required this.hint,
    required this.action,
    required this.onAction,
  });

  final String label;
  final String hint;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _Row(
    label: label,
    hint: hint,
    place: _Place.button,
    control: _button(
      context,
      action,
      onAction,
      variant: RefractionButtonVariant.outline,
    ),
  );
}

enum _Progress { idle, sending, saved, failed }

/// Texts that are saved together, by the button at the foot of their card.
class _TypedGroup extends StatefulWidget {
  const _TypedGroup({
    super.key,
    required this.title,
    required this.typed,
    required this.controllers,
    required this.send,
    required this.onSaved,
    this.children = const [],
  });

  final String title;
  final List<_Typed> typed;
  final Map<_Typed, TextEditingController> controllers;
  final SettingsLayoutSend send;
  final ValueChanged<Map<_Typed, String>> onSaved;

  /// Rows after the texts.
  final List<Widget> children;

  @override
  State<_TypedGroup> createState() => _TypedGroupState();
}

class _TypedGroupState extends State<_TypedGroup> {
  late final _focus = {for (final each in widget.typed) each: FocusNode()};
  var _problems = <_Typed, String>{};
  var _progress = _Progress.idle;

  @override
  void dispose() {
    for (final node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final typed = {
      for (final each in widget.typed)
        each: widget.controllers[each]!.text.trim(),
    };
    final problems = {
      for (final MapEntry(:key, :value) in typed.entries)
        key: ?key.problemWith(value),
    };
    setState(() {
      _problems = problems;
      _progress = problems.isEmpty ? _Progress.sending : _Progress.idle;
    });
    if (problems.isNotEmpty) {
      _focus[problems.keys.first]!.requestFocus();
      return;
    }
    try {
      await widget.send();
    } on Exception {
      if (mounted) setState(() => _progress = _Progress.failed);
      return;
    }
    if (!mounted) return;
    widget.onSaved(typed);
    setState(() => _progress = _Progress.saved);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final body = theme.resolvedTypography.body;
    return _Group(
      title: widget.title,
      children: [
        for (final each in widget.typed)
          _Row(
            label: each.label,
            hint: each.hint,
            error: _problems[each],
            control: RefractionInput(
              controller: widget.controllers[each],
              focusNode: _focus[each],
              style: _isPhone(context)
                  ? RefractionInputStyle(height: theme.controlHeightLg)
                  : null,
              validationState: _problems.containsKey(each)
                  ? RefractionInputValidationState.invalid
                  : null,
              onChanged: (_) => setState(() {
                _problems.remove(each);
                _progress = _Progress.idle;
              }),
              onSubmitted: (_) => _save(),
            ),
          ),
        ...widget.children,
        Padding(
          padding: EdgeInsets.all(theme.spacingLg),
          child: Wrap(
            spacing: theme.spacingMd,
            runSpacing: theme.spacingSm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _button(
                context,
                'Save changes',
                _save,
                isLoading: _progress == _Progress.sending,
              ),
              if (_progress == _Progress.saved)
                Semantics(
                  liveRegion: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: theme.spacingXs,
                    children: [
                      Icon(
                        Icons.check,
                        size: 16,
                        color: theme.colors.successText,
                      ),
                      Text(
                        'Saved',
                        style: body.copyWith(color: theme.colors.successText),
                      ),
                    ],
                  ),
                ),
              if (_progress == _Progress.failed)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    'Not saved: you are offline. Your text is still here.',
                    style: body.copyWith(color: theme.colors.destructiveText),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// --------------------------------- Members ---------------------------------

class _Members extends StatefulWidget {
  const _Members({
    required this.people,
    required this.onRole,
    required this.onRemove,
    required this.send,
  });

  final List<_Person> people;
  final void Function(_Person person, SettingsLayoutRole role) onRole;
  final ValueChanged<_Person> onRemove;
  final SettingsLayoutSend send;

  @override
  State<_Members> createState() => _MembersState();
}

class _MembersState extends State<_Members> {
  String? _sentAgain;

  @override
  Widget build(BuildContext context) => RefractionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, person) in widget.people.indexed) ...[
          if (index > 0) const RefractionSeparator(),
          _member(person),
        ],
      ],
    ),
  );

  Widget _member(_Person person) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final body = theme.resolvedTypography.body;
    final phone = _isPhone(context);
    final fixed = person.isYou || person.role == SettingsLayoutRole.owner;

    final who = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: theme.spacingSm,
          children: [
            Flexible(
              child: Text(
                person.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: body.copyWith(
                  color: colors.foreground,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (person.isYou || person.invited)
              RefractionBadge(
                variant: person.isYou
                    ? RefractionBadgeVariant.outline
                    : RefractionBadgeVariant.secondary,
                child: Text(person.isYou ? 'You' : 'Invited'),
              ),
          ],
        ),
        Semantics(
          liveRegion: _sentAgain == person.email,
          child: Text(
            _sentAgain == person.email
                ? 'Invitation sent again'
                : person.invited
                ? 'Has not answered yet'
                : person.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: body.copyWith(color: colors.mutedForeground),
          ),
        ),
      ],
    );
    final role = fixed
        ? Text(
            person.role.label,
            style: body.copyWith(color: colors.mutedForeground),
          )
        : MergeSemantics(
            child: Semantics(
              label: 'Role of ${person.name}',
              child: RefractionSelect<SettingsLayoutRole>(
                size: phone ? RefractionSelectSize.lg : null,
                value: person.role,
                items: [
                  for (final role in SettingsLayoutRole.given)
                    DropdownMenuItem(value: role, child: Text(role.label)),
                ],
                onChanged: (role) => widget.onRole(person, role!),
              ),
            ),
          );
    final menu = RefractionDropdownMenu(
      triggerBuilder: (context, toggle) => RefractionIconButton(
        icon: const Icon(Icons.more_horiz),
        label: 'More actions for ${person.name}',
        onPressed: toggle,
      ),
      items: [
        if (person.invited) ...[
          RefractionDropdownItem(
            label: 'Send invitation again',
            onSelected: () => setState(() => _sentAgain = person.email),
          ),
          const RefractionDropdownDivider(),
        ],
        RefractionContextMenuItem(
          label: person.invited ? 'Cancel invitation' : 'Remove person',
          destructive: true,
          onSelected: () => widget.onRemove(person),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.all(theme.spacingLg),
      child: Column(
        spacing: theme.spacingSm,
        children: [
          Row(
            spacing: theme.spacingMd,
            children: [
              ExcludeSemantics(
                child: RefractionAvatar(fallbackText: person.initials),
              ),
              Expanded(child: who),
              if (!phone)
                SizedBox(
                  width: _roleWidth,
                  child: fixed
                      ? Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: theme.spacingMd,
                          ),
                          child: role,
                        )
                      : role,
                ),
              if (!fixed)
                menu
              else if (!phone)
                const SizedBox(width: _menuWidth),
            ],
          ),
          // Under the name on a phone, in line with it.
          if (phone)
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: RefractionAvatar.defaultSize + theme.spacingMd,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: role,
              ),
            ),
        ],
      ),
    );
  }
}

class _InviteForm extends StatefulWidget {
  const _InviteForm({required this.taken, required this.send});

  final Set<String> taken;
  final SettingsLayoutSend send;

  @override
  State<_InviteForm> createState() => _InviteFormState();
}

class _InviteFormState extends State<_InviteForm> {
  static final _separator = RegExp(r'[\s,;]+');
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _typed = TextEditingController();
  final _focus = FocusNode();
  var _role = SettingsLayoutRole.member;
  var _progress = _Progress.idle;
  String? _problem;

  @override
  void dispose() {
    _typed.dispose();
    _focus.dispose();
    super.dispose();
  }

  String? _problemWith(Set<String> emails) {
    if (emails.isEmpty) return 'Enter at least one email address.';
    for (final email in emails) {
      if (!_email.hasMatch(email)) return '$email is not an email address.';
      if (widget.taken.contains(email)) return '$email is already here.';
    }
    return null;
  }

  Future<void> _send() async {
    final emails = _typed.text
        .toLowerCase()
        .split(_separator)
        .where((email) => email.isNotEmpty)
        .toSet();
    final problem = _problemWith(emails);
    setState(() {
      _problem = problem;
      _progress = problem == null ? _Progress.sending : _Progress.idle;
    });
    if (problem != null) {
      _focus.requestFocus();
      return;
    }
    try {
      await widget.send();
    } on Exception {
      if (mounted) setState(() => _progress = _Progress.failed);
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop([
      for (final email in emails)
        _Person(email, email, role: _role, invited: true),
    ]);
  }

  @override
  Widget build(BuildContext context) => _DialogForm(
    text: 'They get an email with a link that works for 7 days.',
    action: 'Invite people',
    progress: _progress,
    failure: 'The invitations were not sent: you are offline.',
    onConfirm: _send,
    children: [
      _Problem(
        _problem,
        child: RefractionField(
          label: 'Email addresses',
          hint: _problem == null ? 'Put a comma between two addresses.' : null,
          child: RefractionInput(
            controller: _typed,
            focusNode: _focus,
            validationState: _problem == null
                ? null
                : RefractionInputValidationState.invalid,
            onSubmitted: (_) => _send(),
          ),
        ),
      ),
      RefractionField(
        label: 'Role',
        hint: _role == SettingsLayoutRole.admin
            ? 'Can change settings and members.'
            : 'Can work in projects, but not change settings.',
        child: RefractionSelect<SettingsLayoutRole>(
          value: _role,
          items: [
            for (final role in SettingsLayoutRole.given)
              DropdownMenuItem(value: role, child: Text(role.label)),
          ],
          onChanged: (role) => setState(() => _role = role!),
        ),
      ),
    ],
  );
}

// -------------------------------- Questions --------------------------------

/// Something to answer before it happens.
class _Question {
  const _Question({
    required this.title,
    required this.text,
    required this.action,
    this.cancel = 'Cancel',
    this.destructive = false,
    this.confirmWith,
    this.options = const {},
    this.send,
  });

  final String title;
  final String text;
  final String action;
  final String cancel;
  final bool destructive;

  /// What to type before it happens: for what cannot be undone and touches
  /// other people.
  final String? confirmWith;

  /// One of these has to be chosen: what it is, and how it is called.
  final Map<String, String> options;

  /// Sends the answer, with the dialog open until it is there. Without it
  /// nothing can fail.
  final SettingsLayoutSend? send;
}

class _QuestionForm extends StatefulWidget {
  const _QuestionForm(this.question);

  final _Question question;

  @override
  State<_QuestionForm> createState() => _QuestionFormState();
}

class _QuestionFormState extends State<_QuestionForm> {
  final _typed = TextEditingController();
  final _focus = FocusNode();
  var _progress = _Progress.idle;
  String? _chosen;
  String? _problem;

  @override
  void dispose() {
    _typed.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final _Question(:confirmWith, :options, :send) = widget.question;
    final problem = confirmWith != null && _typed.text.trim() != confirmWith
        ? 'This has to be exactly $confirmWith.'
        : options.isNotEmpty && _chosen == null
        ? 'Choose who becomes the owner.'
        : null;
    setState(() {
      _problem = problem;
      _progress = problem == null && send != null
          ? _Progress.sending
          : _Progress.idle;
    });
    if (problem != null) {
      if (confirmWith != null) _focus.requestFocus();
      return;
    }
    try {
      await send?.call();
    } on Exception {
      if (mounted) setState(() => _progress = _Progress.failed);
      return;
    }
    if (mounted) Navigator.of(context).pop(_chosen ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.question;
    return _DialogForm(
      text: question.text,
      action: question.action,
      cancel: question.cancel,
      destructive: question.destructive,
      progress: _progress,
      failure: 'Nothing was changed: you are offline.',
      onConfirm: _confirm,
      children: [
        if (question.options.isNotEmpty)
          _Problem(
            _problem,
            child: RefractionField(
              label: 'New owner',
              child: RefractionSelect<String>(
                value: _chosen,
                placeholder: 'Choose a person',
                items: [
                  for (final MapEntry(:key, :value) in question.options.entries)
                    DropdownMenuItem(value: key, child: Text(value)),
                ],
                onChanged: (chosen) => setState(() {
                  _chosen = chosen;
                  _problem = null;
                }),
              ),
            ),
          ),
        if (question.confirmWith != null)
          _Problem(
            _problem,
            child: RefractionField(
              label: 'Type ${question.confirmWith} to confirm',
              child: RefractionInput(
                controller: _typed,
                focusNode: _focus,
                validationState: _problem == null
                    ? null
                    : RefractionInputValidationState.invalid,
                onSubmitted: (_) => _confirm(),
              ),
            ),
          ),
      ],
    );
  }
}

/// What a dialog here has under its title: a sentence, fields and two buttons.
class _DialogForm extends StatelessWidget {
  const _DialogForm({
    required this.text,
    required this.action,
    required this.progress,
    required this.failure,
    required this.onConfirm,
    this.cancel = 'Cancel',
    this.destructive = false,
    this.children = const [],
  });

  final String text;
  final String action;
  final String cancel;
  final bool destructive;
  final _Progress progress;
  final String failure;
  final VoidCallback onConfirm;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final sending = progress == _Progress.sending;
    final form = SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacingLg,
        children: [
          Text(text),
          ...children,
          if (progress == _Progress.failed)
            Semantics(
              liveRegion: true,
              child: RefractionCallout(
                variant: RefractionCalloutVariant.destructive,
                description: '$failure Try again when you are back.',
              ),
            ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: theme.spacingSm,
            runSpacing: theme.spacingSm,
            children: [
              _button(
                context,
                cancel,
                sending ? null : () => Navigator.of(context).pop(),
                variant: RefractionButtonVariant.outline,
              ),
              _button(
                context,
                action,
                onConfirm,
                isLoading: sending,
                variant: destructive
                    ? RefractionButtonVariant.destructive
                    : RefractionButtonVariant.primary,
              ),
            ],
          ),
        ],
      ),
    );
    // What is on its way cannot be called back, so the dialog waits for it.
    return PopScope(canPop: !sending, child: form);
  }
}

/// A field with what is wrong with it underneath.
class _Problem extends StatelessWidget {
  const _Problem(this.problem, {required this.child});

  final String? problem;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: theme.spacingXs,
      children: [
        child,
        if (problem != null)
          Semantics(
            liveRegion: true,
            child: Text(
              problem!,
              style: theme.resolvedTypography.caption.copyWith(
                color: theme.colors.destructiveText,
              ),
            ),
          ),
      ],
    );
  }
}

// --------------------------------- Loading ---------------------------------

const _loadingRows = 4;

class _LoadingRows extends StatelessWidget {
  const _LoadingRows();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Semantics(
      label: 'Loading your settings',
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: theme.spacingMd,
        children: [
          const RefractionSkeleton(width: 128, height: 20),
          RefractionCard(
            child: Column(
              children: [
                for (var row = 0; row < _loadingRows; row++) ...[
                  if (row > 0) const RefractionSeparator(),
                  Padding(
                    padding: EdgeInsets.all(theme.spacingLg),
                    child: Row(
                      spacing: theme.spacingXl,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: theme.spacingSm,
                            children: const [
                              FractionallySizedBox(
                                alignment: AlignmentDirectional.centerStart,
                                widthFactor: 0.4,
                                child: RefractionSkeleton(height: 14),
                              ),
                              FractionallySizedBox(
                                alignment: AlignmentDirectional.centerStart,
                                widthFactor: 0.75,
                                child: RefractionSkeleton(height: 14),
                              ),
                            ],
                          ),
                        ),
                        const RefractionSkeleton(width: 96, height: 36),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

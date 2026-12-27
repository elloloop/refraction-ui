import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the screen has to show.
enum ConversationLayoutState {
  /// There are conversations with messages.
  ready,

  /// The conversations are on their way.
  loading,

  /// A new conversation, before its first message.
  empty,

  /// The messages did not load.
  error,
}

/// Messages between people, or with an assistant: the conversations, the
/// messages of one of them, and the replies to a message at the side. On a phone
/// it is one of these at a time.
class ConversationLayout extends StatelessWidget {
  /// What the screen has to show.
  final ConversationLayoutState state;

  /// Puts the text of a message on the clipboard, with `Clipboard.setData` from
  /// `package:flutter/services.dart`. Without it no message offers to be copied.
  final ValueChanged<String>? onCopy;

  /// Creates the screen.
  const ConversationLayout({
    super.key,
    this.state = ConversationLayoutState.ready,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) =>
      _Screen(key: ValueKey(state), initial: state, onCopy: onCopy);
}

// Sample data

enum _Person {
  you('Sam Okafor', 'You'),
  maya(
    'Maya Lindqvist',
    'Online · Project lead',
    RefractionPresenceStatus.online,
  ),
  tomas(
    'Tomas Reyes',
    'Online · Photographer',
    RefractionPresenceStatus.online,
  ),
  ines('Ines Costa', 'Away · Customer support', RefractionPresenceStatus.away),
  jonas('Jonas Weber', 'Offline · Warehouse', RefractionPresenceStatus.offline),
  leila(
    'Leila Haddad',
    'Online · Customer support',
    RefractionPresenceStatus.online,
  ),
  assistant('Assistant', 'Answers from your help pages. Check what matters.');

  const _Person(this.fullName, this.about, [this.presence]);

  final String fullName;
  final String about;
  final RefractionPresenceStatus? presence;

  String get firstName => fullName.split(' ').first;
}

enum _Status { arrived, sending, failed, writing, stopped }

class _Message {
  const _Message(
    this.id,
    this.from,
    this.day,
    this.time,
    this.text, {
    this.status = _Status.arrived,
    this.words = 0,
    this.reactions = const {},
  });

  final String id;
  final _Person from;

  /// The place of its day in [_days].
  final int day;

  /// Such as `09:32`.
  final String time;
  final String text;
  final _Status status;

  /// While an answer is being written: how many of its words there are.
  final int words;
  final Map<String, List<_Person>> reactions;

  /// Minutes since midnight.
  int get minute {
    final [hours, minutes] = time.split(':').map(int.parse).toList();
    return hours * 60 + minutes;
  }

  /// What there is to read: of an answer that is still being written, the words
  /// so far.
  String get shownText => switch (status) {
    _Status.writing || _Status.stopped => text.split(' ').take(words).join(' '),
    _ => text,
  };

  /// The same person within 5 minutes: the avatar and the name are not shown
  /// again.
  bool continues(_Message? previous) =>
      previous != null &&
      previous.from == from &&
      previous.day == day &&
      minute - previous.minute < 5;

  /// With the next word of an answer. With the last one it is complete.
  _Message withNextWord() => words + 1 < text.split(' ').length
      ? copyWith(words: words + 1)
      : copyWith(status: _Status.arrived);

  _Message copyWith({
    _Status? status,
    int? words,
    Map<String, List<_Person>>? reactions,
  }) => _Message(
    id,
    from,
    day,
    time,
    text,
    status: status ?? this.status,
    words: words ?? this.words,
    reactions: reactions ?? this.reactions,
  );
}

class _Conversation {
  const _Conversation(this.id, this.people, {this.name});

  final String id;

  /// Everybody but you.
  final List<_Person> people;

  /// A group has a name of its own.
  final String? name;

  String get title => name ?? people.first.fullName;

  String get about => name == null
      ? people.first.about
      : '${people.map((person) => person.firstName).join(', ')} and you';
}

/// Oldest first, so that the place in the list is the order in time.
const _days = [
  (label: 'Monday 14 April', short: 'Mon'),
  (label: 'Yesterday', short: 'Yesterday'),
  (label: 'Today', short: ''),
];
const _today = 2;

/// Your app takes the time of a new message from the clock.
const _now = '10:12';

const _assistantId = 'assistant';
const _groupId = 'relaunch';

const _sampleConversations = [
  _Conversation(_groupId, [
    _Person.maya,
    _Person.tomas,
    _Person.ines,
  ], name: 'Website relaunch'),
  _Conversation(_assistantId, [_Person.assistant]),
  _Conversation('rota', [_Person.ines, _Person.jonas], name: 'Support rota'),
  _Conversation('maya', [_Person.maya]),
  _Conversation('jonas', [_Person.jonas]),
];
const _newConversation = _Conversation('leila', [_Person.leila]);

/// The messages of each conversation, and the replies to a message under the id
/// of that message.
const _sampleMessages = {
  _groupId: [
    _Message(
      'r1',
      _Person.maya,
      1,
      '16:02',
      'The new product pages are ready to check. The address and the password '
          'are the same as last week.',
    ),
    _Message(
      'r2',
      _Person.maya,
      1,
      '16:03',
      'Please read the delivery text most of all. It is what people ask about.',
    ),
    _Message(
      'r3',
      _Person.tomas,
      1,
      '16:20',
      'I checked on my phone. The size table is cut off on the right.',
      reactions: {
        '👀': [_Person.maya],
      },
    ),
    _Message(
      'r4',
      _Person.you,
      1,
      '16:41',
      'I will rewrite the delivery text tonight.',
      reactions: {
        '👍': [_Person.maya, _Person.ines],
      },
    ),
    _Message(
      'r5',
      _Person.you,
      2,
      '08:55',
      'The delivery text is in. It says 3 to 5 working days now, and what we '
          'do for islands.',
    ),
    _Message(
      'r6',
      _Person.you,
      2,
      '08:57',
      'I also changed the returns page. Can somebody read it before noon?',
      status: _Status.failed,
    ),
    _Message(
      'r7',
      _Person.ines,
      2,
      '09:32',
      'The delivery text is much clearer, thank you.',
      reactions: {
        '👍': [_Person.maya],
      },
    ),
    _Message(
      'r8',
      _Person.ines,
      2,
      '09:33',
      'I would move the part about islands to the top. We get that question '
          'every day.',
    ),
    _Message(
      'r9',
      _Person.tomas,
      2,
      '09:50',
      'The photos for the front page are coming at 11.',
    ),
    _Message(
      'r10',
      _Person.maya,
      2,
      '10:05',
      'Then we go live at 14:00. Is there any reason not to?',
    ),
  ],
  'r3': [
    _Message('t1', _Person.maya, 1, '16:24', 'Which phone is it?'),
    _Message('t2', _Person.tomas, 1, '16:26', 'A small one, 375 wide.'),
    _Message(
      't3',
      _Person.maya,
      1,
      '16:58',
      'Fixed. The table now scrolls inside its own box.',
      reactions: {
        '🎉': [_Person.tomas],
      },
    ),
  ],
  _assistantId: [
    _Message(
      'a1',
      _Person.you,
      2,
      '09:58',
      'A customer wants to return a lamp after 40 days. What can we offer?',
    ),
    _Message(
      'a2',
      _Person.assistant,
      2,
      '09:58',
      'Returns are free for 30 days, so this one is 10 days late. The help '
          'page "Returns" allows two things after that:\n\n'
          '1. An exchange, if the lamp is unused and still in its box.\n'
          '2. A voucher for the price, without the cost of shipping.\n\n'
          'Ask for a photo of the box first. If you tell me which one you '
          'prefer, I will write the reply to the customer.',
      status: _Status.writing,
      words: 24,
    ),
  ],
  'rota': [
    _Message('s1', _Person.ines, 1, '17:15', 'Who can take Friday afternoon?'),
    _Message('s2', _Person.jonas, 2, '08:20', 'I can, from 13:00.'),
    _Message('s3', _Person.ines, 2, '08:21', 'Great. I changed the plan.'),
  ],
  'maya': [
    _Message(
      'm1',
      _Person.maya,
      1,
      '11:30',
      'Do you have ten minutes for the launch plan tomorrow?',
    ),
    _Message('m2', _Person.you, 1, '11:42', 'Yes, at 10:30.'),
  ],
  'jonas': [
    _Message(
      'j1',
      _Person.you,
      0,
      '15:05',
      'How many of the oak chairs are left?',
    ),
    _Message(
      'j2',
      _Person.jonas,
      0,
      '15:20',
      'There are 12 here, and 30 more on Thursday.',
    ),
  ],
};

/// The first message that has not been read, for each conversation that has
/// one.
const _sampleUnread = {_groupId: 'r7', 'rota': 's2'};

const _answers = [
  'Here is a reply you can send:\n\n'
      '> Thank you for writing to us. The 30 days for a free return are over, '
      'but we can exchange the lamp if it is unused and in its box. Could you '
      'send us a photo of the box?\n\n'
      'It takes the customer to the exchange, because that costs you less than '
      'a voucher.',
  'I did not find that on your help pages. Ines Costa answered most questions '
      'about orders this month, so that is a good person to ask.',
];

/// What a conversation without messages says about the person, and ways to begin.
const _facts = {_Person.leila: 'Leila joined customer support today.'};
const _openers = [
  'Do you have everything you need for today?',
  'Can you help me with something?',
  'Shall we have lunch at 12:30?',
];

String _count(int number, String one, String many) =>
    '$number ${number == 1 ? one : many}';

/// Where people use a finger: a keyboard then takes half of the screen, and
/// buttons need to be higher.
bool _usesTouch(BuildContext context) => switch (Theme.of(context).platform) {
  TargetPlatform.android ||
  TargetPlatform.iOS ||
  TargetPlatform.fuchsia => true,
  TargetPlatform.macOS ||
  TargetPlatform.windows ||
  TargetPlatform.linux => false,
};

RefractionButtonStyle? _buttonStyle(BuildContext context) => _usesTouch(context)
    ? RefractionButtonStyle(height: context.refractionTheme.controlHeightLg)
    : null;

// The screen

enum _Pane { list, conversation, thread }

class _Screen extends StatefulWidget {
  const _Screen({super.key, required this.initial, required this.onCopy});

  final ConversationLayoutState initial;
  final ValueChanged<String>? onCopy;

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  /// From this width the conversations stand beside the messages.
  static const double _twoPanes = 768;

  /// From this width a thread stands beside the messages too.
  static const double _threePanes = 1280;
  static const double _listWidth = 320;
  static const double _threadWidth = 360;

  static const _sendingTakes = Duration(milliseconds: 700);
  static const _replyTakes = Duration(milliseconds: 2200);
  static const _loadingTakes = Duration(milliseconds: 900);
  static const _wordEvery = Duration(milliseconds: 80);
  static const _noticeStays = Duration(milliseconds: 2500);

  late ConversationLayoutState _view = widget.initial;
  late List<_Conversation> _conversations = [
    if (widget.initial == ConversationLayoutState.empty) _newConversation,
    ..._sampleConversations,
  ];
  final _messages = <String, List<_Message>>{..._sampleMessages};
  final _unread = <String, String>{..._sampleUnread};

  // In your app the address holds these two, so that a link works.
  late String _openId = widget.initial == ConversationLayoutState.empty
      ? _newConversation.id
      : _groupId;
  String? _threadId;

  /// The one that a phone shows.
  _Pane _pane = _Pane.conversation;
  String _notice = '';

  /// How many messages were added, which gives each one its id.
  int _made = 0;

  /// What was typed stays with each conversation and each thread.
  final _composers = <String, RefractionComposerController>{};
  final _fields = <String, FocusNode>{};

  final _timers = <Timer>{};
  Timer? _writer;

  // The panes keep their place when the window gets wider or narrower.
  final _listKey = GlobalKey();
  final _conversationKey = GlobalKey();
  final _threadKey = GlobalKey();

  @override
  void dispose() {
    _writer?.cancel();
    for (final timer in _timers) {
      timer.cancel();
    }
    for (final composer in _composers.values) {
      composer.dispose();
    }
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  bool get _isLoaded =>
      _view == ConversationLayoutState.ready ||
      _view == ConversationLayoutState.empty;

  _Conversation get _conversation =>
      _conversations.firstWhere((one) => one.id == _openId);

  /// On a phone the list covers the conversation, so nobody reads what comes in
  /// then.
  bool _isRead(String id) => id == _openId && _pane != _Pane.list;

  List<_Message> _messagesOf(String place) => _messages[place] ?? const [];

  RefractionComposerController _composerOf(String place) =>
      _composers.putIfAbsent(place, RefractionComposerController.new);

  FocusNode _fieldOf(String place) => _fields.putIfAbsent(
    place,
    () => FocusNode(debugLabel: 'message in $place'),
  );

  /// The answer that is being written in the conversation that is open.
  _Message? get _answer => _messagesOf(
    _openId,
  ).where((one) => one.status == _Status.writing).firstOrNull;

  /// Every change goes through here, so that the send button and the words of an
  /// answer always fit the messages.
  void _update(VoidCallback change) {
    setState(change);
    final isWriting = _answer != null;
    _composerOf(_openId).setBusy(isWriting);
    if (isWriting && _isLoaded) {
      _writer ??= Timer.periodic(_wordEvery, (_) {
        final answer = _answer;
        if (answer == null) return;
        _change(_openId, answer.id, (one) => one.withNextWord());
      });
    } else {
      _writer?.cancel();
      _writer = null;
    }
  }

  /// Runs something after a while, unless the screen is gone by then.
  void _later(Duration wait, VoidCallback run) {
    late final Timer timer;
    timer = Timer(wait, () {
      _timers.remove(timer);
      run();
    });
    _timers.add(timer);
  }

  void _change(String place, String id, _Message Function(_Message) next) =>
      _update(() {
        _messages[place] = [
          for (final one in _messagesOf(place)) one.id == id ? next(one) : one,
        ];
      });

  String _add(
    String place,
    _Person from,
    String text, {
    _Status status = _Status.arrived,
  }) {
    _made++;
    final message = _Message(
      'new-$_made',
      from,
      _today,
      _now,
      text,
      status: status,
    );
    _update(() => _messages[place] = [..._messagesOf(place), message]);
    return message.id;
  }

  void _send(String place, String text) => _deliver(
    place,
    _add(place, _Person.you, text.trim(), status: _Status.sending),
  );

  /// Your app sends the message here, and gives it [_Status.failed] when that
  /// does not work.
  void _deliver(String place, String id) {
    _change(place, id, (one) => one.copyWith(status: _Status.sending));
    _later(_sendingTakes, () {
      _change(place, id, (one) => one.copyWith(status: _Status.arrived));
      _writeBack(place, id);
    });
  }

  /// What the others in the sample write back.
  void _writeBack(String place, String id) {
    if (place == _assistantId) {
      _add(
        place,
        _Person.assistant,
        _answers[_made ~/ 2 % _answers.length],
        status: _Status.writing,
      );
    } else if (place == _groupId && id == 'new-1') {
      setState(() => _notice = 'Maya is writing…');
      _later(_replyTakes, () {
        final reply = _add(
          place,
          _Person.maya,
          'Good, then 14:00 it is. I will write here when it is live.',
        );
        setState(() {
          _notice = '';
          if (!_isRead(place)) _unread.putIfAbsent(place, () => reply);
        });
      });
    }
  }

  void _open(String id) {
    _update(() {
      _openId = id;
      _threadId = null;
      _pane = _Pane.conversation;
      _notice = '';
    });
    _writeIn(id);
  }

  void _backToList() => setState(() {
    _pane = _Pane.list;
    _threadId = null;
  });

  void _openThread(String id) {
    setState(() {
      _threadId = id;
      _pane = _Pane.thread;
    });
    _writeIn(id);
  }

  void _closeThread() {
    setState(() {
      _threadId = null;
      _pane = _Pane.conversation;
    });
    _writeIn(_openId);
  }

  /// With a mouse the next thing is to type. On a phone that would open the
  /// keyboard over the messages.
  void _writeIn(String place, {bool evenOnTouch = false}) {
    if (_usesTouch(context) && !evenOnTouch) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fieldOf(place).requestFocus();
    });
  }

  void _loadAgain() {
    setState(() => _view = ConversationLayoutState.loading);
    _later(
      _loadingTakes,
      () => _update(() => _view = ConversationLayoutState.ready),
    );
  }

  Future<void> _choosePerson() async {
    final person = await RefractionDialog.show<_Person>(
      context: context,
      title: const Text('New conversation'),
      content: const _People(),
    );
    if (person == null || !mounted) return;
    final existing = _conversations
        .where((one) => one.name == null && one.people.first == person)
        .firstOrNull;
    if (existing == null) {
      _conversations = [
        _Conversation(person.name, [person]),
        ..._conversations,
      ];
    }
    _open(existing?.id ?? person.name);
  }

  void _react(String place, String id, String emoji) =>
      _change(place, id, (one) {
        final before = one.reactions[emoji] ?? const [];
        final after = before.contains(_Person.you)
            ? [...before.where((person) => person != _Person.you)]
            : [...before, _Person.you];
        return one.copyWith(reactions: {...one.reactions, emoji: after});
      });

  void _copy(String text) {
    widget.onCopy?.call(text);
    const copied = 'Message copied';
    setState(() => _notice = copied);
    _later(_noticeStays, () {
      if (_notice == copied) setState(() => _notice = '');
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.refractionTheme.colors.background,
    body: SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final panes = switch (constraints.maxWidth) {
            < _twoPanes => 1,
            < _threePanes => 2,
            _ => 3,
          };
          final back = _threadId != null && panes < 3
              ? _closeThread
              : _pane == _Pane.conversation && panes == 1
              ? _backToList
              : null;
          // The back button of the phone does the same as the one on screen.
          return PopScope(
            canPop: back == null,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) back?.call();
            },
            child: _buildPanes(panes),
          );
        },
      ),
    ),
  );

  /// The panes that do not fit stay behind the one that is read, and keep how
  /// far they were scrolled.
  Widget _buildPanes(int panes) {
    final start = _messagesOf(
      _openId,
    ).where((one) => one.id == _threadId).firstOrNull;
    final list = KeyedSubtree(key: _listKey, child: _buildList());
    final conversation = KeyedSubtree(
      key: _conversationKey,
      child: _buildConversation(panes),
    );
    final thread = start == null
        ? null
        : KeyedSubtree(key: _threadKey, child: _buildThread(start, panes));

    if (panes == 1) {
      return IndexedStack(
        sizing: StackFit.expand,
        index: _pane.index,
        children: [list, conversation, ?thread],
      );
    }
    const line = RefractionSeparator(
      orientation: RefractionSeparatorOrientation.vertical,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: _listWidth, child: list),
        line,
        if (panes == 2)
          Expanded(
            child: IndexedStack(
              sizing: StackFit.expand,
              index: thread == null ? 0 : 1,
              children: [conversation, ?thread],
            ),
          )
        else ...[
          Expanded(child: conversation),
          if (thread != null) ...[
            line,
            SizedBox(width: _threadWidth, child: thread),
          ],
        ],
      ],
    );
  }

  int _headingLevel(_Pane pane) => pane == _pane ? 1 : 2;

  Widget _buildList() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RefractionPaneHeader(
        headingLevel: _headingLevel(_Pane.list),
        title: const Text('Messages'),
        actions: [
          RefractionIconButton(
            icon: const Icon(Icons.edit_outlined),
            label: 'New conversation',
            onPressed: _choosePerson,
          ),
        ],
      ),
      Expanded(
        child:
            _view == ConversationLayoutState.loading &&
                widget.initial == ConversationLayoutState.loading
            ? const _LoadingList()
            : _ConversationList(
                conversations: _conversations,
                messages: _messages,
                unread: _unread,
                drafts: {
                  for (final MapEntry(:key, :value) in _composers.entries)
                    if (key != _openId) key: value.state.value.trim(),
                },
                openId: _openId,
                onOpen: _open,
              ),
      ),
    ],
  );

  Widget _buildConversation(int panes) {
    final conversation = _conversation;
    final title = conversation.title;
    final messages = _messagesOf(_openId);
    final answer = _answer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RefractionPaneHeader(
          headingLevel: _headingLevel(_Pane.conversation),
          leading: panes == 1
              ? RefractionIconButton(
                  icon: const Icon(Icons.arrow_back),
                  label: 'Back to conversations',
                  onPressed: _backToList,
                )
              : null,
          avatar: _Face(
            conversation.people.first,
            group: conversation.name,
            size: 32,
          ),
          title: Text(title),
          subtitle: Text(conversation.about),
        ),
        Expanded(
          child: switch (_view) {
            ConversationLayoutState.loading => const _LoadingMessages(),
            ConversationLayoutState.error => Center(
              child: SingleChildScrollView(
                primary: false,
                child: RefractionEmptyState(
                  icon: const Icon(Icons.error_outline),
                  tone: RefractionEmptyStateTone.danger,
                  title: const Text('The messages did not load'),
                  description: const Text(
                    'Check your connection and try again. Nothing is lost.',
                  ),
                  actions: [
                    RefractionButton(
                      style: _buttonStyle(context),
                      onPressed: _loadAgain,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
            _ => _MessageList(
              key: ValueKey(_openId),
              label: 'Messages in $title',
              messages: messages,
              unreadFrom: _unread[_openId],
              onReadAll: _isRead(_openId)
                  ? () {
                      if (_unread.containsKey(_openId)) {
                        setState(() => _unread.remove(_openId));
                      }
                    }
                  : null,
              // A short conversation sits at the composer.
              alignment: messages.isEmpty
                  ? Alignment.center
                  : Alignment.bottomCenter,
              header: messages.isEmpty
                  ? _buildFirstMessage(conversation.people.first)
                  : null,
              buildRow: (message, {required continues}) =>
                  _buildRow(_openId, message, continues: continues),
            ),
          },
        ),
        _Write(
          key: ValueKey('write in $_openId'),
          controller: _composerOf(_openId),
          focusNode: _fieldOf(_openId),
          placeholder: _openId == _assistantId
              ? 'Ask a question'
              : 'Message $title',
          notice: _notice,
          isEnabled: _isLoaded,
          onSend: (text) => _send(_openId, text),
          onStop: answer == null
              ? null
              : () => _change(
                  _openId,
                  answer.id,
                  (one) => one.copyWith(status: _Status.stopped),
                ),
        ),
      ],
    );
  }

  Widget _buildFirstMessage(_Person person) => RefractionEmptyState(
    icon: const Icon(Icons.waving_hand_outlined),
    title: Text('Say hello to ${person.firstName}'),
    description: Text(
      [
        ?_facts[person],
        'Only the two of you can read this conversation.',
      ].join(' '),
    ),
    actions: [
      for (final opener in _openers)
        RefractionButton(
          variant: RefractionButtonVariant.outline,
          style: _buttonStyle(context),
          // It goes into the composer and is not sent, so that it can change.
          onPressed: () {
            _composerOf(_openId).core.setValue(
              opener,
              selection: ComposerSelection.collapsed(opener.length),
            );
            _writeIn(_openId, evenOnTouch: true);
          },
          child: Text(opener),
        ),
    ],
  );

  Widget _buildThread(_Message start, int panes) {
    final title = _conversation.title;
    final replies = _messagesOf(start.id);
    return Actions(
      // Escape closes the thread.
      actions: {
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) {
            _closeThread();
            return null;
          },
        ),
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RefractionPaneHeader(
            headingLevel: _headingLevel(_Pane.thread),
            leading: panes < 3
                ? RefractionIconButton(
                    icon: const Icon(Icons.arrow_back),
                    label: 'Back to $title',
                    onPressed: _closeThread,
                  )
                : null,
            title: const Text('Thread'),
            subtitle: Text(title),
            actions: [
              if (panes == 3)
                RefractionIconButton(
                  icon: const Icon(Icons.close),
                  label: 'Close thread',
                  onPressed: _closeThread,
                ),
            ],
          ),
          Expanded(
            child: _MessageList(
              key: ValueKey(start.id),
              label: 'Replies',
              messages: replies,
              alignment: Alignment.topCenter,
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildRow(_openId, start, isInThread: true),
                  _Line(
                    replies.isEmpty
                        ? 'No replies yet'
                        : _count(replies.length, 'reply', 'replies'),
                  ),
                ],
              ),
              buildRow: (message, {required continues}) => _buildRow(
                start.id,
                message,
                continues: continues,
                isInThread: true,
              ),
            ),
          ),
          _Write(
            key: ValueKey('reply to ${start.id}'),
            controller: _composerOf(start.id),
            focusNode: _fieldOf(start.id),
            placeholder: 'Reply',
            strings: const RefractionComposerStrings(
              fieldLabel: 'Reply',
              sendLabel: 'Send reply',
            ),
            onSend: (text) => _send(start.id, text),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    String place,
    _Message message, {
    bool continues = false,
    bool isInThread = false,
  }) {
    final id = message.id;
    return _MessageRow(
      key: ValueKey(id),
      message: message,
      continues: continues,
      actions: [
        if (message.status == _Status.arrived) ...[
          _Action(
            'Agree',
            Icons.thumb_up_outlined,
            () => _react(place, id, '👍'),
          ),
          // A reply has no thread of its own.
          if (!isInThread)
            _Action(
              'Reply in thread',
              Icons.chat_bubble_outline,
              () => _openThread(id),
            ),
          if (widget.onCopy != null)
            _Action('Copy text', Icons.copy, () => _copy(message.text)),
        ],
      ],
      footer: switch (message.status) {
        _Status.failed => _NotSent(
          onRetry: () => _deliver(place, id),
          onDelete: () => _update(
            () => _messages[place] = [
              for (final one in _messagesOf(place))
                if (one.id != id) one,
            ],
          ),
        ),
        _Status.stopped => _Stopped(
          onContinue: () => _change(
            place,
            id,
            (one) => one.copyWith(status: _Status.writing),
          ),
        ),
        _Status.arrived => _buildFooter(
          message,
          replies: isInThread ? const [] : _messagesOf(id),
          onReact: (emoji) => _react(place, id, emoji),
        ),
        _ => null,
      },
    );
  }

  /// The reactions and the replies under a message, if there are any.
  Widget? _buildFooter(
    _Message message, {
    required List<_Message> replies,
    required ValueChanged<String> onReact,
  }) {
    final reactions = [
      for (final MapEntry(key: emoji, value: people)
          in message.reactions.entries)
        if (people.isNotEmpty)
          RefractionReaction(
            id: emoji,
            icon: Text(emoji),
            count: people.length,
            userReacted: people.contains(_Person.you),
          ),
    ];
    final last = replies.lastOrNull;
    if (reactions.isEmpty && last == null) return null;
    final theme = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacingXs,
      children: [
        if (reactions.isNotEmpty)
          RefractionReactionBar(
            reactions: reactions,
            onToggle: onReact,
          ),
        if (last != null)
          RefractionThreadSummary(
            participants: [
              for (final person in {for (final reply in replies) reply.from})
                RefractionThreadParticipant(name: person.fullName),
            ],
            label: _count(replies.length, 'reply', 'replies'),
            detail:
                'Last reply '
                '${last.day == _today ? 'at' : _days[last.day].label} '
                '${last.time}',
            style: _usesTouch(context)
                ? RefractionThreadSummaryStyle(minHeight: theme.controlHeightLg)
                : null,
            onPressed: () => _openThread(message.id),
          ),
      ],
    );
  }
}

/// The people to start a conversation with. Pops with the one that is chosen.
class _People extends StatelessWidget {
  const _People();

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    primary: false,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.refractionTheme.spacingSm,
      children: [
        const Text('Who do you want to write to?'),
        RefractionListItemGroup(
          kind: RefractionListKind.navigation,
          children: [
            for (final person in const [
              _Person.ines,
              _Person.jonas,
              _Person.leila,
              _Person.maya,
              _Person.tomas,
            ])
              RefractionListItem(
                leading: _Face(person),
                title: Text(person.fullName),
                subtitle: Text(person.about),
                onTap: () => Navigator.of(context).pop(person),
              ),
          ],
        ),
      ],
    ),
  );
}

// The list of conversations

class _ConversationList extends StatefulWidget {
  const _ConversationList({
    required this.conversations,
    required this.messages,
    required this.unread,
    required this.drafts,
    required this.openId,
    required this.onOpen,
  });

  final List<_Conversation> conversations;
  final Map<String, List<_Message>> messages;
  final Map<String, String> unread;

  /// What was typed and not sent, by conversation.
  final Map<String, String> drafts;
  final String openId;
  final ValueChanged<String> onOpen;

  @override
  State<_ConversationList> createState() => _ConversationListState();
}

class _ConversationListState extends State<_ConversationList> {
  String _search = '';

  /// The search bar empties only when it is made anew.
  int _searches = 0;

  List<_Message> _messagesOf(_Conversation one) =>
      widget.messages[one.id] ?? const [];

  /// When the last message came, in minutes. A conversation without messages was
  /// just made, so it comes first.
  int _lastMinute(_Conversation one) => switch (_messagesOf(one).lastOrNull) {
    final last? => last.day * 24 * 60 + last.minute,
    null => _days.length * 24 * 60,
  };

  bool _matches(_Conversation one) => [
    one.title,
    for (final person in one.people) person.fullName,
  ].any((name) => name.toLowerCase().contains(_search.trim().toLowerCase()));

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final found = widget.conversations.where(_matches).toList()
      ..sort((a, b) => _lastMinute(b).compareTo(_lastMinute(a)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.all(theme.spacingMd),
          child: RefractionSearchBar(
            key: ValueKey(_searches),
            placeholder: 'Search by name',
            onChanged: (text) => setState(() => _search = text),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            primary: false,
            padding: EdgeInsets.fromLTRB(
              theme.spacingSm,
              0,
              theme.spacingSm,
              theme.spacingSm + MediaQuery.viewPaddingOf(context).bottom,
            ),
            child: found.isEmpty
                ? RefractionEmptyState(
                    title: Text('No conversation matches “${_search.trim()}”'),
                    description: const Text(
                      'Search for the name of a person or a group.',
                    ),
                    actions: [
                      RefractionButton(
                        variant: RefractionButtonVariant.outline,
                        style: _buttonStyle(context),
                        onPressed: () => setState(() {
                          _search = '';
                          _searches++;
                        }),
                        child: const Text('Clear search'),
                      ),
                    ],
                  )
                : Semantics(
                    container: true,
                    explicitChildNodes: true,
                    label: 'Conversations',
                    child: RefractionListItemGroup(
                      kind: RefractionListKind.navigation,
                      children: [for (final one in found) _buildItem(one)],
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildItem(_Conversation one) {
    final messages = _messagesOf(one);
    final last = messages.lastOrNull;
    final unread = widget.unread[one.id];
    final missed = unread == null
        ? 0
        : messages.length - messages.indexWhere((it) => it.id == unread);
    return RefractionListItem(
      key: ValueKey(one.id),
      leading: _Face(one.people.first, group: one.name),
      title: Text(one.title),
      subtitle: _buildPreview(one, messages),
      meta: last == null
          ? null
          : Text(last.day == _today ? last.time : _days[last.day].short),
      trailing: missed == 0
          ? null
          : Semantics(
              label: _count(missed, 'new message', 'new messages'),
              excludeSemantics: true,
              child: RefractionBadge(child: Text('$missed')),
            ),
      emphasized: missed > 0,
      selected: one.id == widget.openId,
      onTap: () => widget.onOpen(one.id),
    );
  }

  Widget _buildPreview(_Conversation one, List<_Message> messages) {
    final draft = widget.drafts[one.id] ?? '';
    if (draft.isNotEmpty) return Text('Draft: $draft');
    final last = messages.lastOrNull;
    if (last == null) return const Text('No messages yet');
    if (last.status == _Status.writing) return const Text('Writing…');
    final who = switch (last.from) {
      _Person.you => 'You: ',
      _ when one.name != null => '${last.from.firstName}: ',
      _ => '',
    };
    return Text.rich(
      TextSpan(
        children: [
          if (messages.any((it) => it.status == _Status.failed))
            TextSpan(
              text: 'Not sent · ',
              style: TextStyle(
                color: context.refractionTheme.colors.destructiveText,
                fontWeight: FontWeight.w500,
              ),
            ),
          TextSpan(text: '$who${last.text.split('\n').first}'),
        ],
      ),
    );
  }
}

// The messages

/// The widest that messages get. Longer lines are hard to read.
const double _columnWidth = 720;

/// How far from the end still counts as the end.
const double _nearEnd = 32;

class _MessageList extends StatefulWidget {
  const _MessageList({
    super.key,
    required this.label,
    required this.messages,
    required this.alignment,
    required this.buildRow,
    this.unreadFrom,
    this.onReadAll,
    this.header,
  });

  final String label;
  final List<_Message> messages;

  /// Where messages stand that do not fill the pane.
  final Alignment alignment;
  final Widget Function(_Message message, {required bool continues}) buildRow;
  final String? unreadFrom;

  /// The newest message is in view. Leave it out while the list itself is not.
  final VoidCallback? onReadAll;

  /// Comes before the messages, and scrolls with them.
  final Widget? header;

  @override
  State<_MessageList> createState() => _MessageListState();
}

class _MessageListState extends State<_MessageList> {
  final _scroll = ScrollController();
  final _newLine = GlobalKey();
  late final RefractionJumpToLatestController _latest;

  /// The line stays where it was when the conversation was opened, although the
  /// messages count as read by then.
  late String? _newFrom = widget.unreadFrom;

  /// Where to open is known after the first layout. Until then nothing shows.
  bool _isPlaced = false;

  List<String> get _ids => [for (final one in widget.messages) one.id];

  @override
  void initState() {
    super.initState();
    _latest = RefractionJumpToLatestController(
      scrollController: _scroll,
      keys: _ids,
      threshold: _nearEnd,
      stickToEnd: true,
      scrollToItem: (_, _, {required bool animate}) =>
          _showNewLine(animate: animate),
    )..addListener(_onLatest);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_newFrom == null) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      } else {
        _showNewLine(animate: false);
      }
      setState(() => _isPlaced = true);
      _latest.measure();
      _tellIfRead();
    });
  }

  @override
  void didUpdateWidget(_MessageList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _latest.updateKeys(_ids);
    // Messages that came while the conversation was not in view get the line.
    if (widget.unreadFrom != oldWidget.unreadFrom) {
      _newFrom = widget.unreadFrom ?? _newFrom;
    }
    if (widget.onReadAll != null && oldWidget.onReadAll == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tellIfRead();
      });
    }
    final sending = _sending(widget.messages);
    if (sending == null || sending == _sending(oldWidget.messages)) return;
    // Your own message takes you to the end, wherever you were reading.
    _newFrom = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _latest.jump(animate: false);
    });
  }

  @override
  void dispose() {
    _latest.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The last message, when it is yours and on its way.
  static String? _sending(List<_Message> messages) =>
      switch (messages.lastOrNull) {
        _Message(from: _Person.you, status: _Status.sending, :final id) => id,
        _ => null,
      };

  void _onLatest() {
    // Messages that come while you read older ones get the line too.
    final missed = widget.messages
        .where((one) => one.id == _latest.firstUnreadKey)
        .firstOrNull;
    if (missed != null && missed.from != _Person.you) {
      setState(() => _newFrom = missed.id);
    }
    _tellIfRead();
  }

  void _tellIfRead() {
    if (_isPlaced && _latest.atEnd) widget.onReadAll?.call();
  }

  void _showNewLine({required bool animate}) {
    final line = _newLine.currentContext;
    if (line == null) return;
    final isStill = !animate || MediaQuery.disableAnimationsOf(context);
    Scrollable.ensureVisible(
      line,
      duration: isStill
          ? Duration.zero
          : context.refractionTheme.motionDuration,
    );
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.messages;
    // All of them are laid out, so that the line for the new ones can be found.
    // Load older messages in parts when the reader gets to the top.
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?widget.header,
        for (final (index, message) in messages.indexed) ...[
          if (index == 0 || messages[index - 1].day != message.day)
            _Line(_days[message.day].label),
          if (message.id == _newFrom) _Line('New', key: _newLine, isNew: true),
          widget.buildRow(
            message,
            continues:
                message.id != _newFrom &&
                message.continues(index == 0 ? null : messages[index - 1]),
          ),
        ],
      ],
    );
    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: widget.label,
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: (_) {
                _latest.measure();
                return false;
              },
              child: LayoutBuilder(
                builder: (context, constraints) => Opacity(
                  opacity: _isPlaced ? 1 : 0,
                  child: CustomScrollView(
                    controller: _scroll,
                    physics: const _StayAtEnd(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Align(
                            alignment: widget.alignment,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: _columnWidth,
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: context.refractionTheme.spacingSm,
                                ),
                                child: column,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: context.refractionTheme.spacingMd,
          child: Center(
            child: RefractionJumpToLatest(
              controller: _latest,
              jumpTo: RefractionJumpTarget.firstUnread,
            ),
          ),
        ),
      ],
    );
  }
}

/// At the end, stays there: while an answer grows, the composer gets a line or
/// the keyboard opens. Anywhere else nothing moves.
class _StayAtEnd extends ScrollPhysics {
  const _StayAtEnd({super.parent});

  @override
  _StayAtEnd applyTo(ScrollPhysics? ancestor) =>
      _StayAtEnd(parent: buildParent(ancestor));

  @override
  double adjustPositionForNewDimensions({
    required ScrollMetrics oldPosition,
    required ScrollMetrics newPosition,
    required bool isScrolling,
    required double velocity,
  }) {
    final wasAtEnd =
        oldPosition.maxScrollExtent - newPosition.pixels <= _nearEnd;
    if (wasAtEnd && !isScrolling) return newPosition.maxScrollExtent;
    return super.adjustPositionForNewDimensions(
      oldPosition: oldPosition,
      newPosition: newPosition,
      isScrolling: isScrolling,
      velocity: velocity,
    );
  }
}

/// A line across the messages with a few words: a day, or where the new ones
/// start.
class _Line extends StatelessWidget {
  const _Line(this.label, {super.key, this.isNew = false});

  final String label;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final RefractionThemeData(:colors, :spacingLg, :spacingSm) =
        context.refractionTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(spacingLg, spacingLg, spacingLg, spacingSm),
      child: RefractionSeparator(
        label: Text(label),
        style: isNew
            ? RefractionSeparatorStyle(
                color: colors.primary,
                labelStyle: TextStyle(color: colors.primaryText),
              )
            : null,
      ),
    );
  }
}

/// Something to do with one message.
class _Action {
  const _Action(this.label, this.icon, this.run);

  final String label;
  final IconData icon;
  final VoidCallback run;
}

class _MessageRow extends StatefulWidget {
  const _MessageRow({
    super.key,
    required this.message,
    required this.continues,
    required this.actions,
    required this.footer,
  });

  final _Message message;

  /// Whether the message above is of the same person, so that the avatar, the
  /// name and the time are left out.
  final bool continues;
  final List<_Action> actions;
  final Widget? footer;

  @override
  State<_MessageRow> createState() => _MessageRowState();
}

class _MessageRowState extends State<_MessageRow> {
  static const double _faceSize = 36;

  bool _isHovered = false;
  bool _hasFocus = false;

  /// On touch nothing hovers: a long press opens the actions in a sheet.
  Future<void> _showActions() async {
    Feedback.forLongPress(context);
    final action = await RefractionSheet.show<_Action>(
      context: context,
      side: RefractionSheetSide.bottom,
      showDragHandle: true,
      title: Text('Message from ${widget.message.from.firstName}'),
      content: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final action in widget.actions)
              RefractionListItem(
                leading: Icon(action.icon),
                title: Text(action.label),
                onTap: () => Navigator.of(context).pop(action),
              ),
          ],
        ),
      ),
    );
    action?.run();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final person = widget.message.from;
    final hasActions = widget.actions.isNotEmpty;
    final isActive = _isHovered || _hasFocus;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      // Also where the name is left out for the eye.
      label: '${person.fullName}, ${widget.message.time}',
      child: Padding(
        padding: EdgeInsets.only(top: widget.continues ? 0 : theme.spacingSm),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: GestureDetector(
              // A mouse has the buttons over the message.
              supportedDevices: const {
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
              },
              onLongPress: hasActions ? _showActions : null,
              child: ColoredBox(
                color: colors.muted.withValues(alpha: isActive ? 0.5 : 0),
                child: Stack(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: theme.spacingLg,
                        vertical: theme.spacingXs,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: theme.spacingMd,
                        children: [
                          SizedBox(
                            width: _faceSize,
                            child: widget.continues
                                ? null
                                : _Face(
                                    person,
                                    size: _faceSize,
                                    showsPresence: false,
                                  ),
                          ),
                          Expanded(child: _buildContent(theme)),
                        ],
                      ),
                    ),
                    if (hasActions)
                      PositionedDirectional(
                        top: 0,
                        end: theme.spacingLg,
                        child: _buildButtons(theme, isShown: isActive),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(RefractionThemeData theme) {
    final message = widget.message;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final body = type.body.copyWith(color: colors.foreground);
    final quiet = type.caption.copyWith(color: colors.mutedForeground);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.continues)
          ExcludeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: theme.spacingSm,
              children: [
                Flexible(
                  child: Text(
                    message.from.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(message.time, style: quiet),
              ],
            ),
          ),
        if (message.from == _Person.assistant)
          RefractionMarkdownRenderer(content: message.shownText)
        else
          Text.rich(
            TextSpan(
              text: message.text,
              children: [
                if (message.status == _Status.sending)
                  TextSpan(text: '  Sending…', style: quiet),
              ],
            ),
            style: body,
          ),
        if (message.status == _Status.writing)
          Padding(
            padding: EdgeInsets.only(top: theme.spacingXs),
            child: Row(
              spacing: theme.spacingSm,
              children: [
                const RefractionLiveDot(size: 6),
                Text('Writing…', style: quiet),
              ],
            ),
          ),
        if (widget.footer case final footer?)
          Padding(
            padding: EdgeInsets.only(top: theme.spacingXs),
            child: footer,
          ),
      ],
    );
  }

  /// They are there before they show, so that the Tab key gets to them.
  Widget _buildButtons(RefractionThemeData theme, {required bool isShown}) =>
      IgnorePointer(
        ignoring: !isShown,
        child: Opacity(
          opacity: isShown ? 1 : 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.popover,
              borderRadius: BorderRadius.circular(theme.radiusMd),
              border: Border.all(color: theme.colors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final action in widget.actions)
                  RefractionIconButton(
                    icon: Icon(action.icon),
                    label: action.label,
                    size: RefractionIconButtonSize.xs,
                    // They only show for a mouse or a keyboard.
                    minTapTarget: 28,
                    onPressed: action.run,
                  ),
              ],
            ),
          ),
        ),
      );
}

/// Under a message that did not arrive.
class _NotSent extends StatelessWidget {
  const _NotSent({required this.onRetry, required this.onDelete});

  final VoidCallback onRetry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final color = theme.colors.destructiveText;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: theme.spacingSm,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: theme.spacingXs,
          children: [
            Icon(Icons.error_outline, size: 14, color: color),
            Text(
              'Not sent',
              style: theme.resolvedTypography.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        _SmallButton('Try again', onPressed: onRetry),
        _SmallButton(
          'Delete',
          variant: RefractionButtonVariant.ghost,
          onPressed: onDelete,
        ),
      ],
    );
  }
}

/// Under an answer that was stopped.
class _Stopped extends StatelessWidget {
  const _Stopped({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: theme.spacingSm,
      children: [
        Text(
          'You stopped this answer.',
          style: theme.resolvedTypography.caption.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        _SmallButton('Continue', onPressed: onContinue),
      ],
    );
  }
}

/// A button as wide as its text.
class _SmallButton extends StatelessWidget {
  const _SmallButton(
    this.label, {
    required this.onPressed,
    this.variant = RefractionButtonVariant.outline,
  });

  final String label;
  final VoidCallback onPressed;
  final RefractionButtonVariant variant;

  @override
  Widget build(BuildContext context) => IntrinsicWidth(
    child: RefractionButton(
      variant: variant,
      size: RefractionButtonSize.sm,
      style: _buttonStyle(context),
      onPressed: onPressed,
      child: Text(label),
    ),
  );
}

// Writing

/// Stands below the messages and never inside them, so that it stays in place
/// while they scroll.
class _Write extends StatelessWidget {
  const _Write({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.placeholder,
    required this.onSend,
    this.notice = '',
    this.isEnabled = true,
    this.onStop,
    this.strings = const RefractionComposerStrings(
      fieldLabel: 'Message',
      sendLabel: 'Send',
    ),
  });

  final RefractionComposerController controller;
  final FocusNode focusNode;
  final String placeholder;
  final ValueChanged<String> onSend;
  final String notice;
  final bool isEnabled;
  final VoidCallback? onStop;
  final RefractionComposerStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    // The room for the phone's own bar. It is 0 while the keyboard is open.
    final phoneBar = MediaQuery.viewPaddingOf(context).bottom;
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _columnWidth),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            theme.spacingLg,
            0,
            theme.spacingLg,
            math.max(theme.spacingLg, phoneBar),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // It is there without words too, so that nothing moves when they
              // appear.
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(20),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    notice,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.resolvedTypography.caption.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ),
              ),
              RefractionComposer(
                controller: controller,
                focusNode: focusNode,
                placeholder: placeholder,
                strings: strings,
                maxLines: 6,
                disabled: !isEnabled,
                padSafeArea: false,
                onSubmit: (submission) => onSend(submission.plainText),
                onStop: onStop,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Loading

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Semantics(
      label: 'Loading conversations',
      child: SingleChildScrollView(
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(theme.spacingLg),
        child: Column(
          spacing: theme.spacingXl,
          children: [
            for (final width in const [0.6, 0.45, 0.7, 0.5, 0.65, 0.4])
              _LoadingRow(faceSize: 40, lines: [width, 0.9]),
          ],
        ),
      ),
    );
  }
}

class _LoadingMessages extends StatelessWidget {
  const _LoadingMessages();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Semantics(
      label: 'Loading messages',
      child: SingleChildScrollView(
        primary: false,
        // From the bottom, where the newest message is.
        reverse: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(theme.spacingLg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _columnWidth),
            child: Column(
              spacing: theme.spacingXl,
              children: [
                for (final lines in const [
                  [0.3, 0.8, 0.45],
                  [0.25, 0.55],
                  [0.3, 0.9, 0.7, 0.35],
                  [0.25, 0.4],
                  [0.3, 0.75, 0.5],
                ])
                  _LoadingRow(faceSize: 36, lines: lines),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A grey circle with lines beside it, each a share of the width.
class _LoadingRow extends StatelessWidget {
  const _LoadingRow({required this.faceSize, required this.lines});

  final double faceSize;
  final List<double> lines;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacingMd,
      children: [
        RefractionSkeleton(shape: SkeletonShape.circular, width: faceSize),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: theme.spacingSm,
            children: [
              for (final width in lines)
                FractionallySizedBox(
                  widthFactor: width,
                  child: const RefractionSkeleton(
                    shape: SkeletonShape.text,
                    height: 12,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The picture of a person or a group. It always stands beside a name, so it
/// says nothing itself.
class _Face extends StatelessWidget {
  const _Face(
    this.person, {
    this.group,
    this.size = 40,
    this.showsPresence = true,
  });

  final _Person person;

  /// The name of the group, which then stands for all of its people.
  final String? group;
  final double size;
  final bool showsPresence;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final presence = showsPresence && group == null ? person.presence : null;
    return ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (person == _Person.assistant)
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: colors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.auto_awesome,
                size: size / 2,
                color: colors.primarySoftForeground,
              ),
            )
          else
            RefractionAvatar(
              size: size,
              // A group is a square, a person is a circle.
              radius: group == null ? null : theme.radiusMd,
              fallbackText: [
                for (final word in (group ?? person.fullName).split(' '))
                  word.characters.first,
              ].join(),
            ),
          if (presence != null)
            PositionedDirectional(
              end: -2,
              bottom: -2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.background,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: RefractionPresenceIndicator(
                    status: presence,
                    size: RefractionPresenceSize.sm,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

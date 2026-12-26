import 'dart:async';
import 'dart:collection';

import 'package:characters/characters.dart';
import 'package:flutter/foundation.dart';

import 'chat_bubble.dart' show RefractionChatAttachment;
import 'conversation.dart' show RefractionMessageRole;
import 'thread_view.dart' show RefractionThreadMessageReaction;

/// Who wrote a [RefractionChatMessage].
@immutable
class RefractionChatAuthor {
  /// Stable identity.
  final String id;

  /// The name to show.
  final String name;

  /// The picture; without one the first letter of [name] stands for it.
  final String? avatarUrl;

  /// Creates an author.
  const RefractionChatAuthor({
    required this.id,
    required this.name,
    this.avatarUrl,
  });
}

/// How far a [RefractionChatMessage] is.
enum RefractionMessageStatus {
  /// Written, not yet on its way.
  pending,

  /// Still coming in, piece by piece.
  streaming,

  /// Whole.
  sent,

  /// Failed; [RefractionChatMessage.error] says why.
  error,
}

/// How answers relate to the main timeline.
enum RefractionThreadingMode {
  /// Every message stands in the timeline, an answer with a quote of what it
  /// answers.
  inline,

  /// Only the messages that began a thread stand in the timeline, each with
  /// the number of its answers.
  panel,
}

/// What a [RefractionConversationController] is doing.
enum RefractionConversationStatus {
  /// Nothing.
  idle,

  /// A message is on its way.
  sending,

  /// An answer is coming in.
  streaming,

  /// The last answer failed; [RefractionConversationController.error] says why.
  error,
}

/// One message of a [RefractionConversationController].
@immutable
class RefractionChatMessage {
  /// Stable identity.
  final String id;

  /// The conversation it belongs to.
  final String conversationId;

  /// What wrote it.
  final RefractionMessageRole role;

  /// Who wrote it.
  final RefractionChatAuthor author;

  /// The text, in markdown. It grows while the message streams.
  final String content;

  /// When it was written.
  final DateTime timestamp;

  /// How far it is.
  final RefractionMessageStatus status;

  /// Why it failed, with [RefractionMessageStatus.error].
  final String? error;

  /// The message that began the thread it belongs to; null on a message of the
  /// main timeline. Threads are one level deep.
  final String? parentId;

  /// The very message it answers, which may be an answer itself.
  final String? replyToId;

  /// The reactions to it.
  final List<RefractionThreadMessageReaction> reactions;

  /// Its files and pictures.
  final List<RefractionChatAttachment> attachments;

  /// Whether it was changed after it was sent.
  final bool edited;

  /// The app's own data, which the store never reads.
  final Map<String, Object?>? metadata;

  /// Creates a message.
  const RefractionChatMessage({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.author,
    required this.content,
    required this.timestamp,
    this.status = RefractionMessageStatus.sent,
    this.error,
    this.parentId,
    this.replyToId,
    this.reactions = const [],
    this.attachments = const [],
    this.edited = false,
    this.metadata,
  });

  /// The same message with some of it changed.
  RefractionChatMessage copyWith({
    String? content,
    RefractionMessageStatus? status,
    String? error,
    List<RefractionThreadMessageReaction>? reactions,
    List<RefractionChatAttachment>? attachments,
    bool? edited,
    Map<String, Object?>? metadata,
  }) => RefractionChatMessage(
    id: id,
    conversationId: conversationId,
    role: role,
    author: author,
    content: content ?? this.content,
    timestamp: timestamp,
    status: status ?? this.status,
    error: error ?? this.error,
    parentId: parentId,
    replyToId: replyToId,
    reactions: reactions ?? this.reactions,
    attachments: attachments ?? this.attachments,
    edited: edited ?? this.edited,
    metadata: metadata ?? this.metadata,
  );
}

/// One conversation in the list of a [RefractionConversationController].
@immutable
class RefractionConversationEntry {
  /// Stable identity.
  final String id;

  /// The title; from the first message unless the app set one.
  final String title;

  /// When it began.
  final DateTime createdAt;

  /// When something last happened in it.
  final DateTime updatedAt;

  /// The app's own data, which the store never reads.
  final Map<String, Object?>? metadata;

  /// Creates an entry.
  const RefractionConversationEntry({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.metadata,
  });

  RefractionConversationEntry _with({String? title, DateTime? updatedAt}) =>
      RefractionConversationEntry(
        id: id,
        title: title ?? this.title,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        metadata: metadata,
      );
}

/// What a [RefractionChatTransport] is given to send.
@immutable
class RefractionChatSendContext {
  /// The conversation it belongs to.
  final String conversationId;

  /// The user's message.
  final RefractionChatMessage message;

  /// What was said before: the thread for an answer, otherwise the main
  /// timeline.
  final List<RefractionChatMessage> history;

  /// The message that began the thread, for an answer.
  final String? parentId;

  /// Creates a context.
  const RefractionChatSendContext({
    required this.conversationId,
    required this.message,
    required this.history,
    this.parentId,
  });
}

/// A piece of an answer.
@immutable
class RefractionChatChunk {
  /// Text to add to the answer.
  final String? delta;

  /// Text in place of all that came before, for a backend that does not
  /// stream.
  final String? content;

  /// Data to merge into the answer's own.
  final Map<String, Object?>? metadata;

  /// Creates a piece.
  const RefractionChatChunk({this.delta, this.content, this.metadata});
}

/// The way to a backend, which the app writes. One that streams gives many
/// pieces with a [RefractionChatChunk.delta], another gives one with the whole
/// [RefractionChatChunk.content].
///
/// The subscription to the stream is cancelled when the user presses Stop.
abstract interface class RefractionChatTransport {
  /// A name for logs.
  String get name;

  /// Sends a message and gives the answer. An error of the stream fails the
  /// answer.
  Stream<RefractionChatChunk> send(RefractionChatSendContext context);
}

int _ids = 0;

String _newId(String prefix) =>
    '$prefix-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
    '-${(_ids++).toRadixString(36)}';

/// Holds several conversations with threads, reactions, editing and streamed
/// answers. It knows nothing of a backend: with a [RefractionChatTransport]
/// [sendMessage] shows the user's message at once and streams the answer;
/// without one it only keeps what is written.
///
/// ```dart
/// final conversation = RefractionConversationController(
///   transport: MyTransport(),
/// );
///
/// RefractionChat(conversation: conversation)
/// ```
class RefractionConversationController extends ChangeNotifier {
  /// Creates a store, empty or with the [conversations] and [messages] given.
  /// Without an [activeConversationId] the first conversation is active.
  RefractionConversationController({
    RefractionChatTransport? transport,
    List<RefractionConversationEntry> conversations = const [],
    Map<String, List<RefractionChatMessage>> messages = const {},
    String? activeConversationId,
    this.currentUser = const RefractionChatAuthor(id: 'user', name: 'You'),
    this.assistant = const RefractionChatAuthor(
      id: 'assistant',
      name: 'Assistant',
    ),
    String Function(String firstMessage)? generateTitle,
    RefractionThreadingMode threadingMode = RefractionThreadingMode.inline,
    DateTime Function()? now,
  }) : _transport = transport,
       _generateTitle = generateTitle ?? _firstLine,
       _threadingMode = threadingMode,
       _now = now ?? DateTime.now {
    for (final conversation in conversations) {
      _conversations[conversation.id] = conversation;
      _messages[conversation.id] = [];
    }
    for (final MapEntry(:key, :value) in messages.entries) {
      _messages[key] = [...value];
    }
    _activeId = activeConversationId ?? conversations.firstOrNull?.id;
  }

  static const _defaultTitle = 'New conversation';
  static const _titleLength = 48;

  /// Who writes the messages that [sendMessage] sends.
  final RefractionChatAuthor currentUser;

  /// Who writes the answers.
  final RefractionChatAuthor assistant;

  final String Function(String firstMessage) _generateTitle;
  final DateTime Function() _now;
  final Map<String, RefractionConversationEntry> _conversations = {};
  final Map<String, List<RefractionChatMessage>> _messages = {};

  RefractionChatTransport? _transport;
  RefractionThreadingMode _threadingMode;
  RefractionConversationStatus _status = RefractionConversationStatus.idle;
  String? _activeId;
  String? _openThreadRootId;
  String? _replyTarget;
  String? _error;
  VoidCallback? _stopReply;
  bool _disposed = false;

  static String _firstLine(String message) {
    final line = message.split('\n').first.trim();
    final characters = line.characters;
    if (characters.length <= _titleLength) {
      return line.isEmpty ? _defaultTitle : line;
    }
    return '${characters.take(_titleLength - 1).toString().trimRight()}…';
  }

  /// The conversations, the one with the latest message first.
  List<RefractionConversationEntry> get conversations {
    final entries = [..._conversations.values];
    // Two that changed at the same time keep their order.
    mergeSort(entries, compare: (a, b) => b.updatedAt.compareTo(a.updatedAt));
    return UnmodifiableListView(entries);
  }

  /// The conversation that shows, or null.
  String? get activeConversationId => _activeId;

  /// The entry of the conversation that shows, or null.
  RefractionConversationEntry? get activeConversation =>
      _conversations[_activeId];

  List<RefractionChatMessage> get _list =>
      _messages[_activeId] ?? const <RefractionChatMessage>[];

  /// The messages of the active conversation, answers among them, in the order
  /// they came.
  List<RefractionChatMessage> get messages => UnmodifiableListView(_list);

  /// The message whose thread is open, or null.
  String? get openThreadRootId => _openThreadRootId;

  /// The message that the next answer in the open thread is to.
  String? get replyTarget => _replyTarget;

  /// How answers relate to the main timeline.
  RefractionThreadingMode get threadingMode => _threadingMode;

  /// What the store is doing.
  RefractionConversationStatus get status => _status;

  /// Why the last answer failed, or null.
  String? get error => _error;

  /// Whether an answer is on its way.
  bool get isBusy =>
      _status == RefractionConversationStatus.sending ||
      _status == RefractionConversationStatus.streaming;

  // -- What is where ---------------------------------------------------------

  static List<RefractionChatMessage> _byTime(
    Iterable<RefractionChatMessage> messages,
  ) {
    final sorted = [...messages];
    mergeSort(sorted, compare: (a, b) => a.timestamp.compareTo(b.timestamp));
    return UnmodifiableListView(sorted);
  }

  static RefractionChatMessage? _find(
    List<RefractionChatMessage> list,
    String id,
  ) {
    for (final message in list) {
      if (message.id == id) return message;
    }
    return null;
  }

  static String _rootIdOf(List<RefractionChatMessage> list, String id) =>
      _find(list, id)?.parentId ?? id;

  static List<RefractionChatMessage> _roots(List<RefractionChatMessage> list) =>
      _byTime(list.where((message) => message.parentId == null));

  static List<RefractionChatMessage> _thread(
    List<RefractionChatMessage> list,
    String rootId,
  ) => [
    ?_find(list, rootId),
    ..._byTime(list.where((message) => message.parentId == rootId)),
  ];

  /// A message of the active conversation, or null.
  RefractionChatMessage? findMessage(String id) => _find(_list, id);

  /// The message that began the thread of [id]: itself when it began one.
  String rootIdOf(String id) => _rootIdOf(_list, id);

  /// How many answers the thread of [rootId] has.
  int replyCount(String rootId) =>
      _list.where((message) => message.parentId == rootId).length;

  /// The message [rootId] and its answers, the oldest first.
  List<RefractionChatMessage> threadMessages(String rootId) =>
      UnmodifiableListView(_thread(_list, rootId));

  /// What stands in the main timeline in the present [threadingMode], the
  /// oldest first.
  List<RefractionChatMessage> get mainTimeline => switch (_threadingMode) {
    RefractionThreadingMode.panel => _roots(_list),
    RefractionThreadingMode.inline => _byTime(_list),
  };

  // -- Conversations ---------------------------------------------------------

  /// Begins a conversation and makes it the active one.
  RefractionConversationEntry newConversation({
    String? title,
    Map<String, Object?>? metadata,
  }) {
    final entry = _begin(title: title, metadata: metadata);
    _forgetThread();
    _changed();
    return entry;
  }

  /// Shows a conversation.
  void selectConversation(String conversationId) {
    if (!_conversations.containsKey(conversationId) ||
        _activeId == conversationId) {
      return;
    }
    _activeId = conversationId;
    _forgetThread();
    _changed();
  }

  /// Deletes a conversation and its messages. When it was the active one, the
  /// one with the latest message takes its place.
  void deleteConversation(String conversationId) {
    if (_conversations.remove(conversationId) == null) return;
    _messages.remove(conversationId);
    if (_activeId == conversationId) {
      _activeId = conversations.firstOrNull?.id;
      _forgetThread();
    }
    _changed();
  }

  /// Gives a conversation another title.
  void renameConversation(String conversationId, String title) {
    final entry = _conversations[conversationId];
    if (entry == null) return;
    _conversations[conversationId] = entry._with(title: title);
    _changed();
  }

  RefractionConversationEntry _begin({
    String? id,
    String? title,
    Map<String, Object?>? metadata,
  }) {
    final time = _now();
    final entry = RefractionConversationEntry(
      id: id ?? _newId('rfr-conv'),
      title: title ?? _defaultTitle,
      createdAt: time,
      updatedAt: time,
      metadata: metadata,
    );
    _conversations[entry.id] = entry;
    _messages[entry.id] = [];
    _activeId = entry.id;
    return entry;
  }

  // -- Messages --------------------------------------------------------------

  /// Shows the user's message at once, and then the answer as it comes in. It
  /// is done when the answer is whole, has failed or was stopped.
  ///
  /// It goes to the active conversation, or to [conversationId]; one that is
  /// not there yet is begun. With [replyTo] it answers that message in its
  /// thread.
  Future<void> sendMessage(
    String content, {
    String? conversationId,
    String? replyTo,
    List<RefractionChatAttachment> attachments = const [],
    Map<String, Object?>? metadata,
  }) async {
    final text = content.trim();
    if (text.isEmpty && attachments.isEmpty) return;

    final id = conversationId ?? _activeId;
    final entry = id != null && _conversations.containsKey(id)
        ? _conversations[id]!
        : _begin(id: conversationId);
    final list = _messages[entry.id]!;
    final parentId = replyTo == null ? null : _rootIdOf(list, replyTo);
    final isFirst =
        parentId == null && !list.any((message) => message.parentId == null);

    final message = RefractionChatMessage(
      id: _newId('rfr-msg'),
      conversationId: entry.id,
      role: RefractionMessageRole.user,
      author: currentUser,
      content: text,
      timestamp: _now(),
      parentId: parentId,
      replyToId: replyTo,
      attachments: attachments,
      metadata: metadata,
    );
    final history = _historyFor(list, parentId);
    list.add(message);
    _conversations[entry.id] = entry._with(
      title: isFirst && entry.title == _defaultTitle
          ? _generateTitle(text)
          : null,
      updatedAt: _now(),
    );

    final transport = _transport;
    if (transport == null) {
      _status = RefractionConversationStatus.idle;
      _changed();
      return;
    }
    await _answer(transport, message, history);
  }

  /// Adds a message as it is, without sending it.
  void appendMessage(RefractionChatMessage message) {
    final list = _messages[message.conversationId];
    if (list == null) return;
    list.add(message);
    _touch(message.conversationId);
    _changed();
  }

  /// Changes the text of a message, which is then marked as edited.
  void editMessage(String messageId, String content) => _update(
    messageId,
    (message) => message.copyWith(content: content, edited: true),
  );

  /// Deletes a message, and with one that began a thread its answers.
  void deleteMessage(String messageId) {
    final message = findMessage(messageId);
    if (message == null) return;
    final gone = {
      messageId,
      if (message.parentId == null)
        for (final other in _list)
          if (other.parentId == messageId) other.id,
    };
    _list.removeWhere((message) => gone.contains(message.id));
    if (gone.contains(_openThreadRootId)) _openThreadRootId = null;
    if (gone.contains(_replyTarget)) _replyTarget = _openThreadRootId;
    _changed();
  }

  /// Adds the user's own reaction to a message, or takes it back.
  void react(String messageId, String emoji) => _update(messageId, (message) {
    final reactions = [...message.reactions];
    final index = reactions.indexWhere((one) => one.emoji == emoji);
    final own = index >= 0 && reactions[index].userReacted;
    final count = (index < 0 ? 0 : reactions[index].count) + (own ? -1 : 1);
    final next = RefractionThreadMessageReaction(
      emoji: emoji,
      count: count,
      userReacted: !own,
    );
    if (index < 0) {
      reactions.add(next);
    } else if (count <= 0) {
      reactions.removeAt(index);
    } else {
      reactions[index] = next;
    }
    return message.copyWith(reactions: reactions);
  });

  /// Asks again for the last answer of the active conversation, in place of one
  /// that failed.
  Future<void> retryLast() async {
    final transport = _transport;
    if (_messages[_activeId] == null || transport == null) return;
    final last = _list.lastOrNull;
    if (last != null &&
        last.role == RefractionMessageRole.assistant &&
        last.status == RefractionMessageStatus.error) {
      _list.removeLast();
    }
    final parentId = last?.parentId;
    final scope = parentId == null ? _roots(_list) : _thread(_list, parentId);
    final question = scope.lastWhereOrNull(
      (message) => message.role == RefractionMessageRole.user,
    );
    if (question == null) {
      _changed();
      return;
    }
    await _answer(
      transport,
      question,
      _historyFor(_list, parentId),
      parentId: parentId,
    );
  }

  /// Ends the answer that is coming in and keeps what is there of it.
  void stop() => _stopReply?.call();

  void _update(
    String messageId,
    RefractionChatMessage Function(RefractionChatMessage message) change,
  ) {
    final index = _list.indexWhere((message) => message.id == messageId);
    if (index < 0) return;
    _list[index] = change(_list[index]);
    _changed();
  }

  /// What the transport sees of what was said before.
  static List<RefractionChatMessage> _historyFor(
    List<RefractionChatMessage> list,
    String? parentId,
  ) => [
    for (final message
        in parentId == null ? _roots(list) : _thread(list, parentId))
      if (message.status != RefractionMessageStatus.error) message,
  ];

  /// Streams the answer to [question] into a message of its own.
  Future<void> _answer(
    RefractionChatTransport transport,
    RefractionChatMessage question,
    List<RefractionChatMessage> history, {
    String? parentId,
  }) {
    final conversationId = question.conversationId;
    final thread = parentId ?? question.parentId;
    var answer = RefractionChatMessage(
      id: _newId('rfr-msg'),
      conversationId: conversationId,
      role: RefractionMessageRole.assistant,
      author: assistant,
      content: '',
      timestamp: _now(),
      status: RefractionMessageStatus.streaming,
      parentId: thread,
    );
    _messages[conversationId]!.add(answer);
    _status = RefractionConversationStatus.streaming;
    _changed();

    // The message may have been edited, reacted to or deleted meanwhile.
    void change(
      RefractionChatMessage Function(RefractionChatMessage message) next,
    ) {
      final list = _messages[conversationId];
      final index = list?.lastIndexWhere((one) => one.id == answer.id) ?? -1;
      if (index >= 0) list![index] = answer = next(list[index]);
    }

    final done = Completer<void>();
    StreamSubscription<RefractionChatChunk>? subscription;
    late final VoidCallback stop;

    void finish([Object? failure]) {
      if (done.isCompleted) return;
      final error = failure == null ? null : _wordsOf(failure);
      change(
        (message) => message.copyWith(
          status: error == null
              ? RefractionMessageStatus.sent
              : RefractionMessageStatus.error,
          error: error,
        ),
      );
      if (identical(_stopReply, stop)) _stopReply = null;
      _status = error == null
          ? RefractionConversationStatus.idle
          : RefractionConversationStatus.error;
      _error = error;
      _touch(conversationId);
      done.complete();
      _changed();
    }

    stop = () {
      unawaited(subscription?.cancel());
      finish();
    };
    _stopReply = stop;

    try {
      subscription = transport
          .send(
            RefractionChatSendContext(
              conversationId: conversationId,
              message: question,
              history: history,
              parentId: thread,
            ),
          )
          .listen(
            (chunk) {
              change(
                (message) => message.copyWith(
                  content:
                      (chunk.content ?? message.content) + (chunk.delta ?? ''),
                  metadata: chunk.metadata == null
                      ? null
                      : {...?message.metadata, ...chunk.metadata!},
                ),
              );
              _changed();
            },
            onError: finish,
            onDone: finish,
            cancelOnError: true,
          );
    } catch (failure) {
      finish(failure);
    }
    return done.future;
  }

  /// `Exception: no connection` says no more than `no connection`.
  static String _wordsOf(Object failure) =>
      failure.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');

  void _touch(String conversationId) {
    final entry = _conversations[conversationId];
    if (entry != null) {
      _conversations[conversationId] = entry._with(updatedAt: _now());
    }
  }

  // -- Threads ---------------------------------------------------------------

  /// Opens the thread that [rootId] began. The next answer in it is to that
  /// message.
  void openThread(String rootId) {
    _openThreadRootId = rootId;
    _replyTarget = rootId;
    _changed();
  }

  /// Opens the thread of a message to answer that very message.
  void replyTo(String messageId) {
    if (_activeId == null) return;
    _openThreadRootId = rootIdOf(messageId);
    _replyTarget = messageId;
    _changed();
  }

  /// Closes the thread.
  void closeThread() {
    if (_openThreadRootId == null && _replyTarget == null) return;
    _forgetThread();
    _changed();
  }

  void _forgetThread() {
    _openThreadRootId = null;
    _replyTarget = null;
  }

  /// Chooses how answers relate to the main timeline.
  void setThreadingMode(RefractionThreadingMode mode) {
    if (_threadingMode == mode) return;
    _threadingMode = mode;
    _changed();
  }

  /// Takes another way to a backend from the next message on.
  void setTransport(RefractionChatTransport? transport) =>
      _transport = transport;

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    stop();
    super.dispose();
  }
}

extension on List<RefractionChatMessage> {
  RefractionChatMessage? lastWhereOrNull(
    bool Function(RefractionChatMessage message) test,
  ) {
    for (final message in reversed) {
      if (test(message)) return message;
    }
    return null;
  }
}

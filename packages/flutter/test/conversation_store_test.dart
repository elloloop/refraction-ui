import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/quote_text.dart';
import 'package:refraction_ui/src/internal/time_text.dart';

/// A backend whose answer the test writes itself.
class _Transport implements RefractionChatTransport {
  final List<RefractionChatSendContext> asked = [];
  late StreamController<RefractionChatChunk> answer;

  @override
  String get name => 'test';

  @override
  Stream<RefractionChatChunk> send(RefractionChatSendContext context) {
    asked.add(context);
    answer = StreamController<RefractionChatChunk>();
    return answer.stream;
  }
}

RefractionConversationController _store([RefractionChatTransport? transport]) {
  // Every message is a minute later than the one before.
  var minute = 0;
  final store = RefractionConversationController(
    transport: transport,
    now: () => DateTime(2026, 1, 1, 9, minute++),
  );
  addTearDown(store.dispose);
  return store;
}

/// Lets a stream deliver what was put in it.
Future<void> _deliver() => Future<void>.delayed(Duration.zero);

void main() {
  group('conversations', () {
    test('the first message begins one and names it', () async {
      final store = _store();
      await store.sendMessage('How do I rotate a key?\nIt is urgent.');

      expect(store.activeConversation!.title, 'How do I rotate a key?');
      expect(store.messages.single.content, contains('urgent'));
      expect(store.messages.single.role, RefractionMessageRole.user);
      expect(store.status, RefractionConversationStatus.idle);
    });

    test('a long first line is cut, a given title stays', () async {
      final store = _store();
      await store.sendMessage('word ' * 30);
      expect(store.activeConversation!.title, hasLength(lessThan(49)));
      expect(store.activeConversation!.title, endsWith('…'));

      store.newConversation(title: 'Keys');
      await store.sendMessage('Hello');
      expect(store.activeConversation!.title, 'Keys');
    });

    test('the one with the latest message is first', () async {
      final store = _store();
      final first = store.newConversation(title: 'First');
      store.newConversation(title: 'Second');
      expect(store.conversations.map((one) => one.title), ['Second', 'First']);

      store.selectConversation(first.id);
      await store.sendMessage('Hello');
      expect(store.conversations.map((one) => one.title), ['First', 'Second']);
    });

    test('deleting the active one shows the next', () {
      final store = _store();
      final first = store.newConversation(title: 'First');
      final second = store.newConversation(title: 'Second');
      store.deleteConversation(second.id);
      expect(store.activeConversationId, first.id);
      store.deleteConversation(first.id);
      expect(store.activeConversationId, isNull);
      expect(store.messages, isEmpty);
    });
  });

  group('an answer', () {
    test('comes in piece by piece', () async {
      final transport = _Transport();
      final store = _store(transport);
      final done = store.sendMessage('Hello');
      expect(store.isBusy, isTrue);
      expect(store.messages.last.status, RefractionMessageStatus.streaming);

      transport.answer.add(const RefractionChatChunk(delta: 'Hi '));
      transport.answer.add(const RefractionChatChunk(delta: 'there'));
      await _deliver();
      expect(store.messages.last.content, 'Hi there');

      transport.answer.add(const RefractionChatChunk(content: 'Good morning'));
      await transport.answer.close();
      await done;
      expect(store.messages.last.content, 'Good morning');
      expect(store.messages.last.status, RefractionMessageStatus.sent);
      expect(store.isBusy, isFalse);
    });

    test('that fails says why, and can be asked for again', () async {
      final transport = _Transport();
      final store = _store(transport);
      final failed = store.sendMessage('Hello');
      transport.answer.addError(Exception('No connection'));
      await failed;
      expect(store.status, RefractionConversationStatus.error);
      expect(store.error, 'No connection');
      expect(store.messages.last.error, 'No connection');

      final again = store.retryLast();
      expect(store.messages, hasLength(2), reason: 'the failed one is gone');
      expect(transport.asked.last.message.content, 'Hello');
      await transport.answer.close();
      await again;
      expect(store.status, RefractionConversationStatus.idle);
      expect(store.error, isNull);
    });

    test('that is stopped keeps what is there', () async {
      final transport = _Transport();
      final store = _store(transport);
      final done = store.sendMessage('Hello');
      transport.answer.add(const RefractionChatChunk(delta: 'Well'));
      await _deliver();
      store.stop();
      await done;
      expect(store.messages.last.content, 'Well');
      expect(store.messages.last.status, RefractionMessageStatus.sent);
      expect(transport.answer.hasListener, isFalse);
    });

    test('the backend sees what was said before', () async {
      final transport = _Transport();
      final store = _store(transport);
      final first = store.sendMessage('One');
      await transport.answer.close();
      await first;
      final second = store.sendMessage('Two');
      await transport.answer.close();
      await second;
      expect(transport.asked.last.message.content, 'Two');
      expect(transport.asked.last.history.map((message) => message.role), [
        RefractionMessageRole.user,
        RefractionMessageRole.assistant,
      ]);
    });
  });

  group('threads', () {
    test('an answer to an answer joins the thread of the first', () async {
      final store = _store();
      await store.sendMessage('Question');
      final root = store.messages.single.id;
      await store.sendMessage('First answer', replyTo: root);
      final answer = store.messages.last.id;
      await store.sendMessage('Second answer', replyTo: answer);

      expect(store.replyCount(root), 2);
      expect(store.messages.last.parentId, root);
      expect(store.messages.last.replyToId, answer);
      expect(store.rootIdOf(answer), root);
      expect(store.threadMessages(root).map((message) => message.content), [
        'Question',
        'First answer',
        'Second answer',
      ]);
    });

    test('the main timeline holds answers in inline mode only', () async {
      final store = _store();
      await store.sendMessage('Question');
      await store.sendMessage('Answer', replyTo: store.messages.single.id);
      expect(store.mainTimeline, hasLength(2));
      store.setThreadingMode(RefractionThreadingMode.panel);
      expect(store.mainTimeline, hasLength(1));
    });

    test('a reply is to the message that was chosen', () async {
      final store = _store();
      await store.sendMessage('Question');
      final root = store.messages.single.id;
      await store.sendMessage('Answer', replyTo: root);
      final answer = store.messages.last.id;

      store.replyTo(answer);
      expect(store.openThreadRootId, root);
      expect(store.replyTarget, answer);
      store.openThread(root);
      expect(store.replyTarget, root);
      store.closeThread();
      expect(store.openThreadRootId, isNull);
    });

    test('a deleted message takes its thread along', () async {
      final store = _store();
      await store.sendMessage('Question');
      final root = store.messages.single.id;
      await store.sendMessage('Answer', replyTo: root);
      store
        ..openThread(root)
        ..deleteMessage(root);
      expect(store.messages, isEmpty);
      expect(store.openThreadRootId, isNull);
    });
  });

  test('a message is edited, and a reaction comes and goes', () async {
    final store = _store();
    await store.sendMessage('Helo');
    final id = store.messages.single.id;
    store.editMessage(id, 'Hello');
    expect(store.messages.single.content, 'Hello');
    expect(store.messages.single.edited, isTrue);

    store.react(id, '👍');
    expect(store.messages.single.reactions.single.count, 1);
    expect(store.messages.single.reactions.single.userReacted, isTrue);
    store.react(id, '👍');
    expect(store.messages.single.reactions, isEmpty);
  });

  test('it tells its listeners of every change', () async {
    final store = _store();
    var told = 0;
    store.addListener(() => told++);
    store.newConversation();
    await store.sendMessage('Hello');
    store.openThread(store.messages.single.id);
    expect(told, 3);
  });

  test('a quote is one short line without its markup', () {
    expect(quoteText('word ' * 40).length, lessThanOrEqualTo(81));
    expect(quoteText('word ' * 40), endsWith('…'));
    expect(
      quoteText('**Bold**\n- and [a link](https://example.com)'),
      'Bold and a link',
    );
  });

  test('a time is told from now', () {
    final now = DateTime(2026, 1, 10, 12);
    String ago(Duration time) =>
        formatRelativeTime(now.subtract(time), now: now);
    expect(ago(Duration.zero), 'just now');
    expect(ago(const Duration(minutes: 5)), '5 minutes ago');
    expect(ago(const Duration(hours: 1)), '1 hour ago');
    expect(ago(const Duration(days: 2)), '2 days ago');
  });
}

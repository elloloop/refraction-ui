import 'dart:ui' show PointerDeviceKind;

import 'package:example/layouts/conversation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _phone = Size(390, 844);
const _wide = Size(1280, 900);

void main() {
  Future<void> open(
    WidgetTester tester, {
    Size size = _wide,
    RefractionThemeData? theme,
    ConversationLayoutState state = ConversationLayoutState.ready,
    ValueChanged<String>? onCopy,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RefractionTheme(
        data: theme ?? RefractionThemeData.light(),
        child: MaterialApp(
          home: ConversationLayout(state: state, onCopy: onCopy),
        ),
      ),
    );
    await tester.pump();
  }

  // Something on this screen may always move, so nothing waits for it to
  // settle.
  Future<void> wait(WidgetTester tester, int milliseconds) async {
    await tester.pump();
    await tester.pump(Duration(milliseconds: milliseconds));
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pump();
    await tester.tap(what);
    await wait(tester, 400);
  }

  // Of the panes with messages the conversation comes first, then the thread.
  final messages = find.byType(CustomScrollView).first;
  final replies = find.byType(CustomScrollView).last;
  Finder within(Finder pane, String text) =>
      find.descendant(of: pane, matching: find.textContaining(text));
  Finder iconButton(String label) => find.byWidgetPredicate(
    (widget) => widget is RefractionIconButton && widget.label == label,
  );
  Finder button(String label) => find.widgetWithText(RefractionButton, label);
  Finder conversation(String title) =>
      find.widgetWithText(RefractionListItem, title);
  Finder composer(String placeholder) => find.byWidgetPredicate(
    (widget) =>
        widget is RefractionComposer && widget.placeholder == placeholder,
  );
  Finder fieldOf(Finder composer) =>
      find.descendant(of: composer, matching: find.byType(EditableText));
  EditableText field(WidgetTester tester, String placeholder) =>
      tester.widget(fieldOf(composer(placeholder)));
  ScrollPosition positionOf(WidgetTester tester, Finder pane) => tester
      .state<ScrollableState>(
        find.descendant(of: pane, matching: find.byType(Scrollable)).first,
      )
      .position;

  Future<void> send(
    WidgetTester tester,
    String text, {
    String to = 'Message Website relaunch',
    String button = 'Send',
  }) async {
    await tester.enterText(fieldOf(composer(to)), text);
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: composer(to),
        matching: find.bySemanticsLabel(button),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  final themes = {
    'light': RefractionThemeData.light(),
    'dark': RefractionThemeData.dark(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final size in const [_phone, Size(768, 900), _wide]) {
      for (final state in ConversationLayoutState.values) {
        testWidgets('${state.name} fits ${size.width} px in $name', (
          tester,
        ) async {
          await open(tester, size: size, theme: theme, state: state);
          await wait(tester, 100);
          expect(tester.takeException(), isNull);
          expect(find.byType(RefractionComposer), findsOneWidget);
        });
      }
    }
  }

  testWidgets('groups messages by day and by sender', (tester) async {
    await open(tester);
    for (final line in ['Yesterday', 'Today', 'New']) {
      expect(
        find.descendant(of: messages, matching: find.text(line)),
        findsOneWidget,
      );
    }
    // Two messages each within 5 minutes, and one later.
    expect(within(messages, 'Ines Costa'), findsOneWidget);
    expect(within(messages, 'Maya Lindqvist'), findsNWidgets(2));
    expect(
      tester.getTopLeft(within(messages, 'New')).dy,
      lessThan(tester.getTopLeft(within(messages, 'much clearer')).dy),
    );
  });

  testWidgets('sends a message and gets an answer', (tester) async {
    await open(tester);
    await send(tester, 'No reason. Go ahead.');
    expect(field(tester, 'Message Website relaunch').controller.text, isEmpty);
    expect(within(messages, 'No reason. Go ahead.  Sending…'), findsOneWidget);
    expect(within(messages, 'New'), findsNothing);

    await wait(tester, 700);
    expect(within(messages, 'Sending…'), findsNothing);
    expect(find.text('Maya is writing…'), findsOneWidget);

    await wait(tester, 2200);
    expect(within(messages, '14:00 it is'), findsOneWidget);
    expect(find.text('Maya is writing…'), findsNothing);
  });

  testWidgets('sends a message again that did not arrive', (tester) async {
    await open(tester);
    expect(find.textContaining('Not sent · '), findsOneWidget);
    await press(tester, button('Try again'));
    expect(within(messages, 'before noon?  Sending…'), findsOneWidget);
    await wait(tester, 700);
    expect(within(messages, 'before noon?'), findsOneWidget);
    expect(find.textContaining('Not sent'), findsNothing);
  });

  testWidgets('deletes a message that did not arrive', (tester) async {
    await open(tester);
    await press(tester, button('Delete'));
    expect(within(messages, 'before noon?'), findsNothing);
    expect(find.textContaining('Not sent'), findsNothing);
  });

  testWidgets('writes an answer word by word, and can be stopped', (
    tester,
  ) async {
    await open(tester);
    await press(tester, conversation('Assistant'));
    expect(within(messages, 'Writing…'), findsOneWidget);
    expect(within(messages, 'voucher'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Stop'));
    await wait(tester, 10000);
    expect(within(messages, 'You stopped this answer.'), findsOneWidget);
    expect(within(messages, 'voucher'), findsNothing);

    await press(tester, button('Continue'));
    for (var word = 0; word < 60; word++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
    expect(within(messages, 'voucher'), findsWidgets);
    expect(within(messages, 'Writing…'), findsNothing);
    expect(find.bySemanticsLabel('Send'), findsOneWidget);
    // The end stayed in view while the answer grew.
    expect(positionOf(tester, messages).extentAfter, 0);
  });

  testWidgets('replies in a thread beside the messages', (tester) async {
    await open(tester);
    await press(tester, find.text('3 replies'));
    expect(find.text('Thread'), findsOneWidget);
    expect(within(replies, 'size table is cut off'), findsOneWidget);
    expect(within(replies, 'Which phone is it?'), findsOneWidget);

    await send(
      tester,
      'It looks right on mine now.',
      to: 'Reply',
      button: 'Send reply',
    );
    expect(within(replies, 'It looks right on mine now.'), findsOneWidget);
    expect(within(messages, 'It looks right on mine now.'), findsNothing);

    await press(tester, iconButton('Close thread'));
    expect(find.text('Thread'), findsNothing);
    expect(find.text('4 replies'), findsOneWidget);
  });

  testWidgets('shows one pane at a time on a phone', (tester) async {
    await open(tester, size: _phone);
    expect(composer('Message Website relaunch'), findsOneWidget);
    expect(find.text('Messages'), findsNothing);

    await press(tester, find.text('3 replies'));
    expect(composer('Reply'), findsOneWidget);
    expect(composer('Message Website relaunch'), findsNothing);

    // The back button of the phone goes the same way as the one on screen.
    await tester.binding.handlePopRoute();
    await wait(tester, 100);
    expect(composer('Message Website relaunch'), findsOneWidget);

    await press(tester, iconButton('Back to conversations'));
    expect(find.text('Messages'), findsOneWidget);
    expect(find.byType(RefractionComposer), findsNothing);

    await press(tester, conversation('Jonas Weber'));
    expect(composer('Message Jonas Weber'), findsOneWidget);
    expect(find.text('Messages'), findsNothing);
    // Nothing opened the keyboard.
    expect(field(tester, 'Message Jonas Weber').focusNode.hasFocus, isFalse);
  });

  testWidgets('counts what comes in while a phone shows the list as unread', (
    tester,
  ) async {
    await open(tester, size: _phone);
    await send(tester, 'No reason. Go ahead.');
    await press(tester, iconButton('Back to conversations'));
    await wait(tester, 700);
    await wait(tester, 2200);
    expect(find.bySemanticsLabel(RegExp('1 new message')), findsOneWidget);

    await press(tester, conversation('Website relaunch'));
    expect(within(messages, 'New'), findsOneWidget);
    await press(tester, iconButton('Back to conversations'));
    expect(find.bySemanticsLabel(RegExp('1 new message')), findsNothing);
  });

  testWidgets('starts a conversation with words that can still change', (
    tester,
  ) async {
    await open(tester);
    await press(tester, iconButton('New conversation'));
    await press(tester, conversation('Leila Haddad'));
    expect(find.text('Say hello to Leila'), findsOneWidget);

    await press(tester, button('Can you help me with something?'));
    final written = field(tester, 'Message Leila Haddad');
    expect(written.controller.text, 'Can you help me with something?');
    expect(written.focusNode.hasFocus, isTrue);
    expect(find.text('Say hello to Leila'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Send'));
    await wait(tester, 100);
    expect(find.text('Say hello to Leila'), findsNothing);
    expect(within(messages, 'Can you help me'), findsOneWidget);
    await wait(tester, 700);
  });

  testWidgets('keeps what was typed for each conversation', (tester) async {
    await open(tester);
    await tester.enterText(
      fieldOf(composer('Message Website relaunch')),
      'One thing about the',
    );
    await press(tester, conversation('Jonas Weber'));
    expect(field(tester, 'Message Jonas Weber').controller.text, isEmpty);
    expect(find.text('Draft: One thing about the'), findsOneWidget);

    await press(tester, conversation('Website relaunch'));
    expect(
      field(tester, 'Message Website relaunch').controller.text,
      'One thing about the',
    );
  });

  testWidgets('finds a conversation by name', (tester) async {
    await open(tester);
    final search = find.descendant(
      of: find.byType(RefractionSearchBar),
      matching: find.byType(EditableText),
    );
    await tester.enterText(search, 'jonas');
    await wait(tester, 400);
    expect(conversation('Support rota'), findsOneWidget);
    expect(conversation('Maya Lindqvist'), findsNothing);

    await tester.enterText(search, 'invoce');
    await wait(tester, 400);
    expect(find.text('No conversation matches “invoce”'), findsOneWidget);

    await press(tester, button('Clear search'));
    expect(conversation('Maya Lindqvist'), findsOneWidget);
    expect(tester.widget<EditableText>(search).controller.text, isEmpty);
  });

  testWidgets('loads again after an error', (tester) async {
    await open(tester, state: ConversationLayoutState.error);
    expect(find.text('The messages did not load'), findsOneWidget);
    expect(find.byType(CustomScrollView), findsNothing);

    await press(tester, button('Try again'));
    expect(find.text('The messages did not load'), findsNothing);
    await wait(tester, 900);
    expect(within(messages, 'much clearer'), findsOneWidget);
  });

  testWidgets('does not move somebody who reads further up', (tester) async {
    await open(tester, size: _phone);
    await send(tester, 'No reason. Go ahead.');
    final position = positionOf(tester, messages);
    expect(position.extentAfter, 0);

    await tester.drag(messages, const Offset(0, 300));
    await wait(tester, 100);
    final before = position.pixels;
    expect(position.extentAfter, greaterThan(200));
    expect(find.text('Jump to latest'), findsOneWidget);

    await wait(tester, 700);
    await wait(tester, 2200);
    expect(position.pixels, before);
    expect(find.text('1 new message'), findsOneWidget);
    expect(within(messages, 'New'), findsOneWidget);

    await press(tester, find.text('1 new message'));
    await wait(tester, 1000);
    expect(position.extentAfter, lessThan(32));
  });

  testWidgets('keeps the title, the end and the composer in view over an open '
      'keyboard', (tester) async {
    await open(tester, size: _phone);
    await send(tester, 'No reason. Go ahead.');
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    await wait(tester, 100);

    expect(tester.takeException(), isNull);
    expect(tester.getTopLeft(find.byType(RefractionPaneHeader)).dy, 0);
    expect(
      tester.getBottomLeft(find.byType(RefractionComposer)).dy,
      inInclusiveRange(844 - 336 - 32, 844 - 336),
    );
    expect(positionOf(tester, messages).extentAfter, 0);
  });

  testWidgets('opens what to do with a message after a long press', (
    tester,
  ) async {
    final copied = <String>[];
    await open(tester, size: _phone, onCopy: copied.add);
    final message = within(messages, 'The photos for the front page');
    await tester.ensureVisible(message);
    await tester.pump();
    await tester.longPress(message);
    await wait(tester, 400);
    expect(find.text('Message from Tomas'), findsOneWidget);

    await press(tester, conversation('Copy text'));
    expect(find.text('Message from Tomas'), findsNothing);
    expect(copied, ['The photos for the front page are coming at 11.']);
    expect(find.text('Message copied'), findsOneWidget);
    await wait(tester, 2500);
    expect(find.text('Message copied'), findsNothing);
  });

  testWidgets('works with a mouse and a keyboard', (tester) async {
    await open(tester);
    // The buttons show over the message that the mouse is on.
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(within(messages, 'coming at 11')));
    await wait(tester, 100);
    await tester.tap(
      iconButton('Reply in thread').hitTestable(),
      kind: PointerDeviceKind.mouse,
    );
    await wait(tester, 100);
    expect(find.text('No replies yet'), findsOneWidget);
    expect(field(tester, 'Reply').focusNode.hasFocus, isTrue);

    await tester.enterText(fieldOf(composer('Reply')), 'Thank you.');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await wait(tester, 100);
    expect(within(replies, 'Thank you.  Sending…'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await wait(tester, 700);
    expect(find.text('Thread'), findsNothing);
    expect(
      field(tester, 'Message Website relaunch').focusNode.hasFocus,
      isTrue,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/emoji_types.dart';
import '../internal/selectable_words.dart';
import '../internal/chat_composer.dart';
import '../internal/chat_look.dart';
import '../internal/chat_message.dart';
import '../internal/focus_ring.dart';
import '../internal/name_text.dart';
import '../internal/nav_look.dart';
import '../internal/pressable.dart';
import '../internal/shown_on_hover.dart';
import '../internal/time_text.dart';
import '../internal/words_and_control.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import 'button.dart';
import 'chat_bubble.dart';
import 'composer.dart';
import 'conversation_store.dart';
import 'icon_button.dart';
import 'nav_item.dart';
import 'segmented_control.dart';
import '../internal/line_icons.dart';

export 'conversation_store.dart';

/// What the `/` of a [RefractionChat]'s field offers.
@immutable
class RefractionSlashCommand {
  const RefractionSlashCommand({
    required this.id,
    required this.label,
    this.description,
    this.icon,
    this.insertText,
  });

  final String id;

  /// Its name in the list. Typing part of it finds the command.
  final String label;

  /// What it does, in a few words.
  final String? description;
  final Widget? icon;

  /// The text it puts in the field. Without it the command runs:
  /// [RefractionChat.onSlashCommand] is called.
  final String? insertText;
}

/// Somebody that the `@` of a [RefractionChat]'s field offers.
@immutable
class RefractionChatMention {
  const RefractionChatMention({
    required this.id,
    required this.label,
    this.avatarUrl,
  });

  final String id;

  /// The name, written after the `@`.
  final String label;
  final String? avatarUrl;

  /// Finds a name among [people], for a list that is known beforehand.
  static RefractionChatMentionResolver among(
    List<RefractionChatMention> people,
  ) => (query) {
    final words = query.toLowerCase();
    return [
      for (final person in people)
        if (person.label.toLowerCase().contains(words)) person,
    ];
  };
}

/// The people whose name holds [query], best first. It may ask a server.
typedef RefractionChatMentionResolver =
    FutureOr<List<RefractionChatMention>> Function(String query);

/// Overrides the look of a [RefractionChat]. Unset fields follow the theme.
///
/// The parts that are components of their own keep their style: the face, the
/// name, the time and the reactions come from [RefractionThreadViewStyle].
///
/// ```dart
/// RefractionTheme(
///   data: RefractionThemeData.light(
///     componentStyles: [RefractionChatStyle(listWidth: 260)],
///   ),
///   child: app,
/// )
/// ```
@immutable
class RefractionChatStyle
    extends RefractionComponentStyle<RefractionChatStyle> {
  /// Behind the messages and the composer.
  final Color? background;
  final Color? foreground;

  /// The outline, and the lines between the columns.
  final Color? borderColor;
  final double? borderWidth;
  final BorderRadius? borderRadius;
  final Color? focusRingColor;

  /// The time a change of color takes.
  final Duration? duration;

  /// The height of the bar above the messages.
  final double? headerHeight;

  /// The name of the conversation, and of the open thread.
  final TextStyle? titleStyle;

  /// Behind the list of conversations.
  final Color? listBackground;
  final double? listWidth;

  /// Behind the open thread.
  final Color? threadBackground;
  final double? threadWidth;

  /// The bubble of the reader's own messages.
  final RefractionChatBubbleStyle? bubble;

  /// The text of the messages.
  final TextStyle? textStyle;

  /// The corners of pictures and files.
  final BorderRadius? mediaBorderRadius;

  /// The dots while an answer is on its way.
  final Color? typingColor;

  /// Behind the buttons over a message.
  final Color? actionBackground;
  final Color? actionForeground;
  final Color? actionHoverForeground;
  final Color? actionHoverBackground;

  /// Behind the message that this one answers.
  final Color? quoteBackground;
  final Color? quoteHoverBackground;
  final Color? quoteForeground;

  /// The line at the start of it.
  final Color? quoteBorderColor;
  final BorderRadius? quoteBorderRadius;

  /// The number of replies.
  final Color? linkColor;

  /// The words where there are no messages.
  final Color? emptyColor;
  final Color? errorColor;
  final Color? errorBackground;

  /// The field to write in, with its buttons and its files.
  final RefractionComposerStyle? composer;

  const RefractionChatStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.focusRingColor,
    this.duration,
    this.headerHeight,
    this.titleStyle,
    this.listBackground,
    this.listWidth,
    this.threadBackground,
    this.threadWidth,
    this.bubble,
    this.textStyle,
    this.mediaBorderRadius,
    this.typingColor,
    this.actionBackground,
    this.actionForeground,
    this.actionHoverForeground,
    this.actionHoverBackground,
    this.quoteBackground,
    this.quoteHoverBackground,
    this.quoteForeground,
    this.quoteBorderColor,
    this.quoteBorderRadius,
    this.linkColor,
    this.emptyColor,
    this.errorColor,
    this.errorBackground,
    this.composer,
  });

  @override
  RefractionChatStyle merge(RefractionChatStyle? other) {
    if (other == null) return this;
    return RefractionChatStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
      headerHeight: headerHeight ?? other.headerHeight,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      listBackground: listBackground ?? other.listBackground,
      listWidth: listWidth ?? other.listWidth,
      threadBackground: threadBackground ?? other.threadBackground,
      threadWidth: threadWidth ?? other.threadWidth,
      bubble: bubble?.merge(other.bubble) ?? other.bubble,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      mediaBorderRadius: mediaBorderRadius ?? other.mediaBorderRadius,
      typingColor: typingColor ?? other.typingColor,
      actionBackground: actionBackground ?? other.actionBackground,
      actionForeground: actionForeground ?? other.actionForeground,
      actionHoverForeground:
          actionHoverForeground ?? other.actionHoverForeground,
      actionHoverBackground:
          actionHoverBackground ?? other.actionHoverBackground,
      quoteBackground: quoteBackground ?? other.quoteBackground,
      quoteHoverBackground: quoteHoverBackground ?? other.quoteHoverBackground,
      quoteForeground: quoteForeground ?? other.quoteForeground,
      quoteBorderColor: quoteBorderColor ?? other.quoteBorderColor,
      quoteBorderRadius: quoteBorderRadius ?? other.quoteBorderRadius,
      linkColor: linkColor ?? other.linkColor,
      emptyColor: emptyColor ?? other.emptyColor,
      errorColor: errorColor ?? other.errorColor,
      errorBackground: errorBackground ?? other.errorBackground,
      composer: composer?.merge(other.composer) ?? other.composer,
    );
  }
}

/// A whole chat with an assistant: the conversations, the messages with their
/// threads and reactions, and a field that writes markdown.
///
/// A [RefractionConversationController] holds what was said and sends new
/// messages through a [RefractionChatTransport]. The widget fills the place it
/// is given; in a narrow one an open thread covers the messages.
///
/// ```dart
/// final conversation = RefractionConversationController(
///   transport: MyTransport(),
/// );
///
/// SizedBox(
///   height: 600,
///   child: RefractionChat(conversation: conversation),
/// )
/// ```
class RefractionChat extends StatelessWidget {
  const RefractionChat({
    super.key,
    required this.conversation,
    this.showConversationList = true,
    this.showModeToggle = true,
    this.placeholder = 'Send a message…',
    this.currentUserId,
    this.emptyState,
    this.slashCommands = const [],
    this.mentions,
    this.onSlashCommand,
    this.composerToolbar = true,
    this.onAttachRequested,
    this.onAttachmentTap,
    this.onTapLink,
    this.emojiArtwork = false,
    this.emojiRenderer,
    this.style,
  });

  /// What was said, and how new messages are sent. Whoever makes it disposes
  /// of it.
  final RefractionConversationController conversation;

  /// Whether the conversations stand beside the messages.
  final bool showConversationList;

  /// Whether the reader can choose how answers in a thread are shown.
  final bool showModeToggle;

  /// What the field says while it is empty.
  final String placeholder;

  /// Whose messages stand at the end, as bubbles, and can be edited and
  /// deleted. Without it those with the role of a user.
  final String? currentUserId;

  /// In place of the words where there are no messages.
  final Widget? emptyState;

  /// What `/` offers.
  final List<RefractionSlashCommand> slashCommands;

  /// Finds the people that `@` offers. [RefractionChatMention.among] searches a
  /// list.
  final RefractionChatMentionResolver? mentions;

  /// Called with a command that puts no text in the field.
  final ValueChanged<RefractionSlashCommand>? onSlashCommand;

  /// Whether the field has buttons for bold, lists and the like.
  final bool composerToolbar;

  /// Lets the reader pick files, and returns them. Without it no button for
  /// files shows.
  final Future<List<RefractionChatAttachment>> Function()? onAttachRequested;

  /// Called with a picture or a file that was pressed. Without it a web page
  /// opens it in a new tab.
  final RefractionChatAttachmentTap? onAttachmentTap;

  /// Called with a link in a message. Without it a web page follows the link.
  final void Function(String text, String? href, String title)? onTapLink;

  /// Whether the emoji in messages are drawn as pictures.
  final bool emojiArtwork;

  /// Draws the emoji of messages. Giving one turns [emojiArtwork] on.
  final EmojiRenderer? emojiRenderer;

  /// Overrides the look. Its fields win over the theme's
  /// [RefractionChatStyle].
  final RefractionChatStyle? style;

  /// Where a thread no longer fits beside the messages.
  static const double _narrow = 768;

  @override
  Widget build(BuildContext context) {
    final look = ChatLook.of(context, style);
    return ClipRRect(
      borderRadius: look.borderRadius,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.fromBorderSide(look.line),
          borderRadius: look.borderRadius,
        ),
        child: ColoredBox(
          color: look.background,
          child: DefaultTextStyle.merge(
            style: look.textStyle,
            child: ListenableBuilder(
              listenable: conversation,
              builder: (context, _) => LayoutBuilder(
                builder: (context, box) => _columns(look, box.maxWidth),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _columns(ChatLook look, double width) {
    final narrow = width < _narrow;
    final rootId = conversation.openThreadRootId;
    final thread = rootId == null
        ? null
        : _ThreadPanel(
            key: ValueKey(rootId),
            look: look,
            chat: this,
            rootId: rootId,
          );
    final covered = narrow && thread != null;
    return Stack(
      children: [
        PositionedDirectional(
          top: 0,
          bottom: 0,
          start: 0,
          end: thread == null || narrow ? 0 : look.threadWidth,
          child: ExcludeFocus(
            excluding: covered,
            child: ExcludeSemantics(
              excluding: covered,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showConversationList)
                    SizedBox(
                      // Never so wide that nothing is left for the messages.
                      width: math.min(look.listWidth, width * 0.4),
                      child: _ConversationList(look: look, chat: this),
                    ),
                  Expanded(
                    child: _Main(look: look, chat: this),
                  ),
                ],
              ),
            ),
          ),
        ),
        // The same place in the tree when it covers the messages, so that a
        // reply that is being written stays when a phone is turned.
        if (thread != null)
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: 0,
            width: narrow ? width : look.threadWidth,
            child: thread,
          ),
      ],
    );
  }
}

/// The conversations, the newest first, and a button for a new one.
class _ConversationList extends StatelessWidget {
  const _ConversationList({required this.look, required this.chat});

  final ChatLook look;
  final RefractionChat chat;

  @override
  Widget build(BuildContext context) {
    final conversation = chat.conversation;
    final nav = NavLook.of(
      context,
      surface: RefractionNavStyle(
        foreground: ColorMath.readableOn(look.theme.colors.mutedForeground, [
          look.listBackground,
        ]),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Conversations',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: look.listBackground,
          border: BorderDirectional(end: look.line),
        ),
        child: ListView(
          primary: false,
          padding: const EdgeInsets.all(8),
          children: [
            RefractionButton(
              onPressed: () => conversation.newConversation(),
              child: const Text('+ New chat'),
            ),
            const SizedBox(height: 6),
            for (final entry in conversation.conversations)
              Padding(
                key: ValueKey(entry.id),
                padding: const EdgeInsets.only(bottom: 2),
                child: _ConversationEntry(
                  look: look,
                  nav: nav,
                  entry: entry,
                  selected: entry.id == conversation.activeConversationId,
                  onPressed: () => conversation.selectConversation(entry.id),
                  onDelete: () => conversation.deleteConversation(entry.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ConversationEntry extends StatefulWidget {
  const _ConversationEntry({
    required this.look,
    required this.nav,
    required this.entry,
    required this.selected,
    required this.onPressed,
    required this.onDelete,
  });

  final ChatLook look;
  final NavLook nav;
  final RefractionConversationEntry entry;
  final bool selected;
  final VoidCallback onPressed;
  final VoidCallback onDelete;

  @override
  State<_ConversationEntry> createState() => _ConversationEntryState();
}

class _ConversationEntryState extends State<_ConversationEntry> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final time = formatRelativeTime(entry.updatedAt);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          NavEntry(
            look: widget.nav,
            selected: widget.selected,
            onPressed: widget.onPressed,
            label: '${entry.title}, $time',
            builder: (context, text, fill) => Container(
              width: double.infinity,
              padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 36, 6),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: widget.nav.borderRadius,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  NameText(entry.title, style: text),
                  Text(
                    time,
                    style: widget.look.caption.copyWith(
                      color: text.color,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            end: 6,
            child: ShownOnHover(
              shown: _hovered,
              duration: widget.look.style?.duration,
              child: RefractionIconButton(
                icon: const RefractionIcon(RefractionIcons.close),
                iconSize: 14,
                size: RefractionIconButtonSize.xs,
                minTapTarget: 28,
                label: 'Delete ${entry.title}',
                onPressed: widget.onDelete,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The bar over a column.
class _Header extends StatelessWidget {
  const _Header({required this.look, required this.title, this.action});

  final ChatLook look;
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final name = Semantics(
      header: true,
      child: NameText(title, style: look.titleStyle),
    );
    return Container(
      constraints: BoxConstraints(minHeight: look.headerHeight),
      padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
      decoration: BoxDecoration(border: Border(bottom: look.line)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (action case final action?)
            // The action goes below where the title would have no room.
            WordsAndControl(
              wordsMinWidth: 64,
              gap: 8,
              belowGap: 4,
              belowAtEnd: true,
              words: name,
              control: action,
            )
          else
            name,
        ],
      ),
    );
  }
}

/// The open conversation.
class _Main extends StatelessWidget {
  const _Main({required this.look, required this.chat});

  final ChatLook look;
  final RefractionChat chat;

  @override
  Widget build(BuildContext context) {
    final conversation = chat.conversation;
    final messages = conversation.mainTimeline;
    final inline = conversation.threadingMode == RefractionThreadingMode.inline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          look: look,
          title: conversation.activeConversation?.title ?? 'Chat',
          action: chat.showModeToggle
              ? RefractionSegmentedControl<RefractionThreadingMode>(
                  size: RefractionSegmentedControlSize.sm,
                  semanticLabel: 'Threading mode',
                  value: conversation.threadingMode,
                  onChanged: conversation.setThreadingMode,
                  items: const [
                    RefractionSegmentedControlItem(
                      value: RefractionThreadingMode.inline,
                      label: 'Inline',
                    ),
                    RefractionSegmentedControlItem(
                      value: RefractionThreadingMode.panel,
                      label: 'Threads',
                    ),
                  ],
                )
              : null,
        ),
        Expanded(
          child: messages.isEmpty
              ? _empty()
              : _MessageList(
                  // Another conversation starts at its own last message.
                  key: ValueKey(conversation.activeConversationId),
                  messages: messages,
                  itemBuilder: (message) => ChatMessageView(
                    look: look,
                    chat: chat,
                    message: message,
                    showReplies: true,
                    quoted: inline && message.parentId != null
                        ? conversation.findMessage(
                            message.replyToId ?? message.parentId!,
                          )
                        : null,
                  ),
                ),
        ),
        ChatComposer(
          chat: chat,
          placeholder: chat.placeholder,
          onSend: (text, files) =>
              unawaited(conversation.sendMessage(text, attachments: files)),
        ),
      ],
    );
  }

  Widget _empty() => Center(
    child:
        chat.emptyState ??
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No messages yet. Say hello 👋',
            textAlign: TextAlign.center,
            style: look.textStyle.copyWith(color: look.empty),
          ),
        ),
  );
}

/// The messages from the first to the last, kept at the last one while it
/// grows. A few stand at the top.
class _MessageList extends StatelessWidget {
  const _MessageList({
    super.key,
    required this.messages,
    required this.itemBuilder,
  });

  final List<RefractionChatMessage> messages;
  final Widget Function(RefractionChatMessage message) itemBuilder;

  @override
  Widget build(BuildContext context) => SelectableWords(
    child: Align(
      alignment: Alignment.topCenter,
      child: ListView.builder(
        reverse: true,
        shrinkWrap: true,
        primary: false,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        itemCount: messages.length,
        findChildIndexCallback: (key) {
          final index = messages.indexWhere(
            (message) => ValueKey(message.id) == key,
          );
          return index < 0 ? null : messages.length - 1 - index;
        },
        itemBuilder: (context, index) {
          final message = messages[messages.length - 1 - index];
          return Padding(
            key: ValueKey(message.id),
            padding: EdgeInsets.only(bottom: index == 0 ? 0 : 2),
            child: itemBuilder(message),
          );
        },
      ),
    ),
  );
}

/// A message with its answers, and a field to answer it.
class _ThreadPanel extends StatelessWidget {
  const _ThreadPanel({
    super.key,
    required this.look,
    required this.chat,
    required this.rootId,
  });

  final ChatLook look;
  final RefractionChat chat;
  final String rootId;

  @override
  Widget build(BuildContext context) {
    final conversation = chat.conversation;
    final replies = conversation.replyCount(rootId);
    // An answer to an answer names whom it is for.
    final targetId = conversation.replyTarget;
    final target = targetId == null || targetId == rootId
        ? null
        : conversation.findMessage(targetId);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Thread',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: look.threadBackground,
          border: BorderDirectional(start: look.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              look: look,
              title: replies == 0
                  ? 'Thread'
                  : 'Thread · ${repliesText(replies)}',
              action: RefractionIconButton(
                icon: const RefractionIcon(RefractionIcons.close),
                size: RefractionIconButtonSize.sm,
                minTapTarget: 32,
                label: 'Close thread',
                onPressed: conversation.closeThread,
              ),
            ),
            Expanded(
              child: _MessageList(
                messages: conversation.threadMessages(rootId),
                itemBuilder: (message) =>
                    ChatMessageView(look: look, chat: chat, message: message),
              ),
            ),
            if (target != null) _targetLine(target),
            ChatComposer(
              chat: chat,
              placeholder: 'Reply…',
              autofocus: true,
              onSend: (text, files) => unawaited(
                conversation.sendMessage(
                  text,
                  replyTo: conversation.replyTarget ?? rootId,
                  attachments: files,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _targetLine(RefractionChatMessage target) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 6),
    decoration: BoxDecoration(border: Border(top: look.line)),
    child: Row(
      spacing: 8,
      children: [
        Expanded(
          child: Text(
            'Replying to ${target.author.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: look.caption.copyWith(color: look.actionForeground),
          ),
        ),
        Flexible(
          child: Pressable(
            onPressed: () => chat.conversation.openThread(rootId),
            builder: (context, hovered, focused) => Container(
              foregroundDecoration: focusRing(
                shown: focused,
                color: look.ringColor,
                width: look.theme.focusRingWidth,
                borderRadius: BorderRadius.circular(look.theme.radiusSm),
              ),
              child: Text(
                'Reply to thread instead',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: look.caption.copyWith(
                  color: look.link,
                  fontWeight: FontWeight.w500,
                  decoration: hovered ? TextDecoration.underline : null,
                  decorationColor: look.link,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

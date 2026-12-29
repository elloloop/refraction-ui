import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../components/avatar.dart';
import '../components/button.dart';
import '../components/chat.dart';
import '../components/chat_bubble.dart';
import '../components/conversation.dart';
import '../components/markdown_renderer.dart';
import '../components/reaction_bar.dart';
import '../components/textarea.dart';
import '../theme/refraction_component_style.dart';
import 'anchored_panel.dart';
import 'chat_look.dart';
import 'focus_ring.dart';
import 'menu_look.dart';
import 'message_bubble.dart';
import 'name_text.dart';
import 'pressable.dart';
import 'quote_text.dart';
import 'selectable_words.dart';
import 'shown_on_hover.dart';
import 'time_text.dart';
import 'typing_dots.dart';
import 'line_icons.dart';

/// One message of a [RefractionChat]. An answer has a face and the whole width;
/// one of the reader's own is a bubble at the other side.
class ChatMessageView extends StatefulWidget {
  const ChatMessageView({
    super.key,
    required this.look,
    required this.chat,
    required this.message,
    this.quoted,
    this.showReplies = false,
  });

  final ChatLook look;
  final RefractionChat chat;
  final RefractionChatMessage message;

  /// The message it answers, where that stands apart from it.
  final RefractionChatMessage? quoted;

  /// Whether the number of answers shows, which opens them.
  final bool showReplies;

  @override
  State<ChatMessageView> createState() => _ChatMessageViewState();
}

class _ChatMessageViewState extends State<ChatMessageView>
    with AutomaticKeepAliveClientMixin {
  static const double _avatarSize = 36;

  /// The height of the first line, and how much of that lies above the name.
  static const double _lineHeight = 26;
  static const double _lineRoom = 3;

  final _mouse = RendererBinding.instance.mouseTracker;
  bool _hovered = false;
  bool _editing = false;

  RefractionConversationController get _conversation =>
      widget.chat.conversation;

  bool get _own => switch (widget.chat.currentUserId) {
    final id? => widget.message.author.id == id,
    null => widget.message.role == RefractionMessageRole.user,
  };

  // What somebody types is not lost when the message scrolls away.
  @override
  bool get wantKeepAlive => _editing;

  void _edit(bool editing) {
    setState(() => _editing = editing);
    updateKeepAlive();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final look = widget.look;
    final theme = look.theme;
    final message = widget.message;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Message from ${message.author.name}',
        child: AnimatedContainer(
          duration: look.motionIn(context),
          curve: theme.motionCurve,
          // The first line is as high as the buttons in it, which are higher
          // than the name.
          padding: EdgeInsets.fromLTRB(
            theme.spacingMd,
            theme.spacingSm - _lineRoom,
            theme.spacingMd,
            theme.spacingSm,
          ),
          decoration: BoxDecoration(
            color: _hovered && !_own
                ? look.hoverFill
                : look.hoverFill.withValues(alpha: 0),
            borderRadius:
                look.message?.borderRadius ??
                BorderRadius.circular(theme.radiusMd),
          ),
          child: _own ? _bubble(context) : _answer(context),
        ),
      ),
    );
  }

  /// With a face, over the whole width.
  Widget _answer(BuildContext context) {
    final look = widget.look;
    final author = widget.message.author;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: look.message?.gap ?? look.theme.spacingMd,
      children: [
        // The name beside it says the same.
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: _lineRoom),
            child: RefractionAvatar(
              imageUrl: author.avatarUrl,
              fallbackText: author.name.characters.take(1).toString(),
              size: look.message?.avatar?.size ?? _avatarSize,
              style: look.message?.avatar,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _header(context),
              ..._content(context, _body(context, null)),
            ],
          ),
        ),
      ],
    );
  }

  /// The reader's own, as wide as its text and at most four fifths.
  Widget _bubble(BuildContext context) {
    final bubble = widget.look.bubbleIn(context);
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          _header(context),
          const SizedBox(height: 4 - _lineRoom),
          ConstrainedBox(
            // The field of an edit takes all of it.
            constraints: BoxConstraints(maxWidth: box.maxWidth * 0.8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: _content(
                context,
                Container(
                  padding: bubble.padding,
                  decoration: bubble.decoration,
                  child: _body(context, bubble),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The name, the time, and what can be done with the message.
  Widget _header(BuildContext context) {
    final look = widget.look;
    final message = widget.message;
    final time = formatTimeOf(message.timestamp, use24Hour: false);
    final words = [
      // Gives way, so that the time stays beside it.
      Flexible(
        child: NameText(
          message.author.name,
          style: look.textStyle
              .copyWith(fontWeight: FontWeight.w600)
              .merge(look.message?.nameStyle),
        ),
      ),
      Text(time, style: look.quiet),
      if (message.edited) Text('(edited)', style: look.quiet),
    ];
    final byline = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: look.theme.spacingSm,
      children: _own ? words.reversed.toList() : words,
    );
    return ListenableBuilder(
      listenable: _mouse,
      builder: (context, _) {
        // Over the end of the line, so that nothing moves when they come. For a
        // finger they always show, and stand in the line.
        final floats = _mouse.mouseIsConnected;
        final actions = _MessageActions(
          look: look,
          conversation: _conversation,
          message: message,
          shown: _hovered,
          floats: floats,
          onEdit: _own ? () => _edit(true) : null,
        );
        final line = Wrap(
          spacing: look.theme.spacingSm,
          alignment: _own ? WrapAlignment.end : WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (_own && !floats) actions,
            byline,
            if (!_own && !floats) actions,
          ],
        );
        if (!floats) return line;
        return Stack(
          alignment: AlignmentDirectional.centerStart,
          clipBehavior: Clip.none,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _lineHeight),
              child: Align(
                alignment: _own
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: line,
              ),
            ),
            // At the side the message is not.
            PositionedDirectional(
              top: 0,
              start: _own ? 0 : null,
              end: _own ? null : 0,
              child: actions,
            ),
          ],
        );
      },
    );
  }

  List<Widget> _content(BuildContext context, Widget body) {
    final look = widget.look;
    final message = widget.message;
    final quoted = widget.quoted;
    final replies = widget.showReplies
        ? _conversation.replyCount(message.id)
        : 0;
    return [
      if (quoted != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: _Quote(
            look: look,
            message: quoted,
            onPressed: () =>
                _conversation.openThread(_conversation.rootIdOf(quoted.id)),
          ),
        ),
      if (_editing)
        _EditField(
          message: message,
          onSave: (text) => _conversation.editMessage(message.id, text),
          onDone: () => _edit(false),
        )
      else
        body,
      if (message.status == RefractionMessageStatus.error)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Semantics(
            liveRegion: true,
            child: Text(
              message.error ?? 'Failed to send.',
              style: look.caption.copyWith(color: look.error),
            ),
          ),
        ),
      if (message.reactions.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: _reactions(context),
        ),
      if (replies > 0)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: _RepliesLink(
            look: look,
            count: replies,
            onPressed: () => _conversation.openThread(message.id),
          ),
        ),
    ];
  }

  Widget _body(BuildContext context, BubbleLook? bubble) {
    final look = widget.look;
    final message = widget.message;
    if (message.status == RefractionMessageStatus.streaming &&
        message.content.isEmpty) {
      return Semantics(
        liveRegion: true,
        label: 'Assistant is typing',
        child: SizedBox(
          height: 24,
          child: Center(widthFactor: 1, child: TypingDots(color: look.typing)),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message.content.isNotEmpty)
          RefractionMarkdownRenderer(
            content: message.content,
            size: RefractionMarkdownRendererSize.sm,
            lineBreaks: true,
            onTapLink: widget.chat.onTapLink,
            emojiArtwork: widget.chat.emojiArtwork,
            emojiRenderer: widget.chat.emojiRenderer,
            style: look.markdownStyle(bubble),
          ),
        for (final attachment in message.attachments)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: RefractionChatAttachmentView(
              attachment: attachment,
              onTap: widget.chat.onAttachmentTap,
              style: look.attachmentStyle,
            ),
          ),
      ],
    );
  }

  Widget _reactions(BuildContext context) {
    final look = widget.look;
    // Small here, unless the brand says otherwise.
    final small = RefractionReactionBarStyle(
      height: 24,
      iconSize: look.caption.fontSize,
    );
    final themed = RefractionComponentStyle.resolve(
      context,
      look.message?.reactions,
    );
    return RefractionReactionBar(
      reactions: [
        for (final reaction in widget.message.reactions)
          RefractionReaction(
            id: reaction.emoji,
            icon: Text(reaction.emoji),
            count: reaction.count,
            userReacted: reaction.userReacted,
          ),
      ],
      onToggle: (emoji) => _conversation.react(widget.message.id, emoji),
      style: themed?.merge(small) ?? small,
    );
  }
}

/// Reply, React, Edit and Delete.
class _MessageActions extends StatefulWidget {
  const _MessageActions({
    required this.look,
    required this.conversation,
    required this.message,
    required this.shown,
    required this.floats,
    required this.onEdit,
  });

  final ChatLook look;
  final RefractionConversationController conversation;
  final RefractionChatMessage message;

  /// Whether the pointer is over the message.
  final bool shown;

  /// Whether they lie over the message, in a box of their own.
  final bool floats;

  /// Only the reader's own messages can be edited and deleted.
  final VoidCallback? onEdit;

  @override
  State<_MessageActions> createState() => _MessageActionsState();
}

class _MessageActionsState extends State<_MessageActions> {
  static const _emojis = ['👍', '❤️', '😂', '🎉', '👀', '🙏'];
  static const double _cell = 32;

  final _panel = OverlayPortalController();
  final _around = FocusNode(
    debugLabel: 'React',
    canRequestFocus: false,
    skipTraversal: true,
  );

  bool get _picking => _panel.isShowing;

  @override
  void dispose() {
    _around.dispose();
    super.dispose();
  }

  void _toggle() => _picking ? _close() : setState(_panel.show);

  void _close() {
    if (!_picking) return;
    // The emoji that had the focus goes, so the focus goes back to React.
    if (_around.hasFocus) {
      _around.traversalDescendants.firstOrNull?.requestFocus();
    }
    setState(_panel.hide);
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final radius = BorderRadius.circular(look.theme.buttonRadius);
    Widget action(
      String label,
      VoidCallback onPressed, {
      bool destructive = false,
    }) => RefractionButton(
      variant: RefractionButtonVariant.ghost,
      size: RefractionButtonSize.xs,
      onPressed: onPressed,
      style: look.actionStyle(destructive: destructive),
      child: Text(label),
    );

    final buttons = Wrap(
      children: [
        // Answers this very message, in the thread it belongs to.
        action('Reply', () => widget.conversation.replyTo(widget.message.id)),
        Focus(
          focusNode: _around,
          onKeyEvent: _onKey,
          onFocusChange: (focused) {
            if (!focused) _close();
          },
          child: TapRegion(
            groupId: this,
            onTapOutside: (_) => _close(),
            child: AnchoredPanel(
              controller: _panel,
              maxHeight: 60,
              width: _panelWidth(context),
              panelBuilder: _emojiPanel,
              child: MergeSemantics(
                child: Semantics(
                  expanded: _picking,
                  child: action('React', _toggle),
                ),
              ),
            ),
          ),
        ),
        if (widget.onEdit case final onEdit?) ...[
          action('Edit', onEdit),
          action(
            'Delete',
            () => widget.conversation.deleteMessage(widget.message.id),
            destructive: true,
          ),
        ],
      ],
    );
    // What the buttons say is not part of the words that are selected.
    return UnselectableWords(
      child: ShownOnHover(
        shown: widget.shown || _picking,
        duration: look.style?.duration,
        child: widget.floats
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: look.actionBackground,
                  borderRadius: radius,
                  border: Border.fromBorderSide(look.line),
                ),
                position: DecorationPosition.background,
                child: Padding(
                  padding: EdgeInsets.all(look.line.width),
                  child: buttons,
                ),
              )
            : buttons,
      ),
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_picking ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    _close();
    return KeyEventResult.handled;
  }

  double _panelWidth(BuildContext context) {
    final menu = MenuLook.of(context);
    return _emojis.length * _cell +
        menu.padding.horizontal +
        menu.borderWidth * 2;
  }

  Widget _emojiPanel(BuildContext context) {
    final menu = MenuLook.of(context);
    return TapRegion(
      groupId: this,
      child: Material(
        type: MaterialType.transparency,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: 'Add a reaction',
          child: Container(
            padding: menu.padding,
            decoration: menu.surface(),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final emoji in _emojis)
                    Pressable(
                      onPressed: () {
                        widget.conversation.react(widget.message.id, emoji);
                        _close();
                      },
                      builder: (context, hovered, focused) => Container(
                        width: _cell,
                        height: _cell,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: hovered ? menu.activeBackground : null,
                          borderRadius: menu.itemBorderRadius,
                        ),
                        foregroundDecoration: focusRing(
                          shown: focused,
                          color: menu.ringColor,
                          width: menu.theme.focusRingWidth,
                          borderRadius: menu.itemBorderRadius,
                          gap: -menu.theme.focusRingWidth,
                        ),
                        child: Text(
                          emoji,
                          // token-check: allow a picture, as large as an icon
                          style: const TextStyle(fontSize: 16, height: 1.25),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The start of the message that this one answers.
class _Quote extends StatelessWidget {
  const _Quote({
    required this.look,
    required this.message,
    required this.onPressed,
  });

  final ChatLook look;
  final RefractionChatMessage message;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = look.caption.copyWith(color: look.quoteForeground);
    final corners = look.quoteRadius;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    // The line stands at the start, where the fill has no corners.
    final shape = ltr
        ? BorderRadius.only(
            topRight: corners.topRight,
            bottomRight: corners.bottomRight,
          )
        : BorderRadius.only(
            topLeft: corners.topLeft,
            bottomLeft: corners.bottomLeft,
          );
    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Container(
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: look.quoteLine, width: 2),
          ),
        ),
        foregroundDecoration: focusRing(
          shown: focused,
          color: look.ringColor,
          width: look.theme.focusRingWidth,
          borderRadius: shape,
        ),
        child: AnimatedContainer(
          duration: look.motionIn(context),
          curve: look.theme.motionCurve,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: hovered ? look.quoteHoverBackground : look.quoteBackground,
            borderRadius: shape,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              // A long name leaves the most of the line to what was said.
              Flexible(
                child: NameText(
                  message.author.name,
                  style: text.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              Flexible(
                flex: 2,
                child: Text(
                  quoteText(message.content),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How many answers a message has; a press opens them.
class _RepliesLink extends StatelessWidget {
  const _RepliesLink({
    required this.look,
    required this.count,
    required this.onPressed,
  });

  final ChatLook look;
  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    builder: (context, hovered, focused) => Container(
      foregroundDecoration: focusRing(
        shown: focused,
        color: look.ringColor,
        width: look.theme.focusRingWidth,
        borderRadius: BorderRadius.circular(look.theme.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          RefractionIcon(
            RefractionIcons.replyBubble,
            size: 14,
            color: look.link,
          ),
          Text(
            repliesText(count),
            style: look.caption.copyWith(
              color: look.link,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
              decoration: hovered ? TextDecoration.underline : null,
              decorationColor: look.link,
            ),
          ),
        ],
      ),
    ),
  );
}

/// "1 reply", "4 replies".
String repliesText(int count) => '$count ${count == 1 ? 'reply' : 'replies'}';

/// The field in place of the text of a message that is being edited.
class _EditField extends StatefulWidget {
  const _EditField({
    required this.message,
    required this.onSave,
    required this.onDone,
  });

  final RefractionChatMessage message;
  final ValueChanged<String> onSave;
  final VoidCallback onDone;

  @override
  State<_EditField> createState() => _EditFieldState();
}

class _EditFieldState extends State<_EditField> {
  late final _text = TextEditingController(text: widget.message.content);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _save() {
    final text = _text.text.trim();
    if (text.isNotEmpty && text != widget.message.content) widget.onSave(text);
    widget.onDone();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || !_focus.hasFocus) {
      return KeyEventResult.ignored;
    }
    // Enter chooses a word while one is being composed.
    if (_text.value.composing.isValid) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.escape:
        widget.onDone();
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when !HardwareKeyboard.instance.isShiftPressed:
        _save();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: MergeSemantics(
          child: Semantics(
            label: 'Edit message',
            child: RefractionTextarea(
              controller: _text,
              focusNode: _focus,
              minLines: 2,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
            ),
          ),
        ),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 8,
        children: [
          RefractionButton(
            variant: RefractionButtonVariant.ghost,
            size: RefractionButtonSize.xs,
            onPressed: widget.onDone,
            child: const Text('Cancel'),
          ),
          RefractionButton(
            size: RefractionButtonSize.xs,
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
    ],
  );
}

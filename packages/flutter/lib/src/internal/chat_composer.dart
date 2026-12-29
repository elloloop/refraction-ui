import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../components/avatar.dart';
import '../components/chat.dart';
import '../components/chat_bubble.dart';
import '../components/composer.dart';
import '../components/icon_button.dart';
import 'chat_look.dart';
import 'menu_look.dart';
import 'touch_area.dart';
import 'line_icons.dart';

/// The field at the foot of a [RefractionChat] or of its open thread: markdown
/// with a toolbar, `/` commands, `@` mentions and `:` emoji.
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.chat,
    required this.placeholder,
    required this.onSend,
    this.autofocus = false,
  });

  final RefractionChat chat;
  final String placeholder;

  /// Whether it takes the focus as soon as it shows. Not where that brings up
  /// a keyboard over what somebody came to read.
  final bool autofocus;
  final void Function(String text, List<RefractionChatAttachment> attachments)
  onSend;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

/// A way to write markdown.
enum _Format { bold, italic, code, link, quote, bullets, numbers }

class _ChatComposerState extends State<ChatComposer> {
  static const _command = 'command';
  static const _mention = 'mention';
  static const _emoji = 'emoji';
  static const _menuRows = 8;
  static const _headings = {
    _command: 'Commands',
    _mention: 'Mentions',
    _emoji: 'Emoji',
  };

  /// The room before a group of the toolbar, and where its line stands in it.
  static const double _groupRoom = 9;
  static const double _groupLine = 4;

  late RefractionComposerController _text = _controllerWith('');
  final _focus = FocusNode();

  /// The files about to be sent, by the id the composer gave each.
  final Map<String, RefractionChatAttachment> _files = {};

  /// How many names stand in the field.
  int _names = 0;

  RefractionChat get _chat => widget.chat;
  RefractionConversationController get _conversation => _chat.conversation;

  @override
  void initState() {
    super.initState();
    _conversation.addListener(_followConversation);
    _followConversation();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_touch) _focus.requestFocus();
      });
    }
  }

  bool get _touch => TouchArea.byFinger(context);

  @override
  void didUpdateWidget(ChatComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chat.conversation != _conversation) {
      oldWidget.chat.conversation.removeListener(_followConversation);
      _conversation.addListener(_followConversation);
    }
    // A sign opens a list only where there is one.
    if (_signsOf(oldWidget.chat) != _signsOf(_chat)) {
      final old = _text;
      _names = 0;
      _text = _controllerWith(old.state.value);
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    _followConversation();
  }

  @override
  void dispose() {
    _conversation.removeListener(_followConversation);
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _followConversation() {
    _text
      ..setBusy(_conversation.isBusy)
      ..setError(
        _conversation.status == RefractionConversationStatus.error
            ? _conversation.error
            : null,
      );
  }

  static (bool, bool) _signsOf(RefractionChat chat) =>
      (chat.slashCommands.isNotEmpty, chat.mentions != null);

  RefractionComposerController _controllerWith(String text) {
    final (commands, mentions) = _signsOf(widget.chat);
    final controller = RefractionComposerController(
      initialValue: text,
      triggers: [
        if (commands)
          ComposerTrigger(
            id: _command,
            symbol: '/',
            maxVisibleResults: _menuRows,
            resolve: _findCommands,
          ),
        if (mentions)
          ComposerTrigger(
            id: _mention,
            symbol: '@',
            maxVisibleResults: _menuRows,
            resolve: _findMentions,
          ),
        ComposerTrigger(
          id: _emoji,
          symbol: ':',
          // Not at the colon alone, and not at a smiley typed by hand.
          queryPattern: RegExp(r'^[a-zA-Z0-9_+-]+$'),
          maxVisibleResults: _menuRows,
          resolve: _findEmoji,
          buildDisplay: (candidate) => candidate.metadata![_emoji]! as String,
        ),
      ],
    );
    return controller..addListener(() => _finishChoice(controller));
  }

  // -- What the signs find ---------------------------------------------------

  List<ComposerCandidate> _findCommands(String query) {
    final words = query.toLowerCase();
    return [
      for (final command in _chat.slashCommands)
        if (command.label.toLowerCase().contains(words) ||
            command.id.toLowerCase().contains(words))
          ComposerCandidate(
            id: command.id,
            display: command.label,
            subtitle: command.description,
            metadata: {_command: command},
          ),
    ].take(_menuRows).toList();
  }

  FutureOr<List<ComposerCandidate>> _findMentions(String query) {
    final found =
        _chat.mentions?.call(query) ?? const <RefractionChatMention>[];
    return found is Future<List<RefractionChatMention>>
        ? found.then(_mentionRows)
        : _mentionRows(found);
  }

  static List<ComposerCandidate> _mentionRows(
    List<RefractionChatMention> found,
  ) => [
    for (final mention in found.take(_menuRows))
      ComposerCandidate(
        id: mention.id,
        display: mention.label,
        metadata: {_mention: mention},
      ),
  ];

  /// The names the `:` list offers, in the order it shows them.
  static const Map<String, String> _shortcodes = {
    '100': '💯',
    'smile': '😄',
    'grin': '😁',
    'joy': '😂',
    'rofl': '🤣',
    'wink': '😉',
    'heart_eyes': '😍',
    'thinking': '🤔',
    'neutral': '😐',
    'sob': '😭',
    'scream': '😱',
    'tada': '🎉',
    'fire': '🔥',
    'heart': '❤️',
    'thumbsup': '👍',
    'thumbsdown': '👎',
    'clap': '👏',
    'pray': '🙏',
    'eyes': '👀',
    'rocket': '🚀',
    'sparkles': '✨',
    'star': '⭐',
    'check': '✅',
    'x': '❌',
    'warning': '⚠️',
    'bulb': '💡',
    'bug': '🐛',
    'wave': '👋',
    'ok_hand': '👌',
    'muscle': '💪',
    'poop': '💩',
    'ghost': '👻',
    'robot': '🤖',
    'cat': '🐱',
    'dog': '🐶',
    'coffee': '☕',
    'pizza': '🍕',
    'beer': '🍺',
    'sun': '☀️',
    'moon': '🌙',
    'zap': '⚡',
  };

  static List<ComposerCandidate> _findEmoji(String query) => [
    for (final MapEntry(key: name, value: emoji)
        in _shortcodes.entries
            .where((entry) => entry.key.contains(query.toLowerCase()))
            .take(_menuRows))
      ComposerCandidate(
        id: name,
        display: ':$name:',
        metadata: {_emoji: emoji},
      ),
  ];

  /// A name is followed by the next word. A command is not a word of the
  /// message: it runs, or puts its text in the field.
  void _finishChoice(RefractionComposerController controller) {
    if (controller != _text) return;
    final names = controller.state.tokens
        .where((token) => token.type == _mention)
        .length;
    if (names > _names) {
      scheduleMicrotask(() {
        if (mounted && controller == _text) controller.insertTextAtCursor(' ');
      });
    }
    _names = names;

    final chosen = controller.state.tokens
        .where((token) => token.type == _command)
        .firstOrNull;
    if (chosen == null) return;
    final command = _chat.slashCommands
        .where((command) => command.id == chosen.id)
        .firstOrNull;
    // The controller is still telling its listeners what changed.
    scheduleMicrotask(() {
      if (!mounted || controller != _text) return;
      final value = controller.state.value;
      if (!value.startsWith(chosen.display, chosen.start)) return;
      final insert = command?.insertText ?? '';
      _write(
        value.replaceRange(chosen.start, chosen.end, insert),
        chosen.start + insert.length,
      );
      if (insert.isEmpty && command != null) {
        _chat.onSlashCommand?.call(command);
      }
    });
  }

  // -- Markdown --------------------------------------------------------------

  void _write(String text, int caret) {
    _text.core.setValue(
      text,
      selection: ComposerSelection.collapsed(caret),
      userGenerated: false,
    );
    _focus.requestFocus();
  }

  void _apply(_Format format) {
    final ComposerState(:value, :selection) = _text.state;
    final start = selection.start.clamp(0, value.length);
    final end = selection.end.clamp(start, value.length);
    final chosen = value.substring(start, end);
    String or(String word) => chosen.isEmpty ? word : chosen;
    String lines(String mark) {
      final atStart = start == 0 || value[start - 1] == '\n';
      final marked = or(
        'item',
      ).split('\n').map((line) => '$mark$line').join('\n');
      return atStart ? marked : '\n$marked';
    }

    final written = switch (format) {
      _Format.bold => '**${or('bold')}**',
      _Format.italic => '*${or('italic')}*',
      _Format.code when chosen.contains('\n') => '\n```\n$chosen\n```\n',
      _Format.code => '`${or('code')}`',
      _Format.link => '[${or('text')}](url)',
      _Format.quote => lines('> '),
      _Format.bullets => lines('- '),
      _Format.numbers => lines('1. '),
    };
    _write(
      value.replaceRange(start, end, written),
      // The address comes next.
      start + written.length - (format == _Format.link ? 4 : 0),
    );
  }

  // -- Files -----------------------------------------------------------------

  Future<void> _attach() async {
    final picked = await _chat.onAttachRequested!();
    if (!mounted) return;
    for (final file in picked) {
      final id = _text.addAttachment(
        ComposerAttachment(
          kind: file.isImage
              ? ComposerAttachmentKind.image
              : file.isVideo
              ? ComposerAttachmentKind.video
              : file.isAudio
              ? ComposerAttachmentKind.audio
              : ComposerAttachmentKind.file,
          name: file.name,
          mimeType: file.type,
          sizeBytes: file.size,
          previewUrl: file.isImage ? file.url : null,
          status: ComposerAttachmentStatus.ready,
        ),
      );
      if (id != null) _files[id] = file;
    }
    _focus.requestFocus();
  }

  void _send(ComposerSubmission submission) {
    final files = [
      for (final attachment in submission.attachments) ?_files[attachment.id],
    ];
    _files.clear();
    widget.onSend(submission.plainText, files);
  }

  // -- The look --------------------------------------------------------------

  static bool get _apple =>
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.iOS;

  static const _keys = {
    _Format.bold: LogicalKeyboardKey.keyB,
    _Format.italic: LogicalKeyboardKey.keyI,
    _Format.code: LogicalKeyboardKey.keyE,
    _Format.link: LogicalKeyboardKey.keyK,
  };

  @override
  Widget build(BuildContext context) {
    final look = ChatLook.of(context, _chat.style);
    return CallbackShortcuts(
      bindings: {
        // Also without the buttons: the keys are known from elsewhere.
        for (final MapEntry(key: format, value: key) in _keys.entries)
          SingleActivator(key, meta: _apple, control: !_apple): () =>
              _apply(format),
      },
      child: Padding(
        padding: EdgeInsets.all(look.theme.spacingMd),
        child: ListenableBuilder(
          listenable: _focus,
          builder: (context, _) => RefractionComposer(
            controller: _text,
            focusNode: _focus,
            placeholder: widget.placeholder,
            surface: ComposerSurface.outlined,
            density: ComposerDensity.compact,
            onSubmit: _send,
            onStop: _conversation.stop,
            onRetry: () => unawaited(_conversation.retryLast()),
            overlayItemBuilder: _row,
            suggestionsHeading: (trigger) => _headings[trigger.id],
            // The files of a message come from the chat's own picker.
            takesFiles: false,
            style: look.composerStyle(focused: _focus.hasFocus),
            layoutBuilder:
                (
                  context, {
                  required editor,
                  required primary,
                  leading,
                  trailing,
                }) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: editor,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: 8,
                        children: [
                          Expanded(child: _toolbar(look)),
                          primary,
                        ],
                      ),
                    ),
                  ],
                ),
          ),
        ),
      ),
    );
  }

  /// A row of the list that a sign opened.
  Widget _row(
    BuildContext context,
    ComposerCandidate candidate, {
    required bool active,
  }) {
    final menu = MenuLook.of(context);
    final before = switch (candidate.metadata) {
      {_mention: final RefractionChatMention mention}
          when mention.avatarUrl == null =>
        const Text('@'),
      {_mention: final RefractionChatMention mention} => RefractionAvatar(
        imageUrl: mention.avatarUrl,
        fallbackText: mention.label.characters.take(1).toString(),
        size: menu.iconSize + menu.itemGap / 2,
      ),
      {_command: final RefractionSlashCommand command} => command.icon,
      {_emoji: final String emoji} => Text(emoji),
      _ => null,
    };
    return Row(
      spacing: menu.itemGap,
      children: [
        ?before,
        Expanded(
          child: Text(
            candidate.display,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (candidate.subtitle case final hint?)
          Flexible(
            child: Text(
              hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: active
                  ? menu.shortcutStyle.copyWith(color: menu.activeForeground)
                  : menu.shortcutStyle,
            ),
          ),
      ],
    );
  }

  Widget _toolbar(ChatLook look) {
    Widget button(
      String label,
      RefractionIconShape icon,
      VoidCallback onPressed,
    ) => RefractionIconButton(
      icon: RefractionIcon(icon),
      label: label,
      onPressed: onPressed,
      size: RefractionIconButtonSize.sm,
      minTapTarget: _touch ? look.theme.controlHeightLg : 0,
    );
    Widget format(_Format format, String name, RefractionIconShape icon) {
      final key = _keys[format]?.keyLabel;
      return button(
        key == null
            ? name
            : _apple
            ? '$name (⌘$key)'
            : '$name (Ctrl+$key)',
        icon,
        () => _apply(format),
      );
    }

    final groups = [
      if (_chat.onAttachRequested != null)
        [button('Attach image or GIF', RefractionIcons.paperclip, _attach)],
      if (_chat.composerToolbar) ...[
        [
          format(_Format.bold, 'Bold', RefractionIcons.chatBold),
          format(_Format.italic, 'Italic', RefractionIcons.italic),
          format(_Format.code, 'Code', RefractionIcons.code),
          format(_Format.link, 'Link', RefractionIcons.link),
        ],
        [
          format(_Format.quote, 'Quote', RefractionIcons.chatQuote),
          format(
            _Format.bullets,
            'Bulleted list',
            RefractionIcons.chatBulletList,
          ),
          format(_Format.numbers, 'Numbered list', RefractionIcons.orderedList),
        ],
      ],
    ];
    // Each group has a line before it. The one at the start of a row, also of
    // a wrapped one, lies outside and is cut off.
    return ClipRect(
      child: _PulledBack(
        by: _groupRoom,
        direction: Directionality.of(context),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final group in groups)
              Stack(
                children: [
                  PositionedDirectional(
                    start: _groupLine,
                    top: 6,
                    bottom: 6,
                    width: look.line.width,
                    child: ColoredBox(color: look.line.color),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: _groupRoom,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2,
                      children: group,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Lays its child out [by] wider than itself, over its starting edge.
class _PulledBack extends SingleChildRenderObjectWidget {
  const _PulledBack({
    required this.by,
    required this.direction,
    required super.child,
  });

  final double by;
  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPulledBack(by, direction);

  @override
  void updateRenderObject(BuildContext context, _RenderPulledBack render) {
    render
      ..by = by
      ..direction = direction;
  }
}

class _RenderPulledBack extends RenderShiftedBox {
  _RenderPulledBack(this._by, this._direction) : super(null);

  double _by;
  set by(double value) {
    if (_by == value) return;
    _by = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (_direction == value) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(
      BoxConstraints(maxWidth: constraints.maxWidth + _by),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(child.size.width - _by, child.size.height),
    );
    (child.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.ltr
          ? -_by
          : size.width + _by - child.size.width,
      0,
    );
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../components/avatar.dart';
import '../components/chat.dart';
import '../components/chat_bubble.dart';
import '../components/composer.dart';
import '../components/icon_button.dart';
import 'chat_look.dart';
import 'menu_look.dart';
import 'touch_area.dart';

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
          queryPattern: RegExp(r'^[a-z0-9_+-]+$'),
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

  static final Map<String, String> _shortcodes = refractionDefaultShortcodes();

  static List<ComposerCandidate> _findEmoji(String query) => [
    for (final MapEntry(key: name, value: emoji)
        in _shortcodes.entries
            .where((entry) => entry.key.contains(query))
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
      final marked = or('item')
          .split('\n')
          .map((line) => '$mark$line')
          .join('\n');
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
    final chat = _chat;
    return CallbackShortcuts(
      bindings: {
        if (chat.composerToolbar)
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
    Widget button(String label, IconData icon, VoidCallback onPressed) =>
        RefractionIconButton(
          icon: Icon(icon),
          label: label,
          onPressed: onPressed,
          size: RefractionIconButtonSize.sm,
          minTapTarget: _touch ? look.theme.controlHeightLg : 0,
        );
    Widget format(_Format format, String name, IconData icon) {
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
        [button('Attach image or GIF', Icons.attach_file, _attach)],
      if (_chat.composerToolbar) ...[
        [
          format(_Format.bold, 'Bold', Icons.format_bold),
          format(_Format.italic, 'Italic', Icons.format_italic),
          format(_Format.code, 'Code', Icons.code),
          format(_Format.link, 'Link', Icons.link),
        ],
        [
          format(_Format.quote, 'Quote', Icons.format_quote),
          format(_Format.bullets, 'Bulleted list', Icons.format_list_bulleted),
          format(_Format.numbers, 'Numbered list', Icons.format_list_numbered),
        ],
      ],
    ];
    return Wrap(
      spacing: 4,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (index, group) in groups.indexed)
          Container(
            decoration: index == 0
                ? null
                : BoxDecoration(border: BorderDirectional(start: look.line)),
            padding: EdgeInsetsDirectional.only(start: index == 0 ? 0 : 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: group,
            ),
          ),
      ],
    );
  }
}

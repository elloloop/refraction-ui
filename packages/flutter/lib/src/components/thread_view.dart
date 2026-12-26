import 'package:flutter/material.dart';

import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../internal/shown_on_hover.dart';
import '../internal/time_text.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'avatar.dart';
import 'button.dart';
import 'chat_bubble.dart';
import 'reaction_bar.dart';

/// Who wrote a message of a [RefractionThreadView].
class RefractionThreadMessageAuthor {
  final String id;
  final String name;
  final String? avatarUrl;

  const RefractionThreadMessageAuthor({
    required this.id,
    required this.name,
    this.avatarUrl,
  });
}

/// A reaction to a message of a [RefractionThreadView].
class RefractionThreadMessageReaction {
  final String emoji;
  final int count;

  /// Whether the reader is among the people who reacted.
  final bool userReacted;

  const RefractionThreadMessageReaction({
    required this.emoji,
    required this.count,
    required this.userReacted,
  });
}

/// A file of a message of a [RefractionThreadView].
class RefractionThreadMessageAttachment {
  final String id;
  final String name;
  final String url;

  /// Its MIME type. An `image/…` is shown as a picture.
  final String type;

  /// In bytes; shown beside the name.
  final int? size;

  const RefractionThreadMessageAttachment({
    required this.id,
    required this.name,
    required this.url,
    required this.type,
    this.size,
  });
}

/// A message of a [RefractionThreadView].
class RefractionThreadMessageData {
  final String id;
  final RefractionThreadMessageAuthor author;
  final String content;
  final DateTime timestamp;
  final List<RefractionThreadMessageReaction>? reactions;
  final List<RefractionThreadMessageData>? replies;
  final List<RefractionThreadMessageAttachment>? attachments;
  final bool edited;

  const RefractionThreadMessageData({
    required this.id,
    required this.author,
    required this.content,
    required this.timestamp,
    this.reactions,
    this.replies,
    this.attachments,
    this.edited = false,
  });
}

typedef ThreadReplyCallback = void Function(String messageId);
typedef ThreadReactionCallback = void Function(String messageId, String emoji);
typedef ThreadAttachmentCallback = void Function(
  RefractionThreadMessageAttachment attachment,
);

/// The look of a [RefractionThreadView].
///
/// The faces, the reactions, the files and the Reply button are those of their
/// own components, and follow a brand's styles for them; the fields here
/// correct them in a thread alone. What a field leaves out comes from the
/// theme's tokens.
class RefractionThreadViewStyle
    extends RefractionComponentStyle<RefractionThreadViewStyle> {
  /// The room between messages.
  final double? messageGap;

  /// The fill of a message under the pointer.
  final Color? hoverBackground;

  /// The corners of that fill.
  final BorderRadius? borderRadius;

  /// The room around a message.
  final EdgeInsetsGeometry? padding;

  /// The room between the face and the words.
  final double? gap;

  /// How far the answers to a message step in. The answers to answers take half
  /// of it.
  final double? indent;

  /// The writer's face.
  final RefractionAvatarStyle? avatar;

  /// The writer's name, on top of the theme's text.
  final TextStyle? nameStyle;

  /// The time and the "edited" mark, on top of the theme's caption.
  final TextStyle? timeStyle;

  /// The message, on top of the theme's text.
  final TextStyle? textStyle;

  /// The reactions.
  final RefractionReactionBarStyle? reactions;

  /// The files and pictures.
  final RefractionChatAttachmentStyle? attachment;

  /// The number of answers, which opens them, on top of the theme's caption.
  final TextStyle? repliesStyle;

  /// The Reply button.
  final RefractionButtonStyle? replyButton;

  /// The focus ring of the number of answers.
  final Color? focusRingColor;

  /// How long a change of colour takes.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionThreadViewStyle({
    this.messageGap,
    this.hoverBackground,
    this.borderRadius,
    this.padding,
    this.gap,
    this.indent,
    this.avatar,
    this.nameStyle,
    this.timeStyle,
    this.textStyle,
    this.reactions,
    this.attachment,
    this.repliesStyle,
    this.replyButton,
    this.focusRingColor,
    this.duration,
  });

  @override
  RefractionThreadViewStyle merge(RefractionThreadViewStyle? other) {
    if (other == null) return this;
    return RefractionThreadViewStyle(
      messageGap: messageGap ?? other.messageGap,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      indent: indent ?? other.indent,
      avatar: avatar?.merge(other.avatar) ?? other.avatar,
      nameStyle: other.nameStyle?.merge(nameStyle) ?? nameStyle,
      timeStyle: other.timeStyle?.merge(timeStyle) ?? timeStyle,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      reactions: reactions?.merge(other.reactions) ?? other.reactions,
      attachment: attachment?.merge(other.attachment) ?? other.attachment,
      repliesStyle: other.repliesStyle?.merge(repliesStyle) ?? repliesStyle,
      replyButton: replyButton?.merge(other.replyButton) ?? other.replyButton,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
    );
  }
}

/// A list of messages with their reactions, files and answers. The answers to a
/// message are folded away until its count is pressed.
///
/// ```dart
/// RefractionThreadView(
///   messages: messages,
///   currentUserId: me.id,
///   onReact: toggleReaction,
///   onReply: openComposer,
/// )
/// ```
class RefractionThreadView extends StatelessWidget {
  /// The messages, the oldest first.
  final List<RefractionThreadMessageData> messages;

  /// Called when Reply is pressed on a message. Without it there is no Reply
  /// button.
  final ThreadReplyCallback? onReply;

  /// Called when a reaction is pressed, to add or take back the reader's own.
  /// Without it the reactions are shown only.
  final ThreadReactionCallback? onReact;

  /// Called when an attachment is pressed, to open it. Without it attachments
  /// are shown only.
  final ThreadAttachmentCallback? onAttachmentTap;

  /// Who is reading. A screen reader hears "(you)" after the name on their own
  /// messages.
  final String? currentUserId;

  /// The look of this one thread. What it leaves out comes from the
  /// [RefractionThreadViewStyle] of the theme, and then from its tokens.
  final RefractionThreadViewStyle? style;

  const RefractionThreadView({
    super.key,
    required this.messages,
    this.onReply,
    this.onReact,
    this.onAttachmentTap,
    this.currentUserId,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) {
      return const SizedBox.shrink();
    }

    final style = RefractionComponentStyle.resolve(context, this.style);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Message thread',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing:
            style?.messageGap ?? RefractionTheme.of(context).data.spacingXs,
        children: [
          for (final message in messages)
            _ThreadMessageNode(
              key: ValueKey(message.id),
              message: message,
              thread: this,
              style: style,
            ),
        ],
      ),
    );
  }
}

class _ThreadMessageNode extends StatefulWidget {
  final RefractionThreadMessageData message;
  final RefractionThreadView thread;
  final RefractionThreadViewStyle? style;
  final int depth;

  const _ThreadMessageNode({
    super.key,
    required this.message,
    required this.thread,
    required this.style,
    this.depth = 0,
  });

  @override
  State<_ThreadMessageNode> createState() => _ThreadMessageNodeState();
}

class _ThreadMessageNodeState extends State<_ThreadMessageNode> {
  static const double _avatarSize = 36;

  bool _expanded = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final RefractionThemeData(:colors, resolvedTypography: type) = theme;
    final _ThreadMessageNode(:style, :message, :thread) = widget;
    final replies = message.replies ?? const [];
    final attachments = message.attachments ?? const [];
    final reactions = message.reactions ?? const [];

    final hoverFill =
        style?.hoverBackground ??
        ColorMath.mix(colors.background, colors.muted, 0.5);
    final surfaces = [colors.background, hoverFill];
    final quiet = type.caption
        .copyWith(
          color: ColorMath.readableOn(colors.mutedForeground, surfaces),
          fontFeatures: const [FontFeature.tabularFigures()],
        )
        .merge(style?.timeStyle);
    final text = type.body
        .copyWith(color: colors.foreground)
        .merge(style?.textStyle);

    final time = formatTime(
      message.timestamp.hour * 60 + message.timestamp.minute,
      use24Hour: false,
    );

    final avatarSize = style?.avatar?.size ?? _avatarSize;
    final gap = style?.gap ?? theme.spacingMd;
    // An answer's face stands under the words it answers.
    final indent = style?.indent ?? avatarSize + gap;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: switch (widget.depth) {
          0 => 0,
          1 => indent,
          _ => indent / 2,
        },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: style?.messageGap ?? theme.spacingXs,
        children: [
          MouseRegion(
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label:
                  'Message from ${message.author.name}'
                  '${message.author.id == thread.currentUserId ? ' (you)' : ''}'
                  ' at $time',
              child: AnimatedContainer(
                duration: motionOf(context, style?.duration),
                curve: theme.motionCurve,
                padding:
                    style?.padding ??
                    EdgeInsets.symmetric(
                      horizontal: theme.spacingLg,
                      vertical: theme.spacingSm,
                    ),
                decoration: BoxDecoration(
                  color: _hovered ? hoverFill : hoverFill.withValues(alpha: 0),
                  borderRadius:
                      style?.borderRadius ??
                      BorderRadius.circular(theme.radiusMd),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: gap,
                  children: [
                    // The name beside it says the same.
                    ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: RefractionAvatar(
                          imageUrl: message.author.avatarUrl,
                          fallbackText: message.author.name.characters
                              .take(1)
                              .toString(),
                          size: avatarSize,
                          style: style?.avatar,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: theme.spacingSm,
                            children: [
                              Expanded(
                                child: Wrap(
                                  spacing: theme.spacingSm,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      message.author.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: text
                                          .copyWith(fontWeight: FontWeight.w600)
                                          .merge(style?.nameStyle),
                                    ),
                                    Text(time, style: quiet),
                                    if (message.edited)
                                      Text('(edited)', style: quiet),
                                  ],
                                ),
                              ),
                              if (thread.onReply case final onReply?)
                                _ReplyButton(
                                  author: message.author.name,
                                  shown: _hovered,
                                  onPressed: () => onReply(message.id),
                                  style: style?.replyButton,
                                  duration: style?.duration,
                                ),
                            ],
                          ),
                          Text(message.content, style: text),
                          for (final attachment in attachments)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: RefractionChatAttachmentView(
                                attachment: RefractionChatAttachment(
                                  id: attachment.id,
                                  name: attachment.name,
                                  url: attachment.url,
                                  type: attachment.type,
                                  size: attachment.size,
                                ),
                                onTap: thread.onAttachmentTap == null
                                    ? null
                                    : (_) =>
                                          thread.onAttachmentTap!(attachment),
                                style: style?.attachment,
                              ),
                            ),
                          if (reactions.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: _reactions(context, reactions),
                            ),
                          if (replies.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: _RepliesToggle(
                                count: replies.length,
                                expanded: _expanded,
                                onPressed: () =>
                                    setState(() => _expanded = !_expanded),
                                textStyle: type.caption
                                    .copyWith(
                                      color: ColorMath.readableOn(
                                        colors.primaryText,
                                        surfaces,
                                      ),
                                      fontWeight: FontWeight.w500,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    )
                                    .merge(style?.repliesStyle),
                                ringColor: style?.focusRingColor ?? colors.ring,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded)
            for (final reply in replies)
              _ThreadMessageNode(
                key: ValueKey(reply.id),
                message: reply,
                thread: thread,
                style: style,
                depth: widget.depth + 1,
              ),
        ],
      ),
    );
  }

  Widget _reactions(
    BuildContext context,
    List<RefractionThreadMessageReaction> reactions,
  ) {
    final theme = RefractionTheme.of(context).data;
    // Small here, unless the brand says otherwise.
    final small = RefractionReactionBarStyle(
      height: 24,
      iconSize: theme.resolvedTypography.caption.fontSize,
    );
    final themed = RefractionComponentStyle.resolve(
      context,
      widget.style?.reactions,
    );
    return RefractionReactionBar(
      reactions: [
        for (final reaction in reactions)
          RefractionReaction(
            id: reaction.emoji,
            icon: Text(reaction.emoji),
            count: reaction.count,
            userReacted: reaction.userReacted,
          ),
      ],
      onToggle: widget.thread.onReact == null
          ? null
          : (emoji) => widget.thread.onReact!(widget.message.id, emoji),
      style: themed?.merge(small) ?? small,
    );
  }
}

/// The button that answers a message.
class _ReplyButton extends StatelessWidget {
  final String author;
  final bool shown;
  final VoidCallback onPressed;
  final RefractionButtonStyle? style;
  final Duration? duration;

  const _ReplyButton({
    required this.author,
    required this.shown,
    required this.onPressed,
    required this.style,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final small = RefractionButtonStyle(
      height: 24,
      padding: EdgeInsets.symmetric(horizontal: theme.spacingSm),
      textStyle: TextStyle(fontSize: theme.resolvedTypography.caption.fontSize),
    );
    return ShownOnHover(
      shown: shown,
      duration: duration,
      child: RefractionButton(
        variant: RefractionButtonVariant.outline,
        size: RefractionButtonSize.sm,
        semanticLabel: 'Reply to $author',
        onPressed: onPressed,
        style: style?.merge(small) ?? small,
        child: const ExcludeSemantics(child: Text('Reply')),
      ),
    );
  }
}

/// How many answers a message has; a press shows or hides them.
class _RepliesToggle extends StatelessWidget {
  final int count;
  final bool expanded;
  final VoidCallback onPressed;
  final TextStyle textStyle;
  final Color ringColor;

  const _RepliesToggle({
    required this.count,
    required this.expanded,
    required this.onPressed,
    required this.textStyle,
    required this.ringColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        expanded: expanded,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 2),
          foregroundDecoration: focusRing(
            shown: focused,
            color: ringColor,
            width: theme.focusRingWidth,
            borderRadius: BorderRadius.circular(theme.radiusSm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 2,
            children: [
              Text(
                '$count ${count == 1 ? 'reply' : 'replies'}',
                style: textStyle.copyWith(
                  decoration: hovered ? TextDecoration.underline : null,
                  decorationColor: textStyle.color,
                ),
              ),
              Icon(
                expanded ? Icons.expand_less : Icons.expand_more,
                size: 16,
                color: textStyle.color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

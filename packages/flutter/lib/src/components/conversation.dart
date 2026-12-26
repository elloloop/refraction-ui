import 'package:flutter/material.dart';
import '../internal/message_bubble.dart';
import '../internal/time_text.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'chat_bubble.dart';

/// The role of a message in a conversation.
enum RefractionMessageRole { user, assistant, system }

/// A model representing a single message in a conversation.
class RefractionMessage {
  final String id;
  final String content;
  final RefractionMessageRole role;
  final DateTime? createdAt;
  final Widget? avatar;
  final String? authorName;
  final Widget? customContent;

  /// Optional attachments rendered below the content via the shared
  /// [RefractionChatAttachmentView] renderer (ignored when [customContent]
  /// is set — the host owns that layout).
  final List<RefractionChatAttachment>? attachments;

  const RefractionMessage({
    required this.id,
    this.content = '',
    required this.role,
    this.createdAt,
    this.avatar,
    this.authorName,
    this.customContent,
    this.attachments,
  });
}

/// The look of a [RefractionConversation].
///
/// Its bubbles are those of [RefractionChatBubble], so a brand gives them one
/// [RefractionChatBubbleStyle] for both; [bubble] corrects them here alone.
/// What a field leaves out comes from the theme's tokens.
class RefractionConversationStyle
    extends RefractionComponentStyle<RefractionConversationStyle> {
  /// The room between two messages.
  final double? spacing;

  /// The bubbles.
  final RefractionChatBubbleStyle? bubble;

  /// The widest a bubble gets, so that its lines stay easy to read. The host's
  /// own content is not held to it.
  final double? maxBubbleWidth;

  /// The fill of a message from the system.
  final Color? noticeBackground;

  /// The text of a message from the system.
  final Color? noticeForeground;

  /// The corners of a message from the system.
  final BorderRadius? noticeBorderRadius;

  /// The text of a message from the system, on top of the theme's caption. Its
  /// color is [noticeForeground].
  final TextStyle? noticeStyle;

  /// The dots that say an answer is on its way.
  final Color? typingColor;

  /// The size of those dots.
  final double? typingDotSize;

  /// Creates a style. Everything is optional.
  const RefractionConversationStyle({
    this.spacing,
    this.bubble,
    this.maxBubbleWidth,
    this.noticeBackground,
    this.noticeForeground,
    this.noticeBorderRadius,
    this.noticeStyle,
    this.typingColor,
    this.typingDotSize,
  });

  @override
  RefractionConversationStyle merge(RefractionConversationStyle? other) {
    if (other == null) return this;
    return RefractionConversationStyle(
      spacing: spacing ?? other.spacing,
      bubble: bubble?.merge(other.bubble) ?? other.bubble,
      maxBubbleWidth: maxBubbleWidth ?? other.maxBubbleWidth,
      noticeBackground: noticeBackground ?? other.noticeBackground,
      noticeForeground: noticeForeground ?? other.noticeForeground,
      noticeBorderRadius: noticeBorderRadius ?? other.noticeBorderRadius,
      noticeStyle: other.noticeStyle?.merge(noticeStyle) ?? noticeStyle,
      typingColor: typingColor ?? other.typingColor,
      typingDotSize: typingDotSize ?? other.typingDotSize,
    );
  }
}

/// A headless-inspired conversation stream component.
///
/// Renders a sequential list of [RefractionMessage]s, handling alignment
/// (user messages at the end of the line, assistant messages at its start,
/// system messages in the middle) and styling.
class RefractionConversation extends StatelessWidget {
  final List<RefractionMessage> messages;
  final Widget? emptyState;
  final Widget Function(BuildContext context, RefractionMessage message)?
  messageBuilder;
  final bool isLoading;
  final Widget? typingIndicator;
  final EdgeInsetsGeometry padding;

  /// Scrolls the messages. The conversation opens at its first message and
  /// stays where it is: with this in a `RefractionJumpToLatestController` that
  /// has `stickToEnd`, it keeps up with new messages and with an answer that is
  /// still being written.
  final ScrollController? controller;

  /// The look of this one conversation. What it leaves out comes from the
  /// [RefractionConversationStyle] of the theme, and then from its tokens.
  final RefractionConversationStyle? style;

  const RefractionConversation({
    super.key,
    required this.messages,
    this.emptyState,
    this.messageBuilder,
    this.isLoading = false,
    this.typingIndicator,
    this.padding = const EdgeInsets.all(16.0),
    this.controller,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty && emptyState != null && !isLoading) {
      return emptyState!;
    }

    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final bubble = RefractionComponentStyle.resolve(context, style?.bubble);
    final itemCount = messages.length + (isLoading ? 1 : 0);

    return ListView.separated(
      controller: controller,
      padding: padding,
      itemCount: itemCount,
      separatorBuilder: (context, index) =>
          SizedBox(height: style?.spacing ?? theme.spacingLg),
      itemBuilder: (context, index) {
        if (index == messages.length && isLoading) {
          return typingIndicator ??
              _DefaultTypingIndicator(
                look: BubbleLook.of(context, bubble, outgoing: false),
                style: style,
              );
        }

        final message = messages[index];
        if (messageBuilder != null) {
          return messageBuilder!(context, message);
        }
        if (message.role == RefractionMessageRole.system) {
          return _Notice(text: message.content, style: style);
        }

        return _RefractionMessageBubble(
          message: message,
          look: BubbleLook.of(
            context,
            bubble,
            outgoing: message.role == RefractionMessageRole.user,
            wordsOutside: true,
          ),
          maxWidth: style?.maxBubbleWidth ?? 640,
        );
      },
    );
  }
}

/// What the system says, in the middle of the talk.
class _Notice extends StatelessWidget {
  final String text;
  final RefractionConversationStyle? style;

  const _Notice({required this.text, required this.style});

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final RefractionThemeData(:colors) = theme;
    final background = style?.noticeBackground ?? colors.muted;
    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacingMd,
          vertical: theme.spacingXs,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius:
              style?.noticeBorderRadius ??
              BorderRadius.circular(bubbleRadius(theme)),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: theme.resolvedTypography.caption
              .merge(style?.noticeStyle)
              .copyWith(
                color:
                    style?.noticeForeground ??
                    ColorMath.readableOn(colors.mutedForeground, [background]),
              ),
        ),
      ),
    );
  }
}

class _RefractionMessageBubble extends StatelessWidget {
  final RefractionMessage message;
  final BubbleLook look;
  final double maxWidth;

  const _RefractionMessageBubble({
    required this.message,
    required this.look,
    required this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final isUser = message.role == RefractionMessageRole.user;
    final custom = message.customContent;
    final attachments = message.attachments ?? const [];
    // Under the bubble's own corners, not flush with its edge.
    const words = EdgeInsets.symmetric(horizontal: 4);

    final time = message.createdAt;
    // The picture stands level with the bubble, not with the time below it.
    final timeHeight = time == null
        ? 0.0
        : MediaQuery.textScalerOf(context).scale(look.timeStyle.fontSize!) *
                  (look.timeStyle.height ?? 1.2) +
              theme.spacingXs;
    final avatar = message.avatar == null
        ? null
        : Padding(
            padding: EdgeInsets.only(bottom: timeHeight),
            child: message.avatar,
          );

    final row = Row(
      mainAxisAlignment: isUser
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: theme.spacingSm,
      children: [
        if (!isUser) ?avatar,
        Flexible(
          child: Column(
            crossAxisAlignment: isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            spacing: theme.spacingXs,
            children: [
              if (message.authorName != null)
                Padding(
                  padding: words,
                  child: Text(message.authorName!, style: look.authorStyle),
                ),
              Container(
                constraints: custom == null
                    ? BoxConstraints(maxWidth: maxWidth)
                    : null,
                padding: look.padding,
                decoration: look.decoration,
                child: BubbleScope(
                  look: look,
                  child: IconTheme.merge(
                    data: IconThemeData(color: look.foreground),
                    child: DefaultTextStyle.merge(
                      style: look.textStyle,
                      child:
                          custom ??
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            spacing: theme.spacingSm,
                            children: [
                              if (message.content.isNotEmpty)
                                Text(message.content),
                              for (final attachment in attachments)
                                RefractionChatAttachmentView(
                                  attachment: attachment,
                                  onFilledBubble: isUser,
                                ),
                            ],
                          ),
                    ),
                  ),
                ),
              ),
              if (time != null)
                Padding(
                  padding: words,
                  child: Text(
                    formatTime(time.hour * 60 + time.minute, use24Hour: true),
                    style: look.timeStyle,
                  ),
                ),
            ],
          ),
        ),
        if (isUser) ?avatar,
      ],
    );
    if (custom != null) return row;

    // A long message leaves the other side of the line free, so that it still
    // shows whose it is.
    final free = 2 * theme.spacingXl;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: isUser ? free : 0,
        end: isUser ? 0 : free,
      ),
      child: row,
    );
  }
}

/// Three dots that swell one after the other; they stand still for a person who
/// asked for less motion.
class _DefaultTypingIndicator extends StatefulWidget {
  final BubbleLook look;
  final RefractionConversationStyle? style;

  const _DefaultTypingIndicator({required this.look, required this.style});

  @override
  State<_DefaultTypingIndicator> createState() =>
      _DefaultTypingIndicatorState();
}

class _DefaultTypingIndicatorState extends State<_DefaultTypingIndicator>
    with SingleTickerProviderStateMixin {
  static final _swell = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.35, end: 1), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 1, end: 0.35), weight: 1),
  ]);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  late final List<Animation<double>> _dots = [
    for (var i = 0; i < 3; i++)
      _controller.drive(
        _swell.chain(CurveTween(curve: Interval(i * 0.15, i * 0.15 + 0.6))),
      ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final size = widget.style?.typingDotSize ?? 6;
    final still = MediaQuery.disableAnimationsOf(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        label: 'Typing',
        liveRegion: true,
        child: Container(
          padding: look.padding,
          decoration: look.decoration,
          child: SizedBox(
            // As high as a line of text, so the answer takes the same place.
            height:
                MediaQuery.textScalerOf(
                  context,
                ).scale(look.textStyle.fontSize!) *
                (look.textStyle.height ?? 1.5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                for (final dot in _dots)
                  FadeTransition(
                    opacity: still ? const AlwaysStoppedAnimation(1) : dot,
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        color: widget.style?.typingColor ?? look.quiet,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

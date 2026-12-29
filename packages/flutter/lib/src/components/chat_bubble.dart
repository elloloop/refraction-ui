import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../data/animated_emoji_manifest.dart';
import '../internal/file_info.dart' show fileKind, fileSizeText;
import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
import '../internal/message_bubble.dart';
import '../internal/pressable.dart';
import '../internal/selectable_words.dart';
import '../internal/theme_measures.dart';
import '../internal/time_text.dart';
import '../data/emoji_types.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import '../internal/line_icons.dart';
import '../internal/line_icon_file_kind.dart';

/// Delivery state of an outgoing chat message.
enum RefractionChatMessageStatus { sending, sent, delivered, read, failed }

/// A file/media attachment on a chat message. Mirrors the React
/// `MessageAttachment` shape (`{id, name, url, type, size}`) so the same
/// payload drives both frameworks.
class RefractionChatAttachment {
  /// Stable identity.
  final String id;

  /// File/display name (shown on file cards; media tiles don't show it).
  final String name;

  /// Where the bytes live: `http(s)://` for remote, a filesystem path for
  /// local picks, empty when unknown.
  final String url;

  /// MIME type (`image/png`, `video/mp4`, `application/pdf`, …).
  final String type;

  /// Size in bytes, when known.
  final int? size;

  /// Creates an attachment.
  const RefractionChatAttachment({
    required this.id,
    required this.name,
    required this.url,
    required this.type,
    this.size,
  });

  /// Whether this renders as an image tile.
  bool get isImage => type.startsWith('image/');

  /// Whether this renders as a video tile.
  bool get isVideo => type.startsWith('video/');

  /// Whether this renders as an audio row.
  bool get isAudio => type.startsWith('audio/');
}

/// Builds the visual for an image attachment — the seam for hosts that load
/// media through their own stack (cached_network_image, auth headers,
/// placeholders). The default loads `url` via [Image.network] for http(s)
/// and [Image.file] for local paths.
typedef RefractionChatImageBuilder =
    Widget Function(BuildContext context, RefractionChatAttachment attachment);

/// Fired when an attachment tile/card is tapped (host opens the
/// viewer/player/share sheet).
typedef RefractionChatAttachmentTap =
    void Function(RefractionChatAttachment attachment);

/// The look of a [RefractionChatBubble], and of the bubbles in a
/// `RefractionConversation`.
///
/// It holds for both sides of the conversation; [incoming] and [outgoing]
/// correct one of them. What a field leaves out comes from the theme's tokens.
///
/// ```dart
/// RefractionChatBubbleStyle(
///   borderRadius: BorderRadius.circular(20),
///   outgoing: RefractionChatBubbleStyle(background: brand),
/// )
/// ```
class RefractionChatBubbleStyle
    extends RefractionComponentStyle<RefractionChatBubbleStyle> {
  /// The fill.
  final Color? background;

  /// The text.
  final Color? foreground;

  /// The writer's name, the time and the ticks.
  final Color? mutedForeground;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The lower corner on the writer's side, which says whose message it is.
  final double? tailRadius;

  /// The room between the edge and the text.
  final EdgeInsetsGeometry? padding;

  /// The text, on top of the theme's.
  final TextStyle? textStyle;

  /// The writer's name, on top of the theme's caption.
  final TextStyle? authorStyle;

  /// The time, on top of the theme's caption.
  final TextStyle? timeStyle;

  /// The size of the ticks.
  final double? statusIconSize;

  /// The ticks of a message that has been read.
  final Color? readColor;

  /// The mark of a message that was not sent.
  final Color? failedColor;

  /// The size of an emoji that is sent alone. Two or three are smaller.
  final double? emojiSize;

  /// The size of a sticker.
  final double? stickerSize;

  /// The fill behind the time of a message without a bubble: a sticker, or
  /// emoji alone.
  final Color? footerBackground;

  /// What is different in a message that came in.
  final RefractionChatBubbleStyle? incoming;

  /// What is different in a message of the reader's own.
  final RefractionChatBubbleStyle? outgoing;

  /// Creates a style. Everything is optional.
  const RefractionChatBubbleStyle({
    this.background,
    this.foreground,
    this.mutedForeground,
    this.borderRadius,
    this.tailRadius,
    this.padding,
    this.textStyle,
    this.authorStyle,
    this.timeStyle,
    this.statusIconSize,
    this.readColor,
    this.failedColor,
    this.emojiSize,
    this.stickerSize,
    this.footerBackground,
    this.incoming,
    this.outgoing,
  });

  @override
  RefractionChatBubbleStyle merge(RefractionChatBubbleStyle? other) {
    if (other == null) return this;
    return RefractionChatBubbleStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      mutedForeground: mutedForeground ?? other.mutedForeground,
      borderRadius: borderRadius ?? other.borderRadius,
      tailRadius: tailRadius ?? other.tailRadius,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      authorStyle: other.authorStyle?.merge(authorStyle) ?? authorStyle,
      timeStyle: other.timeStyle?.merge(timeStyle) ?? timeStyle,
      statusIconSize: statusIconSize ?? other.statusIconSize,
      readColor: readColor ?? other.readColor,
      failedColor: failedColor ?? other.failedColor,
      emojiSize: emojiSize ?? other.emojiSize,
      stickerSize: stickerSize ?? other.stickerSize,
      footerBackground: footerBackground ?? other.footerBackground,
      incoming: incoming?.merge(other.incoming) ?? other.incoming,
      outgoing: outgoing?.merge(other.outgoing) ?? other.outgoing,
    );
  }
}

/// The look of a [RefractionChatAttachmentView].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionChatAttachmentStyle
    extends RefractionComponentStyle<RefractionChatAttachmentStyle> {
  /// The fill of a file.
  final Color? background;

  /// The fill of a file under the pointer.
  final Color? hoverBackground;

  /// The name of a file.
  final Color? foreground;

  /// The size of a file and its download mark.
  final Color? mutedForeground;

  /// The outline of a file.
  final Color? borderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners of a file and of a picture.
  final BorderRadius? borderRadius;

  /// The room in a file.
  final EdgeInsetsGeometry? padding;

  /// The fill behind the icon of a file, and of the button that plays a sound.
  final Color? iconBackground;

  /// That icon.
  final Color? iconForeground;

  /// The name of a file, on top of the theme's label.
  final TextStyle? nameStyle;

  /// The size of a file, on top of the theme's caption.
  final TextStyle? detailStyle;

  /// The fill where a picture is missing or not there yet.
  final Color? placeholderColor;

  /// What lies over a picture, behind the words and icons on it.
  final Color? scrimColor;

  /// The words and icons on a picture.
  final Color? onScrimColor;

  /// The focus ring.
  final Color? focusRingColor;

  /// What is different on a filled bubble, the reader's own.
  final RefractionChatAttachmentStyle? onFilledBubble;

  /// Creates a style. Everything is optional.
  const RefractionChatAttachmentStyle({
    this.background,
    this.hoverBackground,
    this.foreground,
    this.mutedForeground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.padding,
    this.iconBackground,
    this.iconForeground,
    this.nameStyle,
    this.detailStyle,
    this.placeholderColor,
    this.scrimColor,
    this.onScrimColor,
    this.focusRingColor,
    this.onFilledBubble,
  });

  @override
  RefractionChatAttachmentStyle merge(RefractionChatAttachmentStyle? other) {
    if (other == null) return this;
    return RefractionChatAttachmentStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      foreground: foreground ?? other.foreground,
      mutedForeground: mutedForeground ?? other.mutedForeground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      iconBackground: iconBackground ?? other.iconBackground,
      iconForeground: iconForeground ?? other.iconForeground,
      nameStyle: other.nameStyle?.merge(nameStyle) ?? nameStyle,
      detailStyle: other.detailStyle?.merge(detailStyle) ?? detailStyle,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      scrimColor: scrimColor ?? other.scrimColor,
      onScrimColor: onScrimColor ?? other.onScrimColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      onFilledBubble:
          onFilledBubble?.merge(other.onFilledBubble) ?? other.onFilledBubble,
    );
  }
}

/// One character as a person sees it, drawn as an emoji: a flag, a keycap, or
/// a picture.
final _emoji = RegExp(
  r'^(?:\p{Regional_Indicator}{2}$|[0-9#*]\uFE0F?\u20E3$|'
  r'\p{Emoji_Presentation}|'
  r'\p{Extended_Pictographic}(?:\uFE0F|\p{Emoji_Modifier}))',
  unicode: true,
);

/// The jumbo rule: a message of 1–3 emoji and nothing else renders as
/// oversized glyphs with no bubble. Returns the jumbo font size for one emoji of
/// size [single] (56: 1 → 56, 2 → 44, 3 → 36), or null when the text isn't
/// emoji-only.
double? _jumboEmojiSize(String text, double single) {
  final clusters = text.characters
      .where((cluster) => cluster.trim().isNotEmpty)
      .toList(growable: false);
  if (clusters.isEmpty || clusters.length > 3) return null;
  if (!clusters.every(_emoji.hasMatch)) return null;
  return switch (clusters.length) {
    1 => single,
    2 => single * 11 / 14,
    _ => single * 9 / 14,
  };
}

/// The bundled-asset key for [cluster] (`1f525` for 🔥), or null when
/// Google's animated set has no animation for it.
String? _animatedEmojiKey(String cluster) {
  final key = cluster.runes
      .where((rune) => rune != 0xFE0F)
      .map((rune) => rune.toRadixString(16))
      .join('_');
  return kAnimatedEmojiAssets.contains(key) ? key : null;
}

/// One jumbo glyph: the animated Noto Lottie when bundled, the static
/// glyph otherwise (motion, with a graceful fallback).
Widget _jumboGlyph(BuildContext context, String cluster, double size) {
  final key = _animatedEmojiKey(cluster);
  if (key != null) {
    return Lottie.asset(
      'assets/emoji_animated/$key.json',
      package: 'refraction_ui',
      width: size,
      height: size,
      repeat: true,
      animate: !MediaQuery.disableAnimationsOf(context),
      errorBuilder: (context, error, stackTrace) =>
          _staticJumboGlyph(context, cluster, size),
    );
  }
  return _staticJumboGlyph(context, cluster, size);
}

Widget _staticJumboGlyph(BuildContext context, String cluster, double size) {
  final theme = RefractionTheme.of(context).data;
  return Text(
    cluster,
    style: theme.textStyle.copyWith(
      fontSize: size,
      height: 1.1,
      color: theme.colors.foreground,
    ),
  );
}

/// The text size of the name of a file.
const double _fileNameSize = 13;

/// What an attachment is drawn with, on the surface it lies on.
class _AttachmentLook {
  final RefractionThemeData theme;
  final Color background;
  final Color hoverBackground;
  final Color foreground;
  final Color quiet;
  final Color? borderColor;
  final double borderWidth;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final Color iconBackground;
  final Color iconForeground;
  final Color playBackground;
  final Color playForeground;
  final TextStyle nameStyle;
  final TextStyle detailStyle;
  final Color placeholder;
  final Color scrim;
  final Color onScrim;
  final Color ring;

  const _AttachmentLook._({
    required this.theme,
    required this.background,
    required this.hoverBackground,
    required this.foreground,
    required this.quiet,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.padding,
    required this.iconBackground,
    required this.iconForeground,
    required this.playBackground,
    required this.playForeground,
    required this.nameStyle,
    required this.detailStyle,
    required this.placeholder,
    required this.scrim,
    required this.onScrim,
    required this.ring,
  });

  factory _AttachmentLook.of(
    BuildContext context,
    RefractionChatAttachmentStyle? own, {
    required bool filled,
  }) {
    final theme = RefractionTheme.of(context).data;
    final RefractionThemeData(:colors, resolvedTypography: type) = theme;
    final resolved = RefractionComponentStyle.resolve(context, own);
    final style = filled
        ? resolved?.onFilledBubble?.merge(resolved) ?? resolved
        : resolved;

    final bubble =
        BubbleScope.maybeOf(context) ??
        (filled
            ? BubbleLook.of(
                context,
                RefractionComponentStyle.resolve<RefractionChatBubbleStyle>(
                  context,
                  null,
                ),
                outgoing: true,
                quietIsInk: true,
              )
            : null);
    final surface = bubble?.background ?? colors.background;
    final ink = bubble?.foreground ?? colors.foreground;

    // On a filled bubble the card steps away from the color of the text, so
    // that its words are read better there than on the bubble itself.
    final away = ColorMath.onColor(ink);
    final background =
        style?.background ??
        (filled ? ColorMath.mix(surface, away, 0.12) : colors.card);
    final foreground =
        style?.foreground ?? (filled ? ink : colors.cardForeground);
    final hoverBackground =
        style?.hoverBackground ??
        ColorMath.mix(background, filled ? away : ink, filled ? 0.1 : 0.04);
    final quiet =
        style?.mutedForeground ??
        (filled
            ? bubble!.quiet
            : ColorMath.readableOn(colors.mutedForeground, [
                background,
                hoverBackground,
                surface,
              ]));

    return _AttachmentLook._(
      theme: theme,
      background: background,
      hoverBackground: hoverBackground,
      foreground: foreground,
      quiet: quiet,
      borderColor: style?.borderColor ?? (filled ? null : colors.border),
      borderWidth: style?.borderWidth ?? theme.lineWidth,
      borderRadius:
          style?.borderRadius ??
          BorderRadius.circular(math.max(0, bubbleRadius(theme) - bubbleInset)),
      padding: style?.padding ?? EdgeInsets.all(theme.spacingSm),
      iconBackground:
          style?.iconBackground ??
          (filled ? ColorMath.mix(surface, ink, 0.16) : colors.primarySoft),
      iconForeground:
          style?.iconForeground ??
          (filled ? ink : colors.primarySoftForeground),
      // The play button lies on the bubble itself, where the soft fill of the
      // file icon can be the color of the bubble.
      playBackground:
          style?.iconBackground ??
          (filled ? ColorMath.mix(surface, ink, 0.16) : colors.primary),
      playForeground:
          style?.iconForeground ?? (filled ? ink : colors.primaryForeground),
      nameStyle: type.label
          .copyWith(
            color: foreground,
            fontSize: _fileNameSize,
            height: type.body.height,
          )
          .merge(style?.nameStyle),
      detailStyle: type.caption
          .copyWith(
            color: quiet,
            fontFeatures: const [FontFeature.tabularFigures()],
          )
          .merge(style?.detailStyle),
      placeholder: style?.placeholderColor ?? ColorMath.mix(surface, ink, 0.1),
      // token-check: allow it has to be dark over any picture, in any theme
      scrim: style?.scrimColor ?? Colors.black.withValues(alpha: 0.6),
      // token-check: allow the words on that dark layer
      onScrim: style?.onScrimColor ?? Colors.white,
      // The theme's ring is the fill of the reader's own bubble.
      ring: style?.focusRingColor ?? (filled ? ink : colors.ring),
    );
  }
}

/// Renders a single chat attachment by type: image tile, video tile with a
/// play affordance, audio row, or a file card. Used by
/// [RefractionChatBubble]; also the shared attachment renderer for
/// `RefractionConversation` and `RefractionThreadView`.
///
/// With [onTap] it is one button, for the pointer and for the keyboard.
class RefractionChatAttachmentView extends StatelessWidget {
  /// The attachment to render.
  final RefractionChatAttachment attachment;

  /// Optional image-loading seam.
  final RefractionChatImageBuilder? imageBuilder;

  /// Optional tap handler (viewer/player/share).
  final RefractionChatAttachmentTap? onTap;

  /// Maximum tile width.
  final double maxWidth;

  /// Whether text/icons sit on a filled (primary) bubble — flips muted
  /// colors so overlays stay readable.
  final bool onFilledBubble;

  /// The look of this one attachment. What it leaves out comes from the
  /// [RefractionChatAttachmentStyle] of the theme, and then from its tokens.
  final RefractionChatAttachmentStyle? style;

  /// Creates an attachment view.
  const RefractionChatAttachmentView({
    super.key,
    required this.attachment,
    this.imageBuilder,
    this.onTap,
    this.maxWidth = 320,
    this.onFilledBubble = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final look = _AttachmentLook.of(context, style, filled: onFilledBubble);
    if (attachment.isImage || attachment.isVideo) {
      return _MediaTile(
        attachment: attachment,
        imageBuilder: imageBuilder,
        onTap: onTap,
        width: maxWidth,
        borderRadius: look.borderRadius,
        look: look,
      );
    }
    if (attachment.isAudio) {
      return _AudioRow(attachment: attachment, onTap: onTap, look: look);
    }
    return _FileCard(attachment: attachment, onTap: onTap, look: look);
  }
}

/// The bubble of a chat message: text, media (image/video grid),
/// audio, and file attachments, with an optional author header, caption, and
/// timestamp/status footer. One renderer per message — apps compose a
/// transcript by listing bubbles.
///
/// The message [text] doubles as the media caption when attachments are
/// present (one caption per message).
class RefractionChatBubble extends StatelessWidget {
  /// Message text; renders as the caption under media when
  /// [attachments] are present.
  final String text;

  /// Attachments to render above the text.
  final List<RefractionChatAttachment> attachments;

  /// A sticker message (no bubble, oversized, animated when
  /// the sticker's builder animates — e.g. the bundled Lottie pack). When
  /// set, [attachments] and [text] are ignored.
  final EmojiSticker? sticker;

  /// A message of the reader's own, in a primary bubble at the end of the line,
  /// when true; one that came in, in a muted bubble at its start, when false.
  final bool outgoing;

  /// Optional author header (incoming group chats).
  final String? authorName;

  /// Optional creation time, shown in the footer.
  final DateTime? createdAt;

  /// Optional delivery status, shown as ticks on outgoing messages.
  final RefractionChatMessageStatus? status;

  /// Optional image-loading seam for media tiles.
  final RefractionChatImageBuilder? imageBuilder;

  /// Optional attachment tap handler. Without it, a web page opens an
  /// attachment in a new tab and shows every picture; with it, more than four
  /// pictures are shown as four and a number.
  final RefractionChatAttachmentTap? onAttachmentTap;

  /// Whether emoji that are sent alone are drawn as the package's moving
  /// pictures, and not as the platform draws them.
  final bool emojiArtwork;

  /// Maximum bubble width.
  final double maxWidth;

  /// The look of this one bubble. What it leaves out comes from the
  /// [RefractionChatBubbleStyle] of the theme, and then from its tokens.
  final RefractionChatBubbleStyle? style;

  /// Creates a chat bubble.
  const RefractionChatBubble({
    super.key,
    this.text = '',
    this.attachments = const [],
    this.sticker,
    this.outgoing = false,
    this.authorName,
    this.createdAt,
    this.status,
    this.imageBuilder,
    this.onAttachmentTap,
    this.emojiArtwork = false,
    this.maxWidth = 320,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, this.style);
    final sticker = this.sticker;

    // Sticker messages and emoji-only messages (1–3
    // emoji, nothing else) render oversized with no bubble background.
    if (sticker != null) {
      final size = style?.stickerSize ?? 96;
      return _buildUnbubbled(
        context,
        style,
        child: Semantics(
          label: sticker.label,
          child:
              sticker.builder?.call(context, size) ??
              Text(
                sticker.glyph ?? '',
                style: TextStyle(fontSize: size * 2 / 3, height: 1.1),
              ),
        ),
      );
    }
    final jumboSize = attachments.isEmpty
        ? _jumboEmojiSize(text, style?.emojiSize ?? 56)
        : null;
    if (jumboSize != null) {
      return _buildUnbubbled(
        context,
        style,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final cluster in text.characters)
              if (cluster.trim().isNotEmpty)
                emojiArtwork
                    ? _jumboGlyph(context, cluster, jumboSize)
                    : _staticJumboGlyph(context, cluster, jumboSize),
          ],
        ),
      );
    }

    final theme = RefractionTheme.of(context).data;
    final look = BubbleLook.of(
      context,
      style,
      outgoing: outgoing,
      quietIsInk: true,
    );
    final media = [
      for (final a in attachments)
        if (a.isImage || a.isVideo) a,
    ];
    final files = [
      for (final a in attachments)
        if (!a.isImage && !a.isVideo) a,
    ];
    final hasMedia = media.isNotEmpty;
    // Media bubbles pad tight so tiles reach the bubble edge; their words keep
    // the distance they have in every other bubble.
    final words = EdgeInsets.symmetric(
      horizontal: hasMedia ? theme.spacingMd - bubbleInset : 0,
    );
    final footer = _footer(look, style);
    // As wide as what is in it: the footer alone would take all there is.
    Widget fitted(Widget child) =>
        !hasMedia && files.isNotEmpty ? IntrinsicWidth(child: child) : child;

    return Align(
      alignment: _side,
      child: Container(
        margin: EdgeInsets.only(bottom: theme.spacingSm),
        constraints: BoxConstraints(maxWidth: maxWidth),
        padding: hasMedia ? const EdgeInsets.all(bubbleInset) : look.padding,
        decoration: look.decoration,
        child: BubbleScope(
          look: look,
          child: DefaultTextStyle.merge(
            style: look.textStyle,
            child: SelectableWords(
              child: fitted(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (authorName != null)
                      Padding(
                        padding: words.copyWith(
                          top: hasMedia ? 2 : 0,
                          bottom: hasMedia || files.isNotEmpty ? 4 : 0,
                        ),
                        child: Text(
                          authorName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: look.authorStyle,
                        ),
                      ),
                    if (hasMedia)
                      _MediaGrid(
                        media: media,
                        imageBuilder: imageBuilder,
                        onTap: onAttachmentTap,
                        maxWidth: maxWidth - 2 * bubbleInset,
                        look: _AttachmentLook.of(
                          context,
                          null,
                          filled: outgoing,
                        ),
                      ),
                    for (final (index, attachment) in files.indexed)
                      Padding(
                        padding: EdgeInsets.only(
                          top: index > 0 || hasMedia ? bubbleInset : 0,
                        ),
                        child: RefractionChatAttachmentView(
                          attachment: attachment,
                          imageBuilder: imageBuilder,
                          onTap: onAttachmentTap,
                          maxWidth: maxWidth - 2 * bubbleInset,
                          onFilledBubble: outgoing,
                        ),
                      ),
                    if (attachments.isEmpty)
                      // Beside a short message, below a long one.
                      Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.end,
                        spacing: theme.spacingSm,
                        children: [if (text.isNotEmpty) Text(text), ?footer],
                      )
                    else ...[
                      if (text.isNotEmpty)
                        Padding(
                          padding: words.copyWith(top: 6),
                          child: Text(text),
                        ),
                      if (footer != null)
                        Padding(
                          padding: words.copyWith(
                            top: 2,
                            bottom: hasMedia ? 2 : 0,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            heightFactor: 1,
                            child: footer,
                          ),
                        )
                      else if (hasMedia && text.isNotEmpty)
                        const SizedBox(height: bubbleInset),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  AlignmentGeometry get _side => outgoing
      ? AlignmentDirectional.centerEnd
      : AlignmentDirectional.centerStart;

  Widget? _footer(BubbleLook look, RefractionChatBubbleStyle? style) {
    final status = outgoing ? this.status : null;
    if (createdAt == null && status == null) return null;
    return _BubbleFooter(
      createdAt: createdAt,
      status: status,
      outgoing: outgoing && look.background != style?.footerBackground,
      look: look,
      style:
          (outgoing ? style?.outgoing : style?.incoming)?.merge(style) ?? style,
    );
  }

  /// Renders content without the bubble background (stickers, jumbo emoji),
  /// keeping alignment and putting the footer in a subtle chip so it stays
  /// readable on the page.
  Widget _buildUnbubbled(
    BuildContext context,
    RefractionChatBubbleStyle? style, {
    required Widget child,
  }) {
    final theme = RefractionTheme.of(context).data;
    final look = BubbleLook.of(
      context,
      RefractionChatBubbleStyle(
        background: style?.footerBackground ?? theme.colors.muted,
        foreground: theme.colors.foreground,
        timeStyle: style?.timeStyle,
      ),
      outgoing: false,
    );
    final footer = _footer(look, style);
    return Align(
      alignment: _side,
      child: Padding(
        padding: EdgeInsets.only(bottom: theme.spacingSm),
        child: Column(
          crossAxisAlignment: outgoing
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            child,
            if (footer != null)
              Container(
                margin: const EdgeInsets.only(top: bubbleInset),
                padding: EdgeInsets.symmetric(
                  horizontal: theme.spacingSm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: look.background,
                  borderRadius: BorderRadius.circular(theme.radiusPill),
                ),
                child: footer,
              ),
          ],
        ),
      ),
    );
  }
}

/// Time + delivery ticks, in one quiet line.
class _BubbleFooter extends StatelessWidget {
  final DateTime? createdAt;
  final RefractionChatMessageStatus? status;

  /// Whether it lies on the reader's own bubble.
  final bool outgoing;
  final BubbleLook look;
  final RefractionChatBubbleStyle? style;

  const _BubbleFooter({
    required this.createdAt,
    required this.status,
    required this.outgoing,
    required this.look,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final colors = RefractionTheme.of(context).data.colors;
    // A mark, not text, so it takes less contrast to be seen.
    Color seen(Color color) =>
        ColorMath.readableOn(color, [look.background], minimum: 3);
    // On the reader's own bubble the colour stays close to that of the text,
    // so that the mark is seen on any primary colour.
    Color mark(Color color, double share) =>
        outgoing ? ColorMath.mix(look.foreground, color, share) : seen(color);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        if (createdAt case final time?)
          Text(formatTimeOf(time, use24Hour: true), style: look.timeStyle),
        if (status case final status?)
          RefractionIcon(
            switch (status) {
              RefractionChatMessageStatus.sending =>
                RefractionIcons.pendingLabelled,
              RefractionChatMessageStatus.sent =>
                RefractionIcons.messageSentLabelled,
              RefractionChatMessageStatus.delivered ||
              RefractionChatMessageStatus.read =>
                RefractionIcons.messageReadLabelled,
              RefractionChatMessageStatus.failed =>
                RefractionIcons.messageFailedLabelled,
            },
            semanticLabel: switch (status) {
              RefractionChatMessageStatus.sending => 'Sending',
              RefractionChatMessageStatus.sent => 'Sent',
              RefractionChatMessageStatus.delivered => 'Delivered',
              RefractionChatMessageStatus.read => 'Read',
              RefractionChatMessageStatus.failed => 'Not sent',
            },
            size: style?.statusIconSize ?? 14,
            color: switch (status) {
              RefractionChatMessageStatus.read =>
                style?.readColor ?? mark(colors.info, 0.25),
              RefractionChatMessageStatus.failed =>
                style?.failedColor ?? mark(colors.destructive, 0.2),
              _ => look.quiet,
            },
          ),
      ],
    );
  }
}

/// The media grid: 1 large tile, 2 side-by-side, 3–4 in a 2×2
/// grid, 5+ as 2×2 with a "+N" overflow tile. The grid has the corners, its
/// tiles have none.
class _MediaGrid extends StatelessWidget {
  static const double _gap = 2;

  final List<RefractionChatAttachment> media;
  final RefractionChatImageBuilder? imageBuilder;
  final RefractionChatAttachmentTap? onTap;
  final double maxWidth;
  final _AttachmentLook look;

  const _MediaGrid({
    required this.media,
    required this.imageBuilder,
    required this.onTap,
    required this.maxWidth,
    required this.look,
  });

  Widget _tile(
    RefractionChatAttachment attachment, {
    required double width,
    int more = 0,
    bool square = false,
  }) => _MediaTile(
    attachment: attachment,
    imageBuilder: imageBuilder,
    onTap: onTap,
    width: width,
    borderRadius: square ? BorderRadius.zero : look.borderRadius,
    look: look,
    more: more,
  );

  @override
  Widget build(BuildContext context) {
    if (media.length == 1) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: 260),
        child: _tile(media.single, width: maxWidth),
      );
    }

    // Only an app that opens them itself can also show the ones left out.
    final shown = onTap == null ? media : media.take(4).toList(growable: false);
    final overflow = media.length - shown.length;
    return ClipRRect(
      borderRadius: look.borderRadius,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          for (var row = 0; row < shown.length; row += 2)
            Row(
              spacing: _gap,
              children: [
                for (var i = row; i < math.min(row + 2, shown.length); i++)
                  Expanded(
                    child: AspectRatio(
                      // A third picture alone in its row is a wide one, not a
                      // square as high as both rows together.
                      aspectRatio: i.isEven && i == shown.length - 1 ? 2 : 1,
                      child: _tile(
                        shown[i],
                        width: maxWidth / 2,
                        more: i == shown.length - 1 ? overflow : 0,
                        square: true,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// What opens [attachment]: the app's own [onTap], or else the web page, in a
/// new tab. Null where there is no way to open it.
VoidCallback? _opener(
  RefractionChatAttachment attachment,
  RefractionChatAttachmentTap? onTap,
) {
  if (onTap != null) return () => onTap(attachment);
  final address = linkAddress(attachment.url);
  final browser = linkBrowser;
  if (address == null || browser == null) return null;
  return () => browser.follow(address, newTab: true);
}

/// Makes [builder] one button that opens [attachment], or leaves it a picture
/// where there is nothing to open.
Widget _openable({
  required RefractionChatAttachment attachment,
  required RefractionChatAttachmentTap? onTap,
  required PressableBuilder builder,
}) {
  final open = _opener(attachment, onTap);
  return open == null
      ? Builder(builder: (context) => builder(context, false, false))
      : Pressable(onPressed: open, builder: builder);
}

Widget _defaultChatImage(
  BuildContext context,
  RefractionChatAttachment attachment,
) {
  final url = attachment.url;
  Widget broken(BuildContext context, Object error, StackTrace? stackTrace) =>
      const _MediaPlaceholder(icon: RefractionIcons.messageBrokenImage);
  // The room is there before the picture, so the talk does not jump.
  Widget loading(
    BuildContext context,
    Widget child,
    int? frame,
    bool wasSynchronous,
  ) => frame != null || wasSynchronous
      ? child
      : const _MediaPlaceholder(icon: RefractionIcons.messageImage);
  if (url.startsWith('http://') || url.startsWith('https://')) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      frameBuilder: loading,
      errorBuilder: broken,
    );
  }
  // A picture that is in its own address, as a browser shows one.
  final data = url.startsWith('data:') ? Uri.tryParse(url)?.data : null;
  if (data != null) {
    return Image.memory(
      data.contentAsBytes(),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      frameBuilder: loading,
      errorBuilder: broken,
    );
  }
  if (url.isEmpty) {
    return const _MediaPlaceholder(icon: RefractionIcons.messageImage);
  }
  return Image.file(
    File(url),
    fit: BoxFit.cover,
    excludeFromSemantics: true,
    frameBuilder: loading,
    errorBuilder: broken,
  );
}

/// Neutral tile used when an image can't be loaded or has no source.
class _MediaPlaceholder extends StatelessWidget {
  final RefractionIconShape icon;

  const _MediaPlaceholder({required this.icon});

  @override
  Widget build(BuildContext context) {
    final bubble = BubbleScope.maybeOf(context);
    final colors = RefractionTheme.of(context).data.colors;
    // As low as it may be, not as high as there is room.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _MediaTile.minHeight),
      child: Center(
        heightFactor: 1,
        child: RefractionIcon(
          icon,
          size: 24,
          color: bubble?.quiet ?? colors.mutedForeground,
        ),
      ),
    );
  }
}

/// A picture, or a video with the button that says it can be played.
class _MediaTile extends StatelessWidget {
  static const double minHeight = 120;

  final RefractionChatAttachment attachment;
  final RefractionChatImageBuilder? imageBuilder;
  final RefractionChatAttachmentTap? onTap;
  final double width;
  final BorderRadius borderRadius;
  final _AttachmentLook look;

  /// How many more pictures there are than the grid shows.
  final int more;

  const _MediaTile({
    required this.attachment,
    required this.imageBuilder,
    required this.onTap,
    required this.width,
    required this.borderRadius,
    required this.look,
    this.more = 0,
  });

  Widget _video(BuildContext context, {required bool hovered}) {
    final play = hovered
        ? Color.alphaBlend(look.scrim, look.scrim.withValues(alpha: 0.4))
        : look.scrim;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: minHeight),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (imageBuilder != null)
            Positioned.fill(child: imageBuilder!(context, attachment)),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: play, shape: BoxShape.circle),
            child: RefractionIcon(
              RefractionIcons.messagePlay,
              color: look.onScrim,
              size: 32,
            ),
          ),
          PositionedDirectional(
            start: look.theme.spacingSm,
            bottom: look.theme.spacingSm,
            child: _OverlayChip(
              icon: RefractionIcons.messageVideo,
              label: attachment.size != null
                  ? fileSizeText(attachment.size!)
                  : 'Video',
              look: look,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _openable(
      attachment: attachment,
      onTap: onTap,
      builder: (context, hovered, focused) => Semantics(
        label: attachment.name,
        image: true,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          // Always there, if only empty: a decoration that comes and goes loads
          // the picture anew.
          decoration:
              focusRing(
                shown: focused,
                color: look.ring,
                width: look.theme.focusRingWidth,
                borderRadius: borderRadius,
                gap: -look.theme.focusRingWidth,
              ) ??
              const BoxDecoration(),
          child: ClipRRect(
            borderRadius: borderRadius,
            child: ColoredBox(
              color: look.placeholder,
              child: SizedBox(
                width: width,
                child: Stack(
                  fit: StackFit.passthrough,
                  children: [
                    if (attachment.isVideo)
                      _video(context, hovered: hovered)
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: minHeight),
                        child: (imageBuilder ?? _defaultChatImage)(
                          context,
                          attachment,
                        ),
                      ),
                    if (more > 0)
                      Positioned.fill(
                        child: ColoredBox(
                          color: look.scrim,
                          child: Center(
                            child: Text(
                              '+$more',
                              style: look.theme.resolvedTypography.title
                                  .copyWith(color: look.onScrim),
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
    );
  }
}

/// Small dark pill overlaid on media (size/duration labels).
class _OverlayChip extends StatelessWidget {
  final RefractionIconShape icon;
  final String label;
  final _AttachmentLook look;

  const _OverlayChip({
    required this.icon,
    required this.label,
    required this.look,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: look.scrim,
        borderRadius: BorderRadius.circular(look.theme.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          RefractionIcon(icon, size: 14, color: look.onScrim),
          Text(label, style: look.detailStyle.copyWith(color: look.onScrim)),
        ],
      ),
    );
  }
}

class _FileCard extends StatelessWidget {
  final RefractionChatAttachment attachment;
  final RefractionChatAttachmentTap? onTap;
  final _AttachmentLook look;

  const _FileCard({
    required this.attachment,
    required this.onTap,
    required this.look,
  });

  @override
  Widget build(BuildContext context) {
    final theme = look.theme;
    final corner = look.borderRadius.topLeft.x;
    final border = look.borderColor;
    return _openable(
      attachment: attachment,
      onTap: onTap,
      builder: (context, hovered, focused) => AnimatedContainer(
        duration: motionOf(context),
        curve: theme.motionCurve,
        padding: look.padding,
        decoration: BoxDecoration(
          color: hovered ? look.hoverBackground : look.background,
          borderRadius: look.borderRadius,
          border: border == null || look.borderWidth <= 0
              ? null
              : Border.all(color: border, width: look.borderWidth),
        ),
        foregroundDecoration: focusRing(
          shown: focused,
          color: look.ring,
          width: theme.focusRingWidth,
          borderRadius: look.borderRadius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: look.iconBackground,
                borderRadius: BorderRadius.circular(
                  math.max(0, corner - theme.spacingSm / 2),
                ),
              ),
              child: RefractionIcon(
                fileKindShape(fileKind(attachment.name, attachment.type)),
                size: 20,
                color: look.iconForeground,
              ),
            ),
            SizedBox(width: theme.spacingSm + 2),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    attachment.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: look.nameStyle,
                  ),
                  if (attachment.size != null)
                    Text(
                      fileSizeText(attachment.size!),
                      style: look.detailStyle,
                    ),
                ],
              ),
            ),
            // Nothing to fetch where nothing opens it.
            if (_opener(attachment, onTap) != null) ...[
              SizedBox(width: theme.spacingMd),
              RefractionIcon(
                RefractionIcons.download,
                color: look.quiet,
                size: 18,
              ),
              SizedBox(width: theme.spacingXs),
            ],
          ],
        ),
      ),
    );
  }
}

class _AudioRow extends StatelessWidget {
  final RefractionChatAttachment attachment;
  final RefractionChatAttachmentTap? onTap;
  final _AttachmentLook look;

  const _AudioRow({
    required this.attachment,
    required this.onTap,
    required this.look,
  });

  @override
  Widget build(BuildContext context) {
    final theme = look.theme;
    final radius = BorderRadius.circular(theme.radiusPill);
    return _openable(
      attachment: attachment,
      onTap: onTap,
      builder: (context, hovered, focused) => Container(
        padding: const EdgeInsets.symmetric(vertical: 2),
        foregroundDecoration: focusRing(
          shown: focused,
          color: look.ring,
          width: theme.focusRingWidth,
          borderRadius: radius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: motionOf(context),
              curve: theme.motionCurve,
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: hovered
                    ? ColorMath.mix(
                        look.playBackground,
                        look.playForeground,
                        0.12,
                      )
                    : look.playBackground,
                shape: BoxShape.circle,
              ),
              child: RefractionIcon(
                RefractionIcons.messagePlay,
                size: 24,
                color: look.playForeground,
              ),
            ),
            SizedBox(width: theme.spacingSm + 2),
            Flexible(
              // The line is as wide as the words under it, not as the room.
              child: IntrinsicWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 4,
                      constraints: const BoxConstraints(minWidth: 120),
                      decoration: BoxDecoration(
                        color: look.quiet.withValues(alpha: 0.35),
                        borderRadius: radius,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      attachment.size != null
                          ? fileSizeText(attachment.size!)
                          : attachment.name,
                      // The size alone does not say what the sound is.
                      semanticsLabel: attachment.size != null
                          ? '${attachment.name}, ${fileSizeText(attachment.size!)}'
                          : null,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: look.detailStyle,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: theme.spacingSm),
            RefractionIcon(
              RefractionIcons.messageSound,
              color: look.quiet,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

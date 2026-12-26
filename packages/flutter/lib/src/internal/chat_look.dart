import 'package:flutter/material.dart';

import '../components/button.dart';
import '../components/chat.dart';
import '../components/chat_bubble.dart';
import '../components/composer.dart';
import '../components/markdown_renderer.dart';
import '../components/thread_view.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'focus_ring.dart';
import 'message_bubble.dart';
import 'theme_measures.dart';

/// What a [RefractionChat] is drawn with: its style, and the tokens of the
/// theme for what that leaves out.
class ChatLook {
  factory ChatLook.of(BuildContext context, RefractionChatStyle? own) {
    final theme = context.refractionTheme;
    return ChatLook._(
      theme,
      RefractionComponentStyle.resolve(context, own),
      theme.componentStyle<RefractionThreadViewStyle>(),
    );
  }

  const ChatLook._(this.theme, this.style, this.message);

  final RefractionThemeData theme;
  final RefractionChatStyle? style;

  /// A message has the face, the name, the time and the reactions of one in a
  /// thread.
  final RefractionThreadViewStyle? message;

  Color get background => style?.background ?? theme.colors.background;
  Color get foreground => style?.foreground ?? theme.colors.foreground;
  Color get ringColor => style?.focusRingColor ?? theme.colors.ring;
  BorderRadius get borderRadius =>
      style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
  Color get listBackground =>
      style?.listBackground ?? theme.colors.surfaceSubtle;
  Color get threadBackground => style?.threadBackground ?? background;
  double get listWidth => style?.listWidth ?? 224;
  double get threadWidth => style?.threadWidth ?? 320;
  double get headerHeight => style?.headerHeight ?? 48;

  /// The outline, and the lines between the columns.
  BorderSide get line => switch (style?.borderWidth ?? theme.lineWidth) {
    0 => BorderSide.none,
    final width => BorderSide(
      color: style?.borderColor ?? theme.colors.border,
      width: width,
    ),
  };

  Duration motionIn(BuildContext context) => motionOf(context, style?.duration);

  TextStyle get titleStyle => theme.resolvedTypography.body
      .copyWith(color: foreground, fontWeight: FontWeight.w600)
      .merge(style?.titleStyle);

  TextStyle get textStyle => theme.resolvedTypography.body
      .copyWith(color: foreground)
      .merge(message?.textStyle)
      .merge(style?.textStyle);

  TextStyle get caption => theme.resolvedTypography.caption;

  /// Behind a message under the pointer.
  Color get hoverFill =>
      message?.hoverBackground ??
      ColorMath.mix(background, theme.colors.muted, 0.5);

  /// What a word of a message can stand on.
  List<Color> get _surfaces => [background, threadBackground, hoverFill];

  /// The time, and that a message was edited.
  TextStyle get quiet => caption
      .copyWith(
        color: ColorMath.readableOn(theme.colors.mutedForeground, _surfaces),
        fontFeatures: const [FontFeature.tabularFigures()],
      )
      .merge(message?.timeStyle);

  Color get typing =>
      style?.typingColor ??
      ColorMath.readableOn(theme.colors.mutedForeground, _surfaces, minimum: 3);
  Color get empty =>
      style?.emptyColor ??
      ColorMath.readableOn(theme.colors.mutedForeground, [background]);
  Color get link =>
      style?.linkColor ??
      ColorMath.readableOn(theme.colors.primaryText, _surfaces);
  Color get error =>
      style?.errorColor ??
      ColorMath.readableOn(theme.colors.destructiveText, _surfaces);

  Color get actionBackground => style?.actionBackground ?? background;
  Color get actionForeground =>
      style?.actionForeground ??
      ColorMath.readableOn(theme.colors.mutedForeground, [
        actionBackground,
        ..._surfaces,
      ]);
  Color get actionHoverForeground => style?.actionHoverForeground ?? foreground;
  Color get actionHoverBackground =>
      style?.actionHoverBackground ?? theme.colors.muted;

  /// Reply, React, Edit and Delete.
  RefractionButtonStyle actionStyle({bool destructive = false}) {
    final hovered = destructive
        ? style?.errorColor ??
              ColorMath.readableOn(theme.colors.destructiveText, [
                actionHoverBackground,
              ])
        : actionHoverForeground;
    return RefractionButtonStyle(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      foreground: actionForeground,
      hoverForeground: hovered,
      hoverBackground: actionHoverBackground,
      focusRingColor: ringColor,
      textStyle: TextStyle(fontSize: caption.fontSize),
    );
  }

  Color get quoteBackground => style?.quoteBackground ?? theme.colors.muted;
  Color get quoteHoverBackground =>
      style?.quoteHoverBackground ??
      ColorMath.mix(quoteBackground, theme.colors.foreground, 0.06);
  Color get quoteForeground =>
      style?.quoteForeground ??
      ColorMath.readableOn(theme.colors.mutedForeground, [
        quoteBackground,
        quoteHoverBackground,
      ]);
  Color get quoteLine =>
      style?.quoteBorderColor ?? theme.colors.foreground.withValues(alpha: 0.2);
  BorderRadius get quoteRadius =>
      style?.quoteBorderRadius ?? _inset(theme.radiusMd);

  static BorderRadius _inset(double radius) =>
      BorderRadius.circular(radius > 2 ? radius - 2 : 0);

  /// The bubble of the reader's own messages, a softer one than that of a
  /// conversation between people: next to it an answer has none.
  BubbleLook bubbleIn(BuildContext context) {
    final soft = RefractionChatBubbleStyle(
      background: theme.colors.primarySoft,
      foreground: foreground,
      textStyle: textStyle.copyWith(
        color: style?.bubble?.foreground ?? foreground,
      ),
    );
    return BubbleLook.of(
      context,
      style?.bubble?.merge(soft) ?? soft,
      outgoing: true,
    );
  }

  /// Pictures and files under a message.
  RefractionChatAttachmentStyle get attachmentStyle {
    final corners = RefractionChatAttachmentStyle(
      borderRadius: style?.mediaBorderRadius ?? _inset(theme.radiusMd),
      foreground: foreground,
      focusRingColor: ringColor,
    );
    return message?.attachment?.merge(corners) ?? corners;
  }

  /// The markdown of a message. On a [bubble] everything has the color of its
  /// text.
  RefractionMarkdownRendererStyle markdownStyle(BubbleLook? bubble) {
    final words = bubble?.textStyle ?? textStyle;
    if (bubble == null) {
      return RefractionMarkdownRendererStyle(textStyle: words, blockSpacing: 6);
    }
    final ink = TextStyle(color: bubble.foreground);
    final tint = bubble.foreground.withValues(alpha: 0.08);
    return RefractionMarkdownRendererStyle(
      textStyle: words,
      blockSpacing: 6,
      headingStyle: ink,
      linkStyle: ink.copyWith(decoration: TextDecoration.underline),
      linkHoverStyle: ink,
      codeStyle: ink.copyWith(backgroundColor: tint),
      codeBlockStyle: ink,
      codeBlockBackground: tint,
      quoteStyle: ink,
      markerStyle: ink,
    );
  }

  /// The card of the composer.
  RefractionComposerStyle composerStyle({required bool focused}) {
    final colors = theme.colors;
    final own = style?.composer;
    final card = RefractionComposerStyle(
      background: background,
      foreground: foreground,
      borderColor: focused ? ringColor : colors.input,
      hoverBorderColor: focused
          ? ringColor
          : colors.foreground.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(bubbleRadius(theme)),
      shadow: theme.elevationSm,
      padding: EdgeInsets.zero,
      sendSize: 36,
      errorColor: style?.errorColor,
      errorBackground: style?.errorBackground,
    );
    return own?.merge(card) ?? card;
  }
}

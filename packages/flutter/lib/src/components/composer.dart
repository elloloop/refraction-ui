import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../core/composer_core.dart';
import '../core/composer_types.dart';
import '../internal/field_frame.dart';
import '../internal/field_text.dart';
import '../internal/focus_ring.dart';
import '../internal/menu_look.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_colors.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import '../theme/refraction_typography.dart';

import 'button.dart';
import 'composer_clipboard.dart';
import 'composer_clipboard_browser_stub.dart'
    if (dart.library.js_interop) 'composer_clipboard_browser_web.dart';
import 'dropdown_menu.dart';
import 'emoji_picker.dart' show EmojiData;
import 'tooltip.dart';
import 'editable_emoji_artwork.dart';
import '../data/unicode_emoji.dart';
import '../data/emoji_types.dart';
import '../data/emoji_renderers.dart';
import '../internal/line_icons.dart';
import '../internal/line_icon_progress.dart';

export '../core/composer_core.dart';
export '../core/composer_trigger_engine.dart';
export '../core/composer_types.dart';
export 'composer_clipboard.dart';

/// Density variant for [RefractionComposer] (issue #426 §2.9).
enum ComposerDensity {
  /// Dense secondary surfaces (embedded/toolbar composers). Its 40dp hit
  /// target is an intentional, reviewed exception below the 44dp floor —
  /// never use compact for a primary, kids-facing conversation composer.
  compact,

  /// The default.
  comfortable,

  /// Accessibility-first spacing (kids-safe surfaces, large type).
  spacious,
}

/// The pill's surface treatment (issue #432 Gap 1).
enum ComposerSurface {
  /// A pill on the page background with an outline. The default.
  outlined,

  /// A filled pill on a secondary surface (`colors.muted`) with a hairline
  /// edge, for a calmer look than [outlined].
  filled,
}

/// Fallback accessory-panel height when no soft-keyboard height has been
/// observed yet and none is supplied (issue #432 Gap 3).
const double defaultAccessoryPanelHeight = 300;

/// The resolved sizing rhythm for one [ComposerDensity].
///
/// Every geometric decision in the composer reads from this table — no
/// magic numbers inline — so a density swap restyles the whole component.
class ComposerDensityTokens {
  /// Minimum pill height.
  final double minHeight;

  /// The room above and below the text.
  final double paddingVertical;

  /// The room left and right of the text; the row of buttons below it has
  /// half of it.
  final double paddingHorizontal;

  /// Visual/layout size of an action slot.
  final double iconSlotSize;

  /// Tap-target size (decoupled from [iconSlotSize] — bleeds beyond it).
  final double hitTargetSize;

  /// Horizontal spacing between slots and the text area.
  final double gutter;

  /// Text line height in logical pixels (pre text-scaling).
  final double lineHeight;

  /// Font size paired with [lineHeight], in a theme whose body text has the
  /// standard size; both grow and shrink with it.
  final double fontSize;

  const ComposerDensityTokens._({
    required this.minHeight,
    required this.paddingVertical,
    required this.paddingHorizontal,
    required this.iconSlotSize,
    required this.hitTargetSize,
    required this.gutter,
    required this.lineHeight,
    required this.fontSize,
  });

  /// Compact table — 40dp hit target is a documented sub-44 exception.
  static const ComposerDensityTokens compact = ComposerDensityTokens._(
    minHeight: 40,
    paddingVertical: 8,
    paddingHorizontal: 12,
    iconSlotSize: 24,
    hitTargetSize: 40,
    gutter: 4,
    lineHeight: 20,
    // token-check: allow the step of the density, scaled by the theme's text
    fontSize: 14,
  );

  /// Comfortable (default) table.
  static const ComposerDensityTokens comfortable = ComposerDensityTokens._(
    minHeight: 44,
    paddingVertical: 12,
    paddingHorizontal: 16,
    iconSlotSize: 28,
    hitTargetSize: 44,
    gutter: 4,
    lineHeight: 21,
    // token-check: allow the step of the density, scaled by the theme's text
    fontSize: 14,
  );

  /// Spacious table.
  static const ComposerDensityTokens spacious = ComposerDensityTokens._(
    minHeight: 56,
    paddingVertical: 16,
    paddingHorizontal: 20,
    iconSlotSize: 36,
    hitTargetSize: 48,
    gutter: 8,
    lineHeight: 26,
    // token-check: allow the step of the density, scaled by the theme's text
    fontSize: 18,
  );

  /// Resolves the token table for [density].
  static ComposerDensityTokens resolve(ComposerDensity density) {
    switch (density) {
      case ComposerDensity.compact:
        return compact;
      case ComposerDensity.comfortable:
        return comfortable;
      case ComposerDensity.spacious:
        return spacious;
    }
  }
}

/// The look of a [RefractionComposer], down to the pixel. What a field leaves
/// out comes from the theme's tokens, and the sizes from the density.
///
/// ```dart
/// RefractionComposerStyle(
///   borderRadius: BorderRadius.circular(12),
///   sendBackground: const Color(0xFF0B6E4F),
/// )
/// ```
class RefractionComposerStyle
    extends RefractionComponentStyle<RefractionComposerStyle> {
  /// The fill of the pill.
  final Color? background;

  /// The fill of a [ComposerSurface.filled] pill. Defaults to [background].
  final Color? filledBackground;

  /// The fill while the text can only be read. Defaults to [background].
  final Color? readOnlyBackground;

  /// The outline of the pill.
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The outline while there is an error. Defaults to [errorColor].
  final Color? invalidBorderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners of the frame: twice the theme's, 16 pixels at most.
  final BorderRadius? borderRadius;

  /// The ring around the frame while the text has the focus. Defaults to the
  /// theme's ring.
  final Color? focusRingColor;

  /// The shadows under the pill.
  final List<BoxShadow>? shadow;

  /// The room between the pill's edge and what is in it.
  final EdgeInsetsGeometry? padding;

  /// The text.
  final Color? foreground;

  /// The hint while the field is empty.
  final Color? placeholderColor;

  /// The hint while the text can only be read. Defaults to [placeholderColor].
  final Color? readOnlyPlaceholderColor;

  /// The text and the hint, on top of the theme's at the size of the density.
  /// Their colors are [foreground] and [placeholderColor].
  final TextStyle? textStyle;

  /// Behind a mention, a command or another token in the text.
  final Color? tokenBackground;

  /// The letters of a token. Defaults to [foreground].
  final Color? tokenForeground;

  /// The attach button and every [ComposerActionSlot].
  final Color? actionForeground;

  /// The same under the pointer. Defaults to [actionForeground].
  final Color? actionHoverForeground;

  /// The disc behind them under the pointer.
  final Color? actionHoverBackground;

  /// The height and width of the send and the stop button. By default it is
  /// that of an action slot of the density.
  final double? sendSize;

  /// The corners of the send and the stop button. By default they are round.
  final BorderRadius? sendBorderRadius;

  /// The fill of the send button while there is something to send.
  final Color? sendBackground;

  /// The same under the pointer.
  final Color? sendHoverBackground;

  /// Its fill while there is nothing to send.
  final Color? sendDisabledBackground;

  /// Its arrow. By default a color that can be seen on [sendBackground].
  final Color? sendForeground;

  /// Its arrow while there is nothing to send.
  final Color? sendDisabledForeground;

  /// The fill of the stop button. Defaults to that of the send button.
  final Color? stopBackground;

  /// The square in the stop button.
  final Color? stopForeground;

  /// The attach button.
  @Deprecated('Use actionForeground')
  Color? get iconColor => actionForeground;

  /// The send button while there is something to send.
  @Deprecated('Use sendBackground')
  Color? get sendColor => sendBackground;

  /// The stop button.
  @Deprecated('Use stopBackground')
  Color? get stopColor => stopBackground;

  /// What went wrong: the banner, a failed attachment, a counter at zero.
  final Color? errorColor;

  /// Behind an error. Defaults to a tint of [errorColor].
  final Color? errorBackground;

  /// Small words around the text: the counter and the notices.
  final Color? hintColor;

  /// The line above the panel below the pill.
  final Color? dividerColor;

  /// The fill of an attachment and of a notice.
  final Color? chipBackground;

  /// The fill of an attachment that failed. Defaults to [errorBackground].
  final Color? chipErrorBackground;

  /// The name of an attachment.
  final Color? chipForeground;

  /// The sign before that name, and the cross after it.
  final Color? chipIconColor;

  /// The outline of an attachment.
  final Color? chipBorderColor;

  /// The corners of an attachment and of a notice.
  final BorderRadius? chipBorderRadius;

  /// The fill of the panel below the pill.
  final Color? panelBackground;

  /// How much of a disabled composer shows.
  final double? disabledOpacity;

  /// The list of mentions and commands, before the theme's own menu style.
  final RefractionMenuStyle? menu;

  /// Creates a style. Everything is optional.
  const RefractionComposerStyle({
    this.background,
    this.filledBackground,
    this.readOnlyBackground,
    this.borderColor,
    this.hoverBorderColor,
    this.invalidBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.focusRingColor,
    this.shadow,
    this.padding,
    this.foreground,
    this.placeholderColor,
    this.readOnlyPlaceholderColor,
    this.textStyle,
    this.tokenBackground,
    this.tokenForeground,
    Color? actionForeground,
    this.actionHoverForeground,
    this.actionHoverBackground,
    this.sendSize,
    this.sendBorderRadius,
    Color? sendBackground,
    this.sendHoverBackground,
    this.sendDisabledBackground,
    this.sendForeground,
    this.sendDisabledForeground,
    Color? stopBackground,
    this.stopForeground,
    @Deprecated('Use actionForeground') Color? iconColor,
    @Deprecated('Use sendBackground') Color? sendColor,
    @Deprecated('Use stopBackground') Color? stopColor,
    this.errorColor,
    this.errorBackground,
    this.hintColor,
    this.dividerColor,
    this.chipBackground,
    this.chipErrorBackground,
    this.chipForeground,
    this.chipIconColor,
    this.chipBorderColor,
    this.chipBorderRadius,
    this.panelBackground,
    this.disabledOpacity,
    this.menu,
  }) : actionForeground = actionForeground ?? iconColor,
       sendBackground = sendBackground ?? sendColor,
       stopBackground = stopBackground ?? stopColor;

  @override
  RefractionComposerStyle merge(RefractionComposerStyle? other) {
    if (other == null) return this;
    return RefractionComposerStyle(
      background: background ?? other.background,
      filledBackground:
          filledBackground ?? background ?? other.filledBackground,
      readOnlyBackground:
          readOnlyBackground ?? background ?? other.readOnlyBackground,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      invalidBorderColor:
          invalidBorderColor ?? errorColor ?? other.invalidBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      readOnlyPlaceholderColor:
          readOnlyPlaceholderColor ??
          placeholderColor ??
          other.readOnlyPlaceholderColor,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      tokenBackground: tokenBackground ?? other.tokenBackground,
      tokenForeground: tokenForeground ?? foreground ?? other.tokenForeground,
      actionForeground: actionForeground ?? other.actionForeground,
      actionHoverForeground:
          actionHoverForeground ??
          actionForeground ??
          other.actionHoverForeground,
      actionHoverBackground:
          actionHoverBackground ?? other.actionHoverBackground,
      sendSize: sendSize ?? other.sendSize,
      sendBorderRadius: sendBorderRadius ?? other.sendBorderRadius,
      sendBackground: sendBackground ?? other.sendBackground,
      sendHoverBackground:
          sendHoverBackground ?? sendBackground ?? other.sendHoverBackground,
      sendDisabledBackground:
          sendDisabledBackground ?? other.sendDisabledBackground,
      sendForeground: sendForeground ?? other.sendForeground,
      sendDisabledForeground:
          sendDisabledForeground ?? other.sendDisabledForeground,
      stopBackground: stopBackground ?? sendBackground ?? other.stopBackground,
      stopForeground: stopForeground ?? sendForeground ?? other.stopForeground,
      errorColor: errorColor ?? other.errorColor,
      errorBackground: errorBackground ?? other.errorBackground,
      hintColor: hintColor ?? other.hintColor,
      dividerColor: dividerColor ?? other.dividerColor,
      chipBackground: chipBackground ?? other.chipBackground,
      chipErrorBackground:
          chipErrorBackground ?? errorBackground ?? other.chipErrorBackground,
      chipForeground: chipForeground ?? other.chipForeground,
      chipIconColor: chipIconColor ?? other.chipIconColor,
      chipBorderColor: chipBorderColor ?? other.chipBorderColor,
      chipBorderRadius: chipBorderRadius ?? other.chipBorderRadius,
      panelBackground: panelBackground ?? other.panelBackground,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      menu: menu?.merge(other.menu) ?? other.menu,
    );
  }
}

/// What a composer is drawn with: its style first, then the theme's tokens.
class _ComposerLook {
  const _ComposerLook(
    this.theme,
    this.style,
    this.density, {
    required this.fill,
    this.artwork = false,
  });

  /// Whether emoji in the text are painted over.
  final bool artwork;

  final RefractionThemeData theme;
  final RefractionComposerStyle? style;
  final ComposerDensityTokens density;

  /// The fill of the pill in its state now.
  final Color fill;

  static final double _bodySize = const RefractionTypography().body.fontSize!;

  /// A little to spare for what a screen rounds off.
  static const double _readable = ColorMath.textContrast + 0.1;

  /// An icon needs less contrast than text.
  static const double _visible = 3;

  RefractionColors get colors => theme.colors;

  /// The text, at the size of the density in a theme with standard body text.
  TextStyle get textStyle {
    final body = theme.resolvedTypography.body;
    return fieldText(
      body
          .copyWith(
            fontSize:
                density.fontSize * (body.fontSize ?? _bodySize) / _bodySize,
            height: density.lineHeight / density.fontSize,
          )
          .merge(style?.textStyle),
    ).copyWith(color: foreground);
  }

  /// One line of text, before the scaling of the device.
  double get lineHeight {
    final text = textStyle;
    return text.fontSize! *
        (text.height ?? density.lineHeight / density.fontSize);
  }

  TextStyle get caption => theme.resolvedTypography.caption;

  Color get foreground => style?.foreground ?? colors.foreground;
  Color get placeholder =>
      style?.placeholderColor ??
      ColorMath.readableOn(colors.placeholder, [fill], minimum: _readable);
  Color get tokenBackground =>
      style?.tokenBackground ?? colors.primary.withValues(alpha: 0.16);
  Color get tokenForeground => style?.tokenForeground ?? foreground;

  Color get action =>
      style?.actionForeground ??
      ColorMath.readableOn(colors.mutedForeground, [fill], minimum: _visible);
  Color get actionHover =>
      style?.actionHoverForeground ?? style?.actionForeground ?? foreground;
  Color get actionTint =>
      style?.actionHoverBackground ?? colors.foreground.withValues(alpha: 0.08);

  double get sendSize =>
      style?.sendSize ??
      (identical(density, ComposerDensityTokens.comfortable)
          ? _comfortableSendSize
          : density.iconSlotSize);
  BorderRadius get sendRadius =>
      style?.sendBorderRadius ?? BorderRadius.circular(theme.radiusPill);

  /// The fill of the send button, or of the stop button in its place.
  Color sendFill({bool stop = false, bool hovered = false}) {
    if (stop) {
      if (style?.stopBackground case final own?) return own;
    }
    final fill = style?.sendBackground ?? colors.primary;
    if (!hovered) return fill;
    return style?.sendHoverBackground ??
        style?.sendBackground ??
        fill.withValues(alpha: 0.9);
  }

  /// What is drawn on [sendFill].
  Color sendInk({bool stop = false}) {
    if (stop) {
      if (style?.stopForeground case final own?) return own;
      if (style?.stopBackground case final fill?) {
        return ColorMath.onColor(fill);
      }
    }
    if (style?.sendForeground case final own?) return own;
    final fill = style?.sendBackground;
    return fill == null ? colors.primaryForeground : ColorMath.onColor(fill);
  }

  /// With nothing to send. The pill itself may have the fill of muted things,
  /// so it is a shade darker there.
  Color get sendOffFill =>
      style?.sendDisabledBackground ??
      (fill == colors.muted
          ? ColorMath.mix(colors.muted, colors.foreground, 0.08)
          : colors.muted);
  Color get sendOffInk =>
      style?.sendDisabledForeground ??
      ColorMath.readableOn(colors.mutedForeground, [
        sendOffFill,
      ], minimum: _visible);

  /// Small words around the text.
  Color get hint => style?.hintColor ?? colors.mutedForeground;
  Color get divider => style?.dividerColor ?? colors.border;

  /// What went wrong, to be read on the page and on [errorTint].
  Color get error =>
      style?.errorColor ??
      ColorMath.readableOn(colors.destructiveText, [
        colors.background,
        Color.alphaBlend(errorTint, colors.background),
      ], minimum: _readable);
  Color get errorTint =>
      style?.errorBackground ??
      (style?.errorColor ?? colors.destructiveText).withValues(alpha: 0.06);

  Color get chipBackground => style?.chipBackground ?? colors.muted;
  Color get chipErrorTint =>
      style?.chipErrorBackground ??
      style?.errorBackground ??
      (style?.errorColor ?? colors.destructiveText).withValues(alpha: 0.12);
  Color get chipForeground => style?.chipForeground ?? colors.foreground;
  Color get chipBorder =>
      style?.chipBorderColor ?? colors.border.withValues(alpha: 0);
  BorderRadius get chipRadius =>
      style?.chipBorderRadius ?? BorderRadius.circular(theme.radiusSm);

  /// Second in rank, on the fill of a chip.
  Color get chipMuted =>
      style?.chipIconColor ??
      ColorMath.readableOn(colors.mutedForeground, [
        chipBackground,
      ], minimum: _readable);
}

/// Hands the look of a composer to what is in it.
class _ComposerScope extends InheritedWidget {
  const _ComposerScope({required this.look, required super.child});

  final _ComposerLook look;

  static _ComposerLook? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ComposerScope>()?.look;

  @override
  bool updateShouldNotify(_ComposerScope oldWidget) =>
      look.theme != oldWidget.look.theme ||
      look.style != oldWidget.look.style ||
      look.density != oldWidget.look.density ||
      look.fill != oldWidget.look.fill ||
      look.artwork != oldWidget.look.artwork;
}

/// How much of the text colour the outline takes under the pointer.
const double _hoverOutline = 0.25;

/// The roundest the frame's corners are.
const double _maxRadius = 16;

/// How much of the muted colour the filled surface takes, and of the accent
/// the frame while files are held over it.
const double _filledFill = 0.5;
const double _dropFill = 0.06;

/// The room above the attachments and above a notice.
const double _partGap = 12;

/// Between two attachments, and between the parts of one.
const double _chipGap = 6;

/// The least height of a banner, and the lines of its and a notice's words.
const double _bannerHeight = 36;
const double _bannerLine = 20 / 12;
const double _noticeLine = 16 / 12;

/// The send button of the usual density, larger than the icons beside it.
const double _comfortableSendSize = 36;

/// Resolves the platform-default Enter behavior: physical Enter submits on
/// hardware-keyboard modalities and inserts a newline on touch platforms. A
/// browser counts by the device it runs on, so [isWeb] changes nothing: a
/// phone's browser breaks the line as its apps do. Pure function so the matrix is unit-testable.
bool resolveSubmitOnEnter({
  required TargetPlatform platform,
  required bool isWeb,
  bool? override,
}) {
  if (override != null) return override;
  switch (platform) {
    case TargetPlatform.macOS:
    case TargetPlatform.windows:
    case TargetPlatform.linux:
      return true;
    case TargetPlatform.android:
    case TargetPlatform.iOS:
    case TargetPlatform.fuchsia:
      return false;
  }
}

Map<String, String>? _cachedDefaultShortcodes;

/// The default `:shortcode:` table, derived from the shared [EmojiData]
/// dataset: canonical `:aliases:` first, then the snake-cased name, then
/// keywords (first writer wins). Both this table and [RefractionEmojiPicker]
/// consume the same single-source dataset, so a `:code:` and a picker tap
/// always resolve to the same glyph.
Map<String, String> refractionDefaultShortcodes() {
  final cached = _cachedDefaultShortcodes;
  if (cached != null) return cached;
  final map = <String, String>{};
  final all = EmojiData.getAllEmojis();
  // Three global passes so canonical aliases always outrank a name, which
  // outranks a keyword tag (a per-entry loop would let an early entry's
  // keyword shadow a later entry's real shortcode, e.g. `:joy:`).
  for (final entry in all) {
    for (final shortcode in entry.shortcodes) {
      map.putIfAbsent(shortcode.replaceAll(' ', '_'), () => entry.emoji);
    }
  }
  for (final entry in all) {
    map.putIfAbsent(entry.name.replaceAll(' ', '_'), () => entry.emoji);
  }
  for (final entry in all) {
    for (final keyword in entry.keywords) {
      map.putIfAbsent(keyword.replaceAll(' ', '_'), () => entry.emoji);
    }
  }
  return _cachedDefaultShortcodes = Map.unmodifiable(map);
}

/// Every user-visible or assistive string in [RefractionComposer], with
/// English defaults. Override fields via the constructor; override the
/// format methods by subclassing for locales that need different shapes.
class RefractionComposerStrings {
  /// Accessible name of the input (deliberately distinct from the
  /// presentational placeholder — placeholder-as-label fails WCAG).
  final String fieldLabel;

  /// Send button label.
  final String sendLabel;

  /// Stop button label (busy state).
  final String stopLabel;

  /// Attach button label.
  final String attachLabel;

  /// Suggestion listbox label.
  final String suggestionsLabel;

  /// Empty suggestion state. `{query}` in it stands for what was typed.
  final String suggestionsEmpty;

  /// Failed suggestion state.
  final String suggestionsError;

  /// The list while its matches are on their way.
  final String suggestionsLoading;

  /// Accessible name of the whole composer.
  final String composerLabel;

  /// Name of the button that shows the accessory panel.
  final String accessoryPanelLabel;

  /// Retry button in the failed suggestion state, and in the error banner
  /// with [RefractionComposer.onRetry].
  final String retryLabel;

  /// Accessible name of the search of the messages sent before.
  final String historySearchLabel;

  /// The hint in the empty field of that search.
  final String historySearchPlaceholder;

  /// The banner while a sent message is being edited.
  final String editingLabel;

  /// The button in that banner, which leaves the message as it was.
  final String cancelEditLabel;

  /// Transient banner after a clamped paste.
  final String trimmedNotice;

  /// Clipboard read failure (the host also receives the cause).
  final String pasteFailedNotice;

  /// Creates the strings bundle.
  const RefractionComposerStrings({
    this.fieldLabel = 'Message',
    this.sendLabel = 'Send',
    this.stopLabel = 'Stop',
    this.attachLabel = 'Attach a file',
    this.suggestionsLabel = 'Suggestions',
    this.suggestionsEmpty = 'No matches for "{query}"',
    this.suggestionsError = "Couldn't load suggestions",
    this.suggestionsLoading = 'Loading suggestions…',
    this.composerLabel = 'Message composer',
    this.accessoryPanelLabel = 'Emoji and stickers',
    this.retryLabel = 'Retry',
    this.historySearchLabel = 'Search sent messages',
    this.historySearchPlaceholder = 'Search sent messages',
    this.editingLabel = 'Editing message',
    this.cancelEditLabel = 'Cancel edit',
    this.trimmedNotice = 'Pasted text was trimmed to fit the length limit',
    this.pasteFailedNotice =
        'Could not paste the clipboard. Try again or attach a file.',
  });

  /// Accessible label for an attachment chip's remove button.
  String removeAttachmentLabel(String name) => 'Remove attachment $name';

  /// The search of the messages sent before when none of them holds [query].
  String historyNoMatchesLabel(String query) =>
      query.isEmpty ? 'Nothing sent yet' : 'No sent message holds "$query"';

  /// Accessible name of the button that leaves a prefix mode.
  String leavePrefixModeLabel(String mode) => 'Leave $mode';

  /// The words of the character counter.
  String counterSemantics(int remaining) => '$remaining characters remaining';

  /// Live-region announcement of the suggestion result count.
  String suggestionCount(int count) =>
      count == 1 ? '1 suggestion available' : '$count suggestions available';
}

/// What the primary-action slot receives so a send ⇄ stop (or send ⇄ mic)
/// swap is a one-prop concern.
class ComposerPrimaryContext {
  /// Whether the trimmed text is non-empty.
  final bool hasText;

  /// Whether submit is currently allowed.
  final bool canSend;

  /// Whether the host marked the composer busy.
  final bool isBusy;

  /// Creates the context.
  const ComposerPrimaryContext({
    required this.hasText,
    required this.canSend,
    required this.isBusy,
  });
}

/// Builds a leading/trailing action slot.
typedef ComposerSlotBuilder =
    Widget Function(
      BuildContext context,
      RefractionComposerController controller,
    );

/// Builds the primary action (send ⇄ stop ⇄ mic …).
typedef ComposerPrimaryBuilder =
    Widget Function(BuildContext context, ComposerPrimaryContext primary);

/// Arranges the existing editor and action widgets inside the composer surface.
/// Mount each supplied widget once. Keep the editor in a stable location across
/// rebuilds to retain its platform input connection. The supplied primary action
/// retains validation and the existing submit/controller-reset behavior.
typedef ComposerLayoutBuilder =
    Widget Function(
      BuildContext context, {
      required Widget editor,
      required Widget primary,
      Widget? leading,
      Widget? trailing,
    });

/// Full-width editor above a compact toolbar, using composer spacing tokens.
class RefractionComposerStackedLayout extends StatelessWidget {
  const RefractionComposerStackedLayout({
    super.key,
    required this.editor,
    required this.toolbar,
  });

  final Widget editor;
  final Widget toolbar;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: EdgeInsets.symmetric(
          vertical: context.refractionTheme.spacingMd,
        ),
        child: editor,
      ),
      toolbar,
    ],
  );
}

/// Compact actions wrap independently of the trailing primary action.
class RefractionComposerToolbar extends StatelessWidget {
  const RefractionComposerToolbar({
    super.key,
    required this.actions,
    this.primary,
  });
  final List<Widget> actions;
  final Widget? primary;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: actions,
        ),
      ),
      if (primary != null) ...[
        SizedBox(width: context.refractionTheme.spacingMd),
        primary!,
      ],
    ],
  );
}

/// Builds one suggestion overlay row.
typedef ComposerOverlayItemBuilder =
    Widget Function(
      BuildContext context,
      ComposerCandidate candidate, {
      required bool active,
    });

/// Builds the empty overlay state for the current query.
typedef ComposerOverlayEmptyBuilder =
    Widget Function(BuildContext context, String query);

/// Builds the error overlay state with a retry callback.
typedef ComposerOverlayErrorBuilder =
    Widget Function(BuildContext context, String error, VoidCallback retry);

/// [ChangeNotifier] facade over the pure [ComposerCore] — the public
/// imperative API of [RefractionComposer].
///
/// Create one to drive the composer from outside (programmatic inserts,
/// busy/error flags, edit-in-place), or let the widget create an internal
/// one from its props. When you pass a controller, the widget's
/// `maxLength`/`triggers`/`prefixModes`/`history`/`maxHistory`/
/// `collapsePastes` props are ignored — the controller's
/// configuration wins.
class RefractionComposerController extends ChangeNotifier {
  /// The underlying pure-Dart core (advanced use; prefer the controller
  /// methods).
  final ComposerCore core;

  late final void Function() _unsubscribe;
  bool _disposed = false;
  bool _coreNotificationPending = false;
  bool _syncingWidgetFlags = false;
  bool _accessoryPanelOpen = false;

  /// Creates a controller and its core.
  RefractionComposerController({
    String initialValue = '',
    List<ComposerToken> initialTokens = const [],
    int? maxLength,
    List<ComposerTrigger> triggers = const [],
    List<ComposerPrefixMode> prefixModes = const [],
    List<ComposerHistoryEntry> history = const [],
    int maxHistory = 500,
    ComposerPasteCollapse? collapsePastes,
    Map<String, String>? shortcodes,
    int? maxAttachments,
    int? maxAttachmentSizeBytes,
    bool Function(ComposerAttachment draft)? acceptAttachment,
    ComposerDraftStore? draftStore,
    String? draftKey,
    String? replyToMessageId,
    DateTime Function()? now,
    String Function()? generateId,
  }) : core = ComposerCore(
         initialValue: initialValue,
         initialTokens: initialTokens,
         maxLength: maxLength,
         triggers: triggers,
         prefixModes: prefixModes,
         history: history,
         maxHistory: maxHistory,
         collapsePastes: collapsePastes,
         shortcodes: shortcodes ?? refractionDefaultShortcodes(),
         maxAttachments: maxAttachments,
         maxAttachmentSizeBytes: maxAttachmentSizeBytes,
         acceptAttachment: acceptAttachment,
         draftStore: draftStore,
         draftKey: draftKey,
         replyToMessageId: replyToMessageId,
         now: now,
         generateId: generateId,
       ) {
    _unsubscribe = core.subscribe(_handleCoreChanged);
  }

  void _syncWidgetFlags({
    bool? disabled,
    bool? readOnly,
    List<ComposerHistoryEntry>? history,
  }) {
    // Only the mounted widget uses this seam. Standalone controller operations
    // remain synchronous and must not require a Flutter binding.
    _syncingWidgetFlags = true;
    try {
      if (disabled != null) core.setDisabled(disabled);
      if (readOnly != null) core.setReadOnly(readOnly);
      if (history != null) core.setHistory(history);
    } finally {
      _syncingWidgetFlags = false;
    }
  }

  void _handleCoreChanged(ComposerState _) {
    // Widget flag synchronization updates the core during build. The new state
    // must be immediately readable, but notifying a host ListenableBuilder now
    // would dirty an ancestor while its composer descendant is building.
    if (_syncingWidgetFlags &&
        SchedulerBinding.instance.schedulerPhase ==
            SchedulerPhase.persistentCallbacks) {
      if (_coreNotificationPending) return;
      _coreNotificationPending = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _coreNotificationPending = false;
        if (!_disposed) notifyListeners();
      });
      return;
    }
    notifyListeners();
  }

  /// Point-in-time snapshot of the composer state.
  ComposerState get state => core.state;

  /// Whether the trimmed text is non-empty.
  bool get hasText => state.value.trim().isNotEmpty;

  /// Committed tokens.
  List<ComposerToken> get tokens => state.tokens;

  /// Staged attachments.
  List<ComposerAttachment> get attachments => state.attachments;

  /// The armed trigger occurrence, if any.
  ComposerActiveTrigger? get activeTrigger => state.activeTrigger;

  /// Inserts [text] at the caret (see [ComposerCore.insertTextAtCursor]).
  void insertTextAtCursor(String text) => core.insertTextAtCursor(text);

  /// Moves the suggestion highlight down.
  void moveSuggestionNext() => core.moveSuggestionNext();

  /// Moves the suggestion highlight up.
  void moveSuggestionPrevious() => core.moveSuggestionPrevious();

  /// Sets the suggestion highlight (pointer hover).
  void setSuggestionActiveIndex(int index) =>
      core.setSuggestionActiveIndex(index);

  /// Commits the highlighted (or [index]-th) suggestion as a token.
  void applySuggestion([int? index]) => core.applySuggestion(index);

  /// Dismisses the suggestion menu (Escape semantics).
  void dismissSuggestion() => core.dismissSuggestion();

  /// Re-runs the resolver after an error.
  void retrySuggestions() => core.retrySuggestions();

  /// Stages an attachment; null when rejected (limits surface as
  /// `ComposerAttachmentRejectedEvent`).
  String? addAttachment(ComposerAttachment draft) => core.addAttachment(draft);

  /// Patches a staged attachment.
  void updateAttachment(
    String id, {
    ComposerAttachmentStatus? status,
    double? progress,
    String? errorMessage,
    String? previewUrl,
    String? name,
  }) => core.updateAttachment(
    id,
    status: status,
    progress: progress,
    errorMessage: errorMessage,
    previewUrl: previewUrl,
    name: name,
  );

  /// Removes a staged attachment.
  void removeAttachment(String id) => core.removeAttachment(id);

  /// Marks the composer busy (send ⇄ stop swap).
  void setBusy(bool busy) => core.setBusy(busy);

  /// Surfaces (or clears) a host error.
  void setError(String? error) => core.setError(error);

  /// Sets the reply target carried into the next submission.
  void setReplyTo(String? messageId) => core.setReplyTo(messageId);

  /// Switches a prefix mode on by its id, or the one that is on off with null.
  void setPrefixMode(String? id) => core.setPrefixMode(id);

  /// Replaces the messages that were sent before, the oldest first.
  void setHistory(List<ComposerHistoryEntry> entries) =>
      core.setHistory(entries);

  /// Shows the message sent before this one (see [ComposerCore.historyPrevious]).
  bool historyPrevious() => core.historyPrevious();

  /// Shows the next message, and after the newest the draft.
  bool historyNext() => core.historyNext();

  /// Opens the search of the messages that were sent before.
  bool openHistorySearch() => core.openHistorySearch();

  /// Closes that search.
  void closeHistorySearch() => core.closeHistorySearch();

  /// Enters edit-in-place mode.
  void beginEdit({
    required String value,
    List<ComposerToken> tokens = const [],
    required String messageId,
  }) => core.beginEdit(value: value, tokens: tokens, messageId: messageId);

  /// Leaves edit mode, restoring the pre-edit draft.
  void cancelEdit() => core.cancelEdit();

  /// Validates (optionally via [validator]) and submits optimistically.
  /// Returns the submission, or null when blocked — a validator failure
  /// surfaces its reason via the state's `error`.
  ComposerSubmission? trySubmit([ComposerValidator? validator]) {
    final snapshot = state;
    if (!snapshot.canSend) return null;
    if (validator != null) {
      final document = core.serialize();
      final result = validator(
        core.rules.payloadFor(document.plainText),
        document.tokens,
      );
      if (!result.isValid) {
        core.setError(result.reason ?? 'Message failed validation');
        return null;
      }
    }
    return core.submit();
  }

  /// Whether the accessory panel (emoji/sticker tray, etc.) is open
  /// (issue #432 Gap 3). Uncontrolled use; ignored when the widget's
  /// `showAccessoryPanel` prop is non-null (controlled).
  bool get isAccessoryPanelOpen => _accessoryPanelOpen;

  /// Opens the accessory panel. The widget dismisses the soft keyboard and
  /// animates the panel into the freed space, keeping the pill visible.
  void openAccessoryPanel() {
    if (_accessoryPanelOpen) return;
    _accessoryPanelOpen = true;
    notifyListeners();
  }

  /// Closes the accessory panel (the field can take focus and the keyboard
  /// returns).
  void closeAccessoryPanel() {
    if (!_accessoryPanelOpen) return;
    _accessoryPanelOpen = false;
    notifyListeners();
  }

  /// Toggles the accessory panel.
  void toggleAccessoryPanel() {
    _accessoryPanelOpen = !_accessoryPanelOpen;
    notifyListeners();
  }

  /// Clears text, tokens, and attachments.
  void clear() => core.clear();

  /// Forces a pending debounced draft write.
  void flushDraft() => core.flushDraft();

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _unsubscribe();
    core.destroy();
    super.dispose();
  }
}

/// Bridges Flutter's native text pipeline to the [ComposerCore] without a
/// feedback loop: the core stays authoritative — a core-originated update
/// writes into [value] guarded by `_applyingCoreValue`; a user/IME write
/// forwards to the core, which recomputes and pushes back. While an IME
/// composition is in flight the IME owns the text (issue #426 §6.9).
class _RefractionComposerTextEditingController extends TextEditingController {
  final ComposerCore _core;
  late final void Function() _unsubscribeCore;
  bool _applyingCoreValue = false;

  _RefractionComposerTextEditingController(this._core)
    : super(text: _core.state.value) {
    _unsubscribeCore = _core.subscribe(_syncFromCore);
    _syncFromCore(_core.state);
  }

  @override
  set value(TextEditingValue newValue) {
    if (_applyingCoreValue) {
      super.value = newValue;
      return;
    }
    if (newValue.composing.isValid) {
      // The IME owns mid-composition text: hold it locally and only tell
      // the core that composition is active (suspends triggers/clamp).
      _core.setComposing(true);
      super.value = newValue;
      return;
    }
    final wasComposing = value.composing.isValid;
    super.value = newValue;
    if (wasComposing) _core.setComposing(false);
    _core.setValue(
      newValue.text,
      selection: ComposerSelection(
        start: newValue.selection.isValid ? newValue.selection.start : 0,
        end: newValue.selection.isValid
            ? newValue.selection.end
            : newValue.text.length,
      ),
    );
    // The core may have canonicalized (atomic token delete, clamp,
    // shortcode commit) — _syncFromCore already pushed the authoritative
    // value back through the guard.
  }

  void _syncFromCore(ComposerState state) {
    if (value.composing.isValid) return; // IME owns the buffer right now
    _applyingCoreValue = true;
    final length = state.value.length;
    final start = state.selection.start.clamp(0, length);
    final end = state.selection.end.clamp(0, length);
    final previousSelection = value.selection;
    // The core stores an ordered range; Flutter also needs the anchor and
    // extent direction. Rebuilding an unchanged backward range as forward
    // makes repeated Shift+Left oscillate instead of extending the selection.
    final selection =
        previousSelection.isValid &&
            previousSelection.start == start &&
            previousSelection.end == end
        ? previousSelection
        : TextSelection(baseOffset: start, extentOffset: end);
    value = TextEditingValue(text: state.value, selection: selection);
    _applyingCoreValue = false;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final tokens = _core.state.tokens;
    final look = _ComposerScope.maybeOf(context);
    // While composing (or on any transient desync) fall back to the
    // default projection, which honors the composing underline.
    if (look == null || value.composing.isValid || _core.state.value != text) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    // Chip-like token runs using only what TextSpan supports — no
    // WidgetSpan inside an editable surface (issue #426 §4.4).
    final tokenStyle = (style ?? const TextStyle()).copyWith(
      color: look.tokenForeground,
      background: Paint()..color = look.tokenBackground,
    );
    final children = <TextSpan>[];
    var cursor = 0;
    for (final token in tokens) {
      if (token.start > cursor) {
        children.add(TextSpan(text: text.substring(cursor, token.start)));
      }
      children.add(
        TextSpan(
          text: text.substring(token.start, token.end),
          style: tokenStyle,
        ),
      );
      cursor = token.end;
    }
    if (cursor < text.length) {
      children.add(TextSpan(text: text.substring(cursor)));
    }
    final runs = refractionUnicodeEmojiRuns(text);
    if (!look.artwork || runs.isEmpty) {
      return TextSpan(style: style, children: children);
    }
    if (children.isEmpty) children.add(TextSpan(text: text));
    final projected = <TextSpan>[];
    var position = 0;
    for (final child in children) {
      final content = child.text!;
      final end = position + content.length;
      var cursor = position;
      for (final run in runs) {
        if (run.start < position || run.end > end) continue;
        if (run.start > cursor) {
          projected.add(
            TextSpan(
              text: text.substring(cursor, run.start),
              style: child.style,
            ),
          );
        }
        projected.add(
          TextSpan(
            text: run.emoji,
            style: (child.style ?? const TextStyle()).copyWith(
              color: Colors.transparent,
            ),
          ),
        );
        cursor = run.end;
      }
      if (cursor < end) {
        projected.add(
          TextSpan(text: text.substring(cursor, end), style: child.style),
        );
      }
      position = end;
    }
    return TextSpan(style: style, children: projected);
  }

  @override
  void dispose() {
    _unsubscribeCore();
    super.dispose();
  }
}

/// A chat composer: an auto-growing field above a row of actions, IME-safe
/// Enter-to-send, trigger suggestions (`@`/`/`/`:`/`#`/custom) committing
/// atomic tokens, an attachments tray, drafts, edit-in-place, busy/stop,
/// density variants, RTL mirroring, and full `Semantics`.
///
/// Logic lives in the pure-Dart [ComposerCore]; this widget is a thin
/// binding reading design tokens from [RefractionTheme].
///
/// ```dart
/// RefractionComposer(
///   placeholder: 'Message #general',
///   triggers: [
///     ComposerTrigger(
///       id: 'mention',
///       symbol: '@',
///       resolve: (q) => searchMembers(q),
///     ),
///   ],
///   onSubmit: (submission) => send(submission),
/// )
/// ```
class RefractionComposer extends StatefulWidget {
  /// External controller; when null an internal one is created from the
  /// widget's props and disposed with the widget.
  final RefractionComposerController? controller;

  /// Whether supported emoji are painted with [emojiRenderer]. Off by default:
  /// the platform draws them.
  final bool emojiArtwork;

  /// Artwork for supported Unicode graphemes, shared with the emoji picker.
  /// Original Unicode remains in the editing buffer, clipboard and submission.
  final EmojiRenderer emojiRenderer;

  /// Presentational hint (never the accessible name — see
  /// [RefractionComposerStrings.fieldLabel]).
  final String placeholder;

  /// Distinct hint while [disabled] (e.g. "You can't reply here").
  final String? disabledPlaceholder;

  /// Resting line count. Defaults to 1.
  final int minLines;

  /// Soft line cap: the field stops growing at
  /// `min(lineHeight × maxLines × textScale, 0.4 × viewport)` and scrolls
  /// internally. Defaults to 6.
  final int maxLines;

  /// Maximum length in grapheme clusters (internal controller only).
  final int? maxLength;

  /// Fully non-interactive when true.
  final bool disabled;

  /// Selectable/copyable but not editable when true.
  final bool readOnly;

  /// Autofocus the field on mount.
  final bool autofocus;

  /// Capitalization behavior; defaults to sentences.
  final TextCapitalization textCapitalization;

  /// Flutter formatters applied to platform text edits, in order.
  ///
  /// Forwarded to [TextField.inputFormatters]. Programmatic controller changes
  /// bypass formatters. A host can temporarily return the previous value to
  /// hold input without changing focus or disconnecting the input client.
  final List<TextInputFormatter>? inputFormatters;

  /// Sizing rhythm; defaults to [ComposerDensity.comfortable].
  final ComposerDensity density;

  /// Pill surface treatment; defaults to [ComposerSurface.outlined].
  final ComposerSurface surface;

  /// External focus node (issue #432 Gap 2). When null an internal one is
  /// created and disposed with the widget; when provided, the host owns its
  /// lifecycle. Gap 3's keyboard choreography reads/controls this node.
  final FocusNode? focusNode;

  /// Builds the accessory panel rendered BELOW the pill, occupying the soft
  /// keyboard's vertical space (issue #432 Gap 3). This is the natural home
  /// for the emoji/sticker picker. Null disables the feature.
  final WidgetBuilder? accessoryPanelBuilder;

  /// Controlled open state for the accessory panel. When non-null it wins
  /// over the controller's [RefractionComposerController.isAccessoryPanelOpen];
  /// null means uncontrolled (drive via the controller).
  final bool? showAccessoryPanel;

  /// Told when the button of the accessory panel is pressed, with whether the
  /// panel is to be open. A host that sets [showAccessoryPanel] opens it here.
  final ValueChanged<bool>? onAccessoryPanelToggle;

  /// A file that a paste or a drop has staged, with its bytes for the host to
  /// upload.
  final void Function(
    ComposerAttachment attachment,
    ComposerClipboardImage file,
  )?
  onAttachmentAdd;

  /// Whether files that are pasted or dropped on it join the message. Without
  /// it they are left to the platform.
  final bool takesFiles;

  /// Explicit accessory-panel height. When null the composer reuses the
  /// last-observed soft-keyboard height (so the swap has no layout jump),
  /// falling back to [defaultAccessoryPanelHeight].
  final double? accessoryPanelHeight;

  /// Trigger configurations (internal controller only).
  final List<ComposerTrigger> triggers;

  /// Modes that a first character switches an empty message into, as `!` runs a
  /// shell command for a coding agent (internal controller only). Backspace in
  /// the empty field leaves the mode.
  final List<ComposerPrefixMode> prefixModes;

  /// Messages sent before, the oldest first (internal controller only).
  /// ArrowUp on the first line and ArrowDown on the last go through them, and
  /// Ctrl+R searches them. Another list replaces them; what is sent from here is
  /// added by itself.
  final List<ComposerHistoryEntry> history;

  /// How many sent messages are kept (internal controller only).
  final int maxHistory;

  /// Shows a long paste as one short piece of the text and sends all of it
  /// (internal controller only). Null leaves pastes as they are.
  final ComposerPasteCollapse? collapsePastes;

  /// Whether a physical Enter submits. Null resolves the platform
  /// default via [resolveSubmitOnEnter] (true with a hardware
  /// keyboard, false on touch). A visible tappable send affordance always exists regardless.
  final bool? submitOnEnter;

  /// Self-contained safe-area handling: keyboard open → inset 0, keyboard
  /// closed → `viewPadding.bottom` (never both). Set false when the host
  /// already wraps the composer in a `SafeArea`.
  final bool padSafeArea;

  /// Custom leading slot. When null, a default attach slot renders iff
  /// [onAttachRequested] is provided.
  final ComposerSlotBuilder? leadingBuilder;

  /// Optional trailing slot (emoji toggle, "+", …).
  final ComposerSlotBuilder? trailingBuilder;

  /// Custom primary action; the default renders send ⇄ stop from the
  /// [ComposerPrimaryContext].
  final ComposerPrimaryBuilder? primaryBuilder;

  /// Optional surface content layout. The default remains a bottom-aligned row.
  /// This changes placement only; the composer retains editor and submit state.
  final ComposerLayoutBuilder? layoutBuilder;

  /// Words above the rows of the list that [ComposerTrigger] opened; null for
  /// none.
  final String? Function(ComposerTrigger trigger)? suggestionsHeading;

  /// Custom suggestion row.
  final ComposerOverlayItemBuilder? overlayItemBuilder;

  /// Custom empty state for the suggestion overlay.
  final ComposerOverlayEmptyBuilder? overlayEmptyBuilder;

  /// Custom loading state for the suggestion overlay.
  final WidgetBuilder? overlayLoadingBuilder;

  /// Custom error state for the suggestion overlay.
  final ComposerOverlayErrorBuilder? overlayErrorBuilder;

  /// Submit validator; a failure blocks submission and surfaces its
  /// reason through the error banner.
  final ComposerValidator? validator;

  /// UI/semantics strings (English defaults).
  final RefractionComposerStrings strings;

  /// Fired on every committed value change.
  final ValueChanged<String>? onChanged;

  /// Fired with the optimistic snapshot when a submission passes.
  final ValueChanged<ComposerSubmission>? onSubmit;

  /// Fired when the primary slot's stop affordance is tapped while busy.
  final VoidCallback? onStop;

  /// Fired by the Retry button of the error banner. Without it the banner has
  /// no button.
  final VoidCallback? onRetry;

  /// Fired by ArrowUp on an empty field (desktop/web modality) — wire to
  /// "edit my last message".
  final VoidCallback? onEditLastRequested;

  /// Fired when editing a message ends without a change, by Escape or by the
  /// button of the "Editing message" banner.
  final VoidCallback? onEditCancel;

  /// Throttled typing signal (default: leading edge, max once per 3s).
  final VoidCallback? onTypingActivity;

  /// Fired when an attachment draft is rejected by the configured limits.
  final void Function(ComposerAttachmentRejectedEvent event)?
  onAttachmentRejected;

  /// Fired by the default attach slot; when null (and no
  /// [leadingBuilder]) the attach slot is omitted entirely.
  final VoidCallback? onAttachRequested;

  /// Opt-in clipboard images. The host stages/uploads them; never sends here.
  ///
  /// A browser hands them over. On a phone or a desktop they need a
  /// [RefractionRichClipboard], such as the one in the package
  /// `refraction_ui_clipboard`; without one only text is pasted there.
  final ValueChanged<List<ComposerClipboardImage>>? onImagesPasted;

  /// Receives clipboard read/size/permission failures.
  final ValueChanged<Object>? onPasteError;

  /// Optional platform reader override, useful for deterministic integration tests.
  /// It comes before [RefractionRichClipboard.instance], and is not used in a
  /// browser.
  final ComposerClipboardReader? clipboardReader;

  /// The look of this one composer, before the theme's own composer style.
  final RefractionComposerStyle? style;

  /// Creates a [RefractionComposer].
  const RefractionComposer({
    super.key,
    this.controller,
    this.emojiArtwork = false,
    this.emojiRenderer = twemojiEmojiRenderer,
    this.placeholder = 'Message',
    this.disabledPlaceholder,
    this.minLines = 1,
    this.maxLines = 6,
    this.maxLength,
    this.disabled = false,
    this.readOnly = false,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.sentences,
    this.inputFormatters,
    this.density = ComposerDensity.comfortable,
    this.surface = ComposerSurface.outlined,
    this.focusNode,
    this.accessoryPanelBuilder,
    this.showAccessoryPanel,
    this.accessoryPanelHeight,
    this.onAccessoryPanelToggle,
    this.onAttachmentAdd,
    this.takesFiles = true,
    this.triggers = const [],
    this.prefixModes = const [],
    this.history = const [],
    this.maxHistory = 500,
    this.collapsePastes,
    this.submitOnEnter,
    this.padSafeArea = true,
    this.leadingBuilder,
    this.trailingBuilder,
    this.primaryBuilder,
    this.layoutBuilder,
    this.suggestionsHeading,
    this.overlayItemBuilder,
    this.overlayEmptyBuilder,
    this.overlayLoadingBuilder,
    this.overlayErrorBuilder,
    this.validator,
    this.strings = const RefractionComposerStrings(),
    this.onChanged,
    this.onSubmit,
    this.onStop,
    this.onRetry,
    this.onEditLastRequested,
    this.onEditCancel,
    this.onTypingActivity,
    this.onAttachmentRejected,
    this.onAttachRequested,
    this.onImagesPasted,
    this.onPasteError,
    this.clipboardReader,
    this.style,
  });

  @override
  State<RefractionComposer> createState() => _RefractionComposerState();
}

class _RefractionComposerState extends State<RefractionComposer>
    with TickerProviderStateMixin {
  /// Deltas larger than this per change are non-incremental
  /// (paste/dictation) and snap without animation (issue #426 §3.1).
  static const int _snapDeltaThreshold = 2;
  static const Duration _noticeDuration = Duration(seconds: 4);

  /// The widest the list of suggestions is, and the least height it keeps.
  static const double _menuMaxWidth = 288;
  static const double _menuMinHeight = 96;

  /// The most height of the messages that were sent before.
  static const double _historyMaxHeight = 288;

  /// The room kept between the list and the edge of the screen.
  static const double _menuMargin = 16;

  late RefractionComposerController _controller;
  bool _ownsController = false;
  late _RefractionComposerTextEditingController _textController;
  late FocusNode _focusNode;
  bool _ownsFocusNode = false;
  bool _panelWasOpen = false;
  double _lastKeyboardHeight = 0;
  UndoHistoryController _undoController = UndoHistoryController();
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _pillKey = GlobalKey();
  // Reparent the editor when snap sizing adds/removes AnimatedSize. Recreating
  // it disconnects the platform input client during autocorrect or paste.
  final GlobalKey _textFieldKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  // Shared tap-region id covering the pill/dock and the suggestion overlay
  // (which lives in a separate OverlayEntry) — taps on either count as
  // "inside"; anything else resigns the field (mobile keyboards do not
  // dismiss on their own).
  final Object _tapRegionGroupId = Object();
  late final AnimationController _overlayAnimation;
  String _lastValue = '';

  /// Whether the last change came at once (paste, dictation) and is not grown
  /// into.
  bool _snaps = false;
  final ScrollController _menuScroll = ScrollController();
  final ScrollController _historyScroll = ScrollController();
  final TextEditingController _historyText = TextEditingController();
  late final FocusNode _historyFocus = FocusNode(
    debugLabel: 'RefractionComposer history',
    onKeyEvent: _handleHistoryKey,
  )..addListener(_handleHistoryFocus);
  bool _historyOpen = false;
  bool _noticeVisible = false;
  bool _pasteFailed = false;
  Timer? _noticeTimer;
  late final VoidCallback _stopBrowserPaste;
  late final VoidCallback _stopBrowserCopy;
  bool _toldImagesNeedReader = false;
  late final VoidCallback _stopBrowserDrop;
  bool _filesHeld = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? _createController();
    _ownsController = widget.controller == null;
    // Flags are synced before wiring listeners so the initial transitions
    // never call setState during initState.
    _controller._syncWidgetFlags(
      disabled: widget.disabled,
      readOnly: widget.readOnly,
    );
    _wire(_controller);
    _textController = _RefractionComposerTextEditingController(
      _controller.core,
    );
    _focusNode =
        widget.focusNode ?? FocusNode(debugLabel: 'RefractionComposer');
    _ownsFocusNode = widget.focusNode == null;
    _focusNode.addListener(_handleFocusChanged);
    _panelWasOpen = _resolveAccessoryPanelOpen();
    _overlayAnimation = AnimationController(vsync: this);
    _lastValue = _controller.state.value;
    _stopBrowserPaste = listenToBrowserPaste(_browserPaste);
    _stopBrowserCopy = listenToBrowserCopy(_browserCopy);
    _stopBrowserDrop = listenToBrowserDrop(
      over: _isOver,
      onHeld: _setFilesHeld,
      onDrop: (read) => unawaited(_drop(read)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Going is quicker than coming, and never no time at all: the fade is what
    // a person who asked for less motion still gets.
    final motion = RefractionTheme.of(context).data.motionDuration;
    _overlayAnimation
      ..duration = motion
      ..reverseDuration = motion * 0.5;
  }

  RefractionComposerController _createController() {
    return RefractionComposerController(
      maxLength: widget.maxLength,
      triggers: widget.triggers,
      prefixModes: widget.prefixModes,
      history: widget.history,
      maxHistory: widget.maxHistory,
      collapsePastes: widget.collapsePastes,
    );
  }

  void _wire(RefractionComposerController controller) {
    controller.addListener(_handleControllerChanged);
    controller.core.onEvent = _handleCoreEvent;
    controller.core.onTypingActivity = _handleTypingActivity;
    // A host can open the search before the composer is on the screen.
    if (!controller.state.historySearch.isOpen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && controller == _controller) _handleControllerChanged();
    });
  }

  void _unwire(RefractionComposerController controller) {
    controller.removeListener(_handleControllerChanged);
    controller.core.onEvent = null;
    controller.core.onTypingActivity = null;
  }

  @override
  void didUpdateWidget(RefractionComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      // Controller swap: close overlays, transfer disposal ownership, and
      // rebuild the text bridge against the new core (leak-safe).
      _removeOverlay();
      _unwire(_controller);
      final previousController = _controller;
      final previousText = _textController;
      _controller = widget.controller ?? _createController();
      _ownsController = widget.controller == null;
      _wire(_controller);
      _textController = _RefractionComposerTextEditingController(
        _controller.core,
      );
      previousText.dispose();
      if (oldWidget.controller == null) previousController.dispose();
      _lastValue = _controller.state.value;
      _pasteFailed = false;
    }
    if (widget.disabled != oldWidget.disabled) {
      _controller._syncWidgetFlags(disabled: widget.disabled);
      if (widget.disabled) _removeOverlay();
    }
    if (widget.readOnly != oldWidget.readOnly) {
      _controller._syncWidgetFlags(readOnly: widget.readOnly);
    }
    if (_ownsController && !listEquals(widget.history, oldWidget.history)) {
      _controller._syncWidgetFlags(history: widget.history);
    }
    if (widget.focusNode != oldWidget.focusNode) {
      // Focus-node swap: move our listener, and dispose only a node we owned.
      _focusNode.removeListener(_handleFocusChanged);
      if (_ownsFocusNode) _focusNode.dispose();
      _focusNode =
          widget.focusNode ?? FocusNode(debugLabel: 'RefractionComposer');
      _ownsFocusNode = widget.focusNode == null;
      _focusNode.addListener(_handleFocusChanged);
    }
    _syncAccessoryPanel();
  }

  @override
  void dispose() {
    _stopBrowserPaste();
    _stopBrowserCopy();
    _stopBrowserDrop();
    _removeOverlay();
    _noticeTimer?.cancel();
    _unwire(_controller);
    _textController.dispose();
    _focusNode.removeListener(_handleFocusChanged);
    if (_ownsFocusNode) _focusNode.dispose();
    _undoController.dispose();
    _overlayAnimation.dispose();
    _menuScroll.dispose();
    _historyScroll.dispose();
    _historyText.dispose();
    _historyFocus.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  bool get _editable => !widget.disabled && !widget.readOnly;

  /// Whether a paste is read here and not only left to the text field: for
  /// images the host takes, and for files of a reader the host has given.
  bool get _acceptsImagePaste =>
      _editable &&
      !_controller.state.isBusy &&
      (widget.onImagesPasted != null || widget.clipboardReader != null);

  /// Whether a paste is read here: for images, or to show a long text as one
  /// short piece.
  bool get _readsPaste =>
      _acceptsImagePaste ||
      (_editable && _controller.core.collapsePastes != null);

  bool _isOver(Offset position) {
    final box = _pillKey.currentContext?.findRenderObject();
    if (!widget.takesFiles || !_editable || box is! RenderBox || !box.hasSize) {
      return false;
    }
    return (Offset.zero & box.size).contains(box.globalToLocal(position));
  }

  void _setFilesHeld(bool held) {
    if (mounted && held != _filesHeld) setState(() => _filesHeld = held);
  }

  Future<void> _drop(ComposerClipboardReader read) async {
    setState(() => _pasteFailed = false);
    final controller = _controller;
    try {
      final dropped = await read();
      if (!mounted || controller != _controller || !_editable) return;
      if (dropped.files.isNotEmpty) {
        _stage(dropped.files);
      } else if (dropped.text case final text?) {
        controller.insertTextAtCursor(text);
      }
    } catch (error) {
      if (mounted && controller == _controller) {
        setState(() => _pasteFailed = true);
        widget.onPasteError?.call(error);
      }
    }
  }

  void _stage(List<ComposerClipboardImage> files) {
    for (final file in files) {
      final type = file.contentType;
      final id = _controller.addAttachment(
        ComposerAttachment(
          kind: type.startsWith('image/')
              ? ComposerAttachmentKind.image
              : type.startsWith('video/')
              ? ComposerAttachmentKind.video
              : type.startsWith('audio/')
              ? ComposerAttachmentKind.audio
              : ComposerAttachmentKind.file,
          name: file.name,
          mimeType: type.isEmpty ? null : type,
          sizeBytes: file.bytes.length,
        ),
      );
      // Null: the limits refused it, which the host has been told.
      if (id == null) continue;
      widget.onAttachmentAdd?.call(
        _controller.attachments.firstWhere((one) => one.id == id),
        file,
      );
    }
  }

  /// Whether this app can read an image from the clipboard. Where it cannot,
  /// Paste is offered as in any other field: when there is text.
  bool get _readsImages =>
      kIsWeb ||
      widget.clipboardReader != null ||
      RefractionRichClipboard.instance != null;

  /// Tells a developer, once, why pasting an image does nothing.
  void _tellImagesNeedReader() {
    if (!kDebugMode || _readsImages || _toldImagesNeedReader) return;
    _toldImagesNeedReader = true;
    debugPrint(
      'RefractionComposer: there is no text on the clipboard to paste. If it '
      'holds an image, this app cannot read it yet: add the package '
      'refraction_ui_clipboard and call RefractionSuperClipboard.register() '
      'before runApp.',
    );
  }

  /// Copies the selection when it holds a collapsed paste, which is copied as
  /// the whole text. Null when it reads as it is, and is left to Flutter.
  String? _takeCopy({required bool cut, required SelectionChangedCause cause}) {
    final text = _controller.core.expandedSelection;
    final value = _textController.value;
    if (text != null && cut && _editable) {
      _focusNode.context
          ?.findAncestorStateOfType<EditableTextState>()
          ?.userUpdateTextEditingValue(
            value.replaced(value.selection, ''),
            cause,
          );
    }
    return text;
  }

  String? _browserCopy({required bool cut}) {
    if (!_focusNode.hasFocus) return null;
    _takeBrowserSelection();
    return _takeCopy(cut: cut, cause: SelectionChangedCause.keyboard);
  }

  bool _copy({required bool cut, required SelectionChangedCause cause}) {
    final text = _takeCopy(cut: cut, cause: cause);
    if (text == null) return false;
    unawaited(Clipboard.setData(ClipboardData(text: text)));
    return true;
  }

  void _browserPaste(ComposerClipboardReader read, bool hasFiles) {
    if (!_focusNode.hasFocus || !_editable) return;
    // Plain text is left to the browser unless the host takes images.
    final files = hasFiles && widget.takesFiles;
    if (!files && !_readsPaste) return;
    // The DOM selection can precede Flutter's asynchronous selectionchange
    // notification (notably after framework undo/redo). Capture it at the
    // gesture before the stale-read guard starts watching for newer edits.
    _takeBrowserSelection();
    // _paste reads before its first await, so while the event still has its
    // data, and that cancels the default browser paste. Text and images then
    // share exactly one paste transaction.
    unawaited(_paste(read, SelectionChangedCause.keyboard, files: files));
  }

  void _takeBrowserSelection() {
    final selection = composerBrowserClipboardSelection(_textController.text);
    final editor = _focusNode.context
        ?.findAncestorStateOfType<EditableTextState>();
    if (selection != null && editor != null) {
      editor.userUpdateTextEditingValue(
        _textController.value.copyWith(selection: selection),
        SelectionChangedCause.keyboard,
      );
    }
  }

  Future<void> _paste(
    ComposerClipboardReader read,
    SelectionChangedCause cause, {
    bool files = false,
  }) async {
    bool accepted() => files ? _editable : _readsPaste;
    if (!accepted()) return;
    setState(() => _pasteFailed = false);
    final controller = _controller;
    final value = _textController.value;
    final editor = _focusNode.context
        ?.findAncestorStateOfType<EditableTextState>();
    try {
      final pasted = await read();
      if (pasted.text == null && pasted.images.isEmpty && _acceptsImagePaste) {
        _tellImagesNeedReader();
      }
      // A late read must not land in a different conversation or over newer edits.
      if (!mounted ||
          controller != _controller ||
          !accepted() ||
          _textController.value != value ||
          editor == null ||
          !editor.mounted) {
        return;
      }
      // Without a host that takes images, files win over the text beside them.
      if (widget.takesFiles &&
          widget.onImagesPasted == null &&
          pasted.files.isNotEmpty) {
        _stage(pasted.files);
        return;
      }
      if (pasted.text != null &&
          value.selection.isValid &&
          !controller.core.collapsePaste(pasted.text!)) {
        editor.userUpdateTextEditingValue(
          value.replaced(value.selection, pasted.text!),
          cause,
        );
      }
      if (pasted.images.isNotEmpty && _acceptsImagePaste) {
        widget.onImagesPasted?.call(pasted.images);
      }
      if (cause == SelectionChangedCause.toolbar) editor.hideToolbar();
    } catch (error) {
      if (mounted && controller == _controller) {
        setState(() => _pasteFailed = true);
        widget.onPasteError?.call(error);
      }
    }
  }

  // -- Controller plumbing ------------------------------------------------

  void _handleControllerChanged() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      // A core transition landed mid-build (e.g. a flag sync in
      // didUpdateWidget) — re-enter after the frame instead of calling
      // setState / mutating the overlay during build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _handleControllerChanged();
      });
      return;
    }
    final state = _controller.state;
    if (state.value != _lastValue) {
      final delta = (state.value.length - _lastValue.length).abs();
      _snaps = delta > _snapDeltaThreshold;
      _lastValue = state.value;
      widget.onChanged?.call(state.value);
    }
    _syncHistory();
    _syncOverlay();
    _syncAccessoryPanel();
    setState(() {});
  }

  // -- Accessory panel (issue #432 Gap 3) ---------------------------------

  bool get _hasAccessoryPanel => widget.accessoryPanelBuilder != null;

  /// The resolved open state: controlled by `showAccessoryPanel` when set,
  /// otherwise the controller's flag.
  bool _resolveAccessoryPanelOpen() {
    if (!_hasAccessoryPanel) return false;
    return widget.showAccessoryPanel ?? _controller.isAccessoryPanelOpen;
  }

  /// On an open transition, dismiss the soft keyboard so the panel animates
  /// into the freed space with no layout jump (issue #432 Gap 3).
  void _syncAccessoryPanel() {
    final open = _resolveAccessoryPanelOpen();
    if (open == _panelWasOpen) return;
    _panelWasOpen = open;
    if (open && _focusNode.hasFocus) _focusNode.unfocus();
  }

  void _handleCoreEvent(ComposerEvent event) {
    if (event is ComposerTextTrimmedEvent) {
      _showTrimmedNotice();
    } else if (event is ComposerAttachmentRejectedEvent) {
      widget.onAttachmentRejected?.call(event);
    }
  }

  void _handleTypingActivity() => widget.onTypingActivity?.call();

  void _handleFocusChanged() {
    if (_focusNode.hasFocus) {
      _controller.core.cancelDeferredDismiss();
      // Tapping the field to type yields the accessory panel so the keyboard
      // returns (issue #432 Gap 3). Only in uncontrolled mode — a controlled
      // host owns the open state.
      if (widget.showAccessoryPanel == null &&
          _controller.isAccessoryPanelOpen) {
        _controller.closeAccessoryPanel();
      }
    } else {
      // Grace period so a pointer tap on a suggestion row lands first.
      _controller.core.dismissSuggestionDeferred();
    }
    if (mounted) setState(() {});
  }

  void _showTrimmedNotice() {
    _noticeTimer?.cancel();
    setState(() => _noticeVisible = true);
    _noticeTimer = Timer(_noticeDuration, () {
      if (mounted) setState(() => _noticeVisible = false);
    });
  }

  bool get _submitOnEnterResolved => resolveSubmitOnEnter(
    platform: defaultTargetPlatform,
    isWeb: kIsWeb,
    override: widget.submitOnEnter,
  );

  // -- Submit & keys ------------------------------------------------------

  void _handleSubmit() {
    final submission = _controller.trySubmit(widget.validator);
    if (submission == null) return;
    // Replace the undo controller along with the accepted draft.
    final previousUndo = _undoController;
    _undoController = UndoHistoryController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      previousUndo.dispose();
    });
    if (mounted) setState(() {});
    widget.onSubmit?.call(submission);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    // The buttons and the panel in the frame have their own keys.
    if (event is! KeyDownEvent || !_focusNode.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final state = _controller.state;
    final composing = _textController.value.composing.isValid;
    final keyboard = HardwareKeyboard.instance;
    final plain =
        !composing &&
        !keyboard.isShiftPressed &&
        !keyboard.isAltPressed &&
        !keyboard.isMetaPressed &&
        !keyboard.isControlPressed;

    // As in a shell. Cmd+R stays the browser's.
    if (_isSearchKey(key) && _controller.openHistorySearch()) {
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.backspace &&
        plain &&
        _controller.core.exitPrefixMode()) {
      return KeyEventResult.handled;
    }

    if (state.suggestion.isOpen) {
      if (key == LogicalKeyboardKey.arrowDown) {
        _controller.moveSuggestionNext();
        _revealActiveRow();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp) {
        _controller.moveSuggestionPrevious();
        _revealActiveRow();
        return KeyEventResult.handled;
      }
      final newline = HardwareKeyboard.instance.isShiftPressed;
      if (key == LogicalKeyboardKey.tab ||
          (!newline &&
              (key == LogicalKeyboardKey.enter ||
                  key == LogicalKeyboardKey.numpadEnter))) {
        // While the menu is open Enter/Tab commit, never submit;
        // Shift+Enter still breaks the line.
        _controller.applySuggestion();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.escape) {
        _controller.dismissSuggestion();
        return KeyEventResult.handled;
      }
      // Left/Right (and everything else) pass through as caret moves.
    }

    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      final hardware = HardwareKeyboard.instance;
      if (hardware.isControlPressed || hardware.isMetaPressed) {
        // Reserved no-op (issue #426 §3.3).
        return KeyEventResult.handled;
      }
      final shouldSubmit = _controller.core.rules.shouldSubmitOnEnter(
        shiftPressed: hardware.isShiftPressed,
        isComposing: composing,
      );
      if (_submitOnEnterResolved && shouldSubmit) {
        // Whitespace-only content makes this a silent no-op (field is
        // not cleared) — still handled so no newline is inserted.
        _handleSubmit();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored; // newline
    }

    if (key == LogicalKeyboardKey.escape && state.editingMessageId != null) {
      _cancelEdit();
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowUp &&
        state.value.isEmpty &&
        widget.onEditLastRequested != null) {
      widget.onEditLastRequested!();
      return KeyEventResult.handled;
    }

    // Only from the first line up and from the last one down, so that the keys
    // still go from line to line.
    if (plain &&
        (key == LogicalKeyboardKey.arrowUp && _controller.historyPrevious() ||
            key == LogicalKeyboardKey.arrowDown && _controller.historyNext())) {
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  bool _isSearchKey(LogicalKeyboardKey key) {
    final keyboard = HardwareKeyboard.instance;
    return key == LogicalKeyboardKey.keyR &&
        keyboard.isControlPressed &&
        !keyboard.isMetaPressed &&
        !keyboard.isAltPressed;
  }

  // -- Messages sent before -------------------------------------------------

  /// The search has the keys while it is open.
  void _syncHistory() {
    final open = _controller.state.historySearch.isOpen;
    if (open == _historyOpen) return;
    _historyOpen = open;
    if (!open) return;
    _historyText.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _historyOpen) _historyFocus.requestFocus();
    });
  }

  void _handleHistoryFocus() {
    if (!_historyFocus.hasFocus) _controller.closeHistorySearch();
  }

  void _acceptHistory() {
    _controller.core.acceptHistorySearch();
    _focusNode.requestFocus();
  }

  KeyEventResult _handleHistoryKey(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    if (event is KeyUpEvent || _historyText.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    final core = _controller.core;
    if (key == LogicalKeyboardKey.arrowDown || _isSearchKey(key)) {
      core.moveHistorySearchNext();
    } else if (key == LogicalKeyboardKey.arrowUp) {
      core.moveHistorySearchPrevious();
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _acceptHistory();
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.escape) {
      core.closeHistorySearch();
      _focusNode.requestFocus();
      return KeyEventResult.handled;
    } else {
      return KeyEventResult.ignored;
    }
    _reveal(_historyScroll, core.state.historySearch.activeIndex);
    return KeyEventResult.handled;
  }

  Widget _buildHistoryPanel(BuildContext context) {
    final look = MenuLook.of(context);
    final strings = widget.strings;
    final ComposerHistorySearchState(:query, :matches, :activeIndex) =
        _controller.state.historySearch;
    final rowExtent = _menuRowExtent = _rowExtent(context, look);
    final style = RefractionComponentStyle.resolve(context, widget.style);
    return Container(
      padding: look.padding,
      decoration: look.surface(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 36),
            margin: EdgeInsets.only(bottom: look.padding.bottom),
            padding: EdgeInsets.symmetric(horizontal: look.itemPadding.left),
            alignment: AlignmentDirectional.centerStart,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: style?.dividerColor ?? look.theme.colors.border,
                  width: look.theme.lineWidth,
                ),
              ),
            ),
            child: Semantics(
              label: strings.historySearchLabel,
              child: TextField(
                controller: _historyText,
                focusNode: _historyFocus,
                onChanged: _controller.core.setHistorySearchQuery,
                // What lies outside closes it by itself; the rows do not.
                onTapOutside: (_) {},
                onEditingComplete: _acceptHistory,
                cursorColor: look.theme.colors.primary,
                style: look.itemTextStyle.copyWith(color: look.foreground),
                decoration: InputDecoration.collapsed(
                  hintText: strings.historySearchPlaceholder,
                  hintStyle: look.itemTextStyle.copyWith(
                    color:
                        style?.placeholderColor ??
                        look.theme.colors.mutedForeground,
                  ),
                ),
              ),
            ),
          ),
          if (matches.isEmpty)
            MenuEmpty(strings.historyNoMatchesLabel(query))
          else
            Flexible(
              child: ListView.builder(
                controller: _historyScroll,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemExtent: rowExtent,
                itemCount: matches.length,
                itemBuilder: (context, index) => _buildHistoryRow(
                  context,
                  matches[index],
                  index,
                  active: index == activeIndex,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHistoryRow(
    BuildContext context,
    ComposerHistoryEntry entry,
    int index, {
    required bool active,
  }) {
    final look = MenuLook.of(context);
    final mode = _modeOf(entry.prefixMode)?.label;
    void take() {
      _controller.core.setHistorySearchActiveIndex(index);
      _acceptHistory();
    }

    return Semantics(
      container: true,
      button: true,
      selected: active,
      label: [entry.text, ?mode].join(', '),
      excludeSemantics: true,
      onTap: take,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: take,
        child: MenuRow(
          active: active,
          child: Row(
            spacing: look.itemGap,
            children: [
              Expanded(
                child: Text(
                  entry.text.replaceAll('\n', ' '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (mode != null)
                Text(
                  mode,
                  style: active
                      ? look.shortcutStyle.copyWith(
                          color: look.activeForeground,
                        )
                      : look.shortcutStyle,
                ),
            ],
          ),
        ),
      ),
    );
  }

  ComposerPrefixMode? _modeOf(String? id) {
    for (final mode in _controller.core.prefixModes) {
      if (mode.id == id) return mode;
    }
    return null;
  }

  // -- Suggestion overlay ---------------------------------------------------

  /// A tap outside the composer surface (pill, tray, counter, accessory
  /// panel, suggestion overlay) resigns the field — mobile soft keyboards
  /// don't dismiss when focus is lost elsewhere, and every messaging app
  /// closes the keyboard when the conversation is tapped. An uncontrolled
  /// accessory panel closes too (a controlled one is the host's call).
  void _handleTapOutside(PointerDownEvent event) {
    if (widget.disabled) return;
    _focusNode.unfocus();
    _historyFocus.unfocus();
    if (widget.showAccessoryPanel == null) {
      _controller.closeAccessoryPanel();
    }
  }

  void _syncOverlay() {
    final shouldShow =
        (_controller.state.suggestion.isOpen || _historyOpen) &&
        !widget.disabled;
    if (shouldShow && _overlayEntry == null) {
      _showOverlay();
    } else if (shouldShow && _overlayEntry != null) {
      // A re-open landed while a close animation was mid-flight — reverse
      // back to fully shown instead of tearing the panel out.
      if (_overlayAnimation.status == AnimationStatus.reverse) {
        _overlayAnimation.forward();
      }
      _overlayEntry?.markNeedsBuild();
    } else if (!shouldShow && _overlayEntry != null) {
      _startOverlayExit();
    }
  }

  void _showOverlay() {
    if (!mounted) return;
    _overlayEntry = OverlayEntry(
      builder: (overlayContext) {
        final theme = RefractionTheme.of(context);
        final style = RefractionComponentStyle.resolve(context, widget.style);
        final pillBox =
            _pillKey.currentContext?.findRenderObject() as RenderBox?;
        final frameWidth = (pillBox != null && pillBox.hasSize)
            ? pillBox.size.width
            : _menuMaxWidth;
        final width = math.min(_menuMaxWidth, frameWidth);
        var anchorBelow = false;
        var maxHeight = double.infinity;
        if (pillBox != null && pillBox.attached && pillBox.hasSize) {
          final origin = pillBox.localToGlobal(Offset.zero);
          final screen = MediaQuery.of(overlayContext);
          final roomBelow =
              screen.size.height -
              screen.viewInsets.bottom -
              origin.dy -
              pillBox.size.height;
          // The side with more room.
          anchorBelow = roomBelow > origin.dy;
          maxHeight = math.max(
            _menuMinHeight,
            (anchorBelow ? roomBelow : origin.dy) - _menuMargin,
          );
        }
        final direction = Directionality.of(context);
        final target =
            (anchorBelow
                    ? AlignmentDirectional.bottomStart
                    : AlignmentDirectional.topStart)
                .resolve(direction);
        final follower =
            (anchorBelow
                    ? AlignmentDirectional.topStart
                    : AlignmentDirectional.bottomStart)
                .resolve(direction);
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  _controller
                    ..dismissSuggestion()
                    ..closeHistorySearch();
                },
                child: const SizedBox.expand(),
              ),
            ),
            Positioned(
              width: width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                targetAnchor: target,
                followerAnchor: follower,
                offset: Offset(0, anchorBelow ? 4 : -4),
                child: Material(
                  color: Colors.transparent,
                  child: TapRegion(
                    groupId: _tapRegionGroupId,
                    child: _animatedOverlayChild(
                      overlayContext,
                      anchorBelow,
                      // The overlay may lie above the theme.
                      RefractionTheme(
                        data: theme.data,
                        child: MenuStyleScope(
                          style: style?.menu,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: _historyOpen
                                  ? math.min(maxHeight, _historyMaxHeight)
                                  : maxHeight,
                            ),
                            child: Builder(
                              builder: _historyOpen
                                  ? _buildHistoryPanel
                                  : _buildSuggestionPanel,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    Overlay.of(context).insert(_overlayEntry!);
    _overlayAnimation.forward(from: 0);
  }

  /// Eased entry (fade + a small settle), opacity-only under reduced motion.
  /// The controller's shorter `reverseDuration` makes the exit faster than
  /// the entry (issue #426 §7.10).
  Widget _animatedOverlayChild(
    BuildContext overlayContext,
    bool anchorBelow,
    Widget child,
  ) {
    final reduceMotion = MediaQuery.disableAnimationsOf(overlayContext);
    final curved = _overlayAnimation.drive(
      CurveTween(curve: RefractionTheme.of(context).data.motionCurve),
    );
    final fade = FadeTransition(
      opacity: curved,
      alwaysIncludeSemantics: true,
      child: child,
    );
    if (reduceMotion) return fade;
    return AnimatedBuilder(
      animation: curved,
      child: fade,
      builder: (context, inner) {
        final t = curved.value;
        return Transform.translate(
          offset: Offset(0, (1 - t) * (anchorBelow ? -6 : 6)),
          child: Transform.scale(
            scale: 0.98 + 0.02 * t,
            alignment: anchorBelow
                ? Alignment.topCenter
                : Alignment.bottomCenter,
            child: inner,
          ),
        );
      },
    );
  }

  void _startOverlayExit() {
    final entry = _overlayEntry;
    if (entry == null) return;
    _overlayAnimation.reverse().whenCompleteOrCancel(() {
      // Only tear down if we actually finished closing (a re-open may have
      // driven the controller forward again in the meantime).
      if (_overlayAnimation.status == AnimationStatus.dismissed &&
          _overlayEntry == entry) {
        _removeOverlay();
      }
    });
  }

  void _removeOverlay() {
    _overlayAnimation.stop();
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  /// The height of one row of the list. All have the same, so that the active
  /// one can be brought into view before it is laid out.
  double _rowExtent(BuildContext context, MenuLook look) {
    final text = look.itemTextStyle;
    final line = MediaQuery.textScalerOf(
      context,
    ).scale(text.fontSize! * (text.height ?? 1.5));
    return math.max(look.itemHeight, line + look.itemPadding.vertical);
  }

  double _menuRowExtent = 0;

  /// The arrow keys reach rows that are scrolled out of the list.
  void _revealActiveRow() =>
      _reveal(_menuScroll, _controller.state.suggestion.activeIndex);

  void _reveal(ScrollController list, int index) {
    if (!list.hasClients) return;
    final position = list.position;
    final top = index * _menuRowExtent;
    final bottom = top + _menuRowExtent;
    if (top < position.pixels) {
      position.jumpTo(top);
    } else if (bottom > position.pixels + position.viewportDimension) {
      position.jumpTo(bottom - position.viewportDimension);
    }
  }

  Widget _buildSuggestionPanel(BuildContext context) {
    final look = MenuLook.of(context);
    final state = _controller.state;
    final suggestion = state.suggestion;
    final trigger = state.activeTrigger;
    final strings = widget.strings;
    final rowExtent = _menuRowExtent = _rowExtent(context, look);

    Widget body;
    if (suggestion.loading && suggestion.items.isEmpty) {
      body =
          widget.overlayLoadingBuilder?.call(context) ??
          SizedBox(
            width: double.infinity,
            child: MenuEmpty(strings.suggestionsLoading),
          );
    } else if (suggestion.error != null) {
      body =
          widget.overlayErrorBuilder?.call(
            context,
            suggestion.error!,
            _controller.retrySuggestions,
          ) ??
          Padding(
            padding: EdgeInsets.all(look.theme.spacingLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: look.theme.spacingSm,
              children: [
                Text(
                  strings.suggestionsError,
                  textAlign: TextAlign.center,
                  style: look.itemTextStyle.copyWith(color: look.destructive),
                ),
                RefractionButton(
                  variant: RefractionButtonVariant.ghost,
                  size: RefractionButtonSize.xs,
                  onPressed: _controller.retrySuggestions,
                  child: Text(strings.retryLabel),
                ),
              ],
            ),
          );
    } else if (suggestion.items.isEmpty) {
      body =
          widget.overlayEmptyBuilder?.call(context, trigger?.query ?? '') ??
          SizedBox(
            width: double.infinity,
            child: MenuEmpty(
              strings.suggestionsEmpty.replaceAll(
                '{query}',
                trigger?.query ?? '',
              ),
            ),
          );
    } else {
      final maxVisible = trigger?.trigger.maxVisibleResults ?? 6;
      body = ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: rowExtent * math.min(maxVisible, suggestion.items.length),
        ),
        child: ListView.builder(
          controller: _menuScroll,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemExtent: rowExtent,
          itemCount: suggestion.items.length,
          itemBuilder: (rowContext, index) => _buildSuggestionRow(
            rowContext,
            suggestion.items[index],
            index,
            index == suggestion.activeIndex,
            trigger?.trigger.id ?? '',
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.menu,
      liveRegion: true,
      label:
          '${strings.suggestionsLabel}, ${strings.suggestionCount(suggestion.items.length)}',
      child: Container(
        padding: look.padding,
        decoration: look.surface(),
        child: switch (trigger == null || suggestion.items.isEmpty
            ? null
            : widget.suggestionsHeading?.call(trigger.trigger)) {
          final heading? => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MenuHeading(heading),
              Flexible(child: body),
            ],
          ),
          null => body,
        },
      ),
    );
  }

  Widget _buildSuggestionRow(
    BuildContext context,
    ComposerCandidate candidate,
    int index,
    bool active,
    String triggerId,
  ) {
    final look = MenuLook.of(context);
    final custom = widget.overlayItemBuilder?.call(
      context,
      candidate,
      active: active,
    );
    final Widget content;
    if (custom != null) {
      content = Align(
        alignment: AlignmentDirectional.centerStart,
        child: custom,
      );
    } else {
      content = Row(
        spacing: look.itemGap,
        children: [
          Expanded(
            child: Text(
              candidate.display,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (candidate.subtitle case final subtitle?)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: active
                    ? look.shortcutStyle.copyWith(color: look.activeForeground)
                    : look.shortcutStyle,
              ),
            ),
        ],
      );
    }
    void commit() {
      _controller.core.cancelDeferredDismiss();
      _controller.applySuggestion(index);
    }

    return Semantics(
      container: true,
      role: SemanticsRole.menuItem,
      button: true,
      selected: active,
      label: [candidate.display, ?candidate.subtitle].join(', '),
      // The row's accessible surface is exactly its option label; the
      // visual content underneath is presentation-only.
      excludeSemantics: true,
      onTap: commit,
      child: MouseRegion(
        onEnter: (_) => _controller.setSuggestionActiveIndex(index),
        // Rows never steal focus: a bare GestureDetector performs the
        // commit without requesting focus from the field.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: commit,
          child: MenuRow(active: active, child: content),
        ),
      ),
    );
  }

  // -- Build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final tokens = ComposerDensityTokens.resolve(widget.density);
    final state = _controller.state;
    final mediaQuery = MediaQuery.of(context);
    final motion = motionOf(context);
    final still = motion == Duration.zero;
    final curve = theme.motionCurve;
    final strings = widget.strings;
    final filled = widget.surface == ComposerSurface.filled;
    final look = _ComposerLook(
      theme,
      style,
      tokens,
      fill: widget.readOnly && !widget.disabled
          ? style?.readOnlyBackground ??
                style?.background ??
                colors.surfaceSubtle
          : filled && !_focusNode.hasFocus
          ? style?.filledBackground ??
                style?.background ??
                Color.alphaBlend(
                  colors.muted.withValues(alpha: _filledFill),
                  colors.background,
                )
          : style?.background ?? colors.background,
      artwork: widget.emojiArtwork,
    );

    // Remember the tallest soft-keyboard inset seen so the accessory panel
    // occupies exactly that space (no layout jump on the swap — #432 Gap 3).
    final keyboardInset = mediaQuery.viewInsets.bottom;
    if (keyboardInset > _lastKeyboardHeight) {
      _lastKeyboardHeight = keyboardInset;
    }
    final panelOpen = _resolveAccessoryPanelOpen();
    final panelHeight =
        widget.accessoryPanelHeight ??
        (_lastKeyboardHeight > 0
            ? _lastKeyboardHeight
            : defaultAccessoryPanelHeight);

    final scaledLineHeight = MediaQuery.textScalerOf(
      context,
    ).scale(look.lineHeight);
    final growCeiling = math.max(
      scaledLineHeight,
      math.min(
        scaledLineHeight * widget.maxLines,
        mediaQuery.size.height * 0.4,
      ),
    );

    final textStyle = look.textStyle;
    final mode = _modeOf(state.prefixMode);

    final placeholder = widget.disabled
        ? (widget.disabledPlaceholder ?? widget.placeholder)
        : mode?.placeholder ?? widget.placeholder;
    final placeholderStyle = textStyle.copyWith(
      color: widget.readOnly && !widget.disabled
          ? style?.readOnlyPlaceholderColor ?? look.placeholder
          : look.placeholder,
    );
    // As Flutter draws the text and a `hintText`.
    final fieldStyle = Theme.of(context).textTheme.bodyLarge!.merge(textStyle);
    final textField = TextField(
      key: _textFieldKey,
      controller: _textController,
      focusNode: _focusNode,
      undoController: _undoController,
      enabled: !widget.disabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      minLines: widget.minLines,
      maxLines: null,
      keyboardType: TextInputType.multiline,
      // Unconditional: soft-keyboard return always inserts a newline;
      // send is the tappable affordance plus the physical-Enter handler.
      textInputAction: TextInputAction.newline,
      textCapitalization: widget.textCapitalization,
      inputFormatters: widget.inputFormatters,
      contextMenuBuilder: (context, editor) {
        final items = editor.contextMenuButtonItems;
        for (final (index, item) in items.indexed) {
          final cut = item.type == ContextMenuButtonType.cut;
          if (!cut && item.type != ContextMenuButtonType.copy) continue;
          items[index] = item.copyWith(
            onPressed: () {
              if (_copy(cut: cut, cause: SelectionChangedCause.toolbar)) {
                editor.hideToolbar();
              } else {
                item.onPressed?.call();
              }
            },
          );
        }
        final pastes = items.any(
          (item) => item.type == ContextMenuButtonType.paste,
        );
        if (!kIsWeb && _readsPaste) {
          if (pastes || (_acceptsImagePaste && _readsImages)) {
            items.removeWhere(
              (item) => item.type == ContextMenuButtonType.paste,
            );
            items.add(
              ContextMenuButtonItem(
                type: ContextMenuButtonType.paste,
                onPressed: () => _paste(
                  widget.clipboardReader ?? readComposerClipboard,
                  SelectionChangedCause.toolbar,
                ),
              ),
            );
          } else if (editor.clipboardStatus.value ==
              ClipboardStatus.notPasteable) {
            _tellImagesNeedReader();
          }
        }
        return TapRegion(
          groupId: _tapRegionGroupId,
          child: AdaptiveTextSelectionToolbar.buttonItems(
            anchors: editor.contextMenuAnchors,
            buttonItems: items,
          ),
        );
      },
      cursorColor: colors.primary,
      style: textStyle,
      decoration: InputDecoration(
        // Flutter would add a `hintText` to the name; the field says it as
        // its description instead.
        hint: ExcludeSemantics(
          child: Text(placeholder, style: fieldStyle.merge(placeholderStyle)),
        ),
        hintStyle: placeholderStyle,
        isDense: true,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        // The room around the text is the frame's.
        contentPadding: EdgeInsets.zero,
      ),
    );

    // Reduced motion and non-incremental changes (paste/dictation) snap by
    // dropping AnimatedSize entirely — a zero-duration AnimatedSize is not
    // legal (it re-dirties itself during its own layout).
    Widget sizedField = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: growCeiling),
      child: Actions(
        actions: kIsWeb
            ? const {}
            : <Type, Action<Intent>>{
                CopySelectionTextIntent: _CopyAction(_copy),
                if (_readsPaste)
                  PasteTextIntent: CallbackAction<PasteTextIntent>(
                    onInvoke: (intent) {
                      unawaited(
                        _paste(
                          widget.clipboardReader ?? readComposerClipboard,
                          intent.cause,
                        ),
                      );
                      return null;
                    },
                  ),
              },
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            EditableEmojiArtwork(
              editor: textField,
              renderer: widget.emojiRenderer,
              runs:
                  !widget.emojiArtwork ||
                      _textController.value.composing.isValid
                  ? const []
                  : refractionUnicodeEmojiRuns(_textController.text),
              size: mediaQuery.textScaler.scale(textStyle.fontSize!),
            ),
            if (state.hint case final hint?)
              // Behind the same words, unseen, so that it starts where they end.
              IgnorePointer(
                child: ExcludeSemantics(
                  child: ClipRect(
                    child: Padding(
                      // The field keeps this room for its caret.
                      padding: const EdgeInsets.only(right: 3),
                      child: Text.rich(
                        TextSpan(
                          text: state.value,
                          style: const TextStyle(color: Colors.transparent),
                          children: [
                            TextSpan(
                              text: state.value.endsWith(' ') ? hint : ' $hint',
                              style: placeholderStyle,
                            ),
                          ],
                        ),
                        style: fieldStyle,
                        strutStyle: StrutStyle.fromTextStyle(
                          fieldStyle,
                          forceStrutHeight: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    // Flutter Web delegates Ctrl/Cmd-Z to the DOM history by default. A
    // clipboard transaction applied through EditableText belongs to Flutter's
    // UndoHistory instead, so use its existing actions for opted-in composers.
    if (kIsWeb && _acceptsImagePaste) {
      sizedField = Shortcuts(
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.keyZ, control: true):
              UndoTextIntent(SelectionChangedCause.keyboard),
          SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true):
              RedoTextIntent(SelectionChangedCause.keyboard),
          SingleActivator(LogicalKeyboardKey.keyZ, meta: true): UndoTextIntent(
            SelectionChangedCause.keyboard,
          ),
          SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true):
              RedoTextIntent(SelectionChangedCause.keyboard),
        },
        child: sizedField,
      );
    }
    if (!still && !_snaps) {
      sizedField = AnimatedSize(
        duration: motion,
        curve: curve,
        alignment: Alignment.bottomCenter,
        child: sizedField,
      );
    }
    final textArea = MergeSemantics(
      child: Semantics(
        // Keep reading order stable as the bottom-aligned field grows. On web,
        // geometric reordering moves the focused DOM input and blurs it.
        sortKey: const OrdinalSortKey(0),
        label: strings.fieldLabel,
        hint:
            _textController.text.isEmpty &&
                placeholder.isNotEmpty &&
                placeholder != strings.fieldLabel
            ? placeholder
            : null,
        child: TextSelectionTheme(
          data: TextSelectionThemeData(
            cursorColor: colors.primary,
            selectionColor: colors.primary.withValues(alpha: 0.2),
            selectionHandleColor: colors.primary,
          ),
          child: sizedField,
        ),
      ),
    );

    final leading =
        widget.leadingBuilder?.call(context, _controller) ??
        (widget.onAttachRequested != null
            ? _ComposerActionSlot(
                tokens: tokens,
                semanticLabel: strings.attachLabel,
                sortKey: const OrdinalSortKey(1),
                onPressed: widget.disabled ? null : widget.onAttachRequested,
                icon: const RefractionIcon(RefractionIcons.paperclip),
              )
            : null);
    final trailing = widget.trailingBuilder?.call(context, _controller);
    final primaryContext = ComposerPrimaryContext(
      hasText: _controller.hasText,
      canSend: state.canSend,
      isBusy: state.isBusy,
    );
    final primaryChild =
        widget.primaryBuilder?.call(context, primaryContext) ??
        _buildDefaultPrimary(look, primaryContext);
    // Morph the primary action (send ⇄ mic ⇄ stop) with a cross-fade + tiny
    // scale so the swap never jumps (issue #426 §7.10). The default slots
    // carry distinct keys (send/stop) so those morph, while a plain
    // enable/disable (same key) updates in place with no double-render. A
    // host `primaryBuilder` gets the morph by keying its own children (e.g.
    // ValueKey('mic') vs ValueKey('send')). Instant under reduced motion.
    final primary = AnimatedSwitcher(
      duration: motion,
      switchInCurve: curve,
      switchOutCurve: curve,
      transitionBuilder: (child, animation) => still
          ? child
          : FadeTransition(
              opacity: animation,
              alwaysIncludeSemantics: true,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.7, end: 1.0).animate(animation),
                child: child,
              ),
            ),
      child: primaryChild,
    );

    final counter = state.counter;
    final px = tokens.paddingHorizontal;
    final counterText = counter != null && counter.isVisible
        ? Padding(
            padding: EdgeInsets.symmetric(horizontal: theme.spacingSm),
            child: Semantics(
              liveRegion: counter.isAtLimit,
              child: Text(
                strings.counterSemantics(counter.remaining),
                style: look.caption.copyWith(
                  color: counter.isAtLimit ? look.error : look.hint,
                  fontWeight: counter.isAtLimit ? FontWeight.w500 : null,
                  // It counts down in place.
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          )
        : null;
    final panelToggle = _hasAccessoryPanel
        ? _ComposerActionSlot(
            tokens: tokens,
            semanticLabel: strings.accessoryPanelLabel,
            sortKey: const OrdinalSortKey(1),
            expanded: panelOpen,
            onPressed: widget.disabled ? null : _togglePanel,
            icon: const RefractionIcon(RefractionIcons.smile, size: 16),
          )
        : null;

    final modeChip = mode == null
        ? null
        : Semantics(
            key: const ValueKey('composer-prefix-mode'),
            container: true,
            explicitChildNodes: true,
            sortKey: const OrdinalSortKey(1),
            child: _ComposerChip(
              sign: ExcludeSemantics(
                child: Text(
                  mode.symbol,
                  style: look.caption.copyWith(color: look.chipMuted),
                ),
              ),
              label: mode.label,
              onRemove: _editable
                  ? () {
                      _controller.setPrefixMode(null);
                      _focusNode.requestFocus();
                    }
                  : null,
              removeLabel: strings.leavePrefixModeLabel(mode.label),
            ),
          );

    final custom = widget.layoutBuilder?.call(
      context,
      editor: textArea,
      primary: primary,
      leading: modeChip == null
          ? leading
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: tokens.gutter,
              children: [
                Flexible(child: modeChip),
                ?leading,
              ],
            ),
      trailing: trailing,
    );
    // A style's own padding takes the place of the room of the parts.
    final own = style?.padding;
    final Widget main = custom != null
        ? Padding(
            padding:
                own ??
                EdgeInsets.symmetric(
                  horizontal: px,
                  vertical: tokens.paddingVertical,
                ),
            child: custom,
          )
        : Padding(
            padding: own ?? EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: own != null
                      ? EdgeInsets.zero
                      : EdgeInsets.symmetric(
                          horizontal: px,
                          vertical: tokens.paddingVertical,
                        ),
                  child: textArea,
                ),
                Padding(
                  padding: own != null
                      ? EdgeInsets.zero
                      : EdgeInsets.fromLTRB(px / 2, 0, px / 2, px / 2),
                  child: Row(
                    spacing: tokens.gutter,
                    children: [
                      ?panelToggle,
                      Expanded(
                        child: Row(
                          spacing: tokens.gutter,
                          children: [
                            if (modeChip != null) Flexible(child: modeChip),
                            if (leading != null)
                              KeyedSubtree(
                                key: const ValueKey('composer-leading'),
                                child: widget.leadingBuilder == null
                                    ? leading
                                    : Semantics(
                                        container: true,
                                        sortKey: const OrdinalSortKey(1),
                                        child: leading,
                                      ),
                              ),
                          ],
                        ),
                      ),
                      ?counterText,
                      if (trailing != null)
                        Semantics(
                          container: true,
                          sortKey: const OrdinalSortKey(2),
                          child: trailing,
                        ),
                      Semantics(
                        container: true,
                        sortKey: const OrdinalSortKey(3),
                        child: primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );

    // The ring lies over the outline, so nothing moves on focus. High contrast
    // strengthens the outline to the foreground token.
    final highContrast = mediaQuery.highContrast;
    final outline = highContrast ? colors.foreground : style?.borderColor;
    final radius =
        style?.borderRadius ??
        BorderRadius.circular(math.min(_maxRadius, theme.borderRadius * 2));
    final pill = FieldFrame(
      key: _pillKey,
      focused: _focusNode.hasFocus,
      disabled: widget.disabled,
      disabledOpacity: style?.disabledOpacity,
      onTap: _focusNode.requestFocus,
      stateColor: state.error != null
          ? style?.invalidBorderColor ?? look.error
          : _filesHeld
          ? colors.primary
          : null,
      background: _filesHeld
          ? Color.alphaBlend(
              colors.primary.withValues(alpha: _dropFill),
              colors.background,
            )
          : look.fill,
      borderColor: outline,
      hoverBorderColor: highContrast
          ? outline
          : style?.hoverBorderColor ??
                colors.foreground.withValues(alpha: _hoverOutline),
      focusRingColor: style?.focusRingColor,
      borderWidth: style?.borderWidth,
      borderRadius: radius,
      shadow:
          style?.shadow ??
          (filled || widget.readOnly ? null : theme.elevationSm),
      minHeight: tokens.minHeight,
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.error case final error?)
              _ComposerBanner(
                text: error,
                isError: true,
                action: strings.retryLabel,
                onPressed: widget.onRetry,
              ),
            if (state.editingMessageId != null)
              _ComposerBanner(
                text: strings.editingLabel,
                action: strings.cancelEditLabel,
                onPressed: _cancelEdit,
              ),
            if (_pasteFailed)
              _ComposerNotice(strings.pasteFailedNotice, isError: true),
            if (_noticeVisible) _ComposerNotice(strings.trimmedNotice),
            _AttachmentTray(
              attachments: state.attachments,
              strings: strings,
              onRemove: widget.disabled ? null : _controller.removeAttachment,
            ),
            main,
            if (_hasAccessoryPanel)
              // A press on the panel is not one on the text.
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: () {},
                child: _AccessoryPanel(
                  open: panelOpen,
                  height: panelHeight,
                  look: look,
                  builder: widget.accessoryPanelBuilder!,
                ),
              ),
          ],
        ),
      ),
    );

    final dock = CompositedTransformTarget(
      link: _layerLink,
      // It only listens: the field and the buttons take the focus.
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _handleKeyEvent,
        child: pill,
      ),
    );

    // §2.8: never stack safe-area and keyboard insets — the keyboard (or an
    // open accessory panel that replaced it) owns the home-indicator inset.
    final keyboardOpen = mediaQuery.viewInsets.bottom > 0;
    final bottomInset = widget.padSafeArea
        ? (keyboardOpen ? 0.0 : mediaQuery.viewPadding.bottom)
        : 0.0;

    return _ComposerScope(
      look: look,
      child: TapRegion(
        groupId: _tapRegionGroupId,
        onTapOutside: _handleTapOutside,
        child: AnimatedPadding(
          duration: motion,
          curve: curve,
          padding: EdgeInsets.only(bottom: bottomInset),
          // One thing with a name, so that two composers are read one after
          // the other.
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            role: SemanticsRole.form,
            label: strings.composerLabel,
            child: dock,
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultPrimary(
    _ComposerLook look,
    ComposerPrimaryContext primary,
  ) {
    final tokens = look.density;
    if (primary.isBusy) {
      return _ComposerActionSlot(
        key: const ValueKey('composer-primary-stop'),
        tokens: tokens,
        semanticLabel: widget.strings.stopLabel,
        // It reads as a button that stops, with or without a handler.
        onPressed: () => widget.onStop?.call(),
        primary: _PrimaryLook.stop,
        icon: const RefractionIcon(RefractionIcons.stop),
      );
    }
    return _ComposerActionSlot(
      key: const ValueKey('composer-primary-send'),
      tokens: tokens,
      semanticLabel: widget.strings.sendLabel,
      onPressed: primary.canSend ? _handleSubmit : null,
      primary: _PrimaryLook.send,
      icon: const RefractionIcon(RefractionIcons.arrowUp),
    );
  }

  void _togglePanel() {
    final open = !_resolveAccessoryPanelOpen();
    if (widget.showAccessoryPanel == null) {
      _controller.toggleAccessoryPanel();
    }
    widget.onAccessoryPanelToggle?.call(open);
  }

  void _cancelEdit() {
    _controller.cancelEdit();
    widget.onEditCancel?.call();
  }
}

/// An action slot for [RefractionComposer]'s leading/trailing positions,
/// sized and aligned exactly like the built-in attach/send slots: the layout
/// box is one scaled text line tall so the glyph stays optically centered
/// with the input text, while the tap target remains the density's full hit
/// size.
///
/// Use inside [RefractionComposer.leadingBuilder] or
/// [RefractionComposer.trailingBuilder]. Pass the same [density] as the
/// enclosing composer when it is not [ComposerDensity.comfortable].
class ComposerActionSlot extends StatelessWidget {
  /// The slot glyph (typically an [Icon]).
  final Widget icon;

  /// Tap handler; null renders the slot disabled.
  final VoidCallback? onPressed;

  /// Accessible label for the slot.
  final String? semanticLabel;

  /// Density table to size against. Should match the enclosing composer's
  /// density (default: [ComposerDensity.comfortable]).
  final ComposerDensity density;

  /// Creates an action slot.
  const ComposerActionSlot({
    super.key,
    required this.icon,
    this.onPressed,
    this.semanticLabel,
    this.density = ComposerDensity.comfortable,
  });

  @override
  Widget build(BuildContext context) {
    return _ComposerActionSlot(
      tokens: ComposerDensityTokens.resolve(density),
      icon: icon,
      onPressed: onPressed,
      semanticLabel: semanticLabel,
    );
  }
}

/// The action-slot primitive (issue #426 §2.5): contributes exactly
/// `iconSlotSize` horizontally and one scaled text line vertically to
/// layout, while its tap target is the larger `hitTargetSize`, bled beyond
/// the slot bounds without inflating the pill.
///
/// The one-line vertical contribution is what keeps the glyph optically
/// centered with the text: the pill's row bottom-anchors slots against the
/// text area (§2.3), so a single-line field and the slot share the same
/// height and center, and on a grown field the glyph centers on the last
/// text line (WhatsApp-style) instead of riding (iconSlotSize − lineHeight)/2
/// above the placeholder.
///
/// Note: Flutter's hit testing is gated by every ancestor's bounds, so
/// the bleed is effective within the pill's content row (guaranteed
/// horizontally; vertically it clips to the pill bounds on a single-line
/// pill).
class _ComposerActionSlot extends StatelessWidget {
  final ComposerDensityTokens tokens;
  final Widget icon;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final SemanticsSortKey? sortKey;

  /// The filled look of the send and the stop button; without it the slot is an
  /// icon.
  final _PrimaryLook? primary;

  /// Whether what the button shows is open; it stays filled then. Null for a
  /// button that shows nothing.
  final bool? expanded;

  const _ComposerActionSlot({
    super.key,
    required this.tokens,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.sortKey,
    this.primary,
    this.expanded,
  });

  double _sizeIn(_ComposerLook? look) =>
      primary == null || look == null ? tokens.iconSlotSize : look.sendSize;

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final look = _ComposerScope.maybeOf(context);
    final size = _sizeIn(look);
    final hitSize = math.max(size, tokens.hitTargetSize);
    final line = MediaQuery.textScalerOf(
      context,
    ).scale(look?.lineHeight ?? tokens.lineHeight);
    return _OversizedHitBox(
      slotWidth: size,
      // Only a button that a style makes larger than an action takes more
      // height than a line of text.
      slotHeight: size > tokens.iconSlotSize ? math.max(size, line) : line,
      hitSize: hitSize,
      // The name and the focus of the button inside are said of one thing.
      child: MergeSemantics(
        child: Semantics(
          sortKey: sortKey,
          button: true,
          enabled: onPressed != null,
          expanded: expanded,
          label: semanticLabel,
          child: IconButton(
            padding: EdgeInsets.zero,
            constraints: BoxConstraints.tightFor(
              width: hitSize,
              height: hitSize,
            ),
            // In a disc of its own a glyph is as large as in every icon button.
            iconSize: primary == null ? size * 0.72 : math.max(16, size / 2),
            onPressed: onPressed,
            style: ButtonStyle(
              foregroundColor: WidgetStateProperty.resolveWith(
                (states) => _ink(look, states) ?? data.colors.mutedForeground,
              ),
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              splashFactory: NoSplash.splashFactory,
              backgroundBuilder: (context, states, child) => Stack(
                alignment: Alignment.center,
                children: [_disc(context, states), ?child],
              ),
            ),
            icon: icon,
          ),
        ),
      ),
    );
  }

  Color? _ink(_ComposerLook? look, Set<WidgetState> states) {
    if (look == null) return null;
    final off = states.contains(WidgetState.disabled);
    return switch (primary) {
      null when expanded == true => look.colors.accentForeground,
      null =>
        !off && states.contains(WidgetState.hovered)
            ? look.actionHover
            : look.action,
      _PrimaryLook.send => off ? look.sendOffInk : look.sendInk(),
      _PrimaryLook.stop => look.sendInk(stop: true),
    };
  }

  Color _fill(
    BuildContext context,
    _ComposerLook? look,
    Set<WidgetState> states,
  ) {
    final ink = RefractionTheme.of(context).data.colors.foreground;
    final off = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final hovered = pressed || states.contains(WidgetState.hovered);
    if (look != null && primary != null) {
      if (off && primary == _PrimaryLook.send) return look.sendOffFill;
      return look.sendFill(
        stop: primary == _PrimaryLook.stop,
        hovered: hovered && !off,
      );
    }
    if (expanded == true) {
      return RefractionTheme.of(context).data.colors.accent;
    }
    final tint = look?.actionTint ?? ink.withValues(alpha: 0.08);
    if (off || !hovered) return tint.withValues(alpha: 0);
    return pressed && look?.style?.actionHoverBackground == null
        ? ink.withValues(alpha: 0.16)
        : tint;
  }

  /// What shows the pointer, a press and the focus: as large as the slot, for
  /// the target reaches over the edge of the pill.
  Widget _disc(BuildContext context, Set<WidgetState> states) {
    final data = RefractionTheme.of(context).data;
    final look = _ComposerScope.maybeOf(context);
    final size = _sizeIn(look);
    final corners = primary == null || look == null
        ? BorderRadius.circular(size / 2)
        : look.sendRadius;
    return AnimatedContainer(
      duration: motionOf(context),
      curve: data.motionCurve,
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: corners,
        color: _fill(context, look, states),
      ),
      foregroundDecoration: focusRing(
        shown:
            states.contains(WidgetState.focused) &&
            FocusManager.instance.highlightMode ==
                FocusHighlightMode.traditional,
        color: data.colors.ring,
        width: data.focusRingWidth,
        borderRadius: corners,
        gap: primary == null ? 0 : 2,
      ),
    );
  }
}

/// Which of the two filled buttons an action slot is.
enum _PrimaryLook { send, stop }

/// Lays out as a tight [slotWidth] × [slotHeight] box while its child (the
/// tap target) is laid out at [hitSize], centered, painting and hit-testing
/// beyond the slot bounds.
class _OversizedHitBox extends SingleChildRenderObjectWidget {
  final double slotWidth;
  final double slotHeight;
  final double hitSize;

  const _OversizedHitBox({
    required this.slotWidth,
    required this.slotHeight,
    required this.hitSize,
    super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOversizedHitBox(
        slotWidth: slotWidth,
        slotHeight: slotHeight,
        hitSize: hitSize,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderOversizedHitBox renderObject,
  ) {
    renderObject
      ..slotWidth = slotWidth
      ..slotHeight = slotHeight
      ..hitSize = hitSize;
  }
}

class _RenderOversizedHitBox extends RenderShiftedBox {
  _RenderOversizedHitBox({
    required double slotWidth,
    required double slotHeight,
    required double hitSize,
    RenderBox? child,
  }) : _slotWidth = slotWidth,
       _slotHeight = slotHeight,
       _hitSize = hitSize,
       super(child);

  double _slotWidth;
  set slotWidth(double value) {
    if (_slotWidth == value) return;
    _slotWidth = value;
    markNeedsLayout();
  }

  double _slotHeight;
  set slotHeight(double value) {
    if (_slotHeight == value) return;
    _slotHeight = value;
    markNeedsLayout();
  }

  double _hitSize;
  set hitSize(double value) {
    if (_hitSize == value) return;
    _hitSize = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    size = constraints.constrain(Size(_slotWidth, _slotHeight));
    final child = this.child;
    if (child != null) {
      child.layout(BoxConstraints.tight(Size.square(_hitSize)));
      (child.parentData! as BoxParentData).offset = Offset(
        (size.width - _hitSize) / 2,
        (size.height - _hitSize) / 2,
      );
    }
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    // Deliberately skip the own-size gate so the oversized child receives
    // taps beyond the slot's layout bounds.
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}

/// The inline attachments tray. Its height eases open/closed via
/// [AnimatedSize] and each chip springs in on mount (issue #426 §7.10);
/// under reduced motion both collapse to an opacity-only fade.
class _AttachmentTray extends StatelessWidget {
  final List<ComposerAttachment> attachments;
  final RefractionComposerStrings strings;
  final void Function(String id)? onRemove;

  const _AttachmentTray({
    required this.attachments,
    required this.strings,
    required this.onRemove,
  });

  static const Map<ComposerAttachmentKind, RefractionIconShape> _kindIcons = {
    ComposerAttachmentKind.text: RefractionIcons.chipText,
    ComposerAttachmentKind.image: RefractionIcons.chipImage,
    ComposerAttachmentKind.video: RefractionIcons.chipVideo,
    ComposerAttachmentKind.audio: RefractionIcons.chipAudio,
    ComposerAttachmentKind.file: RefractionIcons.chipFile,
  };

  @override
  Widget build(BuildContext context) {
    // Nothing to animate when empty — render no box (keeps the grow
    // AnimatedSize the only one in the tree, and adds no spacing).
    if (attachments.isEmpty) return const SizedBox.shrink();
    final data = RefractionTheme.of(context).data;
    final motion = motionOf(context);
    final content = Padding(
      padding: EdgeInsets.fromLTRB(
        _ComposerScope.maybeOf(context)!.density.paddingHorizontal,
        _partGap,
        _ComposerScope.maybeOf(context)!.density.paddingHorizontal,
        0,
      ),
      child: Wrap(
        spacing: _chipGap,
        runSpacing: _chipGap,
        children: [
          for (final attachment in attachments)
            _AttachmentChip(
              // Keyed by id so an existing chip is preserved across rebuilds
              // (no false entrance) while a new id animates in.
              key: ValueKey(attachment.id),
              attachment: attachment,
              strings: strings,
              icon: _kindIcons[attachment.kind],
              onRemove: onRemove,
            ),
        ],
      ),
    );
    // A zero-duration AnimatedSize re-dirties itself during layout, so under
    // reduced motion drop the widget entirely and swap content instantly.
    if (motion == Duration.zero) return content;
    return AnimatedSize(
      duration: motion,
      curve: data.motionCurve,
      alignment: Alignment.topCenter,
      child: content,
    );
  }
}

/// One attachment chip that plays a scale+fade entrance the first time it is
/// mounted (opacity-only under reduced motion).
class _AttachmentChip extends StatefulWidget {
  final ComposerAttachment attachment;
  final RefractionComposerStrings strings;
  final RefractionIconShape? icon;
  final void Function(String id)? onRemove;

  const _AttachmentChip({
    super.key,
    required this.attachment,
    required this.strings,
    required this.icon,
    required this.onRemove,
  });

  @override
  State<_AttachmentChip> createState() => _AttachmentChipState();
}

class _AttachmentChipState extends State<_AttachmentChip>
    with SingleTickerProviderStateMixin {
  AnimationController? _entrance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only a chip that is new comes in; without motion it is simply there.
    _entrance ??= AnimationController(vsync: this, duration: motionOf(context))
      ..forward();
  }

  @override
  void dispose() {
    _entrance?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = _ComposerScope.maybeOf(context)!;
    final data = look.theme;
    final attachment = widget.attachment;
    final isError = attachment.status == ComposerAttachmentStatus.error;
    // One place says what it is and how it is doing, so that a chip does not
    // change its width on the way.
    final Widget sign = switch (attachment.status) {
      ComposerAttachmentStatus.uploading => LineIconProgress(
        value: attachment.progress,
        color: look.chipMuted,
      ),
      ComposerAttachmentStatus.error => RefractionIcon(
        RefractionIcons.chipError,
        size: 14,
        color: look.error,
        semanticLabel: attachment.errorMessage,
      ),
      _ => RefractionIcon(widget.icon!, size: 14, color: look.chipMuted),
    };
    final chip = _ComposerChip(
      sign: SizedBox(width: 14, child: Center(heightFactor: 1, child: sign)),
      label: attachment.name,
      isError: isError,
      onRemove: switch (widget.onRemove) {
        final onRemove? => () => onRemove(attachment.id),
        null => null,
      },
      removeLabel: widget.strings.removeAttachmentLabel(attachment.name),
    );
    // What went wrong is seen on the chip under the pointer.
    final why = isError ? attachment.errorMessage : null;
    final told = why == null
        ? chip
        : RefractionTooltip(message: Text(why), child: chip);
    if (motionOf(context) == Duration.zero) return told;
    final entrance = _entrance!.drive(CurveTween(curve: data.motionCurve));
    return FadeTransition(
      opacity: entrance,
      alwaysIncludeSemantics: true,
      child: ScaleTransition(
        scale: entrance.drive(Tween<double>(begin: 0.9, end: 1)),
        child: told,
      ),
    );
  }
}

/// What is added to a message: a file, or the mode it is written in.
class _ComposerChip extends StatelessWidget {
  final Widget sign;
  final String label;
  final bool isError;
  final VoidCallback? onRemove;
  final String removeLabel;

  const _ComposerChip({
    required this.sign,
    required this.label,
    required this.onRemove,
    required this.removeLabel,
    this.isError = false,
  });

  static const double _height = 28;

  /// The remove button, and the room around it that can be pressed too.
  static const double _removeSize = 20;
  static const double _removeBleed = 2;

  @override
  Widget build(BuildContext context) {
    final look = _ComposerScope.maybeOf(context)!;
    final data = look.theme;
    return Container(
      constraints: const BoxConstraints(minHeight: _height),
      padding: EdgeInsetsDirectional.only(
        // The line is part of the room, as on the web.
        start: data.spacingSm - 1,
        end: onRemove == null ? data.spacingSm - 1 : 1,
        // With the line, the button and its room this makes [_height].
        top: 1,
        bottom: 1,
      ),
      decoration: BoxDecoration(
        color: isError
            ? Color.alphaBlend(look.chipErrorTint, data.colors.background)
            : look.chipBackground,
        borderRadius: look.chipRadius,
        border: Border.all(color: look.chipBorder, width: data.lineWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          sign,
          const SizedBox(width: _chipGap),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 224),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: look.caption.copyWith(
                  color: isError ? look.error : look.chipForeground,
                ),
              ),
            ),
          ),
          if (onRemove case final onRemove?) ...[
            const SizedBox(width: 2),
            Pressable(
              onPressed: onRemove,
              builder: (context, hovered, focused) {
                final ink = isError ? look.error : look.chipMuted;
                return Padding(
                  padding: const EdgeInsets.all(_removeBleed),
                  child: Container(
                    width: _removeSize,
                    height: _removeSize,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: hovered ? ink.withValues(alpha: 0.12) : null,
                      borderRadius: look.chipRadius,
                    ),
                    foregroundDecoration: focusRing(
                      shown: focused,
                      color: data.colors.ring,
                      width: data.focusRingWidth,
                      borderRadius: look.chipRadius,
                    ),
                    child: RefractionIcon(
                      RefractionIcons.close,
                      size: 14,
                      color: ink,
                      semanticLabel: removeLabel,
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

/// Copies a selection that stands for other text, and leaves the rest to
/// Flutter.
class _CopyAction extends Action<CopySelectionTextIntent> {
  _CopyAction(this.copy);

  final bool Function({required bool cut, required SelectionChangedCause cause})
  copy;

  @override
  bool isEnabled(CopySelectionTextIntent intent) =>
      callingAction?.isEnabled(intent) ?? true;

  @override
  void invoke(CopySelectionTextIntent intent) {
    if (!copy(cut: intent.collapseSelection, cause: intent.cause)) {
      callingAction?.invoke(intent);
    }
  }
}

/// A strip across the top of the frame: what went wrong, or that a message is
/// being edited. With [onPressed] it ends in the words [action], which do
/// something about it.
class _ComposerBanner extends StatelessWidget {
  final String text;
  final bool isError;
  final String action;
  final VoidCallback? onPressed;

  const _ComposerBanner({
    required this.text,
    this.isError = false,
    required this.action,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final look = _ComposerScope.maybeOf(context)!;
    final banner = Container(
      constraints: BoxConstraints(minHeight: isError ? 0 : _bannerHeight),
      padding: EdgeInsets.symmetric(
        horizontal: look.density.paddingHorizontal,
        vertical: isError ? look.theme.spacingSm : look.theme.spacingXs,
      ),
      decoration: BoxDecoration(
        color: isError ? look.errorTint : null,
        border: Border(
          bottom: BorderSide(color: look.divider, width: look.theme.lineWidth),
        ),
      ),
      child: Row(
        spacing: look.theme.spacingMd,
        children: [
          Expanded(
            child: Text(
              text,
              style: look.caption.copyWith(
                color: isError ? look.error : look.hint,
                height: _bannerLine,
              ),
            ),
          ),
          if (onPressed != null)
            RefractionButton(
              variant: RefractionButtonVariant.ghost,
              size: RefractionButtonSize.xs,
              onPressed: onPressed,
              child: Text(action),
            ),
        ],
      ),
    );
    // A screen reader is told of it as it appears.
    return Semantics(container: true, liveRegion: true, child: banner);
  }
}

/// A line of small words above the text: what was done to it.
class _ComposerNotice extends StatelessWidget {
  final String text;
  final bool isError;

  const _ComposerNotice(this.text, {this.isError = false});

  @override
  Widget build(BuildContext context) {
    final look = _ComposerScope.maybeOf(context)!;
    final px = look.density.paddingHorizontal;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Padding(
        padding: EdgeInsets.fromLTRB(px, _partGap, px, 0),
        child: Text(
          text,
          style: look.caption.copyWith(
            color: isError ? look.error : look.hint,
            height: _noticeLine,
          ),
        ),
      ),
    );
  }
}

/// The accessory panel rendered below the pill (issue #432 Gap 3): it eases
/// its height open/closed so the pill never jumps, and hosts the emoji /
/// sticker picker in the soft keyboard's freed space. Under reduced motion
/// the height change is instant (content still cross-fades via its own build).
class _AccessoryPanel extends StatelessWidget {
  final bool open;
  final double height;
  final _ComposerLook look;
  final WidgetBuilder builder;

  const _AccessoryPanel({
    required this.open,
    required this.height,
    required this.look,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final targetHeight = open ? height : 0.0;
    final content = SizedBox(
      height: targetHeight,
      width: double.infinity,
      child: open
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: look.style?.panelBackground,
                border: Border(
                  top: BorderSide(
                    color: look.divider,
                    width: look.theme.lineWidth,
                  ),
                ),
              ),
              child: builder(context),
            )
          : null,
    );
    // ClipRect keeps the panel content from painting past the collapsing box.
    final clipped = ClipRect(child: content);
    final motion = motionOf(context);
    if (motion == Duration.zero) return clipped;
    return AnimatedSize(
      duration: motion,
      curve: look.theme.motionCurve,
      alignment: Alignment.topCenter,
      child: clipped,
    );
  }
}

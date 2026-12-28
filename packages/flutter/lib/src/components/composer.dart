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
import 'editable_emoji_artwork.dart';
import '../data/unicode_emoji.dart';
import '../data/emoji_types.dart';
import '../data/emoji_renderers.dart';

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
  /// A hairline-outlined pill on the page background. Calm focus: no
  /// saturated full-perimeter ring — focus reads through the caret.
  outlined,

  /// A filled pill on a secondary surface (`colors.muted`) with a hairline
  /// edge and no coloured focus ring. The default — matches WhatsApp /
  /// iMessage / Slack and avoids a host's saturated brand ring shouting on
  /// every focus.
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

  /// The single vertical-padding owner (the pill's padding).
  final double paddingVertical;

  /// Horizontal pill padding.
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
    paddingVertical: 6,
    paddingHorizontal: 8,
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
    paddingVertical: 8,
    paddingHorizontal: 12,
    iconSlotSize: 28,
    hitTargetSize: 44,
    gutter: 4,
    lineHeight: 22,
    // token-check: allow the step of the density, scaled by the theme's text
    fontSize: 16,
  );

  /// Spacious table.
  static const ComposerDensityTokens spacious = ComposerDensityTokens._(
    minHeight: 56,
    paddingVertical: 12,
    paddingHorizontal: 16,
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

  /// The corners of the pill. By default its ends are round.
  final BorderRadius? borderRadius;

  /// A ring around the pill while it has the focus. By default there is none:
  /// the caret shows it.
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
  });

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

  double get sendSize => style?.sendSize ?? density.iconSlotSize;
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
  Color get chipBorder => style?.chipBorderColor ?? colors.border;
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
      look.fill != oldWidget.look.fill;
}

/// Resolves the platform-default Enter behavior: physical Enter submits on
/// hardware-keyboard modalities (desktop, web) and inserts a newline on
/// touch platforms. Pure function so the matrix is unit-testable.
bool resolveSubmitOnEnter({
  required TargetPlatform platform,
  required bool isWeb,
  bool? override,
}) {
  if (override != null) return override;
  if (isWeb) return true;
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

  /// Empty suggestion state.
  final String suggestionsEmpty;

  /// Failed suggestion state.
  final String suggestionsError;

  /// Retry button in the failed suggestion state, and in the error banner
  /// with [RefractionComposer.onRetry].
  final String retryLabel;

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
    this.suggestionsEmpty = 'No matches',
    this.suggestionsError = "Couldn't load suggestions",
    this.retryLabel = 'Retry',
    this.editingLabel = 'Editing message',
    this.cancelEditLabel = 'Cancel edit',
    this.trimmedNotice = 'Pasted text was trimmed to fit the length limit',
    this.pasteFailedNotice =
        'Could not paste the clipboard. Try again or attach a file.',
  });

  /// Accessible label for an attachment chip's remove button.
  String removeAttachmentLabel(String name) => 'Remove attachment $name';

  /// Accessible character counter.
  String counterSemantics(int remaining) => '$remaining characters remaining';

  /// Live-region announcement of the suggestion result count.
  String suggestionCount(int count) =>
      count == 1
      ? '1 suggestion available'
      : '$count suggestions available';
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
typedef ComposerSlotBuilder = Widget Function(
  BuildContext context,
  RefractionComposerController controller,
);

/// Builds the primary action (send ⇄ stop ⇄ mic …).
typedef ComposerPrimaryBuilder = Widget Function(
  BuildContext context,
  ComposerPrimaryContext primary,
);

/// Arranges the existing editor and action widgets inside the composer surface.
/// Mount each supplied widget once. Keep the editor in a stable location across
/// rebuilds to retain its platform input connection. The supplied primary action
/// retains validation and the existing submit/controller-reset behavior.
typedef ComposerLayoutBuilder = Widget Function(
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
typedef ComposerOverlayItemBuilder = Widget Function(
  BuildContext context,
  ComposerCandidate candidate, {
  required bool active,
});

/// Builds the empty overlay state for the current query.
typedef ComposerOverlayEmptyBuilder = Widget Function(
  BuildContext context,
  String query,
);

/// Builds the error overlay state with a retry callback.
typedef ComposerOverlayErrorBuilder = Widget Function(
  BuildContext context,
  String error,
  VoidCallback retry,
);

/// [ChangeNotifier] facade over the pure [ComposerCore] — the public
/// imperative API of [RefractionComposer].
///
/// Create one to drive the composer from outside (programmatic inserts,
/// busy/error flags, edit-in-place), or let the widget create an internal
/// one from its props. When you pass a controller, the widget's
/// `maxLength`/`triggers` props are ignored — the controller's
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

  void _syncWidgetFlags({bool? disabled, bool? readOnly}) {
    // Only the mounted widget uses this seam. Standalone controller operations
    // remain synchronous and must not require a Flutter binding.
    _syncingWidgetFlags = true;
    try {
      if (disabled != null) core.setDisabled(disabled);
      if (readOnly != null) core.setReadOnly(readOnly);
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
      final result = validator(
        core.rules.payloadFor(snapshot.value),
        snapshot.tokens,
      );
      if (!result.isValid) {
        core.setError(result.reason);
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
    if (runs.isEmpty) return TextSpan(style: style, children: children);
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

/// A chat composer: auto-growing pill input with action slots, IME-safe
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

  /// Pill surface treatment; defaults to [ComposerSurface.filled] (calm
  /// focus, no saturated ring — issue #432 Gap 1).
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

  /// Explicit accessory-panel height. When null the composer reuses the
  /// last-observed soft-keyboard height (so the swap has no layout jump),
  /// falling back to [defaultAccessoryPanelHeight].
  final double? accessoryPanelHeight;

  /// Trigger configurations (internal controller only).
  final List<ComposerTrigger> triggers;

  /// Whether a physical Enter submits. Null resolves the platform
  /// default via [resolveSubmitOnEnter] (true on desktop/web, false on
  /// touch). A visible tappable send affordance always exists regardless.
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
    this.surface = ComposerSurface.filled,
    this.focusNode,
    this.accessoryPanelBuilder,
    this.showAccessoryPanel,
    this.accessoryPanelHeight,
    this.triggers = const [],
    this.submitOnEnter,
    this.padSafeArea = true,
    this.leadingBuilder,
    this.trailingBuilder,
    this.primaryBuilder,
    this.layoutBuilder,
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

  /// Estimated overlay height used for the above/below flip decision.
  static const double _overlayFlipThreshold = 280;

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
  bool _noticeVisible = false;
  bool _pasteFailed = false;
  Timer? _noticeTimer;
  late final VoidCallback _stopBrowserPaste;
  bool _toldImagesNeedReader = false;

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
    );
  }

  void _wire(RefractionComposerController controller) {
    controller.addListener(_handleControllerChanged);
    controller.core.onEvent = _handleCoreEvent;
    controller.core.onTypingActivity = _handleTypingActivity;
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
    _removeOverlay();
    _noticeTimer?.cancel();
    _unwire(_controller);
    _textController.dispose();
    _focusNode.removeListener(_handleFocusChanged);
    if (_ownsFocusNode) _focusNode.dispose();
    _undoController.dispose();
    _overlayAnimation.dispose();
    _menuScroll.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  bool get _acceptsImagePaste =>
      widget.onImagesPasted != null &&
      !widget.disabled &&
      !widget.readOnly &&
      !_controller.state.isBusy;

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

  void _browserPaste(ComposerClipboardReader read) {
    if (!_focusNode.hasFocus || !_acceptsImagePaste) return;
    // The DOM selection can precede Flutter's asynchronous selectionchange
    // notification (notably after framework undo/redo). Capture it at the
    // gesture before the stale-read guard starts watching for newer edits.
    final selection = composerBrowserClipboardSelection(_textController.text);
    final editor = _focusNode.context
        ?.findAncestorStateOfType<EditableTextState>();
    if (selection != null && editor != null) {
      editor.userUpdateTextEditingValue(
        _textController.value.copyWith(selection: selection),
        SelectionChangedCause.keyboard,
      );
    }
    // _paste reads before its first await, so while the event still has its
    // data, and that cancels the default browser paste. Text and images then
    // share exactly one paste transaction.
    unawaited(_paste(read, SelectionChangedCause.keyboard));
  }

  Future<void> _paste(
    ComposerClipboardReader read,
    SelectionChangedCause cause,
  ) async {
    if (!_acceptsImagePaste) return;
    setState(() => _pasteFailed = false);
    final controller = _controller;
    final value = _textController.value;
    final editor = _focusNode.context
        ?.findAncestorStateOfType<EditableTextState>();
    try {
      final pasted = await read();
      if (pasted.text == null && pasted.images.isEmpty) _tellImagesNeedReader();
      // A late read must not land in a different conversation or over newer edits.
      if (!mounted ||
          controller != _controller ||
          !_acceptsImagePaste ||
          _textController.value != value ||
          editor == null ||
          !editor.mounted) {
        return;
      }
      if (pasted.text != null && value.selection.isValid) {
        editor.userUpdateTextEditingValue(
          value.replaced(value.selection, pasted.text!),
          cause,
        );
      }
      if (pasted.images.isNotEmpty) widget.onImagesPasted!(pasted.images);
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

  bool get _desktopModality => resolveSubmitOnEnter(
    platform: defaultTargetPlatform,
    isWeb: kIsWeb,
    override: null,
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
    if (event is! KeyDownEvent || !_focusNode.hasFocus) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final state = _controller.state;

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
      if (key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.numpadEnter ||
          key == LogicalKeyboardKey.tab) {
        // While the menu is open Enter/Tab ALWAYS commit, never submit.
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
      final composing = _textController.value.composing.isValid;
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
        _desktopModality &&
        widget.onEditLastRequested != null) {
      widget.onEditLastRequested!();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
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
    if (widget.showAccessoryPanel == null) {
      _controller.closeAccessoryPanel();
    }
  }

  void _syncOverlay() {
    final shouldShow = _controller.state.suggestion.isOpen && !widget.disabled;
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
        final width = (pillBox != null && pillBox.hasSize)
            ? pillBox.size.width
            : 280.0;
        var anchorBelow = false;
        if (pillBox != null && pillBox.attached && pillBox.hasSize) {
          final origin = pillBox.localToGlobal(Offset.zero);
          final screen = MediaQuery.of(overlayContext);
          final roomBelow =
              screen.size.height -
              screen.viewInsets.bottom -
              origin.dy -
              pillBox.size.height;
          // Above, unless there is little room and more of it below.
          anchorBelow =
              origin.dy < _overlayFlipThreshold && roomBelow > origin.dy;
        }
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _controller.dismissSuggestion,
                child: const SizedBox.expand(),
              ),
            ),
            Positioned(
              width: width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                targetAnchor: anchorBelow
                    ? Alignment.bottomLeft
                    : Alignment.topLeft,
                followerAnchor: anchorBelow
                    ? Alignment.topLeft
                    : Alignment.bottomLeft,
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
                          child: Builder(builder: _buildSuggestionPanel),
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
    final line = MediaQuery.textScalerOf(context)
        .scale(text.fontSize! * (text.height ?? 1.5));
    return math.max(look.itemHeight, line + look.itemPadding.vertical);
  }

  double _menuRowExtent = 0;

  /// The arrow keys reach rows that are scrolled out of the list.
  void _revealActiveRow() {
    if (!_menuScroll.hasClients) return;
    final position = _menuScroll.position;
    final top = _controller.state.suggestion.activeIndex * _menuRowExtent;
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
    if (suggestion.error != null) {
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
              children: [
                Text(
                  strings.suggestionsError,
                  textAlign: TextAlign.center,
                  style: look.itemTextStyle.copyWith(color: look.destructive),
                ),
                SizedBox(height: look.theme.spacingSm),
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  size: RefractionButtonSize.sm,
                  onPressed: _controller.retrySuggestions,
                  child: Text(strings.retryLabel),
                ),
              ],
            ),
          );
    } else if (suggestion.loading && suggestion.items.isEmpty) {
      body =
          widget.overlayLoadingBuilder?.call(context) ??
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final width in const [0.6, 0.4])
                Container(
                  height: rowExtent,
                  padding: look.itemPadding,
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: width,
                    child: Container(
                      height: look.theme.spacingMd,
                      decoration: BoxDecoration(
                        color: look.theme.colors.muted,
                        borderRadius: look.itemBorderRadius,
                      ),
                    ),
                  ),
                ),
            ],
          );
    } else if (suggestion.items.isEmpty) {
      body =
          widget.overlayEmptyBuilder?.call(context, trigger?.query ?? '') ??
          SizedBox(
            width: double.infinity,
            child: MenuEmpty(strings.suggestionsEmpty),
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
      liveRegion: true,
      label:
          '${strings.suggestionsLabel}, ${strings.suggestionCount(suggestion.items.length)}',
      child: Container(
        padding: look.padding,
        decoration: look.surface(),
        child: body,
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
      fill: filled
          ? style?.filledBackground ?? style?.background ?? colors.muted
          : widget.readOnly && !widget.disabled
          ? style?.readOnlyBackground ??
                style?.background ??
                colors.surfaceSubtle
          : style?.background ??
                (widget.disabled ? colors.muted : colors.background),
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

    final scaledLineHeight = MediaQuery.textScalerOf(context)
        .scale(look.lineHeight);
    final growCeiling = math.max(
      scaledLineHeight,
      math.min(
        scaledLineHeight * widget.maxLines,
        mediaQuery.size.height * 0.4,
      ),
    );

    final textStyle = look.textStyle;

    final placeholder = widget.disabled
        ? (widget.disabledPlaceholder ?? widget.placeholder)
        : widget.placeholder;
    final placeholderStyle = textStyle.copyWith(
      color: widget.readOnly && !widget.disabled
          ? style?.readOnlyPlaceholderColor ?? look.placeholder
          : look.placeholder,
    );
    final named = placeholder == widget.strings.fieldLabel;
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
        if (!kIsWeb && _acceptsImagePaste) {
          if (_readsImages) {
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
        // Flutter adds the placeholder to the name. The same words twice would
        // be read twice.
        hintText: named ? null : placeholder,
        hint: named
            ? ExcludeSemantics(
                child: Text(
                  placeholder,
                  // As Flutter draws a `hintText`.
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge!.merge(placeholderStyle),
                ),
              )
            : null,
        hintStyle: placeholderStyle,
        isDense: true,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        // The pill's paddingVertical is the ONLY vertical padding in the
        // component (issue #426 §2.4 ownership rule).
        contentPadding: EdgeInsets.zero,
      ),
    );

    // Reduced motion and non-incremental changes (paste/dictation) snap by
    // dropping AnimatedSize entirely — a zero-duration AnimatedSize is not
    // legal (it re-dirties itself during its own layout).
    Widget sizedField = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: growCeiling),
      child: Actions(
        actions: !kIsWeb && _acceptsImagePaste
            ? <Type, Action<Intent>>{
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
              }
            : const {},
        child: EditableEmojiArtwork(
          editor: textField,
          renderer: widget.emojiRenderer,
          runs: _textController.value.composing.isValid
              ? const []
              : refractionUnicodeEmojiRuns(_textController.text),
          size: mediaQuery.textScaler.scale(textStyle.fontSize!),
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
        sortKey: const OrdinalSortKey(1),
        label: strings.fieldLabel,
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
                sortKey: const OrdinalSortKey(0),
                onPressed: widget.disabled ? null : widget.onAttachRequested,
                icon: const Icon(Icons.attach_file),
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

    // Calm focus (issue #432 Gap 1): no saturated full-perimeter ring on
    // focus — focus reads through the caret. High contrast still strengthens
    // the hairline to the foreground token (the palette is the contrast
    // lever); `filled` sits on a secondary surface, `outlined` on the page.
    final highContrast = mediaQuery.highContrast;
    final outline = highContrast
        ? colors.foreground
        : style?.borderColor ?? (filled ? colors.border : null);
    final pill = FieldFrame(
      key: _pillKey,
      focused: style?.focusRingColor != null && _focusNode.hasFocus,
      disabled: widget.disabled,
      disabledOpacity: style?.disabledOpacity,
      onTap: _focusNode.requestFocus,
      stateColor: state.error == null
          ? null
          : style?.invalidBorderColor ?? look.error,
      background: look.fill,
      borderColor: outline,
      hoverBorderColor: highContrast
          ? outline
          : style?.hoverBorderColor ?? outline,
      focusRingColor: style?.focusRingColor,
      borderWidth: style?.borderWidth,
      borderRadius:
          style?.borderRadius ?? BorderRadius.circular(tokens.minHeight / 2),
      shadow: style?.shadow,
      minHeight: tokens.minHeight,
      // One line is less high than the pill: it stays in its middle.
      child: Center(
        heightFactor: 1,
        child: Padding(
          padding:
              style?.padding ??
              EdgeInsets.symmetric(
                horizontal: tokens.paddingHorizontal,
                vertical: tokens.paddingVertical,
              ),
          child:
              widget.layoutBuilder?.call(
                context,
                editor: textArea,
                primary: primary,
                leading: leading,
                trailing: trailing,
              ) ??
              Row(
                // §2.3 invariant: slots bottom-anchor against the text area and
                // never grow with it — no layout branching on line count.
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (leading != null) ...[
                    if (widget.leadingBuilder == null)
                      leading
                    else
                      Semantics(
                        container: true,
                        sortKey: const OrdinalSortKey(0),
                        child: leading,
                      ),
                    SizedBox(width: tokens.gutter),
                  ],
                  Expanded(child: textArea),
                  if (trailing != null) ...[
                    SizedBox(width: tokens.gutter),
                    Semantics(
                      container: true,
                      sortKey: const OrdinalSortKey(2),
                      child: trailing,
                    ),
                  ],
                  SizedBox(width: tokens.gutter),
                  Semantics(
                    container: true,
                    sortKey: const OrdinalSortKey(3),
                    child: primary,
                  ),
                ],
              ),
        ),
      ),
    );

    final counter = state.counter;
    final dock = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AttachmentTray(
          attachments: state.attachments,
          strings: strings,
          bottomGap: tokens.gutter,
          onRemove: widget.disabled ? null : _controller.removeAttachment,
        ),
        if (state.editingMessageId != null) ...[
          _ComposerBanner(
            text: strings.editingLabel,
            action: strings.cancelEditLabel,
            onPressed: _cancelEdit,
          ),
          SizedBox(height: tokens.gutter),
        ],
        if (state.error case final error?) ...[
          _ComposerBanner(
            text: error,
            isError: true,
            action: strings.retryLabel,
            onPressed: widget.onRetry,
          ),
          SizedBox(height: tokens.gutter),
        ],
        if (_pasteFailed) ...[
          _ComposerBanner(text: strings.pasteFailedNotice, isError: true),
          SizedBox(height: tokens.gutter),
        ],
        if (_noticeVisible) ...[
          _ComposerBanner(text: strings.trimmedNotice),
          SizedBox(height: tokens.gutter),
        ],
        CompositedTransformTarget(
          link: _layerLink,
          // It only listens: the field and the buttons take the focus.
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: _handleKeyEvent,
            child: pill,
          ),
        ),
        if (counter != null && counter.isVisible)
          Padding(
            padding: EdgeInsetsDirectional.only(
              top: tokens.gutter,
              end: tokens.paddingHorizontal,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Semantics(
                liveRegion: counter.isAtLimit,
                label: strings.counterSemantics(counter.remaining),
                child: Text(
                  '${counter.remaining}',
                  style: look.caption.copyWith(
                    color: counter.isAtLimit ? look.error : look.hint,
                    // It counts down in place.
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        if (_hasAccessoryPanel)
          _AccessoryPanel(
            open: panelOpen,
            height: panelHeight,
            look: look,
            bottomSafeInset: widget.padSafeArea
                ? mediaQuery.viewPadding.bottom
                : 0.0,
            builder: widget.accessoryPanelBuilder!,
          ),
      ],
    );

    // §2.8: never stack safe-area and keyboard insets — the keyboard (or an
    // open accessory panel that replaced it) owns the home-indicator inset.
    final keyboardOpen = mediaQuery.viewInsets.bottom > 0;
    final bottomInset = widget.padSafeArea
        ? ((keyboardOpen || panelOpen) ? 0.0 : mediaQuery.viewPadding.bottom)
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
          child: dock,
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
        onPressed: widget.onStop,
        primary: _PrimaryLook.stop,
        icon: const Icon(Icons.stop_rounded),
      );
    }
    return _ComposerActionSlot(
      key: const ValueKey('composer-primary-send'),
      tokens: tokens,
      semanticLabel: widget.strings.sendLabel,
      onPressed: primary.canSend ? _handleSubmit : null,
      primary: _PrimaryLook.send,
      icon: const Icon(Icons.arrow_upward_rounded),
    );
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

  const _ComposerActionSlot({
    super.key,
    required this.tokens,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.sortKey,
    this.primary,
  });

  double _sizeIn(_ComposerLook? look) =>
      primary == null || look == null ? tokens.iconSlotSize : look.sendSize;

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final look = _ComposerScope.maybeOf(context);
    final size = _sizeIn(look);
    final hitSize = math.max(size, tokens.hitTargetSize);
    final line = MediaQuery.textScalerOf(context)
        .scale(look?.lineHeight ?? tokens.lineHeight);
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
  final double bottomGap;
  final void Function(String id)? onRemove;

  const _AttachmentTray({
    required this.attachments,
    required this.strings,
    required this.bottomGap,
    required this.onRemove,
  });

  static const Map<ComposerAttachmentKind, IconData> _kindIcons = {
    ComposerAttachmentKind.text: Icons.notes,
    ComposerAttachmentKind.image: Icons.image_outlined,
    ComposerAttachmentKind.video: Icons.videocam_outlined,
    ComposerAttachmentKind.audio: Icons.audiotrack,
    ComposerAttachmentKind.file: Icons.insert_drive_file_outlined,
  };

  @override
  Widget build(BuildContext context) {
    // Nothing to animate when empty — render no box (keeps the grow
    // AnimatedSize the only one in the tree, and adds no spacing).
    if (attachments.isEmpty) return const SizedBox.shrink();
    final data = RefractionTheme.of(context).data;
    final motion = motionOf(context);
    final content = Padding(
      padding: EdgeInsetsDirectional.only(bottom: bottomGap),
      child: Wrap(
        spacing: data.spacingXs,
        runSpacing: data.spacingXs,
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
  final IconData? icon;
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
  /// High enough for the target of its remove button.
  static const double _height = 32;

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
      ComposerAttachmentStatus.uploading => SizedBox.square(
        dimension: 14,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          value: attachment.progress,
          color: look.chipMuted,
          backgroundColor: look.chipBorder,
        ),
      ),
      ComposerAttachmentStatus.error => Icon(
        Icons.error_outline,
        size: 16,
        color: look.error,
        semanticLabel: attachment.errorMessage,
      ),
      _ => Icon(widget.icon, size: 16, color: look.chipMuted),
    };
    final chip = Container(
      constraints: const BoxConstraints(minHeight: _height),
      padding: EdgeInsetsDirectional.only(
        start: data.spacingSm,
        end: widget.onRemove == null ? data.spacingSm : 0,
      ),
      decoration: BoxDecoration(
        color: isError
            ? Color.alphaBlend(look.chipErrorTint, data.colors.background)
            : look.chipBackground,
        borderRadius: look.chipRadius,
        border: Border.all(
          color: isError ? look.error : look.chipBorder,
          width: data.lineWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 16, child: Center(heightFactor: 1, child: sign)),
          SizedBox(width: data.spacingSm),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Text(
                attachment.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: look.caption.copyWith(
                  color: isError ? look.error : look.chipForeground,
                ),
              ),
            ),
          ),
          if (widget.onRemove case final onRemove?)
            Pressable(
              onPressed: () => onRemove(attachment.id),
              builder: (context, hovered, focused) => Container(
                width: 28,
                height: _height - 2 * data.lineWidth,
                alignment: Alignment.center,
                child: Container(
                  foregroundDecoration: focusRing(
                    shown: focused,
                    color: data.colors.ring,
                    width: data.focusRingWidth,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: hovered ? look.chipForeground : look.chipMuted,
                    semanticLabel: widget.strings.removeAttachmentLabel(
                      attachment.name,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (motionOf(context) == Duration.zero) return chip;
    final entrance = _entrance!.drive(CurveTween(curve: data.motionCurve));
    return FadeTransition(
      opacity: entrance,
      alwaysIncludeSemantics: true,
      child: ScaleTransition(
        scale: entrance.drive(Tween<double>(begin: 0.9, end: 1)),
        child: chip,
      ),
    );
  }
}

/// A line above the pill: what went wrong, what was done to the text, or that
/// a message is being edited. With [onPressed] it ends in the words [action],
/// which do something about it.
class _ComposerBanner extends StatelessWidget {
  final String text;
  final bool isError;
  final String? action;
  final VoidCallback? onPressed;

  const _ComposerBanner({
    required this.text,
    this.isError = false,
    this.action,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final look = _ComposerScope.maybeOf(context)!;
    final ink = isError ? look.error : look.style?.hintColor ?? look.chipMuted;
    final words = Text(text, style: look.caption.copyWith(color: ink));
    final action = this.action;
    return Container(
      // Its text starts where that of the pill's edge does.
      padding: EdgeInsets.symmetric(
        horizontal: look.density.paddingHorizontal,
        vertical: look.theme.spacingSm,
      ),
      decoration: BoxDecoration(
        color: isError ? look.errorTint : look.chipBackground,
        borderRadius: look.chipRadius,
      ),
      child: action == null || onPressed == null
          ? words
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: look.theme.spacingMd,
              children: [
                Expanded(child: words),
                _BannerAction(action, color: ink, onPressed: onPressed!),
              ],
            ),
    );
  }
}

/// The few words at the end of a banner that do something about it.
class _BannerAction extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _BannerAction(
    this.label, {
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final look = _ComposerScope.maybeOf(context)!;
    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Container(
        foregroundDecoration: focusRing(
          shown: focused,
          color: look.colors.ring,
          width: look.theme.focusRingWidth,
          borderRadius: BorderRadius.circular(look.theme.radiusSm),
        ),
        child: Text(
          label,
          style: look.caption.copyWith(
            color: color,
            fontWeight: FontWeight.w500,
            decoration: TextDecoration.underline,
            decorationColor: color,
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
  final double bottomSafeInset;
  final WidgetBuilder builder;

  const _AccessoryPanel({
    required this.open,
    required this.height,
    required this.look,
    required this.bottomSafeInset,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final targetHeight = open ? height + bottomSafeInset : 0.0;
    final content = SizedBox(
      height: targetHeight,
      width: double.infinity,
      child: open
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: look.style?.panelBackground ?? look.colors.background,
                border: Border(
                  top: BorderSide(
                    color: look.divider,
                    width: look.theme.lineWidth,
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomSafeInset),
                child: builder(context),
              ),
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

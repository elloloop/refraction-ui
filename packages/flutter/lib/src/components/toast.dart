import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show Assertiveness, SemanticsRole;
import 'package:flutter/services.dart';

import '../internal/announce.dart';
import '../internal/choice_mark.dart';
import '../internal/focus_ring.dart';
import '../internal/notice_panel.dart';
import '../internal/overlay_surface.dart';
import '../internal/rise_in.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import '../internal/line_icons.dart';

/// What a [RefractionToast] tells of: its colors, and the icon that says the
/// same without color.
enum RefractionToastVariant {
  /// A message without a status, and so without an icon.
  standard,

  /// Something worked, in [RefractionColors.successText].
  success,

  /// Something needs a look, in [RefractionColors.warningText].
  warning,

  /// Something failed, in [RefractionColors.destructiveText].
  error,
}

/// The look of a [RefractionToast], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. [variants] corrects
/// single variants, and wins over the fields beside it.
class RefractionToastStyle
    extends RefractionComponentStyle<RefractionToastStyle> {
  /// The fill.
  final Color? background;

  /// The icon, the title and the words of the action.
  final Color? foreground;

  /// The text under the title.
  final Color? descriptionColor;

  /// The outline.
  final Color? borderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadow.
  final List<BoxShadow>? shadow;

  /// The room around the content. The cross stands in it at the end, unless
  /// this says how much there is.
  final EdgeInsetsGeometry? padding;

  /// How wide it is, on a screen that has the room.
  final double? width;

  /// The room between the icon, the text and the buttons.
  final double? gap;

  /// The size of the icon.
  final double? iconSize;

  /// The room between the toasts and the edges of the screen.
  final EdgeInsetsGeometry? margin;

  /// The title, on top of the theme's body text. Its color is [foreground].
  final TextStyle? titleStyle;

  /// The text under the title, on top of the theme's body text. Its color is
  /// [descriptionColor].
  final TextStyle? descriptionStyle;

  /// The button of the action.
  final RefractionButtonStyle? actionStyle;

  /// The cross of the dismiss button.
  final Color? closeColor;

  /// The cross under the pointer.
  final Color? closeHoverColor;

  /// The fill of the dismiss button under the pointer.
  final Color? closeHoverBackground;

  /// The size of the cross.
  final double? closeSize;

  /// The ring around the button that has the keyboard's focus.
  final Color? focusRingColor;

  /// How long it takes to come in and to leave. A person who asked for less
  /// motion gets none.
  final Duration? duration;

  /// Corrections for single variants.
  final Map<RefractionToastVariant, RefractionToastStyle> variants;

  /// Creates a style. Everything is optional.
  const RefractionToastStyle({
    this.background,
    this.foreground,
    this.descriptionColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.width,
    this.gap,
    this.iconSize,
    this.margin,
    this.titleStyle,
    this.descriptionStyle,
    this.actionStyle,
    this.closeColor,
    this.closeHoverColor,
    this.closeHoverBackground,
    this.closeSize,
    this.focusRingColor,
    this.duration,
    this.variants = const {},
  });

  @override
  RefractionToastStyle merge(RefractionToastStyle? other) {
    if (other == null) return this;
    return RefractionToastStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      descriptionColor: descriptionColor ?? other.descriptionColor,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      width: width ?? other.width,
      gap: gap ?? other.gap,
      iconSize: iconSize ?? other.iconSize,
      margin: margin ?? other.margin,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      actionStyle: actionStyle?.merge(other.actionStyle) ?? other.actionStyle,
      closeColor: closeColor ?? other.closeColor,
      closeHoverColor: closeHoverColor ?? other.closeHoverColor,
      closeHoverBackground: closeHoverBackground ?? other.closeHoverBackground,
      closeSize: closeSize ?? other.closeSize,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
      variants: variants.isEmpty ? other.variants : variants,
    );
  }

  /// The style of one toast: its variant's corrections, then the fields that
  /// hold for every one.
  RefractionToastStyle of(RefractionToastVariant variant) =>
      variants[variant]?.merge(this) ?? this;

  /// The style of one toast in [context], with [own] before the theme's.
  static RefractionToastStyle? resolve(
    BuildContext context,
    RefractionToastStyle? own,
    RefractionToastVariant variant,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionToastStyle>()?.of(variant);
    return own?.of(variant).merge(themed) ?? themed;
  }
}

/// One toast that was shown, as [RefractionToast.show] gives it back.
class RefractionToastHandle {
  const RefractionToastHandle._(this._dismiss);

  final VoidCallback _dismiss;

  /// Closes the toast, for when what it says no longer holds. Once it is gone
  /// this does nothing.
  void dismiss() => _dismiss();
}

/// Imperative API for showing transient toast notifications.
///
/// `RefractionToast` is the Flutter analogue of the `RefractionToast`
/// component from the React and Astro Refraction UI packages
/// (a shadcn-equivalent pattern). Unlike the declarative web variants,
/// the Flutter version is invoked imperatively via the static [show]
/// method which inserts an [OverlayEntry] above the current screen,
/// animates it in at the bottom end corner, and removes it after `duration`.
/// Toasts that are up at the same time stack, the newest at the bottom.
///
/// ```dart
/// RefractionButton(
///   onPressed: () => RefractionToast.show(
///     context: context,
///     variant: RefractionToastVariant.success,
///     title: 'Saved',
///     description: 'Your changes have been synced.',
///     actionLabel: 'View',
///     onAction: openChanges,
///   ),
///   child: const Text('Save'),
/// );
/// ```
///
/// The class itself is never instantiated; only the static API is meant to be
/// used.
class RefractionToast {
  /// The toasts that are up in each overlay.
  static final Expando<_Toasts> _shown = Expando();

  /// How long a toast stays when [show] is given no `duration`.
  static const Duration defaultDuration = Duration(seconds: 4);

  /// Displays a toast at the bottom end corner of the nearest [Overlay].
  ///
  /// The toast contains a bold [title] and an optional [description] under it,
  /// or a [description] alone, for a message that needs no heading. [variant]
  /// says whether it tells of a success, a warning or an error. The last three
  /// have an [icon] of their own, which another one can stand in for; without
  /// one, when [showIcon] is false, say the status in the words, because color
  /// alone does not tell it to everyone.
  ///
  /// With an [actionLabel] and an [onAction] it offers that one action, such
  /// as Undo; taking it closes the toast and calls [onAction]. An action can
  /// be missed, so offer nothing here that is found nowhere else.
  ///
  /// After [duration] has elapsed it goes away by itself; pass a longer
  /// [duration] for messages that need more reading time, and [Duration.zero]
  /// for one that stays until it is dismissed. Its time stands still while a
  /// person points at it or has focus inside it. A person dismisses it with its
  /// cross, whose accessible name is [dismissLabel], or with Escape while the
  /// keyboard is inside it; the app does with the handle this gives back.
  /// [style] is the look of this one toast, before the theme's own toast style.
  ///
  /// A screen reader says an error at once, and everything else when it has
  /// finished what it was saying.
  ///
  /// The [context] must have an ancestor [Overlay] — typically the one
  /// created by [MaterialApp].
  static RefractionToastHandle show({
    required BuildContext context,
    String? title,
    String? description,
    RefractionToastVariant variant = RefractionToastVariant.standard,
    String? actionLabel,
    VoidCallback? onAction,
    Widget? icon,
    bool showIcon = true,
    Duration duration = defaultDuration,
    String dismissLabel = 'Dismiss',
    RefractionToastStyle? style,
  }) {
    assert(
      title != null || description != null,
      'A toast needs a title or a description.',
    );
    final overlay = Overlay.of(context);
    final from = FocusManager.instance.primaryFocus;
    return (_shown[overlay] ??= _Toasts(overlay)).add((
      title: title,
      description: description,
      variant: variant,
      action: actionLabel == null || onAction == null
          ? null
          : (label: actionLabel, onPressed: onAction),
      icon: icon,
      showIcon: showIcon,
      duration: duration,
      dismissLabel: dismissLabel,
      style: RefractionToastStyle.resolve(context, style, variant),
      // The overlay may sit above the theme, so a toast is given the theme of
      // the place it was shown from.
      theme: RefractionTheme.of(context).data,
      from: from,
    ));
  }
}

typedef _Toast = ({
  String? title,
  String? description,
  RefractionToastVariant variant,
  ({String label, VoidCallback onPressed})? action,
  Widget? icon,
  bool showIcon,
  Duration duration,
  String dismissLabel,
  RefractionToastStyle? style,
  RefractionThemeData theme,
  FocusNode? from,
});

/// What a screen reader calls the place where the toasts are.
const _regionName = 'Notifications';

/// The stack of toasts in one overlay. It is in the overlay only while there
/// are any.
class _Toasts {
  _Toasts(this._overlay);

  final OverlayState _overlay;
  final Map<GlobalKey<_ToastViewState>, _Toast> _toasts = {};
  OverlayEntry? _entry;

  RefractionToastHandle add(_Toast toast) {
    final key = GlobalKey<_ToastViewState>();
    _toasts[key] = toast;
    if (_entry case final entry?) {
      entry.markNeedsBuild();
    } else {
      _overlay.insert(_entry = OverlayEntry(builder: _build));
    }
    return RefractionToastHandle._(() {
      if (key.currentState case final view?) {
        view._close();
      } else {
        // Shown in this very frame, and not on the screen yet.
        _remove(key);
      }
    });
  }

  void _remove(GlobalKey<_ToastViewState> key) {
    if (_toasts.remove(key) == null) return;
    final entry = _entry!;
    if (_toasts.isNotEmpty) return entry.markNeedsBuild();
    _entry = null;
    entry.remove();
    entry.dispose();
  }

  Widget _build(BuildContext context) {
    final latest = _toasts.values.last;
    final theme = latest.theme;
    return Positioned(
      left: 0,
      right: 0,
      bottom: MediaQuery.viewInsetsOf(context).bottom,
      child: SafeArea(
        child: Padding(
          padding: latest.style?.margin ?? EdgeInsets.all(theme.spacingLg),
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            role: SemanticsRole.region,
            label: _regionName,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: theme.spacingSm,
              children: [
                for (final MapEntry(:key, value: toast) in _toasts.entries)
                  RefractionTheme(
                    key: ObjectKey(key),
                    data: toast.theme,
                    child: _ToastView(
                      key: key,
                      toast: toast,
                      onClosed: () => _remove(key),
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

class _ToastView extends StatefulWidget {
  const _ToastView({super.key, required this.toast, required this.onClosed});

  final _Toast toast;

  /// Called once, when the toast has left the screen.
  final VoidCallback onClosed;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

/// The colors of a status, whose outline is stronger than that of a notice in
/// the page: a toast has the page behind it.
NoticeColors _status(Color status, Color text) {
  final notice = statusNotice(status, text);
  return (
    background: notice.background,
    foreground: notice.foreground,
    border: status.withValues(alpha: 0.35),
  );
}

class _ToastViewState extends State<_ToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(vsync: this);

  /// How wide a toast is when its style does not say.
  static const double _width = 384;

  /// What ends a sentence, so that a screen reader pauses there.
  static final _sentenceEnd = RegExp('[.!?\u2026\u3002\uFF01\uFF1F]\$');

  Timer? _time;

  /// How long its time has run, which is not while somebody holds it.
  final Stopwatch _shown = Stopwatch();
  bool _pointedAt = false;
  bool _focused = false;
  bool _closing = false;
  bool _said = false;

  @override
  void initState() {
    super.initState();
    _hold();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _entrance.duration = motionOf(
      context,
      widget.toast.style?.duration ?? noticeEntrance,
    );
    if (!_closing) _entrance.forward();
    if (_interrupts && !_said) {
      _said = true;
      announce(context, _words, assertiveness: Assertiveness.assertive);
    }
  }

  /// Whether a screen reader says it at once, and does not finish what it was
  /// saying first.
  bool get _interrupts =>
      widget.toast.variant == RefractionToastVariant.error &&
      !needsLiveRegion(context);

  /// What a screen reader says: the title, the text and the action.
  String get _words {
    final toast = widget.toast;
    final parts = [
      for (final part in [toast.title, toast.description, toast.action?.label])
        if (part != null && part.trim().isNotEmpty) part.trim(),
    ];
    return [
      for (final (index, part) in parts.indexed)
        index == parts.length - 1 || _sentenceEnd.hasMatch(part)
            ? part
            : '$part.',
    ].join(' ');
  }

  @override
  void dispose() {
    _time?.cancel();
    _entrance.dispose();
    super.dispose();
  }

  /// Runs its time while nobody holds it, and stops it while somebody does.
  void _hold({bool? pointedAt, bool? focused}) {
    _pointedAt = pointedAt ?? _pointedAt;
    _focused = focused ?? _focused;
    _time?.cancel();
    if (widget.toast.duration <= Duration.zero) return;
    if (_closing || _pointedAt || _focused) {
      _shown.stop();
    } else {
      _time = Timer(widget.toast.duration - _shown.elapsed, _close);
      _shown.start();
    }
  }

  /// Leaves the screen at once, as the web's does.
  void _close() {
    if (_closing) return;
    setState(() => _closing = true);
    _time?.cancel();
    // After the focus has been given back, which the rebuild does.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => widget.onClosed())
      ..ensureVisualUpdate();
  }

  /// Closes, then does what the action does: once, however often it is pressed
  /// while the toast leaves.
  void _act() {
    if (_closing) return;
    _close();
    widget.toast.action!.onPressed();
  }

  /// The button of the action, which a finger can press as if it were 44
  /// pixels high.
  Widget _action(String label, Color ink) {
    final style = widget.toast.style;
    final colors = widget.toast.theme.colors;
    final own = RefractionButtonStyle(
      foreground: ink,
      // The fill of the toast, its tint too, shows through.
      background: colors.popover.withValues(alpha: 0),
      borderColor: colors.popoverForeground.withValues(alpha: 0.2),
      hoverBackground: colors.popoverForeground.withValues(alpha: 0.06),
      focusRingColor: style?.focusRingColor,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _act,
      child: ConstrainedBox(
        // A long label goes on in a second line, and leaves the text its half.
        constraints: BoxConstraints(
          minHeight: 44,
          maxWidth: (style?.width ?? _width) / 2,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: RefractionButton(
            variant: RefractionButtonVariant.outline,
            size: RefractionButtonSize.sm,
            onPressed: _act,
            style: style?.actionStyle?.merge(own) ?? own,
            child: Text(label),
          ),
        ),
      ),
    );
  }

  /// The button that dismisses it.
  Widget _cross() {
    final toast = widget.toast;
    final style = toast.style;
    final ink = toast.theme.colors.popoverForeground;
    return TouchArea(
      child: RefractionButton(
        variant: RefractionButtonVariant.ghost,
        size: RefractionButtonSize.icon,
        semanticLabel: toast.dismissLabel,
        onPressed: _close,
        style: RefractionButtonStyle(
          foreground: style?.closeColor ?? ink.withValues(alpha: 0.6),
          hoverForeground: style?.closeHoverColor ?? ink,
          hoverBackground:
              style?.closeHoverBackground ?? ink.withValues(alpha: 0.06),
          focusRingColor: style?.focusRingColor,
          height: toast.theme.controlHeightSm,
          iconSize: style?.closeSize ?? 20,
        ),
        // The web draws the sign of the text here.
        child: ExcludeSemantics(
          child: Text(
            '\u00d7',
            style: TextStyle(
              fontSize: style?.closeSize ?? 20,
              fontWeight: FontWeight.w400,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (
      :title,
      :description,
      :variant,
      :action,
      icon: ownIcon,
      :showIcon,
      :style,
      :theme,
      duration: _,
      dismissLabel: _,
      from: _,
    ) = widget.toast;
    final colors = theme.colors;
    final body = theme.resolvedTypography.body;
    final outline = style?.borderWidth ?? theme.lineWidth;
    final gap = style?.gap ?? theme.spacingMd;
    final (status, icon) = switch (variant) {
      RefractionToastVariant.standard => (null, null),
      RefractionToastVariant.success => (
        _status(colors.success, colors.successText),
        RefractionIcons.successCircle,
      ),
      RefractionToastVariant.warning => (
        _status(colors.warning, colors.warningText),
        RefractionIcons.warningTriangle,
      ),
      RefractionToastVariant.error => (
        _status(colors.destructiveText, colors.destructiveText),
        RefractionIcons.errorCircle,
      ),
    };
    final foreground =
        style?.foreground ?? status?.foreground ?? colors.popoverForeground;
    // A line of a toast is 20 high where its text is 14.
    final line = body.copyWith(height: 20 / 14);
    final titleStyle = line
        .copyWith(fontWeight: FontWeight.w600)
        .merge(style?.titleStyle)
        .copyWith(color: foreground);
    final textStyle = line
        .merge(style?.descriptionStyle)
        .copyWith(
          // Alone it is the message itself, not a line under one.
          color: title == null
              ? foreground
              : style?.descriptionColor ??
                    colors.popoverForeground.withValues(alpha: 0.8),
        );
    final firstStyle = title == null ? textStyle : titleStyle;
    final mark = !showIcon
        ? null
        : ownIcon ?? (icon == null ? null : RefractionIcon(icon));

    // The room above and below is the text's. The buttons are taller than a
    // line and stand in that room, the cross beside the first line.
    final above = style?.padding == null ? 14.0 : 0.0;
    final firstLine =
        MediaQuery.textScalerOf(context).scale(firstStyle.fontSize!) *
        firstStyle.height!;
    final crossTop = math.max(
      0.0,
      above + (firstLine - theme.controlHeightSm) / 2,
    );

    return noticeTransition(
      _entrance,
      Material(
        type: MaterialType.transparency,
        child: Semantics(
          container: true,
          liveRegion: !_interrupts,
          child: MouseRegion(
            onEnter: (_) => _hold(pointedAt: true),
            onExit: (_) => _hold(pointedAt: false),
            child: FloatingFocus(
              from: widget.toast.from,
              leaving: _closing,
              onFocusChange: (focused) => _hold(focused: focused),
              onKeyEvent: (_, event) {
                if (event is! KeyDownEvent ||
                    event.logicalKey != LogicalKeyboardKey.escape) {
                  return KeyEventResult.ignored;
                }
                _close();
                return KeyEventResult.handled;
              },
              child: Container(
                width: style?.width ?? _width,
                padding:
                    style?.padding ??
                    EdgeInsetsDirectional.only(
                      start: theme.spacingLg,
                      end: theme.spacingSm,
                    ),
                decoration: BoxDecoration(
                  // The page lies behind it, so the tint is laid over the fill.
                  color:
                      style?.background ??
                      (status == null
                          ? colors.popover
                          : Color.alphaBlend(
                              status.background,
                              colors.popover,
                            )),
                  borderRadius:
                      style?.borderRadius ??
                      BorderRadius.circular(theme.radiusLg),
                  border: outline > 0
                      ? Border.all(
                          color:
                              style?.borderColor ??
                              status?.border ??
                              colors.border,
                          width: outline,
                        )
                      : null,
                  boxShadow: style?.shadow ?? theme.elevationLg,
                ),
                child: Stack(
                  children: [
                    Container(
                      constraints: BoxConstraints(
                        minHeight: theme.controlHeightSm,
                      ),
                      padding: EdgeInsetsDirectional.only(
                        end: theme.controlHeightSm + gap,
                      ),
                      child: Row(
                        spacing: gap,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: above),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: gap,
                                children: [
                                  if (mark != null)
                                    OnFirstLine(
                                      style: firstStyle,
                                      child: ExcludeSemantics(
                                        child: IconTheme.merge(
                                          data: IconThemeData(
                                            size: style?.iconSize ?? 18,
                                            color: foreground,
                                          ),
                                          child: mark,
                                        ),
                                      ),
                                    ),
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 2,
                                      children: [
                                        if (title != null)
                                          Text(title, style: titleStyle),
                                        if (description != null)
                                          Text(description, style: textStyle),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (action != null) _action(action.label, foreground),
                        ],
                      ),
                    ),
                    PositionedDirectional(
                      top: crossTop,
                      end: 0,
                      child: _cross(),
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

import 'dart:async';

import 'package:flutter/material.dart';

import '../internal/choice_mark.dart';
import '../internal/focus_ring.dart';
import '../internal/notice_panel.dart';
import '../internal/rise_in.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';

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

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// How wide it is, on a screen that has the room.
  final double? width;

  /// The room between the icon, the text and the action.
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

  /// Displays a toast at the bottom end corner of the nearest [Overlay].
  ///
  /// The toast contains a bold [title] and an optional [description] under it.
  /// [variant] says whether it tells of a success, a warning or an error.
  ///
  /// With an [actionLabel] and an [onAction] it offers that one action, such
  /// as Undo; taking it closes the toast and calls [onAction]. An action can
  /// be missed, so offer nothing here that is found nowhere else.
  ///
  /// After [duration] has elapsed it goes away by itself; pass a longer
  /// [duration] for messages that need more reading time. Its time stands
  /// still while a person points at it or has focus inside it. [style] is the
  /// look of this one toast, before the theme's own toast style.
  ///
  /// The [context] must have an ancestor [Overlay] — typically the one
  /// created by [MaterialApp].
  static void show({
    required BuildContext context,
    required String title,
    String? description,
    RefractionToastVariant variant = RefractionToastVariant.standard,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
    RefractionToastStyle? style,
  }) {
    final overlay = Overlay.of(context);
    (_shown[overlay] ??= _Toasts(overlay)).add((
      title: title,
      description: description,
      variant: variant,
      action: actionLabel == null || onAction == null
          ? null
          : (label: actionLabel, onPressed: onAction),
      duration: duration,
      style: RefractionToastStyle.resolve(context, style, variant),
      // The overlay may sit above the theme, so a toast is given the theme of
      // the place it was shown from.
      theme: RefractionTheme.of(context).data,
    ));
  }
}

typedef _Toast = ({
  String title,
  String? description,
  RefractionToastVariant variant,
  ({String label, VoidCallback onPressed})? action,
  Duration duration,
  RefractionToastStyle? style,
  RefractionThemeData theme,
});

/// The stack of toasts in one overlay. It is in the overlay only while there
/// are any.
class _Toasts {
  _Toasts(this._overlay);

  final OverlayState _overlay;
  final Map<Key, _Toast> _toasts = {};
  OverlayEntry? _entry;

  void add(_Toast toast) {
    _toasts[UniqueKey()] = toast;
    final entry = _entry;
    if (entry != null) return entry.markNeedsBuild();
    _overlay.insert(_entry = OverlayEntry(builder: _build));
  }

  void _remove(Key key) {
    _toasts.remove(key);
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: theme.spacingSm,
            children: [
              for (final MapEntry(:key, value: toast) in _toasts.entries)
                RefractionTheme(
                  key: key,
                  data: toast.theme,
                  child: _ToastView(toast: toast, onClosed: () => _remove(key)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToastView extends StatefulWidget {
  const _ToastView({required this.toast, required this.onClosed});

  final _Toast toast;

  /// Called once, when the toast has left the screen.
  final VoidCallback onClosed;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status == AnimationStatus.dismissed) widget.onClosed();
    });

  /// How wide a toast is when its style does not say.
  static const double _width = 320;

  Timer? _time;

  /// How long its time has run, which is not while somebody holds it.
  final Stopwatch _shown = Stopwatch();
  bool _pointedAt = false;
  bool _focused = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _hold();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _entrance.duration = motionOf(context);
    if (!_closing) _entrance.forward();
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
    if (_closing || _pointedAt || _focused) {
      _shown.stop();
    } else {
      _time = Timer(widget.toast.duration - _shown.elapsed, _close);
      _shown.start();
    }
  }

  void _close() {
    _closing = true;
    _time?.cancel();
    _entrance.reverse();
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
      borderColor: colors.popoverForeground.withValues(alpha: 0.2),
      hoverBackground: colors.popoverForeground.withValues(alpha: 0.06),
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

  @override
  Widget build(BuildContext context) {
    final (
      :title,
      :description,
      :variant,
      :action,
      :style,
      :theme,
      duration: _,
    ) = widget.toast;
    final colors = theme.colors;
    final body = theme.resolvedTypography.body;
    final outline = style?.borderWidth ?? theme.borderWidth;
    final gap = style?.gap ?? theme.spacingMd;
    final (status, icon) = switch (variant) {
      RefractionToastVariant.standard => (null, null),
      RefractionToastVariant.success => (
        statusNotice(colors.success, colors.successText),
        Icons.check_circle_outline,
      ),
      RefractionToastVariant.warning => (
        statusNotice(colors.warning, colors.warningText),
        Icons.warning_amber_rounded,
      ),
      RefractionToastVariant.error => (
        statusNotice(colors.destructive, colors.destructiveText),
        Icons.cancel_outlined,
      ),
    };
    final foreground =
        style?.foreground ?? status?.foreground ?? colors.popoverForeground;
    final titleStyle = body
        .copyWith(fontWeight: FontWeight.w600)
        .merge(style?.titleStyle)
        .copyWith(color: foreground);

    return riseTransition(
      _entrance.drive(CurveTween(curve: theme.motionCurve)),
      Material(
        type: MaterialType.transparency,
        child: Semantics(
          container: true,
          liveRegion: true,
          child: MouseRegion(
            onEnter: (_) => _hold(pointedAt: true),
            onExit: (_) => _hold(pointedAt: false),
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onFocusChange: (focused) => _hold(focused: focused),
              child: Container(
                width: style?.width ?? _width,
                padding:
                    style?.padding ??
                    EdgeInsets.symmetric(horizontal: theme.spacingLg),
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
                child: Row(
                  spacing: gap,
                  children: [
                    Expanded(
                      child: Padding(
                        // The room above and below is the text's. The action
                        // is taller than a line and stands in that room.
                        padding: EdgeInsets.symmetric(
                          vertical: style?.padding == null ? 14 : 0,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: gap,
                          children: [
                            if (icon != null)
                              OnFirstLine(
                                style: titleStyle,
                                child: Icon(
                                  icon,
                                  size: style?.iconSize ?? 18,
                                  color: foreground,
                                ),
                              ),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 2,
                                children: [
                                  Text(title, style: titleStyle),
                                  if (description != null)
                                    Text(
                                      description,
                                      style: body
                                          .merge(style?.descriptionStyle)
                                          .copyWith(
                                            color:
                                                style?.descriptionColor ??
                                                colors.popoverForeground
                                                    .withValues(alpha: 0.8),
                                          ),
                                    ),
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
            ),
          ),
        ),
      ),
    );
  }
}

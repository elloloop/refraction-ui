import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';

import '../internal/docked_bar.dart';
import '../internal/focus_ring.dart';
import '../internal/overlay_surface.dart';
import '../internal/rise_in.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import '../internal/line_icons.dart';

/// Why a [RefractionSnackbar] closed.
enum RefractionSnackbarCloseReason {
  /// Its time ran out.
  timeout,

  /// A person took its action.
  action,

  /// A person dismissed it, another snackbar took its place, or
  /// [RefractionSnackbar.close] closed it.
  dismiss,
}

/// The look of a [RefractionSnackbar], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
class RefractionSnackbarStyle
    extends RefractionComponentStyle<RefractionSnackbarStyle> {
  /// The fill.
  final Color? background;

  /// The message.
  final Color? foreground;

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

  /// The room between the message and the buttons.
  final double? gap;

  /// The most it is wide, on a screen that is wider than a phone.
  final double? maxWidth;

  /// The room between the bar and the edges of the screen.
  final EdgeInsetsGeometry? margin;

  /// The message, on top of the theme's body text. Its color is [foreground].
  final TextStyle? textStyle;

  /// The words of the action.
  final Color? actionColor;

  /// The action, on top of the theme's body text. Its color is [actionColor].
  final TextStyle? actionStyle;

  /// The cross of the dismiss button.
  final Color? dismissColor;

  /// The cross under the pointer. Defaults to [foreground].
  final Color? dismissHoverColor;

  /// The size of the cross.
  final double? dismissSize;

  /// The fill of a button under the pointer.
  final Color? hoverBackground;

  /// The ring around the button that has the keyboard's focus.
  final Color? focusRingColor;

  /// How long it takes to come in and to leave. A person who asked for less
  /// motion gets none.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionSnackbarStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.gap,
    this.maxWidth,
    this.margin,
    this.textStyle,
    this.actionColor,
    this.actionStyle,
    this.dismissColor,
    this.dismissHoverColor,
    this.dismissSize,
    this.hoverBackground,
    this.focusRingColor,
    this.duration,
  });

  @override
  RefractionSnackbarStyle merge(RefractionSnackbarStyle? other) {
    if (other == null) return this;
    return RefractionSnackbarStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      maxWidth: maxWidth ?? other.maxWidth,
      margin: margin ?? other.margin,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      actionColor: actionColor ?? other.actionColor,
      actionStyle: other.actionStyle?.merge(actionStyle) ?? actionStyle,
      dismissColor: dismissColor ?? other.dismissColor,
      dismissHoverColor: dismissHoverColor ?? other.dismissHoverColor,
      dismissSize: dismissSize ?? other.dismissSize,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
    );
  }
}

/// A short message about something that just happened, with at most one
/// action, such as Undo.
///
/// It closes by itself, and waits while a person points at it or has focus
/// inside it, where Escape dismisses it. `RefractionSnackbar` is the Flutter analogue of the `Snackbar`
/// component from the React Refraction UI package. Like [RefractionToast] it
/// is called and not built: [show] puts it above the page, at the bottom
/// start corner, and gives back why it closed. It stands above a
/// [RefractionBottomNav] or a docked [RefractionAdaptiveTabNav] there.
///
/// ```dart
/// RefractionButton(
///   onPressed: () async {
///     archive();
///     final reason = await RefractionSnackbar.show(
///       context: context,
///       message: 'Item archived',
///       actionLabel: 'Undo',
///       onAction: restore,
///     );
///     debugPrint('closed by ${reason.name}');
///   },
///   child: const Text('Archive'),
/// );
/// ```
///
/// The class itself is never instantiated; only the static API is used.
class RefractionSnackbar {
  /// The one on screen, or about to be. A new one takes its place, so two
  /// never stack.
  static _ShownSnackbar? _current;

  /// How long a snackbar stays when [show] is given no `duration`.
  static const Duration defaultDuration = Duration(seconds: 6);

  /// Shows [message] at the bottom start corner of the nearest [Overlay].
  ///
  /// With an [actionLabel] and an [onAction] it offers that one action; taking
  /// it calls [onAction] and closes with [RefractionSnackbarCloseReason.action].
  /// It stays for [duration] while not pointed at or focused;
  /// [Duration.zero] keeps it until it is acted on. [dismissLabel] is the
  /// accessible name of the dismiss button. [style] is the look of this one
  /// snackbar, before the theme's own snackbar style.
  ///
  /// The future completes once, with why it closed. Showing another snackbar
  /// closes the one on screen with [RefractionSnackbarCloseReason.dismiss].
  ///
  /// The [context] must have an ancestor [Overlay], typically the one made
  /// by [MaterialApp], and a [RefractionTheme].
  static Future<RefractionSnackbarCloseReason> show({
    required BuildContext context,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = defaultDuration,
    String dismissLabel = 'Dismiss',
    RefractionSnackbarStyle? style,
  }) {
    final overlay = Overlay.of(context);
    // The overlay may sit above the theme, so the bar is given the theme of
    // the place it was shown from.
    final theme = RefractionTheme.of(context).data;
    final from = FocusManager.instance.primaryFocus;
    final shown = _ShownSnackbar();

    _current?.close(RefractionSnackbarCloseReason.dismiss);
    _current = shown;

    shown.entry = OverlayEntry(
      builder: (_) => RefractionTheme(
        data: theme,
        child: _SnackbarView(
          key: shown.key,
          message: message,
          actionLabel: onAction == null ? null : actionLabel,
          onAction: onAction,
          duration: duration,
          dismissLabel: dismissLabel,
          style: style,
          overlay: overlay,
          from: from,
          onClosed: shown.leave,
        ),
      ),
    );
    overlay.insert(shown.entry);
    return shown.closed.future;
  }

  /// Closes the snackbar on screen, for when what it says no longer holds,
  /// such as an Undo for something that is gone by now. Without one it does
  /// nothing.
  ///
  /// The future of its [show] completes with
  /// [RefractionSnackbarCloseReason.dismiss].
  static void close() => _current?.close(RefractionSnackbarCloseReason.dismiss);
}

/// One call of [RefractionSnackbar.show], from the moment it is made. The bar
/// itself is there only from the next frame on, and may never be: another call
/// in the same frame takes its place first.
class _ShownSnackbar {
  final key = GlobalKey<_SnackbarViewState>();
  final closed = Completer<RefractionSnackbarCloseReason>();
  late final OverlayEntry entry;

  /// Moves the bar off the screen, or never brings it there.
  void close(RefractionSnackbarCloseReason reason) {
    if (key.currentState case final bar?) {
      bar.close(reason);
    } else {
      leave(reason);
    }
  }

  /// The bar has left, or will not come.
  void leave(RefractionSnackbarCloseReason reason) {
    if (closed.isCompleted) return;
    entry.remove();
    entry.dispose();
    if (RefractionSnackbar._current == this) RefractionSnackbar._current = null;
    closed.complete(reason);
  }
}

class _SnackbarView extends StatefulWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
  final String dismissLabel;
  final RefractionSnackbarStyle? style;

  /// What it lies in.
  final OverlayState overlay;

  /// What had the focus when it was shown.
  final FocusNode? from;

  /// Called once, when the bar has left the screen.
  final ValueChanged<RefractionSnackbarCloseReason> onClosed;

  const _SnackbarView({
    super.key,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.duration,
    required this.dismissLabel,
    required this.style,
    required this.overlay,
    required this.from,
    required this.onClosed,
  });

  @override
  State<_SnackbarView> createState() => _SnackbarViewState();
}

/// The room above and below the message inside the bar's own, which together
/// are what the web page keeps.
const _textRoom = 6.0;

class _SnackbarViewState extends State<_SnackbarView>
    with SingleTickerProviderStateMixin {
  /// The width from which the bar is as wide as its words, and no wider than
  /// its style allows. Below it the bar spans the screen.
  static const double _wide = 640;

  late final AnimationController _entrance = AnimationController(vsync: this);

  /// Counts its time on screen down in steps of [_step], so that stopping it
  /// keeps what is left. It draws nothing: the page rests while the bar waits.
  Timer? _time;
  late Duration _left = widget.duration;
  static const _step = Duration(milliseconds: 100);
  bool _pointedAt = false;
  bool _focused = false;
  bool _closing = false;

  /// How much of the bottom of the overlay is behind a docked bar.
  double _dock = 0;

  @override
  void initState() {
    super.initState();
    DockedBar.changes.addListener(_standClear);
    _entrance.addListener(_standClear);
    _watchFrames();
    _hold();
  }

  /// A page that moves takes its bar along, so the bar is looked up after every
  /// frame that there is, and not only when it says that it changed.
  void _watchFrames() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    _standClear();
    _watchFrames();
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _entrance.duration = motionOf(
      context,
      RefractionComponentStyle.resolve(context, widget.style)?.duration ??
          noticeEntrance,
    );
    if (!_closing) _entrance.forward();
  }

  @override
  void dispose() {
    DockedBar.changes.removeListener(_standClear);
    _time?.cancel();
    _entrance.dispose();
    super.dispose();
  }

  /// Keeps above what is docked at the bottom of the overlay.
  void _standClear() {
    if (!mounted || !widget.overlay.mounted) return;
    final area = widget.overlay.context.findRenderObject();
    if (area is! RenderBox || !area.hasSize) return;
    final dock = DockedBar.coverOf(
      area,
      keyboard: MediaQuery.viewInsetsOf(context).bottom,
    );
    if (dock != _dock) setState(() => _dock = dock);
  }

  /// Runs its time while nobody holds it, and stops it while somebody does.
  void _hold({bool? pointedAt, bool? focused}) {
    _pointedAt = pointedAt ?? _pointedAt;
    _focused = focused ?? _focused;
    if (_closing || widget.duration <= Duration.zero) return;
    if (_pointedAt || _focused) {
      _time?.cancel();
      _time = null;
    } else {
      _time ??= Timer.periodic(_step, (_) {
        _left -= _step;
        if (_left <= Duration.zero) {
          close(RefractionSnackbarCloseReason.timeout);
        }
      });
    }
  }

  /// Leaves the screen at once, as the web's does, and reports [reason].
  void close(RefractionSnackbarCloseReason reason) {
    if (_closing) return;
    setState(() => _closing = true);
    _time?.cancel();
    // After the focus has been given back, which the rebuild does.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => widget.onClosed(reason))
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final colors = theme.colors;
    final body = theme.resolvedTypography.body;
    final foreground = style?.foreground ?? colors.popoverForeground;
    final gap = style?.gap ?? theme.spacingMd;
    final outline = style?.borderWidth ?? theme.lineWidth;
    final isWide = MediaQuery.sizeOf(context).width >= _wide;

    Widget button({
      required VoidCallback onPressed,
      required RefractionButtonSize size,
      required Color ink,
      required Widget child,
      Color? hoverInk,
      TextStyle? textStyle,
      double? iconSize,
      String? label,
    }) => RefractionButton(
      variant: RefractionButtonVariant.ghost,
      size: size,
      onPressed: onPressed,
      semanticLabel: label,
      style: RefractionButtonStyle(
        hoverBackground:
            style?.hoverBackground ?? foreground.withValues(alpha: 0.06),
        foreground: ink,
        hoverForeground: hoverInk,
        focusRingColor: style?.focusRingColor,
        height: theme.controlHeightSm,
        textStyle: textStyle,
        iconSize: iconSize,
      ),
      child: child,
    );

    // The buttons are taller than a line of text, so they stand in the room
    // above, below and after it; only the text keeps clear of the edges.
    final bar = Container(
      padding:
          style?.padding ??
          EdgeInsetsDirectional.fromSTEB(
            theme.spacingLg,
            theme.spacingSm,
            theme.spacingSm,
            theme.spacingSm,
          ),
      decoration: BoxDecoration(
        color: style?.background ?? colors.popover,
        borderRadius:
            style?.borderRadius ?? BorderRadius.circular(theme.radiusLg),
        border: outline > 0
            ? Border.all(
                color: style?.borderColor ?? colors.border,
                width: outline,
              )
            : null,
        boxShadow: style?.shadow ?? theme.elevationLg,
      ),
      child: Row(
        mainAxisSize: isWide ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Flexible(
            fit: isWide ? FlexFit.loose : FlexFit.tight,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: _textRoom),
              child: Text(
                widget.message,
                style: body
                    .copyWith(height: 20 / 14)
                    .merge(style?.textStyle)
                    .copyWith(color: foreground),
              ),
            ),
          ),
          SizedBox(width: gap),
          if (widget.actionLabel != null) ...[
            button(
              size: RefractionButtonSize.sm,
              onPressed: () {
                if (_closing) return;
                widget.onAction!();
                close(RefractionSnackbarCloseReason.action);
              },
              ink: style?.actionColor ?? colors.primaryText,
              textStyle: body
                  .copyWith(fontWeight: FontWeight.w600)
                  .merge(style?.actionStyle),
              child: Text(widget.actionLabel!),
            ),
            SizedBox(width: gap),
          ],
          button(
            size: RefractionButtonSize.icon,
            onPressed: () => close(RefractionSnackbarCloseReason.dismiss),
            ink: style?.dismissColor ?? foreground.withValues(alpha: 0.6),
            hoverInk: style?.dismissHoverColor ?? foreground,
            iconSize: style?.dismissSize ?? 14,
            label: widget.dismissLabel,
            child: const RefractionIcon(RefractionIcons.snackbarClose),
          ),
        ],
      ),
    );

    return Positioned(
      left: 0,
      right: 0,
      bottom: math.max(_dock, MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        // A docked bar already keeps clear of the edge of the screen.
        bottom: _dock == 0,
        child: Padding(
          padding: style?.margin ?? EdgeInsets.all(theme.spacingLg),
          child: Align(
            alignment: AlignmentDirectional.bottomStart,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWide ? style?.maxWidth ?? 448 : double.infinity,
              ),
              child: noticeTransition(
                _entrance,
                Material(
                  type: MaterialType.transparency,
                  child: Semantics(
                    container: true,
                    role: SemanticsRole.status,
                    // A node of its own: the role cannot be the live region.
                    child: Semantics(
                      container: true,
                      liveRegion: true,
                      child: MouseRegion(
                        onEnter: (_) => _hold(pointedAt: true),
                        onExit: (_) => _hold(pointedAt: false),
                        child: FloatingFocus(
                          from: widget.from,
                          leaving: _closing,
                          onFocusChange: (focused) => _hold(focused: focused),
                          onKeyEvent: (_, event) {
                            if (event is! KeyDownEvent ||
                                event.logicalKey != LogicalKeyboardKey.escape) {
                              return KeyEventResult.ignored;
                            }
                            close(RefractionSnackbarCloseReason.dismiss);
                            return KeyEventResult.handled;
                          },
                          child: bar,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

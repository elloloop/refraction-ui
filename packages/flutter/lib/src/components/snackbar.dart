import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/refraction_theme.dart';

/// Why a [RefractionSnackbar] closed.
enum RefractionSnackbarCloseReason {
  /// Its time ran out.
  timeout,

  /// A person took its action.
  action,

  /// A person dismissed it, or another snackbar took its place.
  dismiss,
}

/// A short message about something that just happened, with at most one
/// action, such as Undo.
///
/// It closes by itself, and waits while a person points at it or has focus
/// inside it. `RefractionSnackbar` is the Flutter analogue of the `Snackbar`
/// component from the React Refraction UI package. Like [RefractionToast] it
/// is called and not built: [show] puts it above the page, at the bottom
/// start corner, and gives back why it closed.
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
  /// The one on screen. A new one takes its place, so two never stack.
  static GlobalKey<_SnackbarViewState>? _current;

  /// How long a snackbar stays when [show] is given no `duration`.
  static const Duration defaultDuration = Duration(seconds: 6);

  /// Shows [message] at the bottom start corner of the nearest [Overlay].
  ///
  /// With an [actionLabel] and an [onAction] it offers that one action; taking
  /// it calls [onAction] and closes with [RefractionSnackbarCloseReason.action].
  /// It stays for [duration] while not pointed at or focused;
  /// [Duration.zero] keeps it until it is acted on. [dismissLabel] is the
  /// accessible name of the dismiss button.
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
  }) {
    final overlay = Overlay.of(context);
    // The overlay may sit above the theme, so the bar is given the theme of
    // the place it was shown from.
    final theme = RefractionTheme.of(context).data;
    final closed = Completer<RefractionSnackbarCloseReason>();
    final key = GlobalKey<_SnackbarViewState>();
    late final OverlayEntry entry;

    _current?.currentState?.closeNow(RefractionSnackbarCloseReason.dismiss);
    _current = key;

    entry = OverlayEntry(
      builder: (_) => RefractionTheme(
        data: theme,
        child: _SnackbarView(
          key: key,
          message: message,
          actionLabel: onAction == null ? null : actionLabel,
          onAction: onAction,
          duration: duration,
          dismissLabel: dismissLabel,
          onClosed: (reason) {
            entry.remove();
            entry.dispose();
            if (_current == key) _current = null;
            closed.complete(reason);
          },
        ),
      ),
    );
    overlay.insert(entry);
    return closed.future;
  }
}

class _SnackbarView extends StatefulWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
  final String dismissLabel;

  /// Called once, when the bar has left the screen.
  final ValueChanged<RefractionSnackbarCloseReason> onClosed;

  const _SnackbarView({
    super.key,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.duration,
    required this.dismissLabel,
    required this.onClosed,
  });

  @override
  State<_SnackbarView> createState() => _SnackbarViewState();
}

class _SnackbarViewState extends State<_SnackbarView>
    with TickerProviderStateMixin {
  /// The width from which the bar is as wide as its words, and no wider than
  /// [_maxWidth]. Below it the bar spans the screen.
  static const double _wide = 640;
  static const double _maxWidth = 448;
  static const double _margin = 16;

  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );

  /// Its time on screen. Stopping it keeps what is left, and a person who
  /// asked for less motion is given the same time to read as anyone.
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: widget.duration,
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _pointedAt = false;
  bool _focused = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _entrance.forward();
    _time.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        close(RefractionSnackbarCloseReason.timeout);
      }
    });
    _hold();
  }

  @override
  void dispose() {
    _time.dispose();
    _entrance.dispose();
    super.dispose();
  }

  /// Runs its time while nobody holds it, and stops it while somebody does.
  void _hold({bool? pointedAt, bool? focused}) {
    _pointedAt = pointedAt ?? _pointedAt;
    _focused = focused ?? _focused;
    if (_closing || widget.duration == Duration.zero) return;
    if (_pointedAt || _focused) {
      _time.stop();
    } else {
      _time.forward();
    }
  }

  /// Leaves the screen, then reports [reason].
  Future<void> close(RefractionSnackbarCloseReason reason) async {
    if (_closing) return;
    _closing = true;
    _time.stop();
    await _entrance.reverse();
    widget.onClosed(reason);
  }

  /// Leaves at once, for the snackbar that takes its place.
  void closeNow(RefractionSnackbarCloseReason reason) {
    if (_closing) return;
    _closing = true;
    _time.stop();
    widget.onClosed(reason);
  }

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final colors = theme.colors;
    final isWide = MediaQuery.sizeOf(context).width >= _wide;
    final still = MediaQuery.disableAnimationsOf(context);
    final entrance = still
        ? const AlwaysStoppedAnimation<double>(1)
        : CurvedAnimation(parent: _entrance, curve: Curves.easeOutCubic);

    final bar = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.popover,
        borderRadius: BorderRadius.circular(theme.borderRadius),
        border: Border.all(color: colors.border),
        boxShadow: theme.heavyShadow,
      ),
      child: Row(
        mainAxisSize: isWide ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Flexible(
            fit: isWide ? FlexFit.loose : FlexFit.tight,
            child: Text(
              widget.message,
              style: theme.textStyle.copyWith(
                fontSize: 14,
                color: colors.popoverForeground,
              ),
            ),
          ),
          if (widget.actionLabel != null) ...[
            const SizedBox(width: 12),
            _SnackbarButton(
              label: widget.actionLabel!,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              onPressed: () {
                widget.onAction!();
                close(RefractionSnackbarCloseReason.action);
              },
              builder: (hovered) => Text(
                widget.actionLabel!,
                style: theme.textStyle.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.primary,
                ),
              ),
            ),
          ],
          const SizedBox(width: 12),
          _SnackbarButton(
            label: widget.dismissLabel,
            padding: const EdgeInsets.all(4),
            onPressed: () => close(RefractionSnackbarCloseReason.dismiss),
            builder: (hovered) => Icon(
              Icons.close,
              size: 14,
              color: hovered ? colors.foreground : colors.mutedForeground,
            ),
          ),
        ],
      ),
    );

    return Positioned(
      left: _margin,
      right: _margin,
      bottom: _margin,
      child: SafeArea(
        child: Align(
          alignment: AlignmentDirectional.bottomStart,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isWide ? _maxWidth : double.infinity,
            ),
            child: FadeTransition(
              opacity: entrance,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.25),
                  end: Offset.zero,
                ).animate(entrance),
                child: Material(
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
    );
  }
}

/// A small button of the bar: muted behind it when pointed at, and ringed
/// when the keyboard is on it.
class _SnackbarButton extends StatefulWidget {
  final String label;
  final EdgeInsets padding;
  final VoidCallback onPressed;
  final Widget Function(bool hovered) builder;

  const _SnackbarButton({
    required this.label,
    required this.padding,
    required this.onPressed,
    required this.builder,
  });

  @override
  State<_SnackbarButton> createState() => _SnackbarButtonState();
}

class _SnackbarButtonState extends State<_SnackbarButton> {
  bool _hovered = false;
  bool _highlighted = false;

  @override
  Widget build(BuildContext context) {
    final colors = RefractionTheme.of(context).data.colors;

    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      label: widget.label,
      onTap: widget.onPressed,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (hovered) => setState(() => _hovered = hovered),
        onShowFocusHighlight: (shown) => setState(() => _highlighted = shown),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onPressed(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: Container(
            padding: widget.padding,
            decoration: BoxDecoration(
              color: _hovered ? colors.muted : null,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: _highlighted ? colors.ring : Colors.transparent,
                width: 2,
              ),
            ),
            child: widget.builder(_hovered),
          ),
        ),
      ),
    );
  }
}

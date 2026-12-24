import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/clock_text.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';
import 'avatar.dart';

/// Whether a call is with voice only or with video.
enum RefractionIncomingCallKind { audio, video }

/// What Escape does on a [RefractionIncomingCallCard].
enum RefractionIncomingCallEscape {
  /// Nothing: the call keeps ringing.
  none,

  /// Declines the call.
  decline,

  /// Calls [RefractionIncomingCallCard.onDismiss], to put the card away.
  dismiss,
}

/// How a [RefractionIncomingCallCard] takes its place.
enum RefractionIncomingCallLayout {
  /// A card over the app. The app positions it, usually at the top end.
  overlay,

  /// The whole content of a small window of its own.
  window,
}

/// A ringing call, with Accept and Decline.
///
/// When it appears the card takes the focus itself, never Accept, so that a
/// stray Enter does not answer. With a [timeout] it counts down, and calls
/// [onTimeout] once when the time is up. The card plays no sound.
///
/// ```dart
/// RefractionIncomingCallCard(
///   callerName: 'Ada Lovelace',
///   kind: RefractionIncomingCallKind.video,
///   timeout: const Duration(seconds: 30),
///   onAccept: join,
///   onDecline: hangUp,
/// )
/// ```
class RefractionIncomingCallCard extends StatefulWidget {
  /// Who is calling.
  final String callerName;

  /// A picture of the caller. Without one their initials show.
  final String? imageUrl;

  /// Voice only or video.
  final RefractionIncomingCallKind kind;

  /// Says what kind of call this is, instead of "Incoming audio call" or
  /// "Incoming video call".
  final String? kindLabel;

  /// Where the call is from, such as a meeting or a team.
  final String? detail;

  /// Answers the call.
  final VoidCallback onAccept;

  /// Rejects the call.
  final VoidCallback onDecline;

  /// Puts the card away, for [RefractionIncomingCallEscape.dismiss].
  final VoidCallback? onDismiss;

  /// Called once when the time is up. Without it [onDecline] is called.
  final VoidCallback? onTimeout;

  /// How long the call rings.
  final Duration? timeout;

  /// The time left, when the app keeps the time itself. Without it the card
  /// counts down from [timeout].
  final Duration? remaining;

  /// What Escape does.
  final RefractionIncomingCallEscape escape;

  /// Over the app, or a window of its own.
  final RefractionIncomingCallLayout layout;

  /// Whether the card takes the focus when it appears.
  final bool autofocus;

  /// The words on the Accept button.
  final String acceptLabel;

  /// The words on the Decline button.
  final String declineLabel;

  /// The words for the time left, given as `m:ss`.
  final String Function(String time) countdownLabel;

  /// Creates a ringing call.
  const RefractionIncomingCallCard({
    super.key,
    required this.callerName,
    required this.onAccept,
    required this.onDecline,
    this.imageUrl,
    this.kind = RefractionIncomingCallKind.audio,
    this.kindLabel,
    this.detail,
    this.onDismiss,
    this.onTimeout,
    this.timeout,
    this.remaining,
    this.escape = RefractionIncomingCallEscape.none,
    this.layout = RefractionIncomingCallLayout.overlay,
    this.autofocus = true,
    this.acceptLabel = 'Accept',
    this.declineLabel = 'Decline',
    this.countdownLabel = _endsIn,
  });

  static String _endsIn(String time) => 'Ends in $time';

  @override
  State<RefractionIncomingCallCard> createState() =>
      _RefractionIncomingCallCardState();
}

class _RefractionIncomingCallCardState extends State<RefractionIncomingCallCard>
    with SingleTickerProviderStateMixin {
  final _node = FocusNode(debugLabel: 'incoming call');
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  Timer? _ticker;

  /// The time left while the card keeps it.
  late Duration? _left = widget.timeout;
  bool _timedOut = false;

  /// The length of the ring, when it has one.
  Duration? get _total =>
      (widget.timeout ?? Duration.zero) > Duration.zero ? widget.timeout : null;

  /// The time left to show, or null without a countdown.
  Duration? get _remaining {
    var left = widget.remaining ?? (_total == null ? null : _left);
    if (left == null) return null;
    if (left.isNegative) left = Duration.zero;
    final total = _total;
    return total != null && left > total ? total : left;
  }

  bool get _expired => _remaining == Duration.zero;

  @override
  void initState() {
    super.initState();
    _node.addListener(_onFocus);
    if (widget.autofocus) {
      // Asked for, not `autofocus`, which leaves a focused field its focus and
      // so lets typing go on under the call.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _node.requestFocus();
      });
    }
    _keepTime();
  }

  @override
  void didUpdateWidget(RefractionIncomingCallCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.timeout != oldWidget.timeout) _left = widget.timeout;
    _keepTime();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pulse.dispose();
    _node.dispose();
    super.dispose();
  }

  void _onFocus() => setState(() {});

  /// Runs the clock only while the card keeps a time that can still pass, and
  /// reports the end of it once.
  void _keepTime() {
    final counting =
        widget.remaining == null && _total != null && _left! > Duration.zero;
    if (!counting) {
      _ticker?.cancel();
      _ticker = null;
    } else {
      _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _left = _left! - const Duration(seconds: 1));
        _keepTime();
      });
    }
    if (!_expired) {
      _timedOut = false;
    } else if (!_timedOut) {
      _timedOut = true;
      // After the frame: the app usually removes the card in answer.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) (widget.onTimeout ?? widget.onDecline)();
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final action = switch (widget.escape) {
      RefractionIncomingCallEscape.none => null,
      RefractionIncomingCallEscape.decline => widget.onDecline,
      RefractionIncomingCallEscape.dismiss => widget.onDismiss,
    };
    if (action == null ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    action();
    return KeyEventResult.handled;
  }

  String get _kindLabel =>
      widget.kindLabel ??
      switch (widget.kind) {
        RefractionIncomingCallKind.audio => 'Incoming audio call',
        RefractionIncomingCallKind.video => 'Incoming video call',
      };

  IconData get _kindIcon => switch (widget.kind) {
    RefractionIncomingCallKind.audio => Icons.call,
    RefractionIncomingCallKind.video => Icons.videocam,
  };

  Widget _avatar(BuildContext context) {
    final colors = context.refractionColors;
    final initials = widget.callerName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first)
        .join();
    const size = 72.0;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final pulsing = !_expired && !reduceMotion;
    if (pulsing && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!pulsing) {
      _pulse.stop();
    }
    return ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (pulsing)
            Positioned.fill(
              child: ScaleTransition(
                scale: Tween<double>(begin: 1, end: 1.5).animate(_pulse),
                child: FadeTransition(
                  opacity: Tween<double>(begin: 0.4, end: 0).animate(_pulse),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.card,
              border: Border.all(
                width: _expired ? 2 : 4,
                color: _expired
                    ? colors.border
                    : colors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: RefractionAvatar(
              imageUrl: widget.imageUrl,
              fallbackText: initials,
              size: size,
            ),
          ),
        ],
      ),
    );
  }

  Widget _countdown(BuildContext context, Duration left) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final total = _total;
    // Rounded up, so that part of a second still reads 0:01.
    final shown = Duration(seconds: (left.inMilliseconds / 1000).ceil());
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Column(
      spacing: 6,
      children: [
        Text(
          widget.countdownLabel(clockText(shown)),
          textAlign: TextAlign.center,
          style: theme.textStyle.copyWith(
            fontSize: 12,
            color: colors.mutedForeground,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (total != null)
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(theme.radiusPill),
              child: Container(
                height: 4,
                color: colors.muted,
                alignment: AlignmentDirectional.centerStart,
                child: AnimatedFractionallySizedBox(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(seconds: 1),
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: math.min(
                    1,
                    left.inMicroseconds / total.inMicroseconds,
                  ),
                  heightFactor: 1,
                  child: ColoredBox(color: colors.primary),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _button(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required Color foreground,
    required VoidCallback onPressed,
  }) {
    final theme = context.refractionTheme;
    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: hovered ? color.withValues(alpha: 0.9) : color,
          borderRadius: BorderRadius.circular(theme.radiusPill),
        ),
        // Drawn over the button, so that the ring shows on either colour.
        foregroundDecoration: focused
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(theme.radiusPill),
                border: Border.all(color: theme.colors.ring, width: 3),
              )
            : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            Icon(icon, size: 18, color: foreground),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textStyle.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final window = widget.layout == RefractionIncomingCallLayout.window;
    final left = _remaining;
    final detail = widget.detail;
    final success = colors.success;
    final ringed =
        _node.hasPrimaryFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

    final content = Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          _avatar(context),
          ExcludeSemantics(
            child: Column(
              spacing: 4,
              children: [
                Text(
                  widget.callerName,
                  textAlign: TextAlign.center,
                  style: theme.textStyle.copyWith(
                    fontSize: window ? 24 : 18,
                    fontWeight: FontWeight.w600,
                    color: colors.cardForeground,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: Icon(
                            _kindIcon,
                            size: 16,
                            color: colors.mutedForeground,
                          ),
                        ),
                      ),
                      TextSpan(text: _kindLabel),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textStyle.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: colors.mutedForeground,
                  ),
                ),
                if (detail != null)
                  Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: theme.textStyle.copyWith(
                      fontSize: 14,
                      color: colors.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
          if (left != null) _countdown(context, left),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: _button(
                  context,
                  icon: Icons.call_end,
                  label: widget.declineLabel,
                  color: colors.destructive,
                  foreground: colors.destructiveForeground,
                  onPressed: widget.onDecline,
                ),
              ),
              Expanded(
                child: _button(
                  context,
                  icon: _kindIcon,
                  label: widget.acceptLabel,
                  color: success,
                  foreground:
                      ThemeData.estimateBrightnessForColor(success) ==
                          Brightness.dark
                      ? Colors.white
                      : Colors.black,
                  onPressed: widget.onAccept,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final radius = BorderRadius.circular(window ? 0 : theme.radiusLg);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: true,
      label: [widget.callerName, _kindLabel, ?detail].join(', '),
      child: Focus(
        focusNode: _node,
        includeSemantics: false,
        onKeyEvent: _onKey,
        child: Container(
          width: window ? double.infinity : null,
          height: window ? double.infinity : null,
          constraints: window ? null : const BoxConstraints(maxWidth: 384),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: radius,
            border: window ? null : Border.all(color: colors.border),
            boxShadow: window ? null : theme.heavyShadow,
          ),
          foregroundDecoration: ringed
              ? BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: colors.ring, width: 2),
                )
              : null,
          alignment: window ? Alignment.center : null,
          child: SingleChildScrollView(child: content),
        ),
      ),
    );
  }
}

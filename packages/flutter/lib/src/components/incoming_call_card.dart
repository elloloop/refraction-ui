import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/button_look.dart';
import '../internal/clock_text.dart';
import '../internal/even_or_stacked.dart';
import '../internal/overlay_surface.dart';
import '../internal/ping.dart';
import '../internal/pressable.dart';
import '../internal/rise_in.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'avatar.dart';
import '../internal/line_icons.dart';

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

/// The look of a [RefractionIncomingCallCard]. What a field leaves out comes
/// from the theme's tokens.
class RefractionIncomingCallCardStyle
    extends RefractionComponentStyle<RefractionIncomingCallCardStyle> {
  /// The surface. Defaults to [RefractionColors.card].
  final Color? background;

  /// The outline of the overlay. Defaults to [RefractionColors.border].
  final Color? borderColor;

  /// The width of the outline.
  final double? borderWidth;

  /// The corners of the overlay. A window has none.
  final BorderRadius? borderRadius;

  /// The shadow of the overlay.
  final List<BoxShadow>? shadow;

  /// How wide the overlay grows.
  final double? width;

  /// The room inside the edge.
  final EdgeInsetsGeometry? padding;

  /// The room between avatar, text, time left and buttons.
  final double? gap;

  /// The caller's name.
  final TextStyle? titleStyle;

  /// What kind of call it is, and where it is from.
  final TextStyle? descriptionStyle;

  /// The width and height of the avatar.
  final double? avatarSize;

  /// The ring around the avatar while it rings, drawn at 30% of its strength,
  /// and its pulse. Defaults to [RefractionColors.primary].
  final Color? haloColor;

  /// The ring around the avatar once the time is up. Defaults to
  /// [RefractionColors.border].
  final Color? haloIdleColor;

  /// The width of the ring around the avatar while it rings.
  final double? haloWidth;

  /// The disc that grows from behind the avatar. Defaults to [haloColor] at 40%
  /// of its strength.
  final Color? pulseColor;

  /// How long that disc takes to grow. Defaults to 1.5 seconds.
  final Duration? pulseDuration;

  /// The time left, in the bar. Defaults to [RefractionColors.primary].
  final Color? barColor;

  /// The time gone, in the bar. Defaults to [RefractionColors.muted].
  final Color? barTrackColor;

  /// The height of the bar.
  final double? barHeight;

  /// The least height of the buttons.
  final double? buttonHeight;

  /// The corners of the buttons. Defaults to fully round.
  final BorderRadius? buttonRadius;

  /// The words on the buttons.
  final TextStyle? buttonTextStyle;

  /// The fill of Accept. Defaults to [RefractionColors.success].
  final Color? acceptColor;

  /// The fill of Accept under the pointer. Defaults to [acceptColor] at 90% of
  /// its strength.
  final Color? acceptHoverColor;

  /// The words and the icon on Accept.
  final Color? acceptForeground;

  /// The fill of Decline. Defaults to [RefractionColors.destructive].
  final Color? declineColor;

  /// The fill of Decline under the pointer. Defaults to [declineColor] at 90%
  /// of its strength.
  final Color? declineHoverColor;

  /// The words and the icon on Decline.
  final Color? declineForeground;

  /// The ring around whatever has the keyboard's focus.
  final Color? focusRingColor;

  /// How long the overlay takes to appear. Defaults to
  /// [RefractionThemeData.motionDuration].
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionIncomingCallCardStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.width,
    this.padding,
    this.gap,
    this.titleStyle,
    this.descriptionStyle,
    this.avatarSize,
    this.haloColor,
    this.haloIdleColor,
    this.haloWidth,
    this.pulseColor,
    this.pulseDuration,
    this.barColor,
    this.barTrackColor,
    this.barHeight,
    this.buttonHeight,
    this.buttonRadius,
    this.buttonTextStyle,
    this.acceptColor,
    this.acceptHoverColor,
    this.acceptForeground,
    this.declineColor,
    this.declineHoverColor,
    this.declineForeground,
    this.focusRingColor,
    this.duration,
  });

  @override
  RefractionIncomingCallCardStyle merge(
    RefractionIncomingCallCardStyle? other,
  ) {
    if (other == null) return this;
    return RefractionIncomingCallCardStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      width: width ?? other.width,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      avatarSize: avatarSize ?? other.avatarSize,
      haloColor: haloColor ?? other.haloColor,
      haloIdleColor: haloIdleColor ?? other.haloIdleColor,
      haloWidth: haloWidth ?? other.haloWidth,
      pulseColor: pulseColor ?? other.pulseColor,
      pulseDuration: pulseDuration ?? other.pulseDuration,
      barColor: barColor ?? other.barColor,
      barTrackColor: barTrackColor ?? other.barTrackColor,
      barHeight: barHeight ?? other.barHeight,
      buttonHeight: buttonHeight ?? other.buttonHeight,
      buttonRadius: buttonRadius ?? other.buttonRadius,
      buttonTextStyle:
          other.buttonTextStyle?.merge(buttonTextStyle) ?? buttonTextStyle,
      acceptColor: acceptColor ?? other.acceptColor,
      acceptHoverColor: acceptHoverColor ?? other.acceptHoverColor,
      acceptForeground: acceptForeground ?? other.acceptForeground,
      declineColor: declineColor ?? other.declineColor,
      declineHoverColor: declineHoverColor ?? other.declineHoverColor,
      declineForeground: declineForeground ?? other.declineForeground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
    );
  }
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
  final String? avatarUrl;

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

  /// What Escape does while the focus is in the card.
  final RefractionIncomingCallEscape escapeBehavior;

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

  /// The look of this one card. What it leaves out comes from the
  /// [RefractionIncomingCallCardStyle] of the theme, and then from its tokens.
  final RefractionIncomingCallCardStyle? style;

  /// Creates a ringing call.
  const RefractionIncomingCallCard({
    super.key,
    required this.callerName,
    required this.onAccept,
    required this.onDecline,
    String? avatarUrl,
    @Deprecated('Use avatarUrl') String? imageUrl,
    this.kind = RefractionIncomingCallKind.audio,
    this.kindLabel,
    this.detail,
    this.onDismiss,
    this.onTimeout,
    this.timeout,
    this.remaining,
    RefractionIncomingCallEscape? escapeBehavior,
    @Deprecated('Use escapeBehavior') RefractionIncomingCallEscape? escape,
    this.layout = RefractionIncomingCallLayout.overlay,
    this.autofocus = true,
    this.acceptLabel = 'Accept',
    this.declineLabel = 'Decline',
    this.countdownLabel = _endsIn,
    this.style,
  }) : avatarUrl = avatarUrl ?? imageUrl,
       escapeBehavior =
           escapeBehavior ?? escape ?? RefractionIncomingCallEscape.none;

  /// The picture of the caller.
  @Deprecated('Use avatarUrl')
  String? get imageUrl => avatarUrl;

  /// What Escape does.
  @Deprecated('Use escapeBehavior')
  RefractionIncomingCallEscape get escape => escapeBehavior;

  static String _endsIn(String time) => 'Ends in $time';

  @override
  State<RefractionIncomingCallCard> createState() =>
      _RefractionIncomingCallCardState();
}

class _RefractionIncomingCallCardState extends State<RefractionIncomingCallCard>
    with SingleTickerProviderStateMixin {
  /// It takes the focus when it appears, but is no stop for the Tab key.
  final _node = FocusNode(debugLabel: 'incoming call', skipTraversal: true);
  late final _pulse = AnimationController(vsync: this);

  /// The disc grows fast and slows down, and is gone for the last quarter.
  late final _growth = CurvedAnimation(parent: _pulse, curve: pingCurve);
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
    _growth.dispose();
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
    final action = switch (widget.escapeBehavior) {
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

  RefractionIconShape get _kindIcon => switch (widget.kind) {
    RefractionIncomingCallKind.audio => RefractionIcons.call,
    RefractionIncomingCallKind.video => RefractionIcons.callVideo,
  };

  Widget _avatar(BuildContext context, RefractionIncomingCallCardStyle? look) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final avatar = theme.componentStyle<RefractionAvatarStyle>();
    final halo = look?.haloColor ?? colors.primary;
    final haloWidth = look?.haloWidth ?? 4;
    final size = look?.avatarSize ?? 64;
    // The gap between the picture and its ring.
    const gap = 2.0;
    final lineWidth = _expired ? math.min(2.0, haloWidth) : haloWidth;
    final corners =
        avatar?.borderRadius ?? BorderRadius.circular(theme.avatarRadius);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final pulsing = !_expired && !reduceMotion;
    _pulse.duration = look?.pulseDuration ?? const Duration(milliseconds: 1500);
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
            // Smaller than the avatar, so that it has faded before it reaches
            // the edge of the card.
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(gap + haloWidth + size / 10),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 1, end: 2).animate(_growth),
                  child: FadeTransition(
                    opacity: Tween<double>(begin: 1, end: 0).animate(_growth),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: look?.pulseColor ?? halo.withValues(alpha: 0.4),
                        borderRadius: corners,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Container(
            // The ring keeps its room when the time is up, so nothing moves.
            margin: EdgeInsets.all(haloWidth - lineWidth),
            padding: const EdgeInsets.all(gap),
            decoration: BoxDecoration(
              color: look?.background ?? colors.card,
              borderRadius:
                  corners + BorderRadius.all(Radius.circular(gap + lineWidth)),
              border: Border.all(
                width: lineWidth,
                color: _expired
                    ? look?.haloIdleColor ?? colors.border
                    : halo.withValues(alpha: 0.3),
              ),
            ),
            child: RefractionAvatar(
              imageUrl: widget.avatarUrl,
              fallbackText: widget.callerName,
              size: size,
            ),
          ),
        ],
      ),
    );
  }

  Widget _countdown(
    BuildContext context,
    Duration left,
    RefractionIncomingCallCardStyle? look,
  ) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final total = _total;
    // Rounded up, so that part of a second still reads 0:01.
    final shown = Duration(seconds: (left.inMilliseconds / 1000).ceil());
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Column(
      spacing: theme.spacingSm,
      children: [
        Text(
          widget.countdownLabel(clockText(shown)),
          textAlign: TextAlign.center,
          style: theme.resolvedTypography.caption.copyWith(
            height: 16 / 12,
            color: look?.descriptionStyle?.color ?? colors.mutedForeground,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (total != null)
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(theme.radiusPill),
              child: Container(
                height: look?.barHeight ?? 4,
                color: look?.barTrackColor ?? colors.muted,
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
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: look?.barColor ?? colors.primary,
                      borderRadius: BorderRadius.circular(theme.radiusPill),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _button(
    BuildContext context, {
    required RefractionIncomingCallCardStyle? look,
    required RefractionIconShape icon,
    required String label,
    required Color color,
    required Color? hoverColor,
    required Color foreground,
    required VoidCallback onPressed,
  }) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => ButtonBox(
        constraints: BoxConstraints(
          minHeight: look?.buttonHeight ?? 44,
          minWidth: 44,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacingLg,
          vertical: theme.spacingXs,
        ),
        decoration: BoxDecoration(
          color: hovered
              ? hoverColor ?? color.withValues(alpha: color.a * 0.9)
              : color,
          borderRadius:
              look?.buttonRadius ?? BorderRadius.circular(theme.radiusPill),
        ),
        focusRing: focused ? look?.focusRingColor ?? theme.colors.ring : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: theme.spacingSm,
          children: [
            RefractionIcon(icon, size: 16, color: foreground),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: type.body
                    .copyWith(
                      fontWeight: type.label.fontWeight,
                      height: 20 / 14,
                    )
                    .merge(look?.buttonTextStyle)
                    .copyWith(color: foreground),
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
    final type = theme.resolvedTypography;
    final look = RefractionComponentStyle.resolve(context, widget.style);
    final window = widget.layout == RefractionIncomingCallLayout.window;
    final left = _remaining;
    final detail = widget.detail;
    final ringed =
        _node.hasPrimaryFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final description = type.body
        .copyWith(color: colors.mutedForeground, height: 20 / 14)
        .merge(look?.descriptionStyle);

    // The outline lies over the card, so the room for it is added here.
    final outline = window ? 0.0 : look?.borderWidth ?? theme.lineWidth;
    final content = Padding(
      padding: (look?.padding ?? EdgeInsets.all(theme.cardPadding)).add(
        EdgeInsets.all(outline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: look?.gap ?? 20,
        children: [
          _avatar(context, look),
          Column(
            spacing: 6,
            children: [
              Semantics(
                header: true,
                child: BalancedLines(
                  child: Text(
                    widget.callerName,
                    textAlign: TextAlign.center,
                    style: type.title
                        .apply(fontSizeFactor: window ? 1.2 : 0.9)
                        .copyWith(color: colors.cardForeground, height: 1.25)
                        .merge(look?.titleStyle),
                  ),
                ),
              ),
              Column(
                spacing: theme.spacingXs,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: RefractionIcon(
                              _kindIcon,
                              size: 16,
                              color: description.color,
                            ),
                          ),
                        ),
                        TextSpan(text: _kindLabel),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: description,
                  ),
                  if (detail != null)
                    BalancedLines(
                      child: Text(
                        detail,
                        textAlign: TextAlign.center,
                        style: description,
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (left != null) _countdown(context, left, look),
          EvenOrStacked(
            gap: theme.spacingMd,
            children: [
              _button(
                context,
                look: look,
                icon: RefractionIcons.hangUp,
                label: widget.declineLabel,
                color: look?.declineColor ?? colors.destructive,
                hoverColor: look?.declineHoverColor,
                foreground:
                    look?.declineForeground ?? colors.destructiveForeground,
                onPressed: widget.onDecline,
              ),
              _button(
                context,
                look: look,
                icon: _kindIcon,
                label: widget.acceptLabel,
                color: look?.acceptColor ?? colors.success,
                hoverColor: look?.acceptHoverColor,
                foreground: look?.acceptForeground ?? colors.successForeground,
                onPressed: widget.onAccept,
              ),
            ],
          ),
        ],
      ),
    );

    final radius = window
        ? BorderRadius.zero
        : look?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    Widget panel(bool bounded) => Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: true,
      role: SemanticsRole.alertDialog,
      // Named as a route, which is what gets the name to a web page. VoiceOver
      // on iOS reads the heading by itself and would say it twice.
      scopesRoute: true,
      namesRoute: defaultTargetPlatform != TargetPlatform.iOS,
      label: defaultTargetPlatform == TargetPlatform.iOS
          ? null
          : [widget.callerName, _kindLabel, ?detail].join(', '),
      child: Focus(
        focusNode: _node,
        includeSemantics: false,
        onKeyEvent: _onKey,
        child: Container(
          width: window ? double.infinity : null,
          height: window && bounded ? double.infinity : null,
          constraints: window
              ? null
              : BoxConstraints(maxWidth: look?.width ?? 352),
          clipBehavior: window ? Clip.none : Clip.antiAlias,
          decoration: BoxDecoration(
            color: look?.background ?? colors.card,
            borderRadius: radius,
            boxShadow: window ? null : look?.shadow ?? theme.dialogShadow,
          ),
          foregroundDecoration: ringed
              ? BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(
                    color: look?.focusRingColor ?? colors.ring,
                    width: theme.focusRingWidth,
                  ),
                )
              // Never null: one that comes and goes builds the card anew.
              : window
              ? const BoxDecoration()
              : BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(
                    color: look?.borderColor ?? colors.border,
                    width: look?.borderWidth ?? theme.lineWidth,
                  ),
                ),
          alignment: window ? Alignment.center : null,
          child: SingleChildScrollView(child: content),
        ),
      ),
    );
    // A window comes and goes by itself. In a place without a height, as in a
    // column that scrolls, it takes that of what it holds.
    return window
        ? LayoutBuilder(
            builder: (context, constraints) =>
                panel(constraints.hasBoundedHeight),
          )
        : RiseIn(from: -8, duration: look?.duration, child: panel(true));
  }
}

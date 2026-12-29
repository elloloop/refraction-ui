import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/initials.dart';
import '../internal/ping.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'avatar.dart';
import 'button.dart';
import 'icon_button.dart';
import '../internal/line_icons.dart';

/// Who a [RefractionVoicePill] stands for. It picks the initials and the color
/// of the avatar.
enum RefractionVoicePillSpeaker {
  /// The assistant.
  ai,

  /// The person who uses the app.
  user,

  /// Somebody else, called [RefractionVoicePill.customSpeakerLabel].
  custom,
}

/// Where a [RefractionVoicePill] floats. The start and the end of the top and
/// the bottom follow the reading direction; the sides are left and right.
enum RefractionVoicePillPosition {
  /// Where it is put.
  inline,
  topStart,
  topCenter,
  topEnd,
  bottomStart,
  bottomCenter,
  bottomEnd,
  leftStart,
  leftCenter,
  leftEnd,
  rightStart,
  rightCenter,
  rightEnd,
}

/// The look of a [RefractionVoicePill]. What a field leaves out comes from the
/// theme's tokens.
class RefractionVoicePillStyle
    extends RefractionComponentStyle<RefractionVoicePillStyle> {
  /// The surface.
  final Color? background;

  /// The label.
  final Color? foreground;

  /// The line under the label.
  final Color? subForeground;

  /// The outline.
  final Color? borderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners. They are round by default.
  final BorderRadius? borderRadius;

  /// The shadows around it.
  final List<BoxShadow>? shadow;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The room between the avatar and the text.
  final double? gap;

  /// The width at which it stops growing. Defaults to 352.
  final double? maxWidth;

  /// The avatar and its pulse.
  final Color? accent;

  /// The initials on [accent].
  final Color? accentForeground;

  /// The avatar and its pulse while the user speaks.
  final Color? userAccent;

  /// The initials on [userAccent].
  final Color? userAccentForeground;

  /// The avatar while muted.
  final Color? mutedAccent;

  /// The initials on [mutedAccent].
  final Color? mutedAccentForeground;

  /// The label, on top of the theme's body text. Its color is [foreground].
  final TextStyle? labelStyle;

  /// The line under it, on top of the theme's caption. Its color is
  /// [subForeground].
  final TextStyle? subStyle;

  /// The control that turns the sound off. Its pressed colors are for while the
  /// sound is off.
  final RefractionIconButtonStyle? muteButton;

  /// The length of one pulse. Defaults to 1.4 seconds.
  final Duration? pulseDuration;

  /// Creates a style. Everything is optional.
  const RefractionVoicePillStyle({
    this.background,
    this.foreground,
    this.subForeground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.gap,
    this.maxWidth,
    this.accent,
    this.accentForeground,
    this.userAccent,
    this.userAccentForeground,
    this.mutedAccent,
    this.mutedAccentForeground,
    this.labelStyle,
    this.subStyle,
    this.muteButton,
    this.pulseDuration,
  });

  @override
  RefractionVoicePillStyle merge(RefractionVoicePillStyle? other) {
    if (other == null) return this;
    return RefractionVoicePillStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      subForeground: subForeground ?? other.subForeground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      maxWidth: maxWidth ?? other.maxWidth,
      accent: accent ?? other.accent,
      accentForeground: accentForeground ?? other.accentForeground,
      userAccent: userAccent ?? other.userAccent,
      userAccentForeground: userAccentForeground ?? other.userAccentForeground,
      mutedAccent: mutedAccent ?? other.mutedAccent,
      mutedAccentForeground:
          mutedAccentForeground ?? other.mutedAccentForeground,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      subStyle: other.subStyle?.merge(subStyle) ?? subStyle,
      muteButton: muteButton?.merge(other.muteButton) ?? other.muteButton,
      pulseDuration: pulseDuration ?? other.pulseDuration,
    );
  }
}

/// A pill that shows who is speaking, how loud, and whether the sound is off.
///
/// The avatar has the size, corners and text of the theme's
/// [RefractionAvatarStyle], and the control that turns the sound off is a
/// [RefractionIconButton].
///
/// It is a live region: a screen reader says who speaks, [label], [sub] and
/// whether the pill is [muted] when one of them changes, and never the loudness.
///
/// ```dart
/// RefractionVoicePill(
///   label: 'Alex',
///   sub: 'Listening',
///   intensity: level,
///   muted: muted,
///   onToggleMute: () => setState(() => muted = !muted),
/// )
/// ```
class RefractionVoicePill extends StatefulWidget {
  /// Who the pill stands for.
  final RefractionVoicePillSpeaker speaker;

  /// The name of a [RefractionVoicePillSpeaker.custom] speaker. It gives the
  /// initials and is read out before [label].
  final String? customSpeakerLabel;

  /// The name on the pill, or what goes on.
  final String label;

  /// A second line, such as what the speaker is doing.
  final String? sub;

  /// How loud the voice is, from 0 to 1. The rings around the avatar grow with
  /// it; at 0 there are none.
  final double intensity;

  /// Whether the sound is off. It greys the avatar, stops the rings and turns
  /// the control on.
  final bool muted;

  /// Shows the control that turns the sound off, and is called when it is
  /// pressed. Change [muted] here.
  final VoidCallback? onToggleMute;

  /// Where the pill floats. Defaults to the bottom, in the middle. Any other
  /// place than [RefractionVoicePillPosition.inline] fills its parent to find
  /// it, so put the pill in a [Stack] over the page.
  final RefractionVoicePillPosition position;

  /// A picture or an icon in place of the initials.
  final Widget? avatar;

  /// The look of this one pill. What it leaves out comes from the
  /// [RefractionVoicePillStyle] of the theme, and then from its tokens.
  final RefractionVoicePillStyle? style;

  /// Creates a pill.
  const RefractionVoicePill({
    super.key,
    this.speaker = RefractionVoicePillSpeaker.ai,
    this.customSpeakerLabel,
    required this.label,
    this.sub,
    this.intensity = 0.0,
    this.muted = false,
    this.onToggleMute,
    this.position = RefractionVoicePillPosition.bottomCenter,
    this.avatar,
    this.style,
  });

  @override
  State<RefractionVoicePill> createState() => _RefractionVoicePillState();
}

class _RefractionVoicePillState extends State<RefractionVoicePill>
    with SingleTickerProviderStateMixin {
  /// The room the control takes, for a finger to hit it.
  static const _tapTarget = 44.0;

  /// The length of one pulse, the same at every intensity: with a new length a
  /// ring would jump at every change of a live voice.
  static const _pulseDuration = Duration(milliseconds: 1400);

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updatePulse();
  }

  @override
  void didUpdateWidget(RefractionVoicePill oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updatePulse();
  }

  bool get _still => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _updatePulse() {
    final duration =
        RefractionComponentStyle.resolve(
          context,
          widget.style,
        )?.pulseDuration ??
        _pulseDuration;
    if (_visualIntensity == 0 || _still) {
      _pulseController.reset();
    } else if (!_pulseController.isAnimating ||
        _pulseController.duration != duration) {
      // `repeat` reads the duration once, when it starts.
      _pulseController
        ..duration = duration
        ..repeat();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String get _speakerLabel {
    if (widget.speaker == RefractionVoicePillSpeaker.ai) return 'AI';
    if (widget.speaker == RefractionVoicePillSpeaker.user) return 'User';
    return widget.customSpeakerLabel?.trim().isNotEmpty == true
        ? widget.customSpeakerLabel!.trim()
        : 'AI';
  }

  String get _speakerKey {
    final raw = _speakerLabel
        .toLowerCase()
        .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return raw.isNotEmpty ? raw : 'ai';
  }

  String get _initials {
    if (_speakerKey == 'ai') return 'AI';
    if (_speakerKey == 'user') return 'U';

    // A key such as `guest_host` has two words too.
    return initialsOf(_speakerLabel.replaceAll(RegExp('[_-]+'), ' '));
  }

  /// The second line; an empty one is none.
  String? get _sub => widget.sub?.isEmpty == true ? null : widget.sub;

  /// What a screen reader says.
  String get _description => [
    '$_speakerLabel: ${widget.label}',
    ?_sub,
    if (widget.muted) 'muted',
  ].join(', ');

  /// A level meter that divides by nothing hears nothing.
  double get _clampedIntensity =>
      widget.intensity.isFinite ? widget.intensity.clamp(0.0, 1.0) : 0.0;
  double get _visualIntensity => widget.muted ? 0.0 : _clampedIntensity;

  double get _ringOpacity =>
      _visualIntensity == 0.0 ? 0.0 : 0.12 + _visualIntensity * 0.42;
  double get _ringScale => 1.0 + _visualIntensity * 0.35;

  /// The accent and the initials on it.
  (Color, Color) _accent(
    RefractionThemeData theme,
    RefractionVoicePillStyle? style,
  ) {
    final colors = theme.colors;
    if (widget.muted) {
      return (
        style?.mutedAccent ?? colors.muted,
        style?.mutedAccentForeground ?? colors.mutedForeground,
      );
    }
    if (_speakerKey == 'user') {
      return (
        style?.userAccent ?? colors.accentForeground,
        style?.userAccentForeground ?? colors.accent,
      );
    }
    return (
      style?.accent ?? colors.primary,
      style?.accentForeground ?? colors.primaryForeground,
    );
  }

  /// A pulse starts behind the avatar and fades out at the edge of the pill,
  /// short of the text. Where motion is reduced it stands still around it.
  Widget _buildPulseRing(
    double phaseOffset,
    Color accent,
    BorderRadius radius,
  ) {
    return AnimatedBuilder(
      key: ValueKey('pulse_ring_$phaseOffset'),
      animation: _pulseController,
      builder: (context, child) {
        final still = _still;
        final phase = still
            ? 0.0
            : pingCurve.transform((_pulseController.value + phaseOffset) % 1);
        final start = still ? 1.0 : 0.7;

        return Transform.scale(
          scale: start * (_ringScale + (2 - _ringScale) * phase),
          child: Opacity(opacity: _ringOpacity * (1 - phase), child: child),
        );
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: accent, width: 2),
        ),
      ),
    );
  }

  Widget _buildAvatar(
    RefractionThemeData theme,
    RefractionVoicePillStyle? style,
  ) {
    final look = RefractionComponentStyle.resolve<RefractionAvatarStyle>(
      context,
      null,
    );
    final (accent, accentForeground) = _accent(theme, style);
    final radius =
        look?.borderRadius ?? BorderRadius.circular(theme.radiusPill);

    return SizedBox.square(
      dimension: look?.size ?? RefractionAvatar.defaultSize,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          if (_visualIntensity > 0) ...[
            _buildPulseRing(0.0, accent, radius),
            if (!_still) _buildPulseRing(0.5, accent, radius),
          ],
          Container(
            decoration: BoxDecoration(color: accent, borderRadius: radius),
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            // A picture or a mark of the app's own looks as the initials do.
            child: IconTheme.merge(
              data: IconThemeData(color: accentForeground),
              child: DefaultTextStyle.merge(
                style: theme.resolvedTypography.label
                    .copyWith(height: 1, letterSpacing: 0)
                    .merge(look?.textStyle)
                    .copyWith(color: accentForeground),
                child:
                    widget.avatar ??
                    // A larger text size shrinks to fit the avatar.
                    FittedBox(fit: BoxFit.scaleDown, child: Text(_initials)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    RefractionThemeData theme,
    RefractionVoicePillStyle? style,
  ) {
    final colors = theme.colors;
    final typography = theme.resolvedTypography;
    final borderWidth = style?.borderWidth ?? theme.lineWidth;
    final gap = style?.gap ?? theme.spacingMd;
    final canMute = widget.onToggleMute != null;
    // The row is as high as the control's room: a little higher than an
    // avatar, which so has the same room on every side.
    final edge =
        theme.spacingSm - (_tapTarget - RefractionAvatar.defaultSize) / 2;

    // Round, like the end of the pill it sits in. While the sound is off it
    // looks the same under the pointer.
    final own = style?.muteButton;
    final muted = widget.muted;
    final pressedBackground = own?.pressedBackground ?? colors.muted;
    final pressedForeground = own?.pressedForeground ?? colors.foreground;
    final button = RefractionIconButtonStyle(
      pressedBackground: pressedBackground,
      pressedForeground: pressedForeground,
      pressedBorderColor: Colors.transparent,
      button: RefractionButtonStyle(
        foreground: colors.mutedForeground,
        hoverBackground: muted ? pressedBackground : null,
        hoverForeground: muted ? pressedForeground : colors.accentForeground,
        borderRadius: BorderRadius.circular(theme.radiusPill),
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: true,
      label: _description,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: math.min(
            math.max(0, MediaQuery.sizeOf(context).width - 32),
            style?.maxWidth ?? 352,
          ),
        ),
        padding:
            style?.padding ??
            EdgeInsetsDirectional.fromSTEB(
              theme.spacingSm,
              edge,
              canMute ? theme.spacingSm : theme.spacingLg,
              edge,
            ),
        decoration: BoxDecoration(
          color: style?.background ?? colors.background,
          borderRadius:
              style?.borderRadius ?? BorderRadius.circular(theme.radiusPill),
          border: borderWidth > 0
              ? Border.all(
                  color: style?.borderColor ?? colors.border,
                  width: borderWidth,
                )
              : null,
          boxShadow: style?.shadow ?? theme.elevationLg,
        ),
        child: ConstrainedBox(
          // As high with the control as without it.
          constraints: const BoxConstraints(minHeight: _tapTarget),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // The pill says it all.
              ExcludeSemantics(child: _buildAvatar(theme, style)),
              SizedBox(width: gap),
              Flexible(
                child: ExcludeSemantics(
                  child: Column(
                    spacing: 2,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.label,
                        style: typography.body
                            .copyWith(fontWeight: FontWeight.w500, height: 1.25)
                            .merge(style?.labelStyle)
                            .copyWith(
                              color: style?.foreground ?? colors.foreground,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (_sub case final sub?)
                        Text(
                          sub,
                          style: typography.caption
                              .copyWith(height: 1.25)
                              .merge(style?.subStyle)
                              .copyWith(
                                color:
                                    style?.subForeground ??
                                    colors.mutedForeground,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ),
              if (canMute)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: gap),
                  child: RefractionIconButton(
                    icon: RefractionIcon(
                      muted
                          ? RefractionIcons.voiceMuted
                          : RefractionIcons.voiceOn,
                    ),
                    label: 'Mute voice',
                    showTooltip: false,
                    pressed: muted,
                    size: RefractionIconButtonSize.sm,
                    minTapTarget: _tapTarget,
                    onPressed: widget.onToggleMute,
                    style: own?.merge(button) ?? button,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPositioned(Widget child) {
    if (widget.position == RefractionVoicePillPosition.inline) {
      return child;
    }

    AlignmentGeometry alignment;
    switch (widget.position) {
      case RefractionVoicePillPosition.topStart:
        alignment = AlignmentDirectional.topStart;
        break;
      case RefractionVoicePillPosition.topCenter:
        alignment = Alignment.topCenter;
        break;
      case RefractionVoicePillPosition.topEnd:
        alignment = AlignmentDirectional.topEnd;
        break;
      case RefractionVoicePillPosition.bottomStart:
        alignment = AlignmentDirectional.bottomStart;
        break;
      case RefractionVoicePillPosition.bottomCenter:
        alignment = Alignment.bottomCenter;
        break;
      case RefractionVoicePillPosition.bottomEnd:
        alignment = AlignmentDirectional.bottomEnd;
        break;
      case RefractionVoicePillPosition.leftStart:
        alignment = Alignment.topLeft;
        break;
      case RefractionVoicePillPosition.leftCenter:
        alignment = Alignment.centerLeft;
        break;
      case RefractionVoicePillPosition.leftEnd:
        alignment = Alignment.bottomLeft;
        break;
      case RefractionVoicePillPosition.rightStart:
        alignment = Alignment.topRight;
        break;
      case RefractionVoicePillPosition.rightCenter:
        alignment = Alignment.centerRight;
        break;
      case RefractionVoicePillPosition.rightEnd:
        alignment = Alignment.bottomRight;
        break;
      case RefractionVoicePillPosition.inline:
        alignment = Alignment.center; // Unreachable
    }

    return SafeArea(
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: EdgeInsets.all(context.refractionTheme.spacingLg),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    return _buildPositioned(_buildContent(context.refractionTheme, style));
  }
}

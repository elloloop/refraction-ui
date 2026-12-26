import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../internal/focus_ring.dart' show motionOf;
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'avatar.dart';
import 'button.dart';
import 'icon_button.dart';

enum RefractionVoicePillSpeaker { ai, user, custom }

enum RefractionVoicePillPosition {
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

  /// The control that turns the sound off.
  final RefractionIconButtonStyle? muteButton;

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
    );
  }
}

/// A pill that shows who is speaking, how loud, and whether the sound is off.
///
/// The avatar has the size, corners and text of the theme's
/// [RefractionAvatarStyle], and the control that turns the sound off is a
/// [RefractionIconButton].
class RefractionVoicePill extends StatefulWidget {
  final RefractionVoicePillSpeaker speaker;
  final String? customSpeakerLabel;
  final String label;
  final String? sub;
  final double intensity;
  final bool muted;
  final VoidCallback? onToggleMute;
  final RefractionVoicePillPosition position;
  final Widget? avatar;

  /// The look of this one pill. What it leaves out comes from the
  /// [RefractionVoicePillStyle] of the theme, and then from its tokens.
  final RefractionVoicePillStyle? style;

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
    final duration = Duration(milliseconds: _pulseDurationMs);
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
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return raw.isNotEmpty ? raw : 'ai';
  }

  String get _initials {
    if (_speakerKey == 'ai') return 'AI';
    if (_speakerKey == 'user') return 'U';

    final parts = _speakerLabel.split(RegExp(r'[\s_-]+'));
    final initials = parts
        .where((p) => p.isNotEmpty)
        .map((p) => p[0])
        .join('')
        .substring(0, math.min(2, parts.length))
        .toUpperCase();
    return initials.isNotEmpty ? initials : 'V';
  }

  double get _clampedIntensity => widget.intensity.clamp(0.0, 1.0);
  double get _visualIntensity => widget.muted ? 0.0 : _clampedIntensity;

  double get _ringOpacity =>
      _visualIntensity == 0.0 ? 0.0 : 0.12 + _visualIntensity * 0.42;
  double get _ringScale => 1.0 + _visualIntensity * 0.35;
  int get _pulseDurationMs =>
      _visualIntensity == 0.0 ? 1800 : (1700 - _visualIntensity * 700).round();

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
        final phase = still ? 0.0 : (_pulseController.value + phaseOffset) % 1;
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
            child:
                widget.avatar ??
                // A larger text size shrinks to fit the avatar.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _initials,
                    style: theme.resolvedTypography.label
                        .copyWith(height: 1, letterSpacing: 0)
                        .merge(look?.textStyle)
                        .copyWith(color: accentForeground),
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
    final borderWidth = style?.borderWidth ?? theme.borderWidth;
    final gap = style?.gap ?? theme.spacingMd;
    final canMute = widget.onToggleMute != null;
    // The row is as high as the control's room: a little higher than an
    // avatar, which so has the same room on every side.
    final edge =
        theme.spacingSm - (_tapTarget - RefractionAvatar.defaultSize) / 2;

    // Round, like the end of the pill it sits in.
    final button = RefractionIconButtonStyle(
      button: RefractionButtonStyle(
        foreground: colors.mutedForeground,
        hoverForeground: colors.accentForeground,
        borderRadius: BorderRadius.circular(theme.radiusPill),
      ),
    );

    return Container(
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
            canMute ? edge : theme.spacingLg,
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
            _buildAvatar(theme, style),
            SizedBox(width: gap),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedOpacity(
                    duration: motionOf(context),
                    opacity: widget.muted ? 0.8 : 1.0,
                    child: Text(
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
                  ),
                  if (widget.sub != null)
                    Text(
                      widget.sub!,
                      style: typography.caption
                          .merge(style?.subStyle)
                          .copyWith(
                            color:
                                style?.subForeground ?? colors.mutedForeground,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (canMute)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: math.max(
                    0,
                    gap - (_tapTarget - theme.controlHeightSm) / 2,
                  ),
                ),
                child: RefractionIconButton(
                  icon: Icon(widget.muted ? Icons.volume_off : Icons.volume_up),
                  label: widget.muted ? 'Unmute voice' : 'Mute voice',
                  size: RefractionIconButtonSize.sm,
                  minTapTarget: _tapTarget,
                  onPressed: widget.onToggleMute,
                  style: style?.muteButton?.merge(button) ?? button,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPositioned(Widget child) {
    if (widget.position == RefractionVoicePillPosition.inline) {
      return child;
    }

    Alignment alignment;
    switch (widget.position) {
      case RefractionVoicePillPosition.topStart:
        alignment = Alignment.topLeft;
        break;
      case RefractionVoicePillPosition.topCenter:
        alignment = Alignment.topCenter;
        break;
      case RefractionVoicePillPosition.topEnd:
        alignment = Alignment.topRight;
        break;
      case RefractionVoicePillPosition.bottomStart:
        alignment = Alignment.bottomLeft;
        break;
      case RefractionVoicePillPosition.bottomCenter:
        alignment = Alignment.bottomCenter;
        break;
      case RefractionVoicePillPosition.bottomEnd:
        alignment = Alignment.bottomRight;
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

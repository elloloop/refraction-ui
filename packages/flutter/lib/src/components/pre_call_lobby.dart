import 'package:flutter/material.dart';

import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import 'call_controls.dart';
import 'select.dart';
import '../internal/line_icons.dart';

/// Media device option model.
class RefractionMediaDeviceOption {
  /// Unique identifier for the device.
  final String id;

  /// Display name of the device.
  final String label;

  /// Creates a [RefractionMediaDeviceOption].
  const RefractionMediaDeviceOption({required this.id, required this.label});
}

/// The kind of media device being configured.
enum RefractionDeviceKind {
  /// Camera device.
  camera,

  /// Microphone device.
  microphone,

  /// Audio output / speaker device.
  speaker,
}

/// The look of a [RefractionPreCallLobby]. What a field leaves out comes from
/// the theme's tokens.
///
/// The toggles, the device lists and the join button are the library's own, so
/// the theme's [RefractionCallControlButtonStyle], [RefractionSelectStyle] and
/// [RefractionButtonStyle] change them too; [toggle], [select] and
/// [joinButton] change them here alone.
class RefractionPreCallLobbyStyle
    extends RefractionComponentStyle<RefractionPreCallLobbyStyle> {
  /// The panel. Defaults to [RefractionColors.card].
  final Color? background;

  /// The text and the icons on it that have no color of their own, such as those
  /// of a picture of yours. Defaults to [RefractionColors.cardForeground].
  final Color? foreground;

  /// Its outline. Defaults to [RefractionColors.border].
  final Color? borderColor;

  /// The width of the outline.
  final double? borderWidth;

  /// The corners of the panel.
  final BorderRadius? borderRadius;

  /// The shadow. An empty list leaves the panel flat.
  final List<BoxShadow>? shadow;

  /// How wide the panel grows.
  final double? width;

  /// The room inside the edge.
  final EdgeInsetsGeometry? padding;

  /// The room between the parts of the panel.
  final double? gap;

  /// The fill where the camera's picture goes. Defaults to
  /// [RefractionColors.muted].
  final Color? previewColor;

  /// The words and the icon there without a picture.
  final Color? previewForeground;

  /// The corners of the picture.
  final BorderRadius? previewRadius;

  /// The names of the device lists and of the microphone level.
  final TextStyle? labelStyle;

  /// The part of the microphone level that is reached. Defaults to
  /// [RefractionColors.primary].
  final Color? levelColor;

  /// The rest of the microphone level.
  final Color? levelTrackColor;

  /// The camera and microphone toggles.
  final RefractionCallControlButtonStyle? toggle;

  /// The device lists.
  final RefractionSelectStyle? select;

  /// The join button.
  final RefractionButtonStyle? joinButton;

  /// Creates a style. Everything is optional.
  const RefractionPreCallLobbyStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.width,
    this.padding,
    this.gap,
    this.previewColor,
    this.previewForeground,
    this.previewRadius,
    this.labelStyle,
    this.levelColor,
    this.levelTrackColor,
    this.toggle,
    this.select,
    this.joinButton,
  });

  @override
  RefractionPreCallLobbyStyle merge(RefractionPreCallLobbyStyle? other) {
    if (other == null) return this;
    return RefractionPreCallLobbyStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      width: width ?? other.width,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      previewColor: previewColor ?? other.previewColor,
      previewForeground: previewForeground ?? other.previewForeground,
      previewRadius: previewRadius ?? other.previewRadius,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      levelColor: levelColor ?? other.levelColor,
      levelTrackColor: levelTrackColor ?? other.levelTrackColor,
      toggle: toggle?.merge(other.toggle) ?? other.toggle,
      select: select?.merge(other.select) ?? other.select,
      joinButton: joinButton?.merge(other.joinButton) ?? other.joinButton,
    );
  }
}

/// The panel before a call: the camera's picture, toggles for the camera and
/// the microphone with its level, lists to pick devices from, and a button to
/// join.
///
/// A list without devices is left out, and one without a selected device asks to
/// choose one.
///
/// ```dart
/// RefractionPreCallLobby(
///   cameraOn: cameraOn,
///   micOn: micOn,
///   micLevel: level,
///   cameras: const [
///     RefractionMediaDeviceOption(id: 'c1', label: 'Desk camera'),
///   ],
///   selectedCamera: 'c1',
///   onToggleCamera: _toggleCamera,
///   onToggleMic: _toggleMic,
///   onDeviceChange: (kind, id) => _select(kind, id),
///   previewSlot: preview,
///   onJoin: _join,
/// )
/// ```
class RefractionPreCallLobby extends StatefulWidget {
  /// Whether the camera is currently enabled.
  final bool cameraOn;

  /// Whether the microphone is currently enabled.
  final bool micOn;

  /// Called when the user toggles the camera button.
  final VoidCallback? onToggleCamera;

  /// Called when the user toggles the microphone button.
  final VoidCallback? onToggleMic;

  /// Current microphone level (0.0 .. 1.0).
  final double micLevel;

  /// Available cameras.
  final List<RefractionMediaDeviceOption> cameras;

  /// Available microphones.
  final List<RefractionMediaDeviceOption> microphones;

  /// Available speakers.
  final List<RefractionMediaDeviceOption> speakers;

  /// Selected camera id.
  final String? selectedCamera;

  /// Selected microphone id.
  final String? selectedMicrophone;

  /// Selected speaker id.
  final String? selectedSpeaker;

  /// Called when the user changes a device selection.
  final void Function(RefractionDeviceKind kind, String deviceId)?
  onDeviceChange;

  /// Renders inside the camera preview area when camera is on.
  final Widget? previewSlot;

  /// Text displayed on the join button. Defaults to 'Join'.
  final String joinLabel;

  /// Called when the user clicks the join button.
  final VoidCallback? onJoin;

  /// The look of this one panel. What it leaves out comes from the
  /// [RefractionPreCallLobbyStyle] of the theme, and then from its tokens.
  final RefractionPreCallLobbyStyle? style;

  /// Creates a [RefractionPreCallLobby] panel.
  const RefractionPreCallLobby({
    super.key,
    required this.cameraOn,
    required this.micOn,
    this.onToggleCamera,
    this.onToggleMic,
    this.micLevel = 0.0,
    this.cameras = const [],
    this.microphones = const [],
    this.speakers = const [],
    this.selectedCamera,
    this.selectedMicrophone,
    this.selectedSpeaker,
    this.onDeviceChange,
    this.previewSlot,
    this.joinLabel = 'Join',
    this.onJoin,
    this.style,
  });

  @override
  State<RefractionPreCallLobby> createState() => _RefractionPreCallLobbyState();
}

class _RefractionPreCallLobbyState extends State<RefractionPreCallLobby> {
  /// Where the focus of each device list is, so that its name can give it.
  final _lists = {
    for (final kind in RefractionDeviceKind.values) kind: FocusNode(),
  };

  @override
  void dispose() {
    for (final node in _lists.values) {
      node.dispose();
    }
    super.dispose();
  }

  Widget _buildCameraPreview(
    RefractionThemeData theme,
    RefractionPreCallLobbyStyle? look,
  ) {
    final color = look?.previewForeground ?? theme.colors.mutedForeground;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: look?.previewColor ?? theme.colors.muted,
          borderRadius:
              look?.previewRadius ?? BorderRadius.circular(theme.radiusSm),
        ),
        child: widget.cameraOn && widget.previewSlot != null
            ? widget.previewSlot!
            : Center(
                // Large text shrinks to fit the picture's place.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: theme.spacingSm,
                    children: [
                      RefractionIcon(
                        widget.cameraOn
                            ? RefractionIcons.lobbyCamera
                            : RefractionIcons.lobbyCameraOff,
                        size: 32,
                        color: color,
                      ),
                      Text(
                        widget.cameraOn ? 'No preview' : 'Camera is off',
                        style: theme.resolvedTypography.body.copyWith(
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildMicMeter(
    BuildContext context,
    RefractionThemeData theme,
    RefractionPreCallLobbyStyle? look,
    TextStyle labelStyle,
  ) {
    const bars = 8;
    final level = widget.micLevel;
    final litBars = level.isNaN ? 0 : (level.clamp(0, 1) * bars).round();
    final lit = look?.levelColor ?? theme.colors.primary;
    final rest =
        look?.levelTrackColor ??
        theme.colors.mutedForeground.withValues(alpha: 0.3);

    return Semantics(
      container: true,
      image: true,
      label: 'Mic level: $litBars of $bars',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: theme.spacingSm,
          children: [
            Text('Mic', style: labelStyle),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 3,
              children: [
                for (var i = 0; i < bars; i++)
                  AnimatedContainer(
                    duration: motionOf(context),
                    width: 4,
                    height: 6 + i * 14 / (bars - 1),
                    decoration: BoxDecoration(
                      color: i < litBars ? lit : rest,
                      borderRadius: BorderRadius.circular(theme.radiusPill),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceSelect({
    required RefractionThemeData theme,
    required RefractionPreCallLobbyStyle? look,
    required TextStyle labelStyle,
    required RefractionDeviceKind kind,
    required String label,
    required List<RefractionMediaDeviceOption> options,
    required String? value,
  }) {
    final onChange = widget.onDeviceChange;
    final node = _lists[kind]!;
    // One node, so that a screen reader says which list it is on.
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          // As a web page's label does, its name gives the list the focus.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: node.requestFocus,
            child: Text(label, style: labelStyle),
          ),
          RefractionSelect<String>(
            focusNode: node,
            value: value,
            placeholder: 'Choose a ${label.toLowerCase()}',
            style: look?.select,
            onChanged: onChange == null ? null : (id) => onChange(kind, id!),
            items: [
              for (final option in options)
                DropdownMenuItem(
                  value: option.id,
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final look = RefractionComponentStyle.resolve(context, widget.style);
    final gap = look?.gap ?? 20;
    final foreground = look?.foreground ?? colors.cardForeground;
    final labelStyle = type.caption
        .copyWith(
          height: 16 / 12,
          fontWeight: type.label.fontWeight,
          color: colors.mutedForeground,
        )
        .merge(look?.labelStyle);

    Widget toggle(
      String label,
      bool on,
      RefractionIconShape icon,
      RefractionIconShape iconOff,
      VoidCallback? onPressed,
    ) => RefractionCallControlButton(
      label: label,
      pressed: on,
      // As in the bar of the call: off is what wants the eye.
      tone: on
          ? RefractionCallControlTone.defaultTone
          : RefractionCallControlTone.destructive,
      icon: RefractionIcon(on ? icon : iconOff),
      // The app says what is on; without a callback a press does nothing, and
      // the button is not dimmed for it.
      onPressed: onPressed ?? () {},
      style: look?.toggle,
    );

    final panel = Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Device setup',
      child: Container(
        constraints: BoxConstraints(maxWidth: look?.width ?? 512),
        clipBehavior: Clip.antiAlias,
        decoration: cardSurface(
          theme,
          background: look?.background,
          borderColor: look?.borderColor,
          borderWidth: look?.borderWidth ?? theme.lineWidth,
          borderRadius: look?.borderRadius,
          shadow: look?.shadow,
        ),
        child: SingleChildScrollView(
          padding: look?.padding ?? EdgeInsets.all(theme.cardPadding),
          child: IconTheme.merge(
            data: IconThemeData(color: foreground),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: foreground),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: [
                  _buildCameraPreview(theme, look),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: theme.spacingMd,
                    runSpacing: theme.spacingSm,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: theme.spacingSm,
                        children: [
                          toggle(
                            widget.cameraOn
                                ? 'Turn camera off'
                                : 'Turn camera on',
                            widget.cameraOn,
                            RefractionIcons.lobbyCamera,
                            RefractionIcons.lobbyCameraOff,
                            widget.onToggleCamera,
                          ),
                          toggle(
                            widget.micOn
                                ? 'Mute microphone'
                                : 'Unmute microphone',
                            widget.micOn,
                            RefractionIcons.mic,
                            RefractionIcons.micOff,
                            widget.onToggleMic,
                          ),
                        ],
                      ),
                      _buildMicMeter(context, theme, look, labelStyle),
                    ],
                  ),
                  for (final (kind, label, options, value) in [
                    (
                      RefractionDeviceKind.camera,
                      'Camera',
                      widget.cameras,
                      widget.selectedCamera,
                    ),
                    (
                      RefractionDeviceKind.microphone,
                      'Microphone',
                      widget.microphones,
                      widget.selectedMicrophone,
                    ),
                    (
                      RefractionDeviceKind.speaker,
                      'Speaker',
                      widget.speakers,
                      widget.selectedSpeaker,
                    ),
                  ])
                    if (options.isNotEmpty)
                      _buildDeviceSelect(
                        theme: theme,
                        look: look,
                        labelStyle: labelStyle,
                        kind: kind,
                        label: label,
                        options: options,
                        value: value,
                      ),
                  RefractionButton(
                    size: RefractionButtonSize.lg,
                    onPressed: widget.onJoin ?? () {},
                    style: look?.joinButton,
                    child: Text(widget.joinLabel, textAlign: TextAlign.center),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // In the middle of a wider place.
    return Align(alignment: Alignment.topCenter, heightFactor: 1, child: panel);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/anchored_panel.dart';
import '../internal/button_look.dart';
import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/menu_look.dart';
import '../internal/place_beside.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'dropdown_menu.dart';
import 'placement.dart';
import '../internal/line_icons.dart';

/// Visual sizes for [RefractionCallControls] and [RefractionCallControlButton].
enum RefractionCallControlsSize {
  /// Small size control bar and buttons.
  sm,

  /// Medium (default) size control bar and buttons.
  md,
}

/// Visual/semantic tones for a [RefractionCallControlButton].
enum RefractionCallControlTone {
  /// Neutral muted appearance (standard inactive/toggled-off state).
  defaultTone,

  /// Primary/highlighted appearance (active/toggled-on state).
  active,

  /// Red/danger appearance (e.g. leave call or muted indicator).
  destructive,
}

/// The look of a [RefractionCallControls] bar. What a field leaves out comes
/// from the theme's tokens.
///
/// ```dart
/// RefractionCallControlsStyle(
///   borderRadius: BorderRadius.circular(999),
///   button: RefractionCallControlButtonStyle(size: 48),
///   sizes: const {
///     RefractionCallControlsSize.sm: RefractionCallControlsStyle(gap: 4),
///   },
/// )
/// ```
class RefractionCallControlsStyle
    extends RefractionComponentStyle<RefractionCallControlsStyle> {
  /// The fill. Defaults to [RefractionColors.card].
  final Color? background;

  /// The outline, and the lines between the groups of a dock. Defaults to
  /// [RefractionColors.border].
  final Color? borderColor;

  /// The width of the outline and of those lines.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadow. An empty list leaves the bar flat.
  final List<BoxShadow>? shadow;

  /// The room around the buttons.
  final EdgeInsetsGeometry? padding;

  /// The room between two buttons, and between two rows of them.
  final double? gap;

  /// The buttons that a dock draws. What it leaves out comes from the
  /// [RefractionCallControlButtonStyle] of the theme.
  final RefractionCallControlButtonStyle? button;

  /// The width of the button that leaves the call. Defaults to 64, and to 56 in
  /// a small bar.
  final double? leaveWidth;

  /// The fill of a count, and of the dot on "More controls". Defaults to
  /// [RefractionColors.primary].
  final Color? badgeBackground;

  /// The number in a count. Defaults to [RefractionColors.primaryForeground].
  final Color? badgeForeground;

  /// The height of a count, and its least width. Defaults to 18.
  final double? badgeSize;

  /// The text of a count. Defaults to 11 pixels, half bold.
  final TextStyle? badgeTextStyle;

  /// The panel of "More controls". What it leaves out comes from the
  /// [RefractionMenuStyle] of the theme.
  final RefractionMenuStyle? menu;

  /// What differs for a size.
  final Map<RefractionCallControlsSize, RefractionCallControlsStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionCallControlsStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.gap,
    this.button,
    this.leaveWidth,
    this.badgeBackground,
    this.badgeForeground,
    this.badgeSize,
    this.badgeTextStyle,
    this.menu,
    this.sizes = const {},
  });

  @override
  RefractionCallControlsStyle merge(RefractionCallControlsStyle? other) {
    if (other == null) return this;
    return RefractionCallControlsStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      button: button?.merge(other.button) ?? other.button,
      leaveWidth: leaveWidth ?? other.leaveWidth,
      badgeBackground: badgeBackground ?? other.badgeBackground,
      badgeForeground: badgeForeground ?? other.badgeForeground,
      badgeSize: badgeSize ?? other.badgeSize,
      badgeTextStyle:
          other.badgeTextStyle?.merge(badgeTextStyle) ?? badgeTextStyle,
      menu: menu?.merge(other.menu) ?? other.menu,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// This style with what it says for [size] on top.
  RefractionCallControlsStyle of(RefractionCallControlsSize size) =>
      sizes[size]?.merge(this) ?? this;
}

/// The look of a [RefractionCallControlButton], also in a pre-call lobby. What
/// a field leaves out comes from the theme's tokens.
///
/// ```dart
/// RefractionCallControlButtonStyle(
///   borderRadius: BorderRadius.circular(12),
///   tones: const {
///     RefractionCallControlTone.active: RefractionCallControlButtonStyle(
///       background: Color(0xFF0B5FFF),
///     ),
///   },
/// )
/// ```
class RefractionCallControlButtonStyle
    extends RefractionComponentStyle<RefractionCallControlButtonStyle> {
  /// The fill.
  final Color? background;

  /// The fill under the pointer. Defaults to a shade of [background].
  final Color? hoverBackground;

  /// The icon, or the label of a button without one.
  final Color? foreground;

  /// The ring around a button that has the keyboard's focus.
  final Color? focusRingColor;

  /// The corners. Defaults to fully round.
  final BorderRadius? borderRadius;

  /// The height, and the width of a button with an icon.
  final double? size;

  /// The size of the icon.
  final double? iconSize;

  /// The label of a button without an icon.
  final TextStyle? textStyle;

  /// How much of a button that cannot be pressed is seen.
  final double? disabledOpacity;

  /// How long a change of colour takes.
  final Duration? duration;

  /// What differs for a tone.
  final Map<RefractionCallControlTone, RefractionCallControlButtonStyle> tones;

  /// What differs for a size.
  final Map<RefractionCallControlsSize, RefractionCallControlButtonStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionCallControlButtonStyle({
    this.background,
    this.hoverBackground,
    this.foreground,
    this.focusRingColor,
    this.borderRadius,
    this.size,
    this.iconSize,
    this.textStyle,
    this.disabledOpacity,
    this.duration,
    this.tones = const {},
    this.sizes = const {},
  });

  @override
  RefractionCallControlButtonStyle merge(
    RefractionCallControlButtonStyle? other,
  ) {
    if (other == null) return this;
    return RefractionCallControlButtonStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? background ?? other.hoverBackground,
      foreground: foreground ?? other.foreground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderRadius: borderRadius ?? other.borderRadius,
      size: size ?? other.size,
      iconSize: iconSize ?? other.iconSize,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      duration: duration ?? other.duration,
      tones: tones.isEmpty ? other.tones : tones,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// This style with what it says for [tone] and [size] on top.
  RefractionCallControlButtonStyle of(
    RefractionCallControlTone tone,
    RefractionCallControlsSize size,
  ) {
    final base = tones[tone]?.merge(this) ?? this;
    return sizes[size]?.merge(base) ?? base;
  }
}

/// A round meeting-control button for a call control toolbar.
///
/// It shows its [icon] and tells a screen reader its [label]. Without an icon
/// it shows the label itself, in a pill.
class RefractionCallControlButton extends StatelessWidget {
  /// What the button does. Screen readers say it, and a button without an
  /// [icon] shows it.
  final String label;

  /// Optional icon rendered inside the button.
  final Widget? icon;

  /// Visual/semantic tone of the button. Defaults to [RefractionCallControlTone.defaultTone].
  final RefractionCallControlTone tone;

  /// Whether this control is currently in a "pressed" / toggled-on state.
  final bool? pressed;

  /// Visual size of the button. Defaults to [RefractionCallControlsSize.md].
  final RefractionCallControlsSize size;

  /// Callback when the button is tapped. Without it the button is disabled.
  final VoidCallback? onPressed;

  /// The look of this one button. What it leaves out comes from the
  /// [RefractionCallControlButtonStyle] of the theme, and then from its tokens.
  final RefractionCallControlButtonStyle? style;

  /// Creates a [RefractionCallControlButton].
  const RefractionCallControlButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = RefractionCallControlTone.defaultTone,
    this.pressed,
    this.size = RefractionCallControlsSize.md,
    this.style,
  });

  @override
  Widget build(BuildContext context) => _Control(
    look: _ButtonLook(context.refractionTheme, [style], tone, size),
    label: label,
    icon: icon,
    pressed: pressed,
    onPressed: onPressed == null ? null : (_) => onPressed!(),
  );
}

/// The button of a device menu, joined to the microphone or the camera of a
/// [RefractionCallControls] dock. It takes the height and the colour of that
/// control.
///
/// ```dart
/// RefractionCallControlsMediaToggle(
///   active: micOn,
///   onToggle: toggleMic,
///   menu: RefractionDropdownMenu(
///     align: RefractionPlacementAlign.end,
///     triggerBuilder: (context, toggle) => RefractionCallControlMenuTrigger(
///       label: 'Microphone options',
///       onPressed: toggle,
///     ),
///     items: [...],
///   ),
/// )
/// ```
class RefractionCallControlMenuTrigger extends StatelessWidget {
  /// What it opens. Screen readers say it, and its tooltip shows it.
  final String label;

  /// Opens the menu. Without it the button is disabled.
  final VoidCallback? onPressed;

  /// Drawn in place of an arrow that points up.
  final Widget? icon;

  /// Whether what it opens is open, for a screen reader. It also gets a fill
  /// then. In a [RefractionDropdownMenu] it knows by itself.
  final bool? expanded;

  /// Creates the button.
  const RefractionCallControlMenuTrigger({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final look =
        context.dependOnInheritedWidgetOfExactType<_Capsule>()?.look ??
        _ButtonLook(
          theme,
          const [],
          RefractionCallControlTone.defaultTone,
          RefractionCallControlsSize.md,
        );
    return LabelTooltip(
      label: label,
      child: _Control(
        look: look,
        label: label,
        icon: icon ?? const RefractionIcon(RefractionIcons.chevronUp),
        // The size of the chevron the web's examples put in this place.
        iconSize: 14,
        expanded: expanded ?? MenuController.maybeIsOpenOf(context),
        part: _Part.menu,
        onPressed: onPressed == null ? null : (_) => onPressed!(),
      ),
    );
  }
}

/// An on/off control of a [RefractionCallControls] dock.
class RefractionCallControlsToggle {
  /// Whether it is on: the microphone live, the screen shared, the panel open.
  final bool active;

  /// Called when it is pressed, in the bar or in "More controls".
  final VoidCallback onToggle;

  /// Whether a change is on its way. The control is dimmed and does nothing, but
  /// keeps the focus.
  final bool pending;

  /// A number over the icon, `99+` from 100 on: unread messages, people in the
  /// call, raised hands. It is read with the name. Zero shows none.
  final int? count;

  /// Creates a control.
  const RefractionCallControlsToggle({
    required this.active,
    required this.onToggle,
    this.pending = false,
    this.count,
  });
}

/// The microphone or the camera of a [RefractionCallControls] dock.
class RefractionCallControlsMediaToggle extends RefractionCallControlsToggle {
  /// Stands beside the control, joined to it: the place for the button of a
  /// device menu, a [RefractionCallControlMenuTrigger].
  final Widget? menu;

  /// Creates a control.
  const RefractionCallControlsMediaToggle({
    required super.active,
    required super.onToggle,
    super.pending,
    super.count,
    this.menu,
  });
}

/// The control of a [RefractionCallControls] dock that opens your reaction
/// picker.
class RefractionCallControlsReactions {
  /// Opens the picker. It gets the context of the button to put it at: the one
  /// for reactions, or "More controls" in a short dock.
  final ValueChanged<BuildContext> onOpen;

  /// Whether the picker is open. The button is lit then, and a screen reader is
  /// told.
  final bool? expanded;

  /// Whether it cannot be used right now.
  final bool pending;

  /// Creates the control.
  const RefractionCallControlsReactions({
    required this.onOpen,
    this.expanded,
    this.pending = false,
  });
}

String _nameWithCount(String label, int count) => '$label ($count)';

/// Every word of a [RefractionCallControls] bar, for translation.
class RefractionCallControlsLabels {
  /// The name of the bar.
  final String toolbar;

  /// The name of the group with the microphone and the camera.
  final String media;

  /// The name of the group of actions.
  final String actions;

  /// The name of the group that opens panels.
  final String panels;

  /// The microphone.
  final String mic;

  /// The camera.
  final String camera;

  /// Sharing the screen.
  final String screenShare;

  /// Raising a hand.
  final String hand;

  /// The reactions.
  final String reactions;

  /// The live captions.
  final String captions;

  /// Picture in picture.
  final String pip;

  /// Recording.
  final String record;

  /// The chat.
  final String chat;

  /// The people in the call.
  final String people;

  /// Leaving the call.
  final String leave;

  /// The button that holds what a short dock has no room for.
  final String more;

  /// The name of a control that has a count.
  final String Function(String label, int count) withCount;

  /// Creates the words. Those left out are English.
  const RefractionCallControlsLabels({
    this.toolbar = 'Call controls',
    this.media = 'Audio and video',
    this.actions = 'Call actions',
    this.panels = 'Panels',
    this.mic = 'Microphone',
    this.camera = 'Camera',
    this.screenShare = 'Share screen',
    this.hand = 'Raise hand',
    this.reactions = 'Reactions',
    this.captions = 'Captions',
    this.pip = 'Picture in picture',
    this.record = 'Record',
    this.chat = 'Chat',
    this.people = 'Participants',
    this.leave = 'Leave call',
    this.more = 'More controls',
    this.withCount = _nameWithCount,
  });
}

/// Icons of your own for a [RefractionCallControls] dock. They get their size
/// and their colour from the button they are in, or from the row of "More
/// controls".
class RefractionCallControlsIcons {
  /// The microphone while it is on.
  final Widget? mic;

  /// The microphone while it is off.
  final Widget? micOff;

  /// The camera while it is on.
  final Widget? camera;

  /// The camera while it is off.
  final Widget? cameraOff;

  /// Sharing the screen.
  final Widget? screenShare;

  /// Raising a hand.
  final Widget? hand;

  /// The reactions.
  final Widget? reactions;

  /// The live captions.
  final Widget? captions;

  /// Picture in picture.
  final Widget? pip;

  /// Recording.
  final Widget? record;

  /// The chat.
  final Widget? chat;

  /// The people in the call.
  final Widget? people;

  /// Leaving the call.
  final Widget? leave;

  /// The button that holds what a short dock has no room for.
  final Widget? more;

  /// At the end of a row whose control is on.
  final Widget? check;

  /// Creates the icons. Those left out are the library's.
  const RefractionCallControlsIcons({
    this.mic,
    this.micOff,
    this.camera,
    this.cameraOff,
    this.screenShare,
    this.hand,
    this.reactions,
    this.captions,
    this.pip,
    this.record,
    this.chat,
    this.people,
    this.leave,
    this.more,
    this.check,
  });
}

/// The bar at the bottom of a call: a toolbar of round buttons.
///
/// Give it the controls of the call and it draws them, as a dock: the
/// microphone and the camera, the actions, the panels and a way out, in groups.
/// What is left out is not there. What is on lights up, a microphone or a camera
/// that is off is red, and a count sits over its icon. Where the dock has less
/// than 600 pixels, the actions and the panels move into "More controls", which
/// opens above the bar.
///
/// ```dart
/// RefractionCallControls(
///   mic: RefractionCallControlsMediaToggle(active: micOn, onToggle: toggleMic),
///   camera: RefractionCallControlsMediaToggle(
///     active: cameraOn,
///     onToggle: toggleCamera,
///   ),
///   chat: RefractionCallControlsToggle(
///     active: chatOpen,
///     onToggle: toggleChat,
///     count: unread,
///   ),
///   onLeave: leave,
/// )
/// ```
///
/// Or fill it with [children] of your own, typically
/// [RefractionCallControlButton]s. In a dock they come after the panels.
///
/// Where the buttons do not fit beside each other they take a second row. The
/// left and right arrows, Home and End move between them; each is a stop for the
/// Tab key too.
class RefractionCallControls extends StatelessWidget {
  /// The microphone. It is red with a struck-through icon while it is off, and
  /// always stays in the bar.
  final RefractionCallControlsMediaToggle? mic;

  /// The camera, in the same way.
  final RefractionCallControlsMediaToggle? camera;

  /// Sharing the screen.
  final RefractionCallControlsToggle? screenShare;

  /// Raising a hand. Its count can say how many are up.
  final RefractionCallControlsToggle? hand;

  /// Opens your reaction picker.
  final RefractionCallControlsReactions? reactions;

  /// The live captions.
  final RefractionCallControlsToggle? captions;

  /// Picture in picture. Leave it out where the device has none.
  final RefractionCallControlsToggle? pip;

  /// Recording. It is red while it runs.
  final RefractionCallControlsToggle? record;

  /// The chat. Its count is for unread messages.
  final RefractionCallControlsToggle? chat;

  /// The people in the call. Its count is for how many there are.
  final RefractionCallControlsToggle? people;

  /// Leaves the call. Without it there is no button for that.
  final VoidCallback? onLeave;

  /// The words of the bar, for translation.
  final RefractionCallControlsLabels labels;

  /// Icons of your own for the dock.
  final RefractionCallControlsIcons icons;

  /// Visual size of the bar and of the buttons that a dock draws. Defaults to
  /// [RefractionCallControlsSize.md].
  final RefractionCallControlsSize size;

  /// Buttons of your own.
  final List<Widget> children;

  /// The look of this one bar. What it leaves out comes from the
  /// [RefractionCallControlsStyle] of the theme, and then from its tokens.
  final RefractionCallControlsStyle? style;

  /// Creates a [RefractionCallControls] toolbar.
  const RefractionCallControls({
    super.key,
    this.mic,
    this.camera,
    this.screenShare,
    this.hand,
    this.reactions,
    this.captions,
    this.pip,
    this.record,
    this.chat,
    this.people,
    this.onLeave,
    this.labels = const RefractionCallControlsLabels(),
    this.icons = const RefractionCallControlsIcons(),
    this.size = RefractionCallControlsSize.md,
    this.children = const [],
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final look = _BarLook(context.refractionTheme, style, size);
    final (:media, :actions, :panels) = _controls();
    if (media.isEmpty && actions.isEmpty && panels.isEmpty && onLeave == null) {
      return _Bar(look: look, label: labels.toolbar, children: children);
    }
    return _Dock(
      look: look,
      labels: labels,
      icons: icons,
      media: media,
      actions: actions,
      panels: panels,
      onLeave: onLeave,
      children: children,
    );
  }

  ({List<_Item> media, List<_Item> actions, List<_Item> panels}) _controls() {
    const neutral = RefractionCallControlTone.defaultTone;
    const lit = RefractionCallControlTone.active;
    const red = RefractionCallControlTone.destructive;
    _Item? toggle(
      RefractionCallControlsToggle? control,
      String label,
      Widget? icon,
      RefractionIconShape fallback, {
      RefractionCallControlTone on = lit,
      RefractionCallControlTone off = neutral,
    }) {
      if (control == null) return null;
      final count = control.count ?? 0;
      return _Item(
        label: label,
        name: count > 0 ? labels.withCount(label, count) : label,
        icon: icon ?? RefractionIcon(fallback),
        tone: control.active ? on : off,
        pressed: control.active,
        pending: control.pending,
        badge: count > 99
            ? '99+'
            : count > 0
            ? '$count'
            : null,
        menu: control is RefractionCallControlsMediaToggle
            ? control.menu
            : null,
        onPressed: (_) => control.onToggle(),
      );
    }

    final micOn = mic?.active ?? false;
    final cameraOn = camera?.active ?? false;
    return (
      media: [
        ?toggle(
          mic,
          labels.mic,
          micOn ? icons.mic : icons.micOff,
          micOn ? RefractionIcons.mic : RefractionIcons.micOff,
          on: neutral,
          off: red,
        ),
        ?toggle(
          camera,
          labels.camera,
          cameraOn ? icons.camera : icons.cameraOff,
          cameraOn ? RefractionIcons.camera : RefractionIcons.cameraOff,
          on: neutral,
          off: red,
        ),
      ],
      actions: [
        ?toggle(
          screenShare,
          labels.screenShare,
          icons.screenShare,
          RefractionIcons.screenShare,
        ),
        ?toggle(hand, labels.hand, icons.hand, RefractionIcons.hand),
        if (reactions case final control?)
          _Item(
            label: labels.reactions,
            name: labels.reactions,
            icon:
                icons.reactions ??
                const RefractionIcon(RefractionIcons.reactions),
            tone: control.expanded ?? false ? lit : neutral,
            expanded: control.expanded,
            pending: control.pending,
            onPressed: control.onOpen,
          ),
        ?toggle(
          captions,
          labels.captions,
          icons.captions,
          RefractionIcons.captions,
        ),
        ?toggle(pip, labels.pip, icons.pip, RefractionIcons.pictureInPicture),
        ?toggle(
          record,
          labels.record,
          icons.record,
          RefractionIcons.record,
          on: red,
        ),
      ],
      panels: [
        ?toggle(chat, labels.chat, icons.chat, RefractionIcons.chat),
        ?toggle(people, labels.people, icons.people, RefractionIcons.people),
      ],
    );
  }
}

/// One control of a dock, as it is drawn: a button of the bar or a row of
/// "More controls".
class _Item {
  const _Item({
    required this.label,
    required this.name,
    required this.icon,
    required this.tone,
    required this.pending,
    required this.onPressed,
    this.pressed,
    this.expanded,
    this.badge,
    this.menu,
  });

  /// The text of its row.
  final String label;

  /// What a screen reader says: the [label], with the count when there is one.
  final String name;
  final Widget icon;
  final RefractionCallControlTone tone;
  final bool pending;

  /// Gets the context of the button that was pressed.
  final ValueChanged<BuildContext> onPressed;
  final bool? pressed;
  final bool? expanded;
  final String? badge;
  final Widget? menu;
}

/// What a button is drawn with: what the first of the styles says, then the
/// next one, then the theme's own style, then its tokens. Each style settles its
/// own tones and sizes before the next one is asked.
class _ButtonLook {
  _ButtonLook(
    this.theme,
    List<RefractionCallControlButtonStyle?> styles,
    this.tone,
    this.size,
  ) {
    for (final next in [
      ...styles,
      theme.componentStyle<RefractionCallControlButtonStyle>(),
    ]) {
      style = style?.merge(next?.of(tone, size)) ?? next?.of(tone, size);
    }
  }

  final RefractionThemeData theme;
  final RefractionCallControlTone tone;
  final RefractionCallControlsSize size;
  RefractionCallControlButtonStyle? style;

  bool get small => size == RefractionCallControlsSize.sm;
  double get height => style?.size ?? (small ? 36 : 44);
  double get iconSize => style?.iconSize ?? (small ? 18 : 20);
  BorderRadius get borderRadius =>
      style?.borderRadius ?? BorderRadius.circular(theme.radiusPill);
  Color get ring => style?.focusRingColor ?? theme.colors.ring;
  double get disabledOpacity => style?.disabledOpacity ?? theme.disabledOpacity;

  Color get background =>
      style?.background ??
      switch (tone) {
        RefractionCallControlTone.defaultTone => theme.colors.muted,
        RefractionCallControlTone.active => theme.colors.primary,
        RefractionCallControlTone.destructive => theme.colors.destructive,
      };

  Color get hoverBackground =>
      style?.hoverBackground ??
      style?.background ??
      switch (tone) {
        RefractionCallControlTone.defaultTone => Color.alphaBlend(
          theme.colors.foreground.withValues(alpha: 0.06),
          theme.colors.muted,
        ),
        _ => background.withValues(alpha: 0.9),
      };

  Color get foreground =>
      style?.foreground ??
      switch (tone) {
        RefractionCallControlTone.defaultTone => theme.colors.foreground,
        RefractionCallControlTone.active => theme.colors.primaryForeground,
        RefractionCallControlTone.destructive =>
          theme.colors.destructiveForeground,
      };

  TextStyle get textStyle => theme.resolvedTypography.body
      .copyWith(fontWeight: theme.resolvedTypography.label.fontWeight)
      .merge(style?.textStyle)
      .copyWith(color: foreground);
}

/// What the bar is drawn with, in the same order.
class _BarLook {
  _BarLook(this.theme, RefractionCallControlsStyle? style, this.size)
    : _own = style?.of(size),
      _themed = theme.componentStyle<RefractionCallControlsStyle>()?.of(size);

  final RefractionThemeData theme;
  final RefractionCallControlsSize size;
  final RefractionCallControlsStyle? _own;
  final RefractionCallControlsStyle? _themed;

  late final RefractionCallControlsStyle? style =
      _own?.merge(_themed) ?? _themed;

  bool get _small => size == RefractionCallControlsSize.sm;
  double get gap => style?.gap ?? (_small ? 6 : theme.spacingSm);
  double get borderWidth => style?.borderWidth ?? theme.lineWidth;
  EdgeInsetsGeometry get padding =>
      style?.padding ??
      EdgeInsets.all(_small ? theme.spacingSm : theme.spacingMd);
  double get leaveWidth => style?.leaveWidth ?? (_small ? 56 : 64);

  BoxDecoration get surface => cardSurface(
    theme,
    background: style?.background,
    borderColor: style?.borderColor,
    borderWidth: borderWidth,
    borderRadius: style?.borderRadius,
    shadow: style?.shadow,
  );

  /// The line before a group.
  BorderSide get line => borderWidth <= 0
      ? BorderSide.none
      : BorderSide(
          color: style?.borderColor ?? theme.colors.border,
          width: borderWidth,
        );

  /// The fill of a count and of the dot, with a rim of the bar's own colour
  /// between them and the button.
  BoxDecoration get badge => BoxDecoration(
    color: style?.badgeBackground ?? theme.colors.primary,
    borderRadius: BorderRadius.circular(theme.radiusPill),
    boxShadow: [
      BoxShadow(color: style?.background ?? theme.colors.card, spreadRadius: 2),
    ],
  );

  _ButtonLook button(RefractionCallControlTone tone) =>
      _ButtonLook(theme, [_own?.button, _themed?.button], tone, size);
}

/// Which part of a capsule a button is.
enum _Part { whole, toggle, menu }

/// One button of a bar: round with an [icon], or a pill that shows its [label].
class _Control extends StatelessWidget {
  const _Control({
    required this.look,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconSize,
    this.pressed,
    this.expanded,
    this.pending = false,
    this.width,
    this.focusNode,
    this.ring = true,
    this.part = _Part.whole,
    this.over,
  });

  final _ButtonLook look;
  final String label;

  /// Gets the button's own context.
  final ValueChanged<BuildContext>? onPressed;
  final Widget? icon;
  final double? iconSize;
  final bool? pressed;
  final bool? expanded;
  final bool pending;

  /// Its width, when it is not round.
  final double? width;
  final FocusNode? focusNode;

  /// Whether the keyboard's focus is shown on it.
  final bool ring;
  final _Part part;

  /// Stands over it, in a [Stack]: a count or a dot.
  final Widget? over;

  /// The fill. The parts of a capsule let its own fill through, and only tint
  /// it.
  Color _fill(bool hovered) {
    if (part == _Part.whole) {
      return hovered ? look.hoverBackground : look.background;
    }
    final tint = part == _Part.menu && (expanded ?? false)
        ? 0.15
        : hovered
        ? 0.1
        : 0.0;
    return look.foreground.withValues(alpha: look.foreground.a * tint);
  }

  /// The corners, which are square where the parts of a capsule meet.
  BorderRadius _corners(TextDirection direction) {
    final all = look.borderRadius;
    if (part == _Part.whole) return all;
    final onLeft = (part == _Part.toggle) == (direction == TextDirection.ltr);
    return onLeft
        ? BorderRadius.only(topLeft: all.topLeft, bottomLeft: all.bottomLeft)
        : BorderRadius.only(
            topRight: all.topRight,
            bottomRight: all.bottomRight,
          );
  }

  @override
  Widget build(BuildContext context) {
    final theme = look.theme;
    final height = look.height;
    return Pressable(
      onPressed: onPressed == null ? null : () => onPressed!(context),
      busy: pending,
      focusNode: focusNode,
      builder: (context, hovered, focused) {
        final Widget box = ButtonBox(
          duration: look.style?.duration,
          constraints: icon == null
              ? BoxConstraints(minHeight: height, minWidth: height)
              : BoxConstraints.tightFor(
                  width: part == _Part.menu ? null : width ?? height,
                  height: height,
                ),
          padding: icon == null
              ? EdgeInsets.symmetric(
                  horizontal: look.small ? theme.spacingMd : theme.spacingLg,
                  vertical: theme.spacingXs,
                )
              : part == _Part.menu
              // More room at the outer side, where the corner is round.
              ? EdgeInsetsDirectional.only(
                  start: theme.spacingSm,
                  end: theme.spacingMd,
                )
              : null,
          decoration: BoxDecoration(
            color: _fill(hovered),
            borderRadius: _corners(Directionality.of(context)),
          ),
          focusRing: focused && ring ? look.ring : null,
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: icon == null
                ? Text(
                    label,
                    // One line, as the button is a pill.
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: look.textStyle,
                  )
                : IconTheme.merge(
                    data: IconThemeData(
                      color: look.foreground,
                      size: iconSize ?? look.iconSize,
                    ),
                    child: icon!,
                  ),
          ),
        );
        return Semantics(
          label: label,
          toggled: pressed,
          expanded: expanded,
          child: ExcludeSemantics(
            // A button that waits takes no press, and the pointer says so.
            child: MouseRegion(
              cursor: pending
                  ? SystemMouseCursors.forbidden
                  : MouseCursor.defer,
              child: Opacity(
                opacity: onPressed == null || pending
                    ? look.disabledOpacity
                    : 1,
                child: over == null
                    ? box
                    : Stack(clipBehavior: Clip.none, children: [box, over!]),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Tells the button of a device menu what it is joined to.
class _Capsule extends InheritedWidget {
  const _Capsule({required this.look, required super.child});

  final _ButtonLook look;

  @override
  bool updateShouldNotify(_Capsule oldWidget) => look != oldWidget.look;
}

/// Moves the focus between the buttons of [group], which run along a line of
/// text in [direction], or from top to bottom without one.
///
/// Only what is drawn in the group counts: not a menu that one of its buttons
/// has opened, and not a field for text, which needs these keys itself.
KeyEventResult _moveFocus(
  FocusNode group,
  KeyEvent event, {
  TextDirection? direction,
}) {
  final keyboard = HardwareKeyboard.instance;
  final key = event.logicalKey;
  final (back, forth) = switch (direction) {
    TextDirection.ltr => (
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
    ),
    TextDirection.rtl => (
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowLeft,
    ),
    null => (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown),
  };
  if (event is KeyUpEvent ||
      keyboard.isAltPressed ||
      keyboard.isControlPressed ||
      keyboard.isMetaPressed ||
      !{
        back,
        forth,
        LogicalKeyboardKey.home,
        LogicalKeyboardKey.end,
      }.contains(key)) {
    return KeyEventResult.ignored;
  }

  final place = group.context?.findRenderObject();
  bool counts(FocusNode node) {
    final context = node.context;
    if (context == null ||
        context.findAncestorWidgetOfExactType<EditableText>() != null) {
      return false;
    }
    var box = context.findRenderObject();
    while (box != null && box != place) {
      box = box.parent;
    }
    return box != null;
  }

  final buttons = group.traversalDescendants.where(counts).toList()
    ..sort((a, b) {
      final (one, other) = (a.rect, b.rect);
      if (one.center.dy < other.top) return -1;
      if (other.center.dy < one.top) return 1;
      final x = one.center.dx.compareTo(other.center.dx);
      return direction == TextDirection.rtl ? -x : x;
    });
  final current = buttons.indexWhere((button) => button.hasPrimaryFocus);
  if (current < 0) return KeyEventResult.ignored;
  final next = switch (key) {
    LogicalKeyboardKey.home => 0,
    LogicalKeyboardKey.end => buttons.length - 1,
    _ => (current + (key == forth ? 1 : -1)) % buttons.length,
  };
  buttons[next].requestFocus();
  return KeyEventResult.handled;
}

/// The bar itself: a surface with [children] in a row.
class _Bar extends StatelessWidget {
  const _Bar({required this.look, required this.label, required this.children});

  final _BarLook look;
  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Semantics(
    explicitChildNodes: true,
    container: true,
    label: label,
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (bar, event) =>
          _moveFocus(bar, event, direction: Directionality.of(context)),
      child: Container(
        decoration: look.surface,
        padding: look.padding,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: look.gap,
          runSpacing: look.gap,
          children: children,
        ),
      ),
    ),
  );
}

/// The bar with the controls that it was given, and "More controls" above it.
class _Dock extends StatefulWidget {
  const _Dock({
    required this.look,
    required this.labels,
    required this.icons,
    required this.media,
    required this.actions,
    required this.panels,
    required this.onLeave,
    required this.children,
  });

  final _BarLook look;
  final RefractionCallControlsLabels labels;
  final RefractionCallControlsIcons icons;
  final List<_Item> media;
  final List<_Item> actions;
  final List<_Item> panels;
  final VoidCallback? onLeave;
  final List<Widget> children;

  /// What a short dock has no room for.
  List<_Item> get collapsed => [...actions, ...panels];

  @override
  State<_Dock> createState() => _DockState();
}

class _DockState extends State<_Dock> {
  /// Below this width the actions and the panels go into "More controls". It is
  /// that of the dock's own place, so that a side panel shortens the dock as a
  /// phone does.
  static const double _collapseWidth = 600;

  /// The width of "More controls", and its distance to the bar.
  static const double _panelWidth = 224;
  static const double _panelGap = 8;

  final _panel = OverlayPortalController();
  late final _panelFocus = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
  )..addListener(_onFocusMoved);
  late final _moreFocus = FocusNode()..addListener(_onFocusMoved);

  /// "More controls" and its panel: a press on neither closes it.
  final _region = Object();

  /// Whether the keyboard moves the focus in the panel. A press brings it there
  /// too, but has no ring.
  bool _byKey = false;

  /// Whether "More controls" has the focus only because the pointer closed its
  /// panel. It has no ring then either.
  bool _quiet = false;

  @override
  void dispose() {
    _panelFocus.dispose();
    _moreFocus.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_panel.isShowing) return _close(refocus: true);
    setState(() {
      _byKey = _moreFocus.hasPrimaryFocus && !_quiet;
      _panel.show();
    });
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _panelFocus.traversalDescendants.firstOrNull?.requestFocus(),
    );
  }

  void _close({bool refocus = false}) {
    if (!mounted || !_panel.isShowing) return;
    if (refocus) _moreFocus.requestFocus();
    setState(() {
      _quiet = refocus && !_byKey;
      _panel.hide();
    });
  }

  void _choose(_Item item) {
    _close(refocus: true);
    item.onPressed(_moreFocus.context!);
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (_quiet) setState(() => _quiet = false);
    if (!_panel.isShowing ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    _close(refocus: true);
    return KeyEventResult.handled;
  }

  /// Closes the panel once the focus has gone on to something else than it and
  /// its button. A window that is left keeps it open.
  void _onFocusMoved() {
    final now = FocusManager.instance.primaryFocus;
    if (now == null ||
        now is FocusScopeNode ||
        now == _moreFocus ||
        now.ancestors.contains(_panelFocus)) {
      return;
    }
    _quiet = false;
    _close();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final short = constraints.maxWidth < _collapseWidth;
      final hasMore = short && widget.collapsed.isNotEmpty;
      if (_panel.isShowing && !hasMore) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _close());
      }
      // The Tab key goes through "More controls" before what is after it.
      return FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: _onKey,
          child: Center(
            heightFactor: 1,
            child: OverlayPortal.overlayChildLayoutBuilder(
              controller: _panel,
              overlayChildBuilder: _buildPanel,
              child: _Bar(
                look: widget.look,
                label: widget.labels.toolbar,
                children: _parts(short: short, hasMore: hasMore),
              ),
            ),
          ),
        ),
      );
    },
  );

  List<Widget> _parts({required bool short, required bool hasMore}) {
    final labels = widget.labels;
    final leave = widget.onLeave;
    final parts = <Widget>[];
    void add(Widget part, {double order = 0}) => parts.add(
      FocusTraversalOrder(order: NumericFocusOrder(order), child: part),
    );
    void group(List<Widget> children, {String? label, double order = 0}) {
      if (children.isEmpty) return;
      final Widget row = Container(
        padding: parts.isEmpty
            ? null
            : EdgeInsetsDirectional.only(start: widget.look.gap),
        decoration: parts.isEmpty
            ? null
            : BoxDecoration(border: BorderDirectional(start: widget.look.line)),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: widget.look.gap,
          runSpacing: widget.look.gap,
          children: children,
        ),
      );
      add(
        label == null
            ? row
            : Semantics(
                container: true,
                explicitChildNodes: true,
                label: label,
                child: row,
              ),
        order: order,
      );
    }

    group([...widget.media.map(_control)], label: labels.media);
    if (!short) {
      group([...widget.actions.map(_control)], label: labels.actions);
      group([...widget.panels.map(_control)], label: labels.panels);
    }
    group(widget.children);
    if (hasMore) add(_more(), order: 1);
    if (leave != null) {
      group([
        LabelTooltip(
          label: labels.leave,
          child: _Control(
            look: widget.look.button(RefractionCallControlTone.destructive),
            label: labels.leave,
            icon:
                widget.icons.leave ??
                const RefractionIcon(RefractionIcons.leave),
            width: widget.look.leaveWidth,
            onPressed: (_) => leave(),
          ),
        ),
      ], order: 3);
    }
    return parts;
  }

  Widget _control(_Item item) {
    final look = widget.look.button(item.tone);
    final menu = item.menu;
    final button = LabelTooltip(
      label: item.name,
      child: _Control(
        look: look,
        label: item.name,
        icon: item.icon,
        pressed: item.pressed,
        expanded: item.expanded,
        pending: item.pending,
        part: menu == null ? _Part.whole : _Part.toggle,
        over: item.badge == null ? null : _badge(item.badge!),
        onPressed: item.onPressed,
      ),
    );
    if (menu == null) return button;
    final inset = look.height * 0.28;
    return AnimatedContainer(
      duration: motionOf(context, look.style?.duration),
      curve: look.theme.motionCurve,
      height: look.height,
      decoration: BoxDecoration(
        color: look.background,
        borderRadius: look.borderRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          button,
          Stack(
            fit: StackFit.passthrough,
            children: [
              _Capsule(
                look: look,
                child: IconTheme.merge(
                  data: IconThemeData(color: look.foreground),
                  child: menu,
                ),
              ),
              PositionedDirectional(
                start: 0,
                top: inset,
                bottom: inset,
                width: 1,
                child: IgnorePointer(
                  child: ColoredBox(
                    color: look.foreground.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// A count over the end of a button. A wide one has its middle where a short
  /// one has it, so that it leaves the icon free.
  Widget _badge(String count) {
    final look = widget.look;
    final style = look.style;
    final size = style?.badgeSize ?? 18;
    final caption = look.theme.resolvedTypography.caption;
    final toEnd = Directionality.of(context) == TextDirection.ltr ? 0.5 : -0.5;
    return PositionedDirectional(
      end: size / 2 - 4,
      top: size / 2 - 6,
      child: FractionalTranslation(
        translation: Offset(toEnd, -0.5),
        child: Container(
          constraints: BoxConstraints(minWidth: size, minHeight: size),
          padding: EdgeInsets.symmetric(horizontal: look.theme.spacingXs),
          decoration: look.badge,
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              count,
              maxLines: 1,
              style: caption
                  .copyWith(
                    // 11 pixels, unless the theme changes its small text.
                    fontSize: (caption.fontSize ?? 12) * 11 / 12,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color:
                        style?.badgeForeground ??
                        look.theme.colors.primaryForeground,
                  )
                  .merge(style?.badgeTextStyle),
            ),
          ),
        ),
      ),
    );
  }

  Widget _more() {
    final open = _panel.isShowing;
    return TapRegion(
      groupId: _region,
      child: LabelTooltip(
        label: widget.labels.more,
        // Not over the panel, nor over the button that just closed it.
        enabled: !open && !_quiet,
        child: _Control(
          look: widget.look.button(
            open
                ? RefractionCallControlTone.active
                : RefractionCallControlTone.defaultTone,
          ),
          label: widget.labels.more,
          icon:
              widget.icons.more ??
              const RefractionIcon(RefractionIcons.moreSmall),
          expanded: open,
          focusNode: _moreFocus,
          ring: !_quiet,
          // Says that one of them has a count.
          over: widget.collapsed.any((item) => item.badge != null)
              ? PositionedDirectional(
                  end: 2,
                  top: 2,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: widget.look.badge,
                  ),
                )
              : null,
          onPressed: (_) => _toggle(),
        ),
      ),
    );
  }

  /// "More controls", above the bar and in line with its end.
  Widget _buildPanel(BuildContext context, OverlayChildLayoutInfo info) {
    final menu = widget.look.style?.menu;
    final look = MenuLook.of(context, menu);
    final items = widget.collapsed;
    final window = panelWindow(context, info.overlaySize);
    final size = Size(
      (menu?.width ?? _panelWidth).clamp(0, window.width),
      items.length * look.itemHeight +
          look.padding.vertical +
          2 * look.borderWidth,
    );
    final place = placeBeside(
      trigger: MatrixUtils.transformRect(
        info.childPaintTransform,
        Offset.zero & info.childSize,
      ),
      size: size,
      window: window,
      side: RefractionPlacement.top,
      align: RefractionPlacementAlign.end,
      direction: Directionality.of(context),
      gap: _panelGap,
    );
    final above = place.side == RefractionPlacement.top;
    return Stack(
      children: [
        Positioned(
          left: place.at.dx,
          width: size.width,
          // It grows away from the bar where the text is larger.
          top: above ? null : place.at.dy,
          bottom: above
              ? info.overlaySize.height - place.at.dy - size.height
              : null,
          child: FocusTraversalOrder(
            order: const NumericFocusOrder(2),
            child: TapRegion(
              groupId: _region,
              onTapOutside: (_) => _close(),
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                label: widget.labels.more,
                child: Focus(
                  focusNode: _panelFocus,
                  includeSemantics: false,
                  onKeyEvent: (panel, event) {
                    if (!_byKey) setState(() => _byKey = true);
                    return _moveFocus(panel, event);
                  },
                  child: _entrance(
                    above: above,
                    child: Container(
                      constraints: BoxConstraints(maxHeight: window.height),
                      decoration: look.surface(),
                      child: MenuStyleScope(
                        style: menu,
                        child: Material(
                          type: MaterialType.transparency,
                          child: SingleChildScrollView(
                            padding: look.padding,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [...items.map(_row)],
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
        ),
      ],
    );
  }

  /// The panel comes on as the other menus do: it fades in and grows from the
  /// end at which it meets the bar.
  Widget _entrance({required bool above, required Widget child}) =>
      TweenAnimationBuilder<double>(
        duration: motionOf(context),
        curve: Curves.easeOut,
        tween: Tween(begin: 0, end: 1),
        builder: (context, shown, child) => Opacity(
          opacity: shown,
          child: Transform.scale(
            scale: 0.95 + 0.05 * shown,
            alignment: above ? Alignment.bottomCenter : Alignment.topCenter,
            child: child,
          ),
        ),
        child: child,
      );

  Widget _row(_Item item) {
    final colors = widget.look.theme.colors;
    final tint = switch (item.tone) {
      RefractionCallControlTone.defaultTone => null,
      RefractionCallControlTone.active => colors.primaryText,
      RefractionCallControlTone.destructive => colors.destructiveText,
    };
    return Pressable(
      onPressed: () => _choose(item),
      busy: item.pending,
      builder: (context, hovered, focused) {
        // The row with the focus is tinted, however the focus came to it.
        final active =
            hovered || (Focus.maybeOf(context)?.hasPrimaryFocus ?? false);
        return Semantics(
          label: item.name,
          toggled: item.pressed,
          expanded: item.expanded,
          child: ExcludeSemantics(
            child: MouseRegion(
              cursor: item.pending
                  ? SystemMouseCursors.forbidden
                  : MouseCursor.defer,
              child: MenuRow(
                icon: active
                    ? item.icon
                    : IconTheme.merge(
                        data: IconThemeData(color: tint),
                        child: item.icon,
                      ),
                shortcut: item.badge,
                trailing: item.pressed ?? false
                    ? widget.icons.check ??
                          const RefractionIcon(RefractionIcons.check)
                    : null,
                active: active,
                showFocus: focused && _byKey,
                disabled: item.pending,
                child: Text(item.label),
              ),
            ),
          ),
        );
      },
    );
  }
}

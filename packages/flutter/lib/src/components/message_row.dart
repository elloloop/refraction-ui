import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../internal/focus_ring.dart';
import '../internal/menu_align.dart';
import '../internal/menu_host.dart';
import '../internal/menu_look.dart';
import '../internal/press_actions.dart';
import '../internal/selectable_words.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_hold.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import 'context_menu.dart';
import 'dropdown_menu.dart';
import 'icon_button.dart';
import 'placement.dart';
import '../internal/line_icons.dart';

/// Something to do with the message of a [RefractionMessageRow].
@immutable
class RefractionMessageAction {
  /// The icon. [label] says what it means.
  final Widget icon;

  /// The name: the tooltip, the row of a menu and what a screen reader says.
  final String label;

  /// What choosing it does.
  final VoidCallback onSelected;

  /// Marks an action that cannot be undone.
  final bool destructive;

  /// Creates an action.
  const RefractionMessageAction({
    required this.icon,
    required this.label,
    required this.onSelected,
    this.destructive = false,
  });
}

/// The look of a [RefractionMessageRow].
///
/// [incoming] and [outgoing] correct the messages of others and the reader's
/// own, and win over the fields beside them. What a field leaves out comes from
/// the theme's tokens.
///
/// ```dart
/// RefractionMessageRowStyle(
///   gap: 8,
///   outgoing: RefractionMessageRowStyle(
///     background: context.refractionColors.primarySoft,
///   ),
/// )
/// ```
class RefractionMessageRowStyle
    extends RefractionComponentStyle<RefractionMessageRowStyle> {
  /// The fill.
  final Color? background;

  /// The fill under the pointer, and while the keyboard is in the row.
  final Color? activeBackground;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The room around the message.
  final EdgeInsetsGeometry? padding;

  /// The room between the picture and the words.
  final double? gap;

  /// The message, on top of the theme's text.
  final TextStyle? textStyle;

  /// The writer's name, on top of [textStyle].
  final TextStyle? authorStyle;

  /// The time, the labels, the edited mark and the state, on top of the theme's
  /// caption.
  final TextStyle? metaStyle;

  /// The words that the message answers, and those in place of a deleted
  /// message, on top of [textStyle].
  final TextStyle? quoteStyle;

  /// The line beside the words that the message answers.
  final Color? quoteBorderColor;

  /// The width of that line.
  final double? quoteBorderWidth;

  /// The fill of a message that is pointed out.
  final Color? highlightBackground;

  /// The edge of a message that is pointed out.
  final Color? highlightBorderColor;

  /// The width of that edge.
  final double? highlightBorderWidth;

  /// The fill of the toolbar.
  final Color? toolbarBackground;

  /// The icons in the toolbar.
  final Color? toolbarForeground;

  /// The edge of the toolbar.
  final Color? toolbarBorderColor;

  /// The width of that edge.
  final double? toolbarBorderWidth;

  /// The corners of the toolbar.
  final BorderRadius? toolbarBorderRadius;

  /// The shadow of the toolbar.
  final List<BoxShadow>? toolbarShadow;

  /// The buttons of the toolbar.
  final RefractionIconButtonStyle? toolbarButton;

  /// The menus with the actions.
  final RefractionMenuStyle? menu;

  /// An action that destroys something, in the toolbar and in the menus.
  final Color? destructiveForeground;

  /// The corners that the writer's picture is cut to. It keeps its own shape
  /// without it.
  final BorderRadius? avatarBorderRadius;

  /// The ring around a row that the keyboard is on.
  final Color? focusRingColor;

  /// How long the toolbar and the time take to appear.
  final Duration? duration;

  /// Corrections for the messages of others.
  final RefractionMessageRowStyle? incoming;

  /// Corrections for the reader's own messages.
  final RefractionMessageRowStyle? outgoing;

  /// Creates a style. Everything is optional.
  const RefractionMessageRowStyle({
    this.background,
    this.activeBackground,
    this.borderRadius,
    this.padding,
    this.gap,
    this.textStyle,
    this.authorStyle,
    this.metaStyle,
    this.quoteStyle,
    this.quoteBorderColor,
    this.quoteBorderWidth,
    this.highlightBackground,
    this.highlightBorderColor,
    this.highlightBorderWidth,
    this.toolbarBackground,
    this.toolbarForeground,
    this.toolbarBorderColor,
    this.toolbarBorderWidth,
    this.toolbarBorderRadius,
    this.toolbarShadow,
    this.toolbarButton,
    this.menu,
    this.destructiveForeground,
    this.avatarBorderRadius,
    this.focusRingColor,
    this.duration,
    this.incoming,
    this.outgoing,
  });

  @override
  RefractionMessageRowStyle merge(RefractionMessageRowStyle? other) {
    if (other == null) return this;
    return RefractionMessageRowStyle(
      background: background ?? other.background,
      activeBackground: activeBackground ?? other.activeBackground,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      authorStyle: other.authorStyle?.merge(authorStyle) ?? authorStyle,
      metaStyle: other.metaStyle?.merge(metaStyle) ?? metaStyle,
      quoteStyle: other.quoteStyle?.merge(quoteStyle) ?? quoteStyle,
      quoteBorderColor: quoteBorderColor ?? other.quoteBorderColor,
      quoteBorderWidth: quoteBorderWidth ?? other.quoteBorderWidth,
      highlightBackground: highlightBackground ?? other.highlightBackground,
      highlightBorderColor: highlightBorderColor ?? other.highlightBorderColor,
      highlightBorderWidth: highlightBorderWidth ?? other.highlightBorderWidth,
      toolbarBackground: toolbarBackground ?? other.toolbarBackground,
      toolbarForeground: toolbarForeground ?? other.toolbarForeground,
      toolbarBorderColor: toolbarBorderColor ?? other.toolbarBorderColor,
      toolbarBorderWidth: toolbarBorderWidth ?? other.toolbarBorderWidth,
      toolbarBorderRadius: toolbarBorderRadius ?? other.toolbarBorderRadius,
      toolbarShadow: toolbarShadow ?? other.toolbarShadow,
      toolbarButton:
          toolbarButton?.merge(other.toolbarButton) ?? other.toolbarButton,
      menu: menu?.merge(other.menu) ?? other.menu,
      destructiveForeground:
          destructiveForeground ?? other.destructiveForeground,
      avatarBorderRadius: avatarBorderRadius ?? other.avatarBorderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
      incoming: incoming?.merge(other.incoming) ?? other.incoming,
      outgoing: outgoing?.merge(other.outgoing) ?? other.outgoing,
    );
  }
}

/// One message of a conversation: the writer's picture and name, the time, the
/// words, and what belongs to them.
///
/// Messages that one person writes one after the other read as a group: give
/// every one but the first [continuation]. It leaves out the picture and the
/// name, and shows its time under the pointer.
///
/// The [actions] stand in a toolbar over the end of the first line. It shows
/// under a mouse and while the keyboard is in the row; the actions after
/// [maxInlineActions] are behind a button.
/// All of them are also in a menu, which a finger or a pen opens with a long
/// press, a mouse with a secondary click, the keyboard with the Menu key, and a
/// screen reader with its long press.
///
/// A screen reader reads the writer, the time and the words as one. The row
/// takes the width it is given.
///
/// ```dart
/// RefractionMessageRow(
///   authorName: message.author.name,
///   avatar: RefractionAvatar(fallbackText: message.author.name),
///   timestamp: '10:42',
///   body: Text(message.text),
///   continuation: message.author == previous?.author,
///   outgoing: message.author == me,
///   actions: [
///     RefractionMessageAction(
///       icon: const Icon(Icons.reply),
///       label: 'Reply',
///       onSelected: () => reply(message),
///     ),
///   ],
/// )
/// ```
///
/// See also:
///
///  * `RefractionChatBubble`, a message in a bubble.
class RefractionMessageRow extends StatefulWidget {
  /// The writer. With [continuation] only a screen reader says it.
  final String authorName;

  /// The writer's picture, as large as [avatarSize]. A screen reader skips it,
  /// as it says [authorName].
  final Widget? avatar;

  /// When the message was written, ready to show, such as "10:42".
  final String? timestamp;

  /// The message.
  final Widget? body;

  /// Whether the message goes on from the one before it: the same writer, a
  /// short time later.
  final bool continuation;

  /// Whether the message is the reader's own. It then stands at the end of the
  /// line, and the toolbar at its start.
  final bool outgoing;

  /// The words that the message answers, above it.
  final Widget? quote;

  /// Beside the name, such as "Forwarded" or a badge.
  final List<Widget> labels;

  /// After a message that was changed, such as "(edited)".
  final String? editedLabel;

  /// After the message: whether it was sent, or read.
  final Widget? status;

  /// Below the message, such as a `RefractionReactionBar` or a
  /// `RefractionThreadSummary`.
  final Widget? footer;

  /// What can be done with the message. Put what destroys something last.
  final List<RefractionMessageAction> actions;

  /// How many of the [actions] are buttons of the toolbar. The rest are behind
  /// one more button.
  final int maxInlineActions;

  /// At the start of the toolbar, such as a few reactions to choose from.
  final Widget? toolbarLeading;

  /// Called when the row is pressed, or Enter while the keyboard is on it.
  final VoidCallback? onTap;

  /// Called when a finger or a pen is held on the row, in place of opening the
  /// menu with the [actions]. A mouse that is held down selects text.
  final VoidCallback? onLongPress;

  /// How long that is. 500 milliseconds by default.
  final Duration longPressDelay;

  /// Points the message out, such as after a jump to it. That fades after a
  /// second; for a person who asked for less motion it stays until this is
  /// false.
  final bool highlighted;

  /// What a screen reader says in place of [authorName] and [timestamp].
  final String? semanticLabel;

  /// The width and height of [avatar]. A row without one keeps the room, so
  /// that the words stand in line.
  final double avatarSize;

  /// Whether the message was deleted. It then shows [tombstoneText], and has no
  /// actions.
  final bool tombstone;

  /// In place of a message that was deleted.
  final String tombstoneText;

  /// What a screen reader calls the toolbar and the menu.
  final String toolbarLabel;

  /// The name of the button for the rest of the [actions].
  final String moreActionsLabel;

  /// Its icon, three dots by default.
  final Widget moreActionsIcon;

  /// The look of this one row. What it leaves out comes from the
  /// [RefractionMessageRowStyle] of the theme, and then from its tokens.
  final RefractionMessageRowStyle? style;

  /// Creates a message.
  const RefractionMessageRow({
    super.key,
    required this.authorName,
    this.avatar,
    this.timestamp,
    this.body,
    this.continuation = false,
    this.outgoing = false,
    this.quote,
    this.labels = const [],
    this.editedLabel,
    this.status,
    this.footer,
    this.actions = const [],
    this.maxInlineActions = 3,
    this.toolbarLeading,
    this.onTap,
    this.onLongPress,
    this.longPressDelay = kLongPressTimeout,
    this.highlighted = false,
    this.semanticLabel,
    this.avatarSize = 36,
    this.tombstone = false,
    this.tombstoneText = 'This message was deleted',
    this.toolbarLabel = 'Message actions',
    this.moreActionsLabel = 'More actions',
    this.moreActionsIcon = const RefractionIcon(RefractionIcons.more),
    this.style,
  });

  @override
  State<RefractionMessageRow> createState() => _RefractionMessageRowState();
}

class _RefractionMessageRowState extends State<RefractionMessageRow> {
  static const _defaultAvatarSize = 36.0;
  static const _defaultMaxInline = 3;

  /// Below nothing is no number of buttons, and no size for a picture.
  int get _maxInline =>
      widget.maxInlineActions < 0 ? _defaultMaxInline : widget.maxInlineActions;

  double get _avatarSize => widget.avatarSize > 0 && widget.avatarSize.isFinite
      ? widget.avatarSize
      : _defaultAvatarSize;

  bool _hovered = false;

  /// Whether the keyboard is on something in the row.
  bool _focused = false;

  /// Whether the keyboard is on the row itself.
  bool _ringed = false;
  bool _menuOpen = false;

  /// Where a mouse went down on the message, until it is up again.
  Offset? _pressed;

  void _setHovered(bool hovered) {
    if (hovered != _hovered) setState(() => _hovered = hovered);
  }

  void _onFocusChange(bool focused) {
    // A finger or a mouse that puts the focus into the text of the message is
    // no reason to hold the toolbar open.
    final byKeyboard =
        focused &&
        _pressed == null &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    if (byKeyboard != _focused) setState(() => _focused = byKeyboard);
  }

  void _onPointerDown(PointerDownEvent event) {
    if (event.kind == PointerDeviceKind.mouse) _pressed = event.position;
  }

  /// A mouse that is dragged selects text, which the toolbar must not cover. It
  /// comes back when the mouse moves again without a button down.
  void _onPointerMove(PointerMoveEvent event) {
    final from = _pressed;
    if (from != null &&
        (event.position - from).distance > kPrecisePointerPanSlop) {
      _setHovered(false);
    }
  }

  void _onPointerUp(PointerEvent event) {
    if (_pressed == null) return;
    // The press may still move the focus, before the next frame.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _pressed = null)
      ..ensureVisualUpdate();
  }

  /// A row whose message is deleted shuts its menu in the middle of a build.
  void _onMenuOpenChanged(bool open) {
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      setState(() => _menuOpen = open);
    } else {
      scheduler.addPostFrameCallback((_) {
        if (mounted) setState(() => _menuOpen = open);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final all = RefractionComponentStyle.resolve(context, widget.style);
    final style =
        (widget.outgoing ? all?.outgoing : all?.incoming)?.merge(all) ?? all;
    final look = _Look(theme, style);

    final tombstone = widget.tombstone;
    final actions = tombstone
        ? const <RefractionMessageAction>[]
        : widget.actions;
    final hasToolbar =
        actions.isNotEmpty || (!tombstone && widget.toolbarLeading != null);
    final active = _hovered || _focused || _menuOpen;
    final padding = look.padding.resolve(Directionality.of(context));
    final menuStyle = look.menu;

    final row = Stack(
      clipBehavior: Clip.none,
      children: [
        if (widget.highlighted)
          Positioned.fill(child: _Highlight(decoration: look.highlight)),
        Listener(
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerUp,
          onPointerCancel: _onPointerUp,
          child: Padding(
            padding: padding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: style?.gap ?? theme.spacingMd,
              children: [
                if (!widget.outgoing) _gutter(look, active: active),
                Expanded(child: _message(look)),
                if (widget.outgoing) _gutter(look, active: active),
              ],
            ),
          ),
        ),
        if (hasToolbar)
          // Inside the row: what stands out of a widget cannot be pressed.
          Positioned(
            top: 0,
            left: padding.left,
            right: padding.right,
            child: Align(
              alignment: widget.outgoing
                  ? AlignmentDirectional.topStart
                  : AlignmentDirectional.topEnd,
              child: UnselectableWords(
                child: _Toolbar(
                  shown: _hovered || _focused,
                  label: widget.toolbarLabel,
                  leading: widget.toolbarLeading,
                  actions: actions,
                  maxInline: _maxInline,
                  moreLabel: widget.moreActionsLabel,
                  moreIcon: widget.moreActionsIcon,
                  style: style,
                  menuStyle: menuStyle,
                  outgoing: widget.outgoing,
                ),
              ),
            ),
          ),
      ],
    );

    final onTap = widget.onTap;
    final onLongPress = tombstone ? null : widget.onLongPress;
    final message = Semantics(
      container: true,
      label:
          widget.semanticLabel ??
          [widget.authorName, ?widget.timestamp].join(', '),
      child: RefractionContextMenu(
        items: [for (final action in actions) _menuItem(action)],
        // A message that is deleted shuts its menu.
        enabled: actions.isNotEmpty,
        // What is in the row takes the focus, or the row itself with onTap.
        focusable: false,
        longPressDelay: widget.longPressDelay,
        openMenuHint: widget.toolbarLabel,
        onOpenChanged: _onMenuOpenChanged,
        style: menuStyle,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onFocusChange: _onFocusChange,
          child: MouseRegion(
            // Not a mouse that comes in while it selects text.
            onEnter: (event) => _setHovered(!event.down),
            onHover: (_) => _setHovered(true),
            onExit: (_) => _setHovered(false),
            child: FocusableActionDetector(
              enabled: onTap != null,
              includeFocusSemantics: onTap != null,
              mouseCursor: onTap == null
                  ? MouseCursor.defer
                  : SystemMouseCursors.click,
              onShowFocusHighlight: (shown) => setState(() => _ringed = shown),
              actions: pressActions(onTap),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Semantics(
                  // With actions a screen reader's long press opens the menu.
                  onLongPress: actions.isEmpty ? onLongPress : null,
                  child: TouchHold(
                    delay: widget.longPressDelay,
                    onHeld: onLongPress == null ? null : (_) => onLongPress(),
                    child: AnimatedContainer(
                      duration: motionOf(context, style?.duration),
                      curve: theme.motionCurve,
                      decoration: BoxDecoration(
                        color: active
                            ? look.activeBackground
                            : style?.background ??
                                  look.activeBackground.withValues(alpha: 0),
                        borderRadius: look.borderRadius,
                      ),
                      foregroundDecoration: focusRing(
                        shown: _ringed,
                        color: style?.focusRingColor ?? theme.colors.ring,
                        width: theme.focusRingWidth,
                        borderRadius: look.borderRadius,
                        gap: -theme.focusRingWidth,
                      ),
                      child: row,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Where a finger that rests opens the actions, it cannot also select.
    final held = actions.isNotEmpty || onLongPress != null;
    final touch = switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.fuchsia => true,
      _ => false,
    };
    // Outside what answers a press, so that the row's presses stay its own.
    return held && touch ? message : SelectableWords(child: message);
  }

  /// The picture; in a row that goes on from the one before, its time. The row
  /// says both to a screen reader in its name.
  Widget _gutter(_Look look, {required bool active}) {
    final Widget? child;
    if (!widget.continuation) {
      child = widget.avatar == null
          ? null
          : SizedBox(
              height: _avatarSize,
              child: look.style?.avatarBorderRadius == null
                  ? widget.avatar
                  : ClipRRect(
                      borderRadius: look.style!.avatarBorderRadius!,
                      child: widget.avatar,
                    ),
            );
    } else {
      child = widget.timestamp == null
          ? null
          : AnimatedOpacity(
              opacity: active ? 1 : 0,
              duration: motionOf(context, look.style?.duration),
              // Large text would run into the message.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: widget.outgoing
                    ? AlignmentDirectional.centerStart
                    : AlignmentDirectional.centerEnd,
                child: Text(widget.timestamp!, style: look.meta),
              ),
            );
    }
    return SizedBox(
      width: _avatarSize,
      child: child == null
          ? null
          : ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: child,
              ),
            ),
    );
  }

  /// The words, with what stands above, after and below them.
  Widget _message(_Look look) {
    final theme = look.theme;
    final outgoing = widget.outgoing;
    final lead = !widget.continuation;
    final tombstone = widget.tombstone;
    final labels = tombstone ? const <Widget>[] : widget.labels;
    final alignment = outgoing ? WrapAlignment.end : WrapAlignment.start;

    return Column(
      crossAxisAlignment: outgoing
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (lead || labels.isNotEmpty)
          Wrap(
            alignment: alignment,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: theme.spacingSm,
            children: [
              // The row's own name has the writer and the time.
              if (lead)
                ExcludeSemantics(
                  child: Text(widget.authorName, style: look.author),
                ),
              for (final label in labels) _small(look, label),
              if (lead && widget.timestamp != null)
                ExcludeSemantics(
                  child: Text(widget.timestamp!, style: look.meta),
                ),
            ],
          ),
        if (!tombstone && widget.quote != null)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: EdgeInsetsDirectional.only(start: theme.spacingSm),
            decoration: BoxDecoration(
              border: BorderDirectional(start: look.quoteLine),
            ),
            child: DefaultTextStyle.merge(
              style: look.quote,
              child: widget.quote!,
            ),
          ),
        Wrap(
          alignment: alignment,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 6,
          children: [
            if (tombstone)
              Text(
                widget.tombstoneText,
                style: look.quote.copyWith(fontStyle: FontStyle.italic),
              )
            else ...[
              if (widget.body case final body?)
                DefaultTextStyle.merge(style: look.text, child: body),
              if (widget.editedLabel case final edited?)
                Text(edited, style: look.meta),
              if (widget.status case final status?) _small(look, status),
            ],
          ],
        ),
        if (!tombstone && widget.footer != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: DefaultTextStyle.merge(
              style: look.text,
              child: widget.footer!,
            ),
          ),
      ],
    );
  }

  /// Gives what stands beside the message its small text and icons.
  Widget _small(_Look look, Widget child) => IconTheme.merge(
    data: IconThemeData(size: 14, color: look.meta.color),
    child: DefaultTextStyle.merge(style: look.meta, child: child),
  );
}

RefractionDropdownItem _menuItem(RefractionMessageAction action) =>
    RefractionDropdownItem(
      icon: action.icon,
      label: action.label,
      destructive: action.destructive,
      onSelected: action.onSelected,
    );

/// What a row is drawn with: its style, and the theme's tokens for what that
/// leaves out.
class _Look {
  _Look(this.theme, this.style);

  final RefractionThemeData theme;
  final RefractionMessageRowStyle? style;

  /// Lines of 20 for the words and of 16 for what is said about them.
  static const _textLineHeight = 20 / 14;
  static const _metaLineHeight = 16 / 12;

  Color get activeBackground =>
      style?.activeBackground ??
      ColorMath.mix(
        style?.background ?? theme.colors.background,
        theme.colors.muted,
        0.5,
      );

  BorderRadius get borderRadius =>
      style?.borderRadius ?? BorderRadius.circular(theme.radiusSm);

  EdgeInsetsGeometry get padding =>
      style?.padding ??
      EdgeInsets.symmetric(horizontal: theme.spacingLg, vertical: 6);

  /// The menus, with the row's own colour for what destroys something.
  RefractionMenuStyle? get menu {
    final color = style?.destructiveForeground;
    if (color == null) return style?.menu;
    final own = RefractionMenuStyle(destructiveColor: color);
    return style?.menu?.merge(own) ?? own;
  }

  Color get _highlightBackground =>
      style?.highlightBackground ?? theme.colors.primarySoft;

  BoxDecoration get highlight => BoxDecoration(
    color: _highlightBackground,
    borderRadius: borderRadius,
    border: Border.all(
      color: style?.highlightBorderColor ?? theme.colors.primary,
      width: style?.highlightBorderWidth ?? theme.lineWidth,
    ),
  );

  /// Every fill that the words can lie on.
  late final List<Color> _surfaces = () {
    final page = theme.colors.background;
    final base = Color.alphaBlend(
      style?.background ?? Colors.transparent,
      page,
    );
    return [
      base,
      Color.alphaBlend(activeBackground, page),
      Color.alphaBlend(_highlightBackground, base),
    ];
  }();

  late final Color _quiet = ColorMath.readableOn(
    theme.colors.mutedForeground,
    _surfaces,
  );

  late final TextStyle text = theme.resolvedTypography.body
      .copyWith(
        color: ColorMath.readableOn(theme.colors.foreground, _surfaces),
        height: _textLineHeight,
      )
      .merge(style?.textStyle);

  late final TextStyle author = text
      .copyWith(fontWeight: FontWeight.w600)
      .merge(style?.authorStyle);

  late final TextStyle meta = theme.resolvedTypography.caption
      .copyWith(
        color: _quiet,
        height: _metaLineHeight,
        fontFeatures: const [FontFeature.tabularFigures()],
      )
      .merge(style?.metaStyle);

  late final TextStyle quote = text
      .copyWith(color: _quiet)
      .merge(style?.quoteStyle);

  BorderSide get quoteLine {
    final width = style?.quoteBorderWidth ?? 2;
    if (width == 0) return BorderSide.none;
    return BorderSide(
      color:
          style?.quoteBorderColor ??
          theme.colors.foreground.withValues(alpha: 0.2),
      width: width,
    );
  }
}

/// The fill of a message that is pointed out. It goes after a while, or stays
/// for a person who asked for less motion.
class _Highlight extends StatefulWidget {
  final BoxDecoration decoration;

  const _Highlight({required this.decoration});

  @override
  State<_Highlight> createState() => _HighlightState();
}

class _HighlightState extends State<_Highlight> {
  static const _hold = Duration(seconds: 1);
  static const _fade = Duration(seconds: 1);

  late final Timer _timer;
  bool _over = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_hold, () => setState(() => _over = true));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedOpacity(
      opacity: _over && !MediaQuery.disableAnimationsOf(context) ? 0 : 1,
      duration: _fade,
      curve: Curves.easeOut,
      child: DecoratedBox(decoration: widget.decoration),
    ),
  );
}

/// The actions over the corner of a row. It is one stop for the Tab key; the
/// arrow keys move inside it.
class _Toolbar extends StatefulWidget {
  /// Whether the row shows it. It also shows while the focus is in it: its
  /// buttons take that while they cannot be seen.
  final bool shown;
  final String label;
  final Widget? leading;
  final List<RefractionMessageAction> actions;
  final int maxInline;
  final String moreLabel;
  final Widget moreIcon;
  final RefractionMessageRowStyle? style;
  final RefractionMenuStyle? menuStyle;
  final bool outgoing;

  const _Toolbar({
    required this.shown,
    required this.label,
    required this.leading,
    required this.actions,
    required this.maxInline,
    required this.moreLabel,
    required this.moreIcon,
    required this.style,
    required this.menuStyle,
    required this.outgoing,
  });

  @override
  State<_Toolbar> createState() => _ToolbarState();
}

class _ToolbarState extends State<_Toolbar> {
  /// Lines the menu up with the end of its button.
  final _align = MenuAlign();

  /// One around each button.
  final _stops = <FocusNode>[];

  /// The button that Tab goes to.
  int _current = 0;

  /// Around [_Toolbar.leading], whose buttons are stops of the arrow keys too.
  final _leading = FocusNode(skipTraversal: true, canRequestFocus: false);

  /// Whether Tab goes to the leading widget and not to a button. It is the
  /// first thing in the toolbar, so it has the stop from the start.
  bool _inLeading = false;

  static bool _takesFocus(FocusNode node) =>
      node.canRequestFocus &&
      !node.descendants.any((inner) => inner.canRequestFocus);

  @override
  void initState() {
    super.initState();
    // What it holds is known once it has been built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _leading.descendants.any(_takesFocus)) {
        setState(() => _inLeading = true);
      }
    });
  }

  /// Whether the focus is in the toolbar or its menu.
  bool _within = false;

  /// Around the button that opens the menu. It takes the focus only while the
  /// menu is open: a mouse that opened it would leave it there, and that would
  /// hold the toolbar open.
  final _anchor = FocusNode(skipTraversal: true, canRequestFocus: false);
  late final _menu = MenuHost(anchorFocus: _anchor);

  @override
  void dispose() {
    _menu.dispose();
    _anchor.dispose();
    _leading.dispose();
    for (final stop in _stops) {
      stop.dispose();
    }
    super.dispose();
  }

  /// From the keyboard the first row of the menu takes the focus.
  void _toggleMenu() {
    if (_menu.controller.isOpen) {
      _menu.controller.close();
      return;
    }
    final byKeyboard =
        _anchor.hasFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    _anchor.canRequestFocus = true;
    _menu.open(focusFirst: byKeyboard);
  }

  /// The button that opens the menu says that it is open, and keeps its name
  /// to itself while the menu is where its tooltip would be.
  void _onMenuOpen() => setState(() {});

  void _onMenuClose() {
    _menu.restoreFocus();
    _anchor.canRequestFocus = false;
    // A row that is deleted shuts its menu in the middle of a build.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) setState(() {});
      })
      ..ensureVisualUpdate();
  }

  KeyEventResult _onKey(KeyEvent event, int count) {
    if (event is KeyUpEvent || count == 0 || _menu.controller.isOpen) {
      return KeyEventResult.ignored;
    }
    final targets = [
      ..._leading.descendants.where(_takesFocus),
      for (final stop in _stops.take(count))
        stop.descendants.firstWhere((node) => node.canRequestFocus),
    ];
    final at = targets.indexWhere((node) => node.hasFocus);
    if (at < 0) return KeyEventResult.ignored;
    // The arrow keys go round.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => (at + (rtl ? -1 : 1)) % targets.length,
      LogicalKeyboardKey.arrowLeft => (at + (rtl ? 1 : -1)) % targets.length,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => targets.length - 1,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    if (to != at) targets[to].requestFocus();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = widget.style;
    final background = style?.toolbarBackground ?? theme.colors.popover;
    final rest = widget.actions.skip(widget.maxInline).toList();
    final buttons = [
      for (final action in widget.actions.take(widget.maxInline))
        _button(
          theme,
          icon: action.icon,
          label: action.label,
          onPressed: action.onSelected,
          color: action.destructive
              ? style?.destructiveForeground ??
                    ColorMath.readableOn(theme.colors.destructiveText, [
                      background,
                      theme.colors.accent,
                    ], minimum: 3)
              : style?.toolbarForeground,
        ),
      if (rest.isNotEmpty) _more(theme, rest),
    ];
    while (_stops.length < buttons.length) {
      _stops.add(FocusNode());
    }
    _current = math.min(_current, math.max(0, buttons.length - 1));
    final shown = widget.shown || _within;
    final inLeading = _inLeading && widget.leading != null;

    return _Untouchable(
      untouchable: !shown,
      child: AnimatedOpacity(
        opacity: shown ? 1 : 0,
        // A screen reader has the buttons whether or not they are seen.
        alwaysIncludeSemantics: true,
        duration: motionOf(context, style?.duration),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: widget.label,
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onFocusChange: (within) => setState(() => _within = within),
            onKeyEvent: (_, event) => _onKey(event, buttons.length),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: background,
                borderRadius:
                    style?.toolbarBorderRadius ??
                    BorderRadius.circular(theme.buttonRadius + 2),
                border: Border.all(
                  color: style?.toolbarBorderColor ?? theme.colors.border,
                  width: style?.toolbarBorderWidth ?? theme.lineWidth,
                ),
                boxShadow: style?.toolbarShadow ?? theme.elevationSm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  if (widget.leading case final leading?)
                    Flexible(
                      child: Focus(
                        focusNode: _leading,
                        canRequestFocus: false,
                        skipTraversal: true,
                        includeSemantics: false,
                        descendantsAreTraversable: inLeading,
                        onFocusChange: (focused) {
                          if (focused && !_inLeading) {
                            setState(() => _inLeading = true);
                          }
                        },
                        child: leading,
                      ),
                    ),
                  for (final (i, button) in buttons.indexed)
                    Focus(
                      focusNode: _stops[i],
                      canRequestFocus: false,
                      skipTraversal: true,
                      includeSemantics: false,
                      descendantsAreTraversable: !inLeading && i == _current,
                      onFocusChange: (focused) {
                        if (focused && (i != _current || _inLeading)) {
                          setState(() {
                            _current = i;
                            _inLeading = false;
                          });
                        }
                      },
                      child: button,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _button(
    RefractionThemeData theme, {
    required Widget icon,
    required String label,
    required VoidCallback onPressed,
    Color? color,
    bool showTooltip = true,
  }) {
    final own = widget.style?.toolbarButton;
    return RefractionIconButton(
      icon: icon,
      label: label,
      onPressed: onPressed,
      showTooltip: showTooltip,
      size: RefractionIconButtonSize.xs,
      // Only a mouse and the keyboard get here. A finger has the menu.
      minTapTarget: 0,
      style: color == null
          ? own
          : RefractionIconButtonStyle(
              button: RefractionButtonStyle(
                foreground: color,
                hoverForeground: color,
              ),
            ).merge(own),
    );
  }

  /// The button for the actions that are no buttons of their own.
  Widget _more(RefractionThemeData theme, List<RefractionMessageAction> rest) {
    final style = widget.menuStyle;
    final look = MenuLook.of(context, style);
    final open = _menu.controller.isOpen;
    return MenuStyleScope(
      style: style,
      child: MenuAnchor(
        controller: _menu.controller,
        style: look.menuStyle(
          look.width,
          alignment: _align.alignment(
            widget.outgoing
                ? RefractionPlacementAlign.start
                : RefractionPlacementAlign.end,
            Directionality.of(context),
          ),
        ),
        // The surface draws its own shadow, outside of its box.
        clipBehavior: Clip.none,
        childFocusNode: _anchor,
        // Without this a menu ignores its width.
        crossAxisUnconstrained: false,
        alignmentOffset: Offset(0, theme.spacingXs),
        onOpen: _onMenuOpen,
        onClose: _onMenuClose,
        menuChildren: [
          _align.probe,
          ..._menu.rows(context, [
            for (final action in rest) _menuItem(action),
          ]),
        ],
        child: Focus(
          focusNode: _anchor,
          includeSemantics: false,
          onKeyEvent: (_, event) {
            // Before the closed menu, which takes the arrow keys for itself.
            final moved = _onKey(event, widget.maxInline + 1);
            return moved == KeyEventResult.ignored
                ? _menu.onAnchorKey(event)
                : moved;
          },
          child: MergeSemantics(
            child: Semantics(
              expanded: open,
              child: _button(
                theme,
                icon: widget.moreIcon,
                label: widget.moreLabel,
                onPressed: _toggleMenu,
                color: widget.style?.toolbarForeground,
                showTooltip: !open,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets a pointer through what cannot be seen. A screen reader and the Tab key
/// still reach it, which an [IgnorePointer] would not let them.
class _Untouchable extends SingleChildRenderObjectWidget {
  const _Untouchable({required this.untouchable, super.child});

  final bool untouchable;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderUntouchable(untouchable);

  @override
  void updateRenderObject(BuildContext context, _RenderUntouchable box) =>
      box.untouchable = untouchable;
}

class _RenderUntouchable extends RenderProxyBox {
  _RenderUntouchable(this.untouchable);

  bool untouchable;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !untouchable && super.hitTest(result, position: position);
}

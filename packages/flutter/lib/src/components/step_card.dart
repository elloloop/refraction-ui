import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/announce.dart';
import '../internal/card_surface.dart';
import '../internal/first_line.dart';
import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_colors.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'badge.dart';
import 'button.dart';
import 'instruction_list.dart';
import 'markup_text.dart';
import '../internal/line_icons.dart';
import 'step_card/title_row.dart';

/// How far one step of a setup is.
enum RefractionStepStatus {
  /// The app has not looked yet.
  notDetermined('Not checked yet', RefractionIcons.pendingLabelled),

  /// The person still has something to do.
  needed('Needed', RefractionIcons.stepAlert),

  /// The app waits for the change to arrive.
  checking('Checking…', RefractionIcons.loading),

  /// Done.
  granted('Granted', RefractionIcons.check),

  /// The check failed, or the person said no.
  failed('Failed', RefractionIcons.close);

  const RefractionStepStatus(this.defaultLabel, this._icon);

  /// The words for the status when the card gets none.
  final String defaultLabel;

  final RefractionIconShape _icon;

  Color _background(RefractionColors colors) => switch (this) {
    notDetermined => colors.muted,
    needed => colors.warning,
    checking => colors.info,
    granted => colors.success,
    failed => colors.destructive,
  };

  Color _foreground(RefractionColors colors) => switch (this) {
    notDetermined => colors.mutedForeground,
    needed => colors.warningForeground,
    checking => colors.infoForeground,
    granted => colors.successForeground,
    failed => colors.destructiveForeground,
  };
}

/// The look of a [RefractionStepCard], down to the pixel. What a field leaves
/// out comes from the theme's tokens. The button has the look of every
/// [RefractionButton].
class RefractionStepCardStyle
    extends RefractionComponentStyle<RefractionStepCardStyle> {
  /// The fill.
  final Color? background;

  /// The title, the icon and the line that opens the tips.
  final Color? foreground;

  /// The outline.
  final Color? borderColor;

  /// The outline's width. `0` draws none.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under the fill.
  final List<BoxShadow>? shadow;

  /// The room inside.
  final EdgeInsetsGeometry? padding;

  /// The room inside a card that is not expanded. Defaults to [padding].
  final EdgeInsetsGeometry? collapsedPadding;

  /// The room between the heading, the instructions and the button.
  final double? gap;

  /// The width and height of the square behind the icon. The icon is half of
  /// it.
  final double? iconSize;

  /// The square behind the icon.
  final Color? iconBackground;

  /// The icon.
  final Color? iconColor;

  /// The corners of the square behind the icon.
  final BorderRadius? iconRadius;

  /// The title, on top of the theme's body text, a step larger. Its color is
  /// [foreground].
  final TextStyle? titleStyle;

  /// The reason and the tips.
  final Color? reasonColor;

  /// The reason and the tips, on top of the theme's body text. Their color is
  /// [reasonColor].
  final TextStyle? reasonStyle;

  /// The line that opens the tips and the tips, on top of [reasonStyle].
  final TextStyle? troubleshootingStyle;

  /// The line that opens the tips, on top of [troubleshootingStyle]. Its color
  /// is [foreground].
  final TextStyle? troubleshootingTitleStyle;

  /// The fill of the hint shown while the app checks.
  final Color? hintBackground;

  /// The text of that hint.
  final Color? hintForeground;

  /// The corners of that hint.
  final BorderRadius? hintRadius;

  /// The ring around the line that opens the tips, while it has the keyboard's
  /// focus.
  final Color? focusRingColor;

  /// The instructions, on top of the theme's own
  /// [RefractionInstructionListStyle].
  final RefractionInstructionListStyle? instructions;

  /// The status, on top of the theme's own [RefractionBadgeStyle]. A status
  /// left out has the colors of its meaning.
  final Map<RefractionStepStatus, RefractionBadgeStyle> statuses;

  /// Creates a style. Everything is optional.
  const RefractionStepCardStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.collapsedPadding,
    this.gap,
    this.iconSize,
    this.iconBackground,
    this.iconColor,
    this.iconRadius,
    this.titleStyle,
    this.reasonColor,
    this.reasonStyle,
    this.troubleshootingStyle,
    this.troubleshootingTitleStyle,
    this.hintBackground,
    this.hintForeground,
    this.hintRadius,
    this.focusRingColor,
    this.instructions,
    this.statuses = const {},
  });

  @override
  RefractionStepCardStyle merge(RefractionStepCardStyle? other) {
    if (other == null) return this;
    return RefractionStepCardStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      collapsedPadding: collapsedPadding ?? other.collapsedPadding,
      gap: gap ?? other.gap,
      iconSize: iconSize ?? other.iconSize,
      iconBackground: iconBackground ?? other.iconBackground,
      iconColor: iconColor ?? other.iconColor,
      iconRadius: iconRadius ?? other.iconRadius,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      reasonColor: reasonColor ?? other.reasonColor,
      reasonStyle: other.reasonStyle?.merge(reasonStyle) ?? reasonStyle,
      troubleshootingStyle:
          other.troubleshootingStyle?.merge(troubleshootingStyle) ??
          troubleshootingStyle,
      troubleshootingTitleStyle:
          other.troubleshootingTitleStyle?.merge(troubleshootingTitleStyle) ??
          troubleshootingTitleStyle,
      hintBackground: hintBackground ?? other.hintBackground,
      hintForeground: hintForeground ?? other.hintForeground,
      hintRadius: hintRadius ?? other.hintRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      instructions:
          instructions?.merge(other.instructions) ?? other.instructions,
      statuses: statuses.isEmpty ? other.statuses : statuses,
    );
  }
}

/// One step of a guided setup, such as a permission to grant or a device to
/// connect, with a status that changes while the person looks at it.
///
/// The status is an icon and words, never colour alone. A screen reader says
/// each change of it, but not the first status, so a page full of cards opens
/// quietly.
///
/// ```dart
/// RefractionStepCard(
///   icon: const Icon(Icons.mic_none),
///   title: 'Microphone',
///   reason: 'So that others can hear you.',
///   status: status,
///   instructions: const ['Open **System Settings**.', 'Turn the app on.'],
///   actionLabel: 'Open settings',
///   onAction: openSettings,
///   liveHint: 'Waiting for the change in System Settings…',
/// )
/// ```
class RefractionStepCard extends StatefulWidget {
  /// A decorative picture of the step.
  final Widget? icon;

  /// The name of the step.
  final String title;

  /// The level of the title as a heading, 1 to 6.
  final int headingLevel;

  /// Why the app needs this step.
  final String? reason;

  /// How far the step is.
  final RefractionStepStatus status;

  /// The words for the status, in place of
  /// [RefractionStepStatus.defaultLabel].
  final String? statusLabel;

  /// The words on the button. Without them there is no button.
  final String? actionLabel;

  /// What the button does. Without it the button is disabled.
  final VoidCallback? onAction;

  /// What to do, step by step, with the marks of a [RefractionMarkupText].
  final List<String> instructions;

  /// Words above the instructions.
  final String? instructionsTitle;

  /// Tips behind a line that opens them, with the marks of a
  /// [RefractionMarkupText].
  final List<String> troubleshooting;

  /// The words on the line that opens the tips.
  final String troubleshootingTitle;

  /// What the app waits for. It is shown and said only while the status is
  /// [RefractionStepStatus.checking].
  final String? liveHint;

  /// Whether the instructions, the button and the tips are shown.
  final bool expanded;

  /// The widget for each `{token}` in the instructions and the tips.
  final Map<String, Widget> inline;

  /// The look of this one card, before the theme's own step card style.
  final RefractionStepCardStyle? style;

  /// Creates a step of a setup.
  const RefractionStepCard({
    super.key,
    required this.title,
    this.headingLevel = 3,
    this.icon,
    this.reason,
    this.status = RefractionStepStatus.notDetermined,
    this.statusLabel,
    this.actionLabel,
    this.onAction,
    this.instructions = const [],
    this.instructionsTitle,
    this.troubleshooting = const [],
    this.troubleshootingTitle = 'Having trouble?',
    this.liveHint,
    this.expanded = true,
    this.inline = const {},
    this.style,
  }) : assert(headingLevel >= 1 && headingLevel <= 6);

  @override
  State<RefractionStepCard> createState() => _RefractionStepCardState();
}

class _RefractionStepCardState extends State<RefractionStepCard> {
  /// [text], or null if there is nothing to read in it.
  static String? _words(String? text) {
    final words = text?.trim() ?? '';
    return words.isEmpty ? null : words;
  }

  String get _status =>
      _words(widget.statusLabel) ?? widget.status.defaultLabel;

  /// What was last said of the status, for a live region. Null until the status
  /// has changed.
  String? _change;

  String? get _liveHint => widget.status == RefractionStepStatus.checking
      ? _words(widget.liveHint)
      : null;

  @override
  void didUpdateWidget(RefractionStepCard old) {
    super.didUpdateWidget(old);
    if (old.status == widget.status) {
      // Words that changed under the same status take the place of what was
      // said of it.
      if (old.title != widget.title ||
          old.statusLabel != widget.statusLabel ||
          old.liveHint != widget.liveHint) {
        _change = null;
      }
      return;
    }
    final hint = _liveHint;
    final said = '${widget.title}: $_status${hint == null ? '' : '. $hint'}';
    _change = said;
    announce(context, said);
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    // The words stand beside an icon and in a box, in the middle of both.
    final body = type.body.copyWith(
      leadingDistribution: TextLeadingDistribution.even,
    );
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final foreground = style?.foreground ?? colors.cardForeground;
    final gap = style?.gap ?? data.spacingLg;
    final side = data.cardPadding / 1.2;
    final padding =
        (widget.expanded ? null : style?.collapsedPadding) ??
        style?.padding ??
        EdgeInsets.symmetric(
          horizontal: side,
          vertical: widget.expanded ? side : data.cardPadding / 1.5,
        );
    final reasonStyle = body
        .merge(style?.reasonStyle)
        .copyWith(color: style?.reasonColor ?? colors.mutedForeground);
    final hint = _liveHint;
    final reason = _words(widget.reason);
    final action = _words(widget.actionLabel);
    final instructions = widget.instructions.where((s) => _words(s) != null);
    final tips = [
      for (final tip in widget.troubleshooting)
        if (_words(tip) != null) tip,
    ];
    final hasTips = widget.expanded && tips.isNotEmpty;
    final tipStyle = reasonStyle
        .merge(style?.troubleshootingStyle)
        .copyWith(color: reasonStyle.color);
    final triggerStyle = tipStyle
        .copyWith(fontWeight: type.label.fontWeight)
        .merge(style?.troubleshootingTitleStyle)
        .copyWith(color: foreground);
    // The line that opens the tips is easy to hit: the area around it takes
    // its room from the gap above and the padding below.
    final slack = hasTips
        ? math.max(
            0.0,
            (_Tips.minHeight - lineHeightOf(context, triggerStyle)) / 2,
          )
        : 0.0;
    final resolved = padding.resolve(Directionality.of(context));
    final below = math.min(slack, resolved.bottom);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.title,
      child: Container(
        padding: resolved.copyWith(bottom: resolved.bottom - below),
        decoration: cardSurface(
          data,
          background: style?.background,
          borderColor: style?.borderColor,
          borderWidth: style?.borderWidth ?? data.lineWidth,
          borderRadius: style?.borderRadius,
          shadow: style?.shadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              // A title alone stands in the middle of its icon.
              crossAxisAlignment: reason == null
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              spacing: data.spacingMd,
              children: [
                if (widget.icon case final icon?)
                  _icon(icon, style, foreground),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // The status goes below the title where both do not fit.
                      TitleRow(
                        gap: data.spacingMd,
                        runGap: data.spacingXs * 1.5,
                        title: Semantics(
                          header: true,
                          headingLevel: widget.headingLevel,
                          child: Text(
                            widget.title,
                            style: body
                                .apply(fontSizeFactor: 8 / 7)
                                .copyWith(
                                  fontWeight: FontWeight.w600,
                                  height: 1.375,
                                )
                                .merge(style?.titleStyle)
                                .copyWith(color: foreground),
                          ),
                        ),
                        status: _pill(style),
                      ),
                      if (reason != null)
                        Padding(
                          padding: EdgeInsets.only(top: data.spacingXs),
                          child: Text(reason, style: reasonStyle),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (hint != null)
              Container(
                margin: EdgeInsets.only(
                  top: widget.expanded ? gap : data.spacingMd,
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: data.spacingMd,
                  vertical: data.spacingSm,
                ),
                decoration: BoxDecoration(
                  color: style?.hintBackground ?? colors.muted,
                  borderRadius:
                      style?.hintRadius ?? BorderRadius.circular(data.radiusSm),
                ),
                child: Text(
                  hint,
                  style: reasonStyle.copyWith(
                    color: style?.hintForeground ?? colors.mutedForeground,
                  ),
                ),
              ),
            if (widget.expanded) ...[
              if (instructions.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: gap),
                  child: RefractionInstructionList(
                    title: widget.instructionsTitle,
                    steps: instructions.toList(),
                    inline: widget.inline,
                    style: style?.instructions,
                  ),
                ),
              if (action != null)
                Padding(
                  padding: EdgeInsets.only(top: gap),
                  child: RefractionButton(
                    onPressed: widget.onAction,
                    child: Text(action),
                  ),
                ),
              if (hasTips)
                Padding(
                  padding: EdgeInsets.only(top: math.max(0, gap - slack)),
                  child: _Tips(
                    title: widget.troubleshootingTitle,
                    tips: tips,
                    inline: widget.inline,
                    style: tipStyle,
                    triggerStyle: triggerStyle,
                    ring: style?.focusRingColor ?? colors.ring,
                    roomBelow: below,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _icon(Widget icon, RefractionStepCardStyle? style, Color foreground) {
    final data = RefractionTheme.of(context).data;
    final size = style?.iconSize ?? 40;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: style?.iconBackground ?? data.colors.muted,
          borderRadius:
              style?.iconRadius ?? BorderRadius.circular(data.radiusMd),
        ),
        child: IconTheme.merge(
          data: IconThemeData(
            size: size / 2,
            color: style?.iconColor ?? foreground,
          ),
          child: icon,
        ),
      ),
    );
  }

  Widget _pill(RefractionStepCardStyle? style) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final status = widget.status;
    final icon = RefractionIcon(status._icon, size: 14);
    final meaning = RefractionBadgeStyle(
      background: status._background(colors),
      foreground: status._foreground(colors),
      borderColor: status == RefractionStepStatus.notDetermined
          ? colors.border
          : null,
    );
    final badge = RefractionBadge(
      style: style?.statuses[status]?.merge(meaning) ?? meaning,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: data.spacingXs,
        children: [
          if (status == RefractionStepStatus.checking)
            _Spinning(child: icon)
          else
            icon,
          Flexible(child: Text(_status)),
        ],
      ),
    );
    if (!needsLiveRegion(context)) {
      return Semantics(container: true, child: badge);
    }
    // Where nothing can be announced, the live region says the whole change.
    return Semantics(
      container: true,
      liveRegion: true,
      label: _change ?? _status,
      child: ExcludeSemantics(child: badge),
    );
  }
}

/// Turns [child] round and round, or holds it still under reduced motion.
class _Spinning extends StatefulWidget {
  final Widget child;

  const _Spinning({required this.child});

  @override
  State<_Spinning> createState() => _SpinningState();
}

class _SpinningState extends State<_Spinning>
    with SingleTickerProviderStateMixin {
  late final _turns = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _turns.reset();
    } else if (!_turns.isAnimating) {
      _turns.repeat();
    }
  }

  @override
  void dispose() {
    _turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: _turns, child: widget.child);
}

/// A line that opens and closes the tips under it.
class _Tips extends StatefulWidget {
  final String title;
  final List<String> tips;
  final Map<String, Widget> inline;
  final TextStyle style;
  final TextStyle triggerStyle;
  final Color ring;

  /// What the padding below lacks once the tips are open.
  final double roomBelow;

  const _Tips({
    required this.title,
    required this.tips,
    required this.inline,
    required this.style,
    required this.triggerStyle,
    required this.ring,
    required this.roomBelow,
  });

  /// The least height that is easy to hit with a finger.
  static const double minHeight = 44;

  /// How far the focus ring stands off the words.
  static const double ringGap = 4;

  @override
  State<_Tips> createState() => _TipsState();
}

class _TipsState extends State<_Tips> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Pressable(
          onPressed: () => setState(() => _open = !_open),
          builder: (context, hovered, focused) => Semantics(
            expanded: _open,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _Tips.minHeight),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration:
                      focusRing(
                        shown: focused,
                        color: widget.ring,
                        width: data.focusRingWidth,
                        gap: _Tips.ringGap,
                        borderRadius: BorderRadius.circular(data.radiusSm),
                      ) ??
                      const BoxDecoration(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: data.spacingXs,
                    children: [
                      Flexible(
                        child: Text(
                          widget.title,
                          style: widget.triggerStyle.copyWith(
                            decoration: hovered
                                ? TextDecoration.underline
                                : null,
                            decorationColor: widget.triggerStyle.color,
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: _open ? 0.5 : 0,
                        duration: motionOf(context),
                        curve: data.motionCurve,
                        child: RefractionIcon(
                          RefractionIcons.chevronDown,
                          size: 16,
                          color: widget.triggerStyle.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: motionOf(context),
          switchInCurve: data.motionCurve,
          switchOutCurve: data.motionCurve,
          transitionBuilder: (child, shown) => SizeTransition(
            sizeFactor: shown,
            alignment: Alignment.topCenter,
            child: FadeTransition(opacity: shown, child: child),
          ),
          layoutBuilder: (current, previous) => Stack(
            alignment: AlignmentDirectional.topStart,
            children: [...previous, ?current],
          ),
          child: _open ? _list(data) : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _list(RefractionThemeData data) {
    final style = widget.style;
    final several = widget.tips.length > 1;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.title,
      child: Padding(
        padding: EdgeInsets.only(bottom: widget.roomBelow),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          role: several ? SemanticsRole.list : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: data.spacingXs * 1.5,
            children: [
              for (final tip in widget.tips)
                Semantics(
                  container: true,
                  role: several ? SemanticsRole.listItem : null,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (several)
                        ExcludeSemantics(
                          child: SizedBox(
                            width: data.spacingLg * 1.25,
                            child: Text('•', style: style),
                          ),
                        ),
                      Expanded(
                        child: RefractionMarkupText(
                          tip,
                          inline: widget.inline,
                          style: style,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

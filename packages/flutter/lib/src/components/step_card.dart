import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import '../internal/pressable.dart';
import '../theme/refraction_colors.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'instruction_list.dart';
import 'markup_text.dart';

/// How far one step of a setup is.
enum RefractionStepStatus {
  /// The app has not looked yet.
  notDetermined('Not checked yet', Icons.schedule),

  /// The person still has something to do.
  needed('Needed', Icons.error_outline),

  /// The app waits for the change to arrive.
  checking('Checking…', Icons.autorenew),

  /// Done.
  granted('Granted', Icons.check),

  /// The check failed, or the person said no.
  failed('Failed', Icons.close);

  const RefractionStepStatus(this.defaultLabel, this._icon);

  /// The words for the status when the card gets none.
  final String defaultLabel;

  final IconData _icon;

  Color _background(RefractionColors colors) => switch (this) {
    notDetermined => colors.muted,
    needed => colors.warning,
    checking => colors.info,
    granted => colors.success,
    failed => colors.destructive,
  };

  Color _foreground(RefractionColors colors) => switch (this) {
    notDetermined => colors.mutedForeground,
    failed => colors.destructiveForeground,
    _ =>
      ThemeData.estimateBrightnessForColor(_background(colors)) ==
              Brightness.dark
          ? Colors.white
          : Colors.black,
  };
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

  /// Creates a step of a setup.
  const RefractionStepCard({
    super.key,
    required this.title,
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
  });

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

  String? get _liveHint => widget.status == RefractionStepStatus.checking
      ? _words(widget.liveHint)
      : null;

  @override
  void didUpdateWidget(RefractionStepCard old) {
    super.didUpdateWidget(old);
    if (old.status == widget.status) return;
    // Where the platform cannot be told to say something, the status is a live
    // region instead.
    if (!MediaQuery.supportsAnnounceOf(context)) return;
    final hint = _liveHint;
    SemanticsService.sendAnnouncement(
      View.of(context),
      '${widget.title}: $_status${hint == null ? '' : '. $hint'}',
      Directionality.of(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final text = theme.textStyle.copyWith(fontSize: 14, height: 1.6);
    final hint = _liveHint;
    final reason = _words(widget.reason);
    final action = _words(widget.actionLabel);
    final instructions = widget.instructions.where((s) => _words(s) != null);
    final tips = [
      for (final tip in widget.troubleshooting)
        if (_words(tip) != null) tip,
    ];

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.title,
      child: Container(
        padding: widget.expanded
            ? const EdgeInsets.all(20)
            : const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(theme.radiusLg),
          border: Border.all(color: colors.border),
          boxShadow: theme.elevationSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: widget.expanded ? 16 : 8,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                if (widget.icon != null) _icon(widget.icon!),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          widget.title,
                          style: text.copyWith(
                            color: colors.foreground,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            height: 1.375,
                          ),
                        ),
                      ),
                      if (reason != null)
                        Text(
                          reason,
                          style: text.copyWith(color: colors.mutedForeground),
                        ),
                    ],
                  ),
                ),
                Flexible(flex: 0, child: _pill()),
              ],
            ),
            if (hint != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colors.muted,
                  borderRadius: BorderRadius.circular(theme.radiusMd),
                ),
                child: Text(
                  hint,
                  style: text.copyWith(color: colors.mutedForeground),
                ),
              ),
            if (widget.expanded) ...[
              if (instructions.isNotEmpty)
                RefractionInstructionList(
                  title: widget.instructionsTitle,
                  steps: instructions.toList(),
                  inline: widget.inline,
                ),
              if (action != null)
                IntrinsicWidth(
                  child: RefractionButton(
                    onPressed: widget.onAction,
                    child: Text(action),
                  ),
                ),
              if (tips.isNotEmpty)
                _Tips(
                  title: widget.troubleshootingTitle,
                  tips: tips,
                  inline: widget.inline,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _icon(Widget icon) {
    final theme = context.refractionTheme;
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.colors.muted,
          borderRadius: BorderRadius.circular(theme.radiusLg),
        ),
        child: IconTheme.merge(
          data: IconThemeData(size: 20, color: theme.colors.foreground),
          child: icon,
        ),
      ),
    );
  }

  Widget _pill() {
    final theme = context.refractionTheme;
    final status = widget.status;
    final foreground = status._foreground(theme.colors);
    final icon = Icon(status._icon, size: 14, color: foreground);
    return Semantics(
      container: true,
      liveRegion: !MediaQuery.supportsAnnounceOf(context),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(
          color: status._background(theme.colors),
          borderRadius: BorderRadius.circular(theme.radiusPill),
          border: Border.all(
            color: status == RefractionStepStatus.notDetermined
                ? theme.colors.border
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (status == RefractionStepStatus.checking)
              _Spinning(child: icon)
            else
              icon,
            Flexible(
              child: Text(
                _status,
                style: theme.textStyle.copyWith(
                  color: foreground,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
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

  const _Tips({required this.title, required this.tips, required this.inline});

  @override
  State<_Tips> createState() => _TipsState();
}

class _TipsState extends State<_Tips> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = theme.textStyle.copyWith(
      color: colors.mutedForeground,
      fontSize: 14,
      height: 1.6,
    );
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Pressable(
          onPressed: () => setState(() => _open = !_open),
          builder: (context, hovered, focused) => Semantics(
            expanded: _open,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(theme.radiusMd),
                border: focused
                    ? Border.all(color: colors.ring, width: 2)
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Flexible(
                    child: Text(
                      widget.title,
                      style: style.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w500,
                        decoration: hovered ? TextDecoration.underline : null,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: reduced
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.expand_more,
                      size: 16,
                      color: colors.foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_open)
          for (final tip in widget.tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.tips.length > 1)
                    ExcludeSemantics(
                      child: SizedBox(
                        width: 20,
                        child: Text(
                          '•',
                          textAlign: TextAlign.center,
                          style: style,
                        ),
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
    );
  }
}

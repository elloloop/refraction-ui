import 'package:flutter/material.dart';

import '../internal/announce.dart';
import '../internal/code_scroll.dart';
import '../internal/code_text.dart';
import '../internal/keyboard_scroll_region.dart';
import '../internal/new_lines.dart';
import '../internal/said_region.dart';
import '../internal/selectable_words.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The semantic kind of a terminal output line.
enum TerminalLineKind { command, stdout, stderr, info, success }

/// Height cap for the scrollable terminal surface.
enum TerminalMaxHeight { sm, md, lg, none }

/// A single line displayed in the terminal output panel.
class TerminalLine {
  /// Optional stable key for list rendering.
  final String? id;

  /// Semantic kind — drives styling and screen-reader announcements.
  final TerminalLineKind kind;

  /// Text content of the line.
  final String text;

  const TerminalLine({this.id, required this.kind, required this.text});
}

/// The look of a [RefractionTerminal], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
///
/// ```dart
/// RefractionTerminal(
///   style: const RefractionTerminalStyle(
///     borderRadius: BorderRadius.zero,
///     promptStyle: TextStyle(color: Color(0xFF7C3AED)),
///   ),
///   lines: lines,
/// )
/// ```
class RefractionTerminalStyle
    extends RefractionComponentStyle<RefractionTerminalStyle> {
  /// The fill.
  final Color? background;

  /// The outline.
  final Color? borderColor;

  /// The width of the outline.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadow. There is none by default.
  final List<BoxShadow>? shadow;

  /// The focus ring, which shows while the arrow keys can scroll the lines.
  final Color? focusRingColor;

  /// The greatest height, in place of the one of
  /// [RefractionTerminal.maxHeight].
  final double? maxHeight;

  /// The room around the lines. It scrolls with them. 14 above and below and
  /// 16 beside them by default.
  final EdgeInsetsGeometry? padding;

  /// Every line, on top of the theme's body in its font for code.
  final TextStyle? textStyle;

  /// A command, on top of [textStyle].
  final TextStyle? commandStyle;

  /// The prompt before a command, on top of [commandStyle].
  final TextStyle? promptStyle;

  /// An error, on top of [textStyle].
  final TextStyle? stderrStyle;

  /// A note or a summary, on top of [textStyle].
  final TextStyle? infoStyle;

  /// What passed, on top of [textStyle].
  final TextStyle? successStyle;

  /// The room above a command that follows other lines.
  final double? commandSpacing;

  /// Corrections for single sizes. They win over the fields beside them.
  final Map<TerminalMaxHeight, RefractionTerminalStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionTerminalStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.focusRingColor,
    this.maxHeight,
    this.padding,
    this.textStyle,
    this.commandStyle,
    this.promptStyle,
    this.stderrStyle,
    this.infoStyle,
    this.successStyle,
    this.commandSpacing,
    this.sizes = const {},
  });

  @override
  RefractionTerminalStyle merge(RefractionTerminalStyle? other) {
    if (other == null) return this;
    return RefractionTerminalStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      maxHeight: maxHeight ?? other.maxHeight,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      commandStyle: other.commandStyle?.merge(commandStyle) ?? commandStyle,
      promptStyle: other.promptStyle?.merge(promptStyle) ?? promptStyle,
      stderrStyle: other.stderrStyle?.merge(stderrStyle) ?? stderrStyle,
      infoStyle: other.infoStyle?.merge(infoStyle) ?? infoStyle,
      successStyle: other.successStyle?.merge(successStyle) ?? successStyle,
      commandSpacing: commandSpacing ?? other.commandSpacing,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of a terminal in one size: the corrections for it, then the fields
  /// that hold for every size.
  RefractionTerminalStyle of(TerminalMaxHeight size) =>
      sizes[size]?.merge(this) ?? this;

  /// The style of a terminal in [context], with [own] before the theme's.
  static RefractionTerminalStyle? resolve(
    BuildContext context,
    RefractionTerminalStyle? own,
    TerminalMaxHeight size,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionTerminalStyle>()?.of(size);
    return own?.of(size).merge(themed) ?? themed;
  }
}

/// A read-only output console panel.
///
/// It scrolls once its lines are taller than [maxHeight], with the arrow keys
/// too. Lines that are added are said to a screen reader. They run from left to
/// right on every page, as in a terminal.
///
/// For one that is always dark, put a [RefractionTheme] with a dark theme
/// around it.
class RefractionTerminal extends StatefulWidget {
  /// Lines to render in order. Each line's kind determines its styling.
  final List<TerminalLine> lines;

  /// Prompt symbol prepended to command lines. Copying the lines leaves it out.
  final String promptSymbol;

  /// How tall it grows before its lines scroll: 192, 320 or 512, or without
  /// end.
  final TerminalMaxHeight maxHeight;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// The look of this terminal. It comes before the theme's
  /// [RefractionTerminalStyle].
  final RefractionTerminalStyle? style;

  /// Creates a terminal.
  const RefractionTerminal({
    super.key,
    required this.lines,
    this.promptSymbol = '\$',
    this.maxHeight = TerminalMaxHeight.md,
    String? semanticLabel,
    @Deprecated('Use semanticLabel') String? ariaLabel,
    this.style,
  }) : semanticLabel = semanticLabel ?? ariaLabel ?? 'Terminal output';

  /// Accessible label for the live region.
  @Deprecated('Use semanticLabel')
  String? get ariaLabel => semanticLabel;

  @override
  State<RefractionTerminal> createState() => _RefractionTerminalState();
}

class _RefractionTerminalState extends State<RefractionTerminal> {
  /// The columns of a tab, as the web sets them.
  static const int _tabSize = 4;

  /// How far outside the box its ring stands.
  static const double _ringGap = 2;

  final ScrollController _scroll = ScrollController();
  late List<TerminalLine> _lines = List.of(widget.lines);
  String _said = '';

  @override
  void didUpdateWidget(RefractionTerminal old) {
    super.didUpdateWidget(old);
    final added = newLines(
      _lines,
      widget.lines,
      (a, b) => a.id == b.id && a.kind == b.kind && a.text == b.text,
    ).map((line) => line.text).where((text) => text.isNotEmpty).join('\n');
    _lines = List.of(widget.lines);
    if (added.isEmpty) return;
    _said = added;
    announce(context, added);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionTerminalStyle.resolve(
      context,
      widget.style,
      widget.maxHeight,
    );

    final text = wholeLines(
      codeText(data, data.resolvedTypography.body)
          .copyWith(color: colors.foreground, height: 1.625)
          .merge(style?.textStyle),
    );
    final command = text
        .copyWith(fontWeight: FontWeight.w600)
        .merge(style?.commandStyle);
    final prompt = command
        .copyWith(color: colors.mutedForeground, fontWeight: FontWeight.normal)
        .merge(style?.promptStyle);

    Widget line(TerminalLine line) => switch (line.kind) {
      // It wraps beside the prompt, not under it.
      TerminalLineKind.command => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UnselectableWords(
            child: Text('${widget.promptSymbol} ', style: prompt),
          ),
          Expanded(
            child: Text(expandTabs(line.text, _tabSize), style: command),
          ),
        ],
      ),
      TerminalLineKind.stdout => Text(
        expandTabs(line.text, _tabSize),
        style: text,
      ),
      TerminalLineKind.stderr => Text(
        expandTabs(line.text, _tabSize),
        style: text
            .copyWith(color: colors.destructiveText)
            .merge(style?.stderrStyle),
      ),
      TerminalLineKind.info => Text(
        expandTabs(line.text, _tabSize),
        style: text
            .copyWith(color: colors.mutedForeground)
            .merge(style?.infoStyle),
      ),
      TerminalLineKind.success => Text(
        expandTabs(line.text, _tabSize),
        style: text
            .copyWith(color: colors.successText)
            .merge(style?.successStyle),
      ),
    };

    final borderWidth = style?.borderWidth ?? data.lineWidth;
    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusLg);
    final corners = radius - BorderRadius.circular(borderWidth);
    Widget row(int index, TerminalLine entry) => SelectableLine(
      child: index > 0 && entry.kind == TerminalLineKind.command
          ? Padding(
              padding: EdgeInsets.only(
                top: style?.commandSpacing ?? data.spacingSm,
              ),
              child: line(entry),
            )
          : line(entry),
    );
    return Semantics(
      container: true,
      // As wide as there is room, so that its width does not follow the lines.
      child: LimitedBox(
        maxWidth: 560,
        // Around the box, so that the ring stands outside it.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: KeyboardScrollRegion(
            vertical: _scroll,
            semanticLabel: widget.semanticLabel,
            ringColor: style?.focusRingColor,
            borderRadius: radius,
            ringGap: _ringGap,
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight:
                    style?.maxHeight ??
                    switch (widget.maxHeight) {
                      TerminalMaxHeight.sm => 192,
                      TerminalMaxHeight.md => 320,
                      TerminalMaxHeight.lg => 512,
                      TerminalMaxHeight.none => double.infinity,
                    },
              ),
              decoration: BoxDecoration(
                color: style?.background ?? colors.card,
                borderRadius: radius,
                border: Border.all(
                  color: style?.borderColor ?? colors.border,
                  width: borderWidth,
                ),
                boxShadow: style?.shadow,
              ),
              child: ClipRRect(
                // Inside the outline, so that lines scroll away under its edge.
                borderRadius: corners,
                child: SaidRegion(
                  said: _said,
                  child: SelectableWords(
                    child: SingleChildScrollView(
                      controller: _scroll,
                      padding:
                          style?.padding ??
                          EdgeInsets.symmetric(
                            horizontal: data.spacingLg,
                            vertical: 14,
                          ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // As tall as with a line, before there is one.
                          if (widget.lines.isEmpty)
                            ExcludeSemantics(child: Text('', style: text)),
                          for (final (index, entry) in widget.lines.indexed)
                            row(index, entry),
                        ],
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

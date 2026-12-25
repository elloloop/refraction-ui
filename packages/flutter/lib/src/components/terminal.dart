import 'package:flutter/material.dart';
import '../internal/code_text.dart';
import '../internal/keyboard_scroll_region.dart';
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

  /// The room around the lines. It scrolls with them.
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

  /// Creates a style. Everything is optional.
  const RefractionTerminalStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.textStyle,
    this.commandStyle,
    this.promptStyle,
    this.stderrStyle,
    this.infoStyle,
    this.successStyle,
    this.commandSpacing,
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
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      commandStyle: other.commandStyle?.merge(commandStyle) ?? commandStyle,
      promptStyle: other.promptStyle?.merge(promptStyle) ?? promptStyle,
      stderrStyle: other.stderrStyle?.merge(stderrStyle) ?? stderrStyle,
      infoStyle: other.infoStyle?.merge(infoStyle) ?? infoStyle,
      successStyle: other.successStyle?.merge(successStyle) ?? successStyle,
      commandSpacing: commandSpacing ?? other.commandSpacing,
    );
  }
}

/// A read-only output console panel.
///
/// It scrolls once its lines are taller than [maxHeight], with the arrow keys
/// too.
class RefractionTerminal extends StatefulWidget {
  /// Lines to render in order. Each line's kind determines its styling.
  final List<TerminalLine> lines;

  /// Prompt symbol prepended to command lines.
  final String promptSymbol;

  /// Maximum height of the scroll region before it becomes scrollable.
  final TerminalMaxHeight maxHeight;

  /// Accessible label for the live region.
  final String? ariaLabel;

  /// The look of this terminal. It comes before the theme's
  /// [RefractionTerminalStyle].
  final RefractionTerminalStyle? style;

  /// Creates a terminal.
  const RefractionTerminal({
    super.key,
    required this.lines,
    this.promptSymbol = '\$',
    this.maxHeight = TerminalMaxHeight.md,
    this.ariaLabel,
    this.style,
  });

  @override
  State<RefractionTerminal> createState() => _RefractionTerminalState();
}

class _RefractionTerminalState extends State<RefractionTerminal> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);

    final text = codeText(
      data,
      data.resolvedTypography.body,
    ).copyWith(color: colors.foreground).merge(style?.textStyle);
    final command = text
        .copyWith(fontWeight: FontWeight.w600)
        .merge(style?.commandStyle);
    final prompt = command
        .copyWith(color: colors.mutedForeground, fontWeight: FontWeight.normal)
        .merge(style?.promptStyle);

    Widget line(TerminalLine line) => switch (line.kind) {
      TerminalLineKind.command => Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '${widget.promptSymbol} ', style: prompt),
            TextSpan(text: line.text),
          ],
        ),
        style: command,
      ),
      TerminalLineKind.stdout => Text(line.text, style: text),
      TerminalLineKind.stderr => Text(
        line.text,
        style: text
            .copyWith(color: colors.destructiveText)
            .merge(style?.stderrStyle),
      ),
      TerminalLineKind.info => Text(
        line.text,
        style: text
            .copyWith(color: colors.mutedForeground)
            .merge(style?.infoStyle),
      ),
      TerminalLineKind.success => Text(
        line.text,
        style: text
            .copyWith(color: colors.successText)
            .merge(style?.successStyle),
      ),
    };

    final borderWidth = style?.borderWidth ?? data.borderWidth;
    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusMd);
    return Semantics(
      container: true,
      // As wide as there is room, so that its width does not follow the lines.
      child: LimitedBox(
        maxWidth: 560,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxHeight: switch (widget.maxHeight) {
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
            borderRadius: radius - BorderRadius.circular(borderWidth),
            child: KeyboardScrollRegion(
              vertical: _scroll,
              semanticLabel: widget.ariaLabel ?? 'Terminal output',
              child: SingleChildScrollView(
                controller: _scroll,
                padding:
                    style?.padding ??
                    EdgeInsets.symmetric(
                      horizontal: data.spacingLg,
                      vertical: data.spacingMd,
                    ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // As tall as with a line, before there is one.
                    if (widget.lines.isEmpty)
                      ExcludeSemantics(child: Text('', style: text)),
                    for (final (index, entry) in widget.lines.indexed)
                      if (index > 0 && entry.kind == TerminalLineKind.command)
                        Padding(
                          padding: EdgeInsets.only(
                            top: style?.commandSpacing ?? data.spacingSm,
                          ),
                          child: line(entry),
                        )
                      else
                        line(entry),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../internal/code_text.dart';
import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// The status of a file in the diff.
enum RefractionDiffFileStatus {
  /// The file was newly added.
  added,

  /// The file was modified.
  modified,

  /// The file was deleted.
  deleted,

  /// The file was renamed.
  renamed,
}

/// A representation of a single file in a diff viewer.
class RefractionDiffFile {
  /// File path.
  final String path;

  /// Change status.
  final RefractionDiffFileStatus status;

  /// Number of lines added.
  final int additions;

  /// Number of lines deleted.
  final int deletions;

  /// Old path for renamed files.
  final String? oldPath;

  /// The original content of the file.
  final String original;

  /// The modified content of the file.
  final String modified;

  const RefractionDiffFile({
    required this.path,
    this.status = RefractionDiffFileStatus.modified,
    this.additions = 0,
    this.deletions = 0,
    this.oldPath,
    this.original = '',
    this.modified = '',
  });
}

/// The visual mode for the diff viewer.
enum RefractionDiffViewMode {
  /// Show original and modified texts side by side.
  sideBySide,

  /// Show changes inline.
  inline,
}

/// The look of a [RefractionDiffViewer], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
///
/// ```dart
/// RefractionDiffViewer(
///   style: const RefractionDiffViewerStyle(
///     borderRadius: BorderRadius.zero,
///     addedBackground: Color(0x1A0969DA),
///   ),
///   original: before,
///   modified: after,
/// )
/// ```
class RefractionDiffViewerStyle
    extends RefractionComponentStyle<RefractionDiffViewerStyle> {
  /// Behind the code.
  final Color? background;

  /// The code, and the name of the active file.
  final Color? foreground;

  /// Other files, folders, the heading and line numbers.
  final Color? mutedForeground;

  /// The outline and the lines between the parts.
  final Color? borderColor;

  /// The width of those lines.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The ring around a file that has the keyboard's focus.
  final Color? ringColor;

  /// Behind the files.
  final Color? sidebarBackground;

  /// A file under the pointer.
  final Color? hoverBackground;

  /// The active file.
  final Color? activeBackground;

  /// The mark at the edge of the active file.
  final Color? indicatorColor;

  /// Counts, marks, signs and line numbers of what was added.
  final Color? addedForeground;

  /// Behind an added line.
  final Color? addedBackground;

  /// Counts, marks, signs and line numbers of what was deleted.
  final Color? deletedForeground;

  /// Behind a deleted line.
  final Color? deletedBackground;

  /// The mark of a modified file.
  final Color? modifiedForeground;

  /// The mark of a renamed file.
  final Color? renamedForeground;

  /// Where one side has no line to show.
  final Color? gapBackground;

  /// The files, on top of the theme's caption.
  final TextStyle? fileStyle;

  /// The code, on top of the theme's label in its font for code.
  final TextStyle? codeStyle;

  /// Creates a style. Everything is optional.
  const RefractionDiffViewerStyle({
    this.background,
    this.foreground,
    this.mutedForeground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.ringColor,
    this.sidebarBackground,
    this.hoverBackground,
    this.activeBackground,
    this.indicatorColor,
    this.addedForeground,
    this.addedBackground,
    this.deletedForeground,
    this.deletedBackground,
    this.modifiedForeground,
    this.renamedForeground,
    this.gapBackground,
    this.fileStyle,
    this.codeStyle,
  });

  @override
  RefractionDiffViewerStyle merge(RefractionDiffViewerStyle? other) {
    if (other == null) return this;
    return RefractionDiffViewerStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      mutedForeground: mutedForeground ?? other.mutedForeground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      ringColor: ringColor ?? other.ringColor,
      sidebarBackground: sidebarBackground ?? other.sidebarBackground,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      activeBackground: activeBackground ?? other.activeBackground,
      indicatorColor: indicatorColor ?? other.indicatorColor,
      addedForeground: addedForeground ?? other.addedForeground,
      addedBackground: addedBackground ?? other.addedBackground,
      deletedForeground: deletedForeground ?? other.deletedForeground,
      deletedBackground: deletedBackground ?? other.deletedBackground,
      modifiedForeground: modifiedForeground ?? other.modifiedForeground,
      renamedForeground: renamedForeground ?? other.renamedForeground,
      gapBackground: gapBackground ?? other.gapBackground,
      fileStyle: other.fileStyle?.merge(fileStyle) ?? fileStyle,
      codeStyle: other.codeStyle?.merge(codeStyle) ?? codeStyle,
    );
  }
}

enum _DiffType { added, deleted, same }

class _DiffLine {
  final _DiffType type;
  final String text;
  final int? oldNumber;
  final int? newNumber;

  const _DiffLine(this.type, this.text, {this.oldNumber, this.newNumber});
}

/// The lines of [text]. A line break at its end does not start another one.
List<String> _linesOf(String text) {
  if (text.isEmpty) return const [];
  final lines = text.split('\n');
  if (lines.last.isEmpty) lines.removeLast();
  return lines;
}

/// The lines of both texts in reading order, what was deleted before what
/// replaced it.
List<_DiffLine> _diffLines(String original, String modified) {
  final before = _linesOf(original);
  final after = _linesOf(modified);

  // The longest run of lines that both texts have, from each pair on.
  final common = List.generate(
    before.length + 1,
    (_) => List.filled(after.length + 1, 0),
  );
  for (var i = before.length - 1; i >= 0; i--) {
    for (var j = after.length - 1; j >= 0; j--) {
      common[i][j] = before[i] == after[j]
          ? common[i + 1][j + 1] + 1
          : math.max(common[i + 1][j], common[i][j + 1]);
    }
  }

  final lines = <_DiffLine>[];
  var i = 0;
  var j = 0;
  while (i < before.length || j < after.length) {
    if (i < before.length && j < after.length && before[i] == after[j]) {
      lines.add(
        _DiffLine(
          _DiffType.same,
          before[i],
          oldNumber: i + 1,
          newNumber: j + 1,
        ),
      );
      i++;
      j++;
    } else if (j == after.length ||
        (i < before.length && common[i + 1][j] >= common[i][j + 1])) {
      lines.add(_DiffLine(_DiffType.deleted, before[i], oldNumber: i + 1));
      i++;
    } else {
      lines.add(_DiffLine(_DiffType.added, after[j], newNumber: j + 1));
      j++;
    }
  }
  return lines;
}

/// [lines] for two columns: replaced lines are level, and the side that has
/// fewer gets gaps.
List<(_DiffLine?, _DiffLine?)> _pairLines(List<_DiffLine> lines) {
  final rows = <(_DiffLine?, _DiffLine?)>[];
  final deleted = <_DiffLine>[];
  final added = <_DiffLine>[];
  void flush() {
    for (var i = 0; i < math.max(deleted.length, added.length); i++) {
      rows.add((deleted.elementAtOrNull(i), added.elementAtOrNull(i)));
    }
    deleted.clear();
    added.clear();
  }

  for (final line in lines) {
    switch (line.type) {
      case _DiffType.deleted:
        if (added.isNotEmpty) flush();
        deleted.add(line);
      case _DiffType.added:
        added.add(line);
      case _DiffType.same:
        flush();
        rows.add((line, line));
    }
  }
  flush();
  return rows;
}

/// Two versions of a text, line by line, with an optional list of files.
class RefractionDiffViewer extends StatefulWidget {
  /// The list of files to show in the sidebar (if [showSidebar] is true).
  ///
  /// If provided, [onFileSelect] will be triggered when a user taps a file.
  /// Ensure you update [original] and [modified] dynamically to reflect
  /// the active file selection.
  final List<RefractionDiffFile> files;

  /// The original text block.
  final String original;

  /// The modified text block.
  final String modified;

  /// The active view mode.
  final RefractionDiffViewMode viewMode;

  /// Whether to show the file sidebar.
  final bool showSidebar;

  /// Width of the file sidebar.
  final double sidebarWidth;

  /// The index of the active file in [files].
  final int activeFileIndex;

  /// Called when a file is selected from the sidebar.
  final ValueChanged<int>? onFileSelect;

  /// The room around the lines.
  final EdgeInsetsGeometry padding;

  /// The look of this viewer. It comes before the theme's
  /// [RefractionDiffViewerStyle].
  final RefractionDiffViewerStyle? style;

  const RefractionDiffViewer({
    super.key,
    this.files = const [],
    this.original = '',
    this.modified = '',
    this.viewMode = RefractionDiffViewMode.inline,
    this.showSidebar = true,
    this.sidebarWidth = 240,
    this.activeFileIndex = 0,
    this.onFileSelect,
    this.padding = EdgeInsets.zero,
    this.style,
  });

  @override
  State<RefractionDiffViewer> createState() => _RefractionDiffViewerState();
}

class _RefractionDiffViewerState extends State<RefractionDiffViewer> {
  late int _activeIdx = widget.activeFileIndex;
  late List<_DiffLine> _lines = _diffLines(widget.original, widget.modified);

  @override
  void didUpdateWidget(RefractionDiffViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeFileIndex != widget.activeFileIndex) {
      _activeIdx = widget.activeFileIndex;
    }
    if (oldWidget.original != widget.original ||
        oldWidget.modified != widget.modified) {
      _lines = _diffLines(widget.original, widget.modified);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final look = _Look(
      data,
      RefractionComponentStyle.resolve(context, widget.style),
      longestNumber: _lines.length,
      textScaler: MediaQuery.textScalerOf(context),
    );
    final sideBySide = widget.viewMode == RefractionDiffViewMode.sideBySide;
    final rows = sideBySide ? _pairLines(_lines) : null;

    return Container(
      decoration: BoxDecoration(
        color: look.background,
        borderRadius: look.borderRadius,
      ),
      // Over the fills inside, which would otherwise cut into its corners.
      foregroundDecoration: BoxDecoration(
        border: look.outline,
        borderRadius: look.borderRadius,
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showSidebar && widget.files.isNotEmpty)
            _Sidebar(
              look: look,
              width: widget.sidebarWidth,
              files: widget.files,
              activeIndex: _activeIdx,
              onSelect: (index) {
                setState(() => _activeIdx = index);
                widget.onFileSelect?.call(index);
              },
            ),
          Expanded(
            child: ListView.builder(
              padding: widget.padding,
              itemCount: rows?.length ?? _lines.length,
              itemBuilder: (context, index) => rows == null
                  ? _Line(look: look, line: _lines[index], inline: true)
                  : IntrinsicHeight(
                      child: Row(
                        // A tint is as high as the longer of the two sides.
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: DecoratedBox(
                              position: DecorationPosition.foreground,
                              decoration: BoxDecoration(
                                border: BorderDirectional(end: look.divider),
                              ),
                              child: _Line(look: look, line: rows[index].$1),
                            ),
                          ),
                          Expanded(
                            child: _Line(
                              look: look,
                              line: rows[index].$2,
                              modified: true,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The style with every gap filled from the theme.
class _Look {
  final RefractionThemeData data;
  final RefractionDiffViewerStyle style;

  /// Wide enough for the longest line number.
  final double numberWidth;

  _Look(
    this.data,
    RefractionDiffViewerStyle? style, {
    required int longestNumber,
    required TextScaler textScaler,
  }) : style = style ?? const RefractionDiffViewerStyle(),
       numberWidth = _widthOf(
         '0' * math.max(2, '$longestNumber'.length),
         _codeStyle(data, style),
         textScaler,
       );

  static TextStyle _codeStyle(
    RefractionThemeData data,
    RefractionDiffViewerStyle? style,
  ) => codeText(data, data.resolvedTypography.label)
      .copyWith(
        color: style?.foreground ?? data.colors.foreground,
        fontWeight: FontWeight.normal,
      )
      .merge(style?.codeStyle);

  static double _widthOf(String text, TextStyle style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  Color get background => style.background ?? data.colors.background;
  Color get foreground => style.foreground ?? data.colors.foreground;
  Color get muted => style.mutedForeground ?? data.colors.mutedForeground;
  Color get ring => style.ringColor ?? data.colors.ring;
  Color get indicator => style.indicatorColor ?? data.colors.primary;
  BorderRadius get borderRadius =>
      style.borderRadius ?? BorderRadius.circular(data.radiusMd);

  BorderSide get divider {
    final width = style.borderWidth ?? data.borderWidth;
    return width > 0
        ? BorderSide(
            color: style.borderColor ?? data.colors.border,
            width: width,
          )
        : BorderSide.none;
  }

  Border? get outline =>
      divider == BorderSide.none ? null : Border.fromBorderSide(divider);

  Color get sidebarBackground =>
      style.sidebarBackground ?? data.colors.surfaceSubtle;
  Color get hoverBackground => style.hoverBackground ?? data.colors.muted;
  Color get activeBackground => style.activeBackground ?? data.colors.muted;

  Color get added => style.addedForeground ?? data.colors.successText;
  Color get deleted => style.deletedForeground ?? data.colors.destructiveText;

  Color status(RefractionDiffFileStatus status) => switch (status) {
    RefractionDiffFileStatus.added => added,
    RefractionDiffFileStatus.modified =>
      style.modifiedForeground ?? data.colors.warningText,
    RefractionDiffFileStatus.deleted => deleted,
    RefractionDiffFileStatus.renamed =>
      style.renamedForeground ?? data.colors.infoText,
  };

  Color ink(_DiffType type) => switch (type) {
    _DiffType.added => added,
    _DiffType.deleted => deleted,
    _DiffType.same => muted,
  };

  Color? fill(_DiffType? type) => switch (type) {
    _DiffType.added =>
      style.addedBackground ?? data.colors.success.withValues(alpha: 0.12),
    _DiffType.deleted =>
      style.deletedBackground ??
          data.colors.destructiveText.withValues(alpha: 0.08),
    _DiffType.same => null,
    null => style.gapBackground ?? data.colors.muted,
  };

  TextStyle get code => _codeStyle(data, style);
  TextStyle get file => codeText(data, data.resolvedTypography.caption)
      .copyWith(color: muted, fontWeight: FontWeight.normal)
      .merge(style.fileStyle);
  TextStyle get heading => data.resolvedTypography.caption.copyWith(
    color: muted,
    fontWeight: FontWeight.w500,
  );
}

/// One line of code with its number, or both of its numbers when [inline].
/// Without a [line] it is the gap beside a line that the other side has.
class _Line extends StatelessWidget {
  final _Look look;
  final _DiffLine? line;
  final bool inline;
  final bool modified;

  const _Line({
    required this.look,
    required this.line,
    this.inline = false,
    this.modified = false,
  });

  @override
  Widget build(BuildContext context) {
    final line = this.line;
    if (line == null) return ColoredBox(color: look.fill(null)!);
    final data = look.data;
    final quiet = look.code.copyWith(
      color: look.ink(line.type),
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget number(int? value) => Padding(
      padding: EdgeInsetsDirectional.only(start: data.spacingSm),
      child: SizedBox(
        width: look.numberWidth,
        child: value == null
            ? null
            : Text('$value', style: quiet, textAlign: TextAlign.end),
      ),
    );

    return ColoredBox(
      color: look.fill(line.type) ?? Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (inline || !modified) number(line.oldNumber),
            if (inline || modified) number(line.newNumber),
            SizedBox(
              width: data.spacingSm * 3,
              child: line.type == _DiffType.same
                  ? null
                  : Text(
                      line.type == _DiffType.added ? '+' : '−',
                      style: quiet,
                      textAlign: TextAlign.center,
                      semanticsLabel: line.type == _DiffType.added
                          ? 'Added'
                          : 'Deleted',
                    ),
            ),
            Expanded(child: Text(line.text, style: look.code)),
            SizedBox(width: data.spacingSm),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final _Look look;
  final double width;
  final List<RefractionDiffFile> files;
  final int activeIndex;
  final ValueChanged<int> onSelect;

  const _Sidebar({
    required this.look,
    required this.width,
    required this.files,
    required this.activeIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final data = look.data;
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: look.sidebarBackground,
        border: BorderDirectional(end: look.divider),
      ),
      child: ListView.builder(
        padding: EdgeInsets.only(bottom: data.spacingSm),
        itemCount: files.length + 1,
        itemBuilder: (context, index) => index == 0
            ? Padding(
                padding: EdgeInsets.fromLTRB(
                  data.spacingMd,
                  data.spacingMd,
                  data.spacingMd,
                  data.spacingXs + 2,
                ),
                child: Text('Files (${files.length})', style: look.heading),
              )
            : _FileRow(
                look: look,
                file: files[index - 1],
                active: index - 1 == activeIndex,
                onPressed: () => onSelect(index - 1),
              ),
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  final _Look look;
  final RefractionDiffFile file;
  final bool active;
  final VoidCallback onPressed;

  const _FileRow({
    required this.look,
    required this.file,
    required this.active,
    required this.onPressed,
  });

  static const double _mark = 14;

  @override
  Widget build(BuildContext context) {
    final data = look.data;
    final slash = file.path.lastIndexOf('/');
    final name = file.path.substring(slash + 1);
    final folder = slash > 0 ? file.path.substring(0, slash) : null;
    final counts = look.file.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Semantics(
      selected: active,
      child: Pressable(
        onPressed: onPressed,
        builder: (context, hovered, focused) => AnimatedContainer(
          duration: motionOf(context),
          curve: data.motionCurve,
          color: active
              ? look.activeBackground
              : hovered
              ? look.hoverBackground
              : look.hoverBackground.withValues(alpha: 0),
          foregroundDecoration: BoxDecoration(
            border: focused
                ? Border.all(color: look.ring, width: data.focusRingWidth)
                : active
                ? BorderDirectional(
                    start: BorderSide(color: look.indicator, width: 2),
                  )
                : null,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: data.spacingMd,
            vertical: data.spacingXs + 2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Semantics(
                    label: switch (file.status) {
                      RefractionDiffFileStatus.added => 'Added',
                      RefractionDiffFileStatus.modified => 'Modified',
                      RefractionDiffFileStatus.deleted => 'Deleted',
                      RefractionDiffFileStatus.renamed => 'Renamed',
                    },
                    child: CustomPaint(
                      size: const Size.square(_mark),
                      painter: _StatusPainter(
                        file.status,
                        look.status(file.status),
                      ),
                    ),
                  ),
                  SizedBox(width: data.spacingXs + 2),
                  Expanded(
                    child: Text(
                      name,
                      style: active || hovered
                          ? look.file.copyWith(color: look.foreground)
                          : look.file,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (file.additions > 0) ...[
                    SizedBox(width: data.spacingXs + 2),
                    Text(
                      '+${file.additions}',
                      style: counts.copyWith(color: look.added),
                    ),
                  ],
                  if (file.deletions > 0) ...[
                    SizedBox(width: data.spacingXs + 2),
                    Text(
                      '-${file.deletions}',
                      style: counts.copyWith(color: look.deleted),
                    ),
                  ],
                ],
              ),
              if (folder != null)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: _mark + data.spacingXs + 2,
                    top: 2,
                  ),
                  child: Text(
                    folder,
                    style: look.file,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The mark in front of a file: a square with a plus, a dot, a minus or an
/// arrow, so that a status is not told by its colour alone.
class _StatusPainter extends CustomPainter {
  final RefractionDiffFileStatus status;
  final Color color;

  const _StatusPainter(this.status, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 16);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(2, 2, 14, 14),
        // token-check: allow part of the drawing, on its 16 × 16 grid
        const Radius.circular(2.5),
      ),
      line,
    );
    switch (status) {
      case RefractionDiffFileStatus.added:
        canvas.drawLine(const Offset(5.5, 8), const Offset(10.5, 8), line);
        canvas.drawLine(const Offset(8, 5.5), const Offset(8, 10.5), line);
      case RefractionDiffFileStatus.deleted:
        canvas.drawLine(const Offset(5.5, 8), const Offset(10.5, 8), line);
      case RefractionDiffFileStatus.modified:
        canvas.drawCircle(const Offset(8, 8), 1.5, Paint()..color = color);
      case RefractionDiffFileStatus.renamed:
        canvas.drawPath(
          Path()
            ..moveTo(5.5, 8)
            ..lineTo(10.5, 8)
            ..moveTo(8.5, 6)
            ..lineTo(10.5, 8)
            ..lineTo(8.5, 10),
          line,
        );
    }
  }

  @override
  bool shouldRepaint(_StatusPainter old) =>
      old.status != status || old.color != color;
}

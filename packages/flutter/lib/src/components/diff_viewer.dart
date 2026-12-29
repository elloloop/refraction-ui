import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../internal/code_highlighter.dart';
import '../internal/code_scroll.dart';
import '../internal/code_text.dart';
import '../internal/focus_ring.dart';
import '../internal/keyboard_scroll_region.dart';
import '../internal/pressable.dart';
import '../internal/selectable_words.dart';
import '../internal/shortcut_keys.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_syntax_colors.dart';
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

  /// The file before the change. A viewer that is given no text of its own
  /// shows it.
  final String original;

  /// The file after the change.
  final String modified;

  /// Creates a file of a diff.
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

  /// The lines between the parts.
  final Color? borderColor;

  /// The width of those lines.
  final double? borderWidth;

  /// The corners. Square by default, since the viewer fills its parent.
  final BorderRadius? borderRadius;

  /// The ring around a file, or the code, that has the keyboard's focus.
  final Color? focusRingColor;

  /// The old name of [focusRingColor].
  @Deprecated('Use focusRingColor')
  Color? get ringColor => focusRingColor;

  /// Behind the files and the tabs.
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

  /// Behind the added words of a line, on top of [addedBackground].
  final Color? addedWordBackground;

  /// Counts, marks, signs and line numbers of what was deleted.
  final Color? deletedForeground;

  /// Behind a deleted line.
  final Color? deletedBackground;

  /// Behind the deleted words of a line, on top of [deletedBackground].
  final Color? deletedWordBackground;

  /// The mark of a modified file.
  final Color? modifiedForeground;

  /// The mark of a renamed file.
  final Color? renamedForeground;

  /// Where one side has no line to show.
  final Color? gapBackground;

  /// The height of the tabs. 36 by default; larger text makes them higher.
  final double? tabHeight;

  /// Behind the status bar.
  final Color? statusBarBackground;

  /// The text of the status bar.
  final Color? statusBarForeground;

  /// The height of the status bar. 28 by default; larger text makes it higher.
  final double? statusBarHeight;

  /// The files, the tabs and the status bar, on top of the theme's caption.
  final TextStyle? fileStyle;

  /// The code, on top of 13 pixels on lines of 20 in the theme's font for code.
  final TextStyle? codeStyle;

  /// The colours of the code.
  final RefractionSyntaxColors? syntaxColors;

  /// Creates a style. Everything is optional.
  const RefractionDiffViewerStyle({
    this.background,
    this.foreground,
    this.mutedForeground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    Color? focusRingColor,
    @Deprecated('Use focusRingColor') Color? ringColor,
    this.sidebarBackground,
    this.hoverBackground,
    this.activeBackground,
    this.indicatorColor,
    this.addedForeground,
    this.addedBackground,
    this.addedWordBackground,
    this.deletedForeground,
    this.deletedBackground,
    this.deletedWordBackground,
    this.modifiedForeground,
    this.renamedForeground,
    this.gapBackground,
    this.tabHeight,
    this.statusBarBackground,
    this.statusBarForeground,
    this.statusBarHeight,
    this.fileStyle,
    this.codeStyle,
    this.syntaxColors,
  }) : focusRingColor = focusRingColor ?? ringColor;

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
      focusRingColor: focusRingColor ?? other.focusRingColor,
      sidebarBackground: sidebarBackground ?? other.sidebarBackground,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      activeBackground: activeBackground ?? other.activeBackground,
      indicatorColor: indicatorColor ?? other.indicatorColor,
      addedForeground: addedForeground ?? other.addedForeground,
      addedBackground: addedBackground ?? other.addedBackground,
      addedWordBackground: addedWordBackground ?? other.addedWordBackground,
      deletedForeground: deletedForeground ?? other.deletedForeground,
      deletedBackground: deletedBackground ?? other.deletedBackground,
      deletedWordBackground:
          deletedWordBackground ?? other.deletedWordBackground,
      modifiedForeground: modifiedForeground ?? other.modifiedForeground,
      renamedForeground: renamedForeground ?? other.renamedForeground,
      gapBackground: gapBackground ?? other.gapBackground,
      tabHeight: tabHeight ?? other.tabHeight,
      statusBarBackground: statusBarBackground ?? other.statusBarBackground,
      statusBarForeground: statusBarForeground ?? other.statusBarForeground,
      statusBarHeight: statusBarHeight ?? other.statusBarHeight,
      fileStyle: other.fileStyle?.merge(fileStyle) ?? fileStyle,
      codeStyle: other.codeStyle?.merge(codeStyle) ?? codeStyle,
      syntaxColors:
          syntaxColors?.merge(other.syntaxColors) ?? other.syntaxColors,
    );
  }
}

enum _DiffType { added, deleted, same }

class _DiffLine {
  final _DiffType type;
  final String text;
  final int? oldNumber;
  final int? newNumber;

  /// Where it differs from the line that it stands level with.
  List<TextRange> changes = const [];

  /// Whether no line of the other text stands level with it: it was added or
  /// deleted as a whole.
  bool whole = false;

  _DiffLine(this.type, this.text, {this.oldNumber, this.newNumber});
}

/// The lines of [text], as an editor counts them: a line break at its end
/// starts an empty last line, and no text is one empty line.
List<String> _linesOf(String text) => text.split('\n');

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
      final before = deleted.elementAtOrNull(i);
      final after = added.elementAtOrNull(i);
      if (before != null && after != null) {
        _markChanges(before, after);
      } else {
        (before ?? after)!.whole = true;
      }
      rows.add((before, after));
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

final _words = RegExp(r'[\p{L}\p{N}_]+|\s+|.', unicode: true);

/// Marks the words that only one of two lines has. Lines that share no word
/// are different as a whole, which their tints already say.
void _markChanges(_DiffLine before, _DiffLine after) {
  final old = [for (final word in _words.allMatches(before.text)) word[0]!];
  final now = [for (final word in _words.allMatches(after.text)) word[0]!];
  // A long line, as in a file that a tool wrote, is not worth the wait.
  if (old.length * now.length > 250000) return;

  final common = List.generate(
    old.length + 1,
    (_) => List.filled(now.length + 1, 0),
  );
  for (var i = old.length - 1; i >= 0; i--) {
    for (var j = now.length - 1; j >= 0; j--) {
      common[i][j] = old[i] == now[j]
          ? common[i + 1][j + 1] + 1
          : math.max(common[i + 1][j], common[i][j + 1]);
    }
  }

  final deleted = <TextRange>[];
  final added = <TextRange>[];
  void mark(List<TextRange> ranges, int start, int end) {
    if (ranges.isNotEmpty && ranges.last.end == start) {
      start = ranges.removeLast().start;
    }
    ranges.add(TextRange(start: start, end: end));
  }

  var sharesWord = false;
  var i = 0;
  var j = 0;
  var oldAt = 0;
  var newAt = 0;
  while (i < old.length || j < now.length) {
    if (i < old.length && j < now.length && old[i] == now[j]) {
      sharesWord |= _word.hasMatch(old[i]);
      oldAt += old[i++].length;
      newAt += now[j++].length;
    } else if (j == now.length ||
        (i < old.length && common[i + 1][j] >= common[i][j + 1])) {
      mark(deleted, oldAt, oldAt += old[i++].length);
    } else {
      mark(added, newAt, newAt += now[j++].length);
    }
  }
  if (!sharesWord) return;
  before.changes = deleted;
  after.changes = added;
}

final _word = RegExp(r'[\p{L}\p{N}_]', unicode: true);

/// The coloured pieces of [code], line by line.
List<List<CodeToken>> _tokensOf(String code, String? language) {
  final lines = [<CodeToken>[]];
  for (final (:text, :kind) in highlightCode(code, language)) {
    for (final (index, part) in text.split('\n').indexed) {
      if (index > 0) lines.add([]);
      lines.last.add((text: part, kind: kind));
    }
  }
  return lines;
}

/// The two texts, and what their code is written in.
typedef _Source = ({String original, String modified, String? language});

/// What there is to draw of a [_Source].
class _Diff {
  final List<_DiffLine> lines;
  final List<(_DiffLine?, _DiffLine?)> rows;
  final List<List<CodeToken>> _before;
  final List<List<CodeToken>> _after;

  _Diff._(this.lines, this._before, this._after) : rows = _pairLines(lines);

  factory _Diff.of(_Source source) => _Diff._(
    _diffLines(source.original, source.modified),
    _tokensOf(source.original, source.language),
    _tokensOf(source.modified, source.language),
  );

  /// The columns of the longest line.
  int longest(int tabSize) => lines.fold(
    0,
    (longest, line) => math.max(longest, expandTabs(line.text, tabSize).length),
  );

  List<CodeToken> tokens(_DiffLine line) => switch (line.newNumber) {
    final number? => _after[number - 1],
    null => _before[line.oldNumber! - 1],
  };
}

/// What changed in a set of files: a list of them, and the code of the active
/// one, before and after.
///
/// It fills its parent, so give it a height. The keys J and K go to the next
/// and the previous file, B hides the list and V changes between two columns
/// and one, wherever the focus is, but not while somebody types.
///
/// ```dart
/// SizedBox(
///   height: 360,
///   child: RefractionDiffViewer(
///     files: const [
///       RefractionDiffFile(
///         path: 'lib/greet.dart',
///         additions: 1,
///         deletions: 1,
///         original: 'String greet(name) => name;',
///         modified: 'String greet(String name) => name;',
///       ),
///     ],
///     statusBarTitle: 'typed-greeting',
///   ),
/// )
/// ```
///
/// For a viewer that is dark on every page, give it the dark [theme] of your
/// app. For round corners and an outline, put it in a box that has them.
class RefractionDiffViewer extends StatefulWidget {
  /// The files that changed.
  final List<RefractionDiffFile> files;

  /// The text before the change. Without it, the active file's own.
  String get original => _original ?? '';
  final String? _original;

  /// The text after the change. Without it, the active file's own.
  String get modified => _modified ?? '';
  final String? _modified;

  /// What the code is written in, such as `dart`. Without it, the name of the
  /// active file decides.
  final String? language;

  /// Two columns, or one. Where the code has less than 560 pixels it is one.
  final RefractionDiffViewMode viewMode;

  /// Called when somebody presses V, which changes between two columns and
  /// one.
  final ValueChanged<RefractionDiffViewMode>? onViewModeChanged;

  /// Whether to show the list of files.
  final bool showSidebar;

  /// The width of that list.
  final double sidebarWidth;

  /// Whether to show the files as tabs above the code.
  final bool showTabs;

  /// Whether to show the bar below the code, with the lines added and deleted
  /// in all files. It is left out while there is nothing to say in it.
  final bool showStatusBar;

  /// First in that bar, such as the name of a branch.
  final String? statusBarTitle;

  /// Further along in that bar, such as "2 comments".
  final String? statusBarStatus;

  /// The index of the active file in [files].
  final int activeFileIndex;

  /// Called when somebody chooses a file.
  final ValueChanged<int>? onFileSelect;

  /// The room around the lines. 8 above and below by default.
  final EdgeInsetsGeometry? padding;

  /// The theme it is drawn in, which is the one around it by default. Give it
  /// the dark theme of your app for a viewer that is dark on every page.
  final RefractionThemeData? theme;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// The look of this viewer. It comes before the theme's
  /// [RefractionDiffViewerStyle].
  final RefractionDiffViewerStyle? style;

  /// Creates a diff viewer.
  const RefractionDiffViewer({
    super.key,
    this.files = const [],
    String? original,
    String? modified,
    this.language,
    this.viewMode = RefractionDiffViewMode.sideBySide,
    this.onViewModeChanged,
    this.showSidebar = true,
    this.sidebarWidth = 220,
    this.showTabs = true,
    this.showStatusBar = true,
    this.statusBarTitle,
    this.statusBarStatus,
    this.activeFileIndex = 0,
    this.onFileSelect,
    this.padding,
    this.theme,
    this.semanticLabel = 'Diff viewer',
    this.style,
  }) : _original = original,
       _modified = modified;

  @override
  State<RefractionDiffViewer> createState() => _RefractionDiffViewerState();
}

class _RefractionDiffViewerState extends State<RefractionDiffViewer> {
  late int _active = widget.activeFileIndex;
  late bool _showSidebar = widget.showSidebar;
  late RefractionDiffViewMode _viewMode = widget.viewMode;
  late _Source _source = _readSource();
  late _Diff _diff = _Diff.of(_source);

  RefractionDiffFile? get _file =>
      _active < 0 ? null : widget.files.elementAtOrNull(_active);

  _Source _readSource() {
    final file = _file;
    return (
      original: widget._original ?? file?.original ?? '',
      modified: widget._modified ?? file?.modified ?? '',
      // `dart` of `lib/main.dart`, and `Dockerfile` itself.
      language: widget.language ?? file?.path.split('/').last.split('.').last,
    );
  }

  void _compare() {
    final source = _readSource();
    if (source == _source) return;
    _source = source;
    _diff = _Diff.of(source);
  }

  @override
  void initState() {
    super.initState();
    listenForKeys(_onKey);
  }

  @override
  void didUpdateWidget(RefractionDiffViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeFileIndex != widget.activeFileIndex) {
      _active = widget.activeFileIndex;
    }
    if (oldWidget.showSidebar != widget.showSidebar) {
      _showSidebar = widget.showSidebar;
    }
    if (oldWidget.viewMode != widget.viewMode) _viewMode = widget.viewMode;
    _compare();
  }

  @override
  void dispose() {
    ignoreKeys(_onKey);
    super.dispose();
  }

  void _select(int index) {
    if (index < 0 || index >= widget.files.length) return;
    setState(() {
      _active = index;
      _compare();
    });
    widget.onFileSelect?.call(index);
  }

  bool _onKey(KeyEvent event) {
    final keys = <String, VoidCallback>{
      if (widget.files.isNotEmpty) ...{
        'J': () => _select(_active + 1),
        'K': () => _select(_active - 1),
        'B': () => setState(() => _showSidebar = !_showSidebar),
      },
      'V': _changeViewMode,
    };
    for (final MapEntry(key: key, value: act) in keys.entries) {
      if (!pressesShortcut(event, [key], apple: false)) continue;
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
      act();
      return true;
    }
    return false;
  }

  void _changeViewMode() {
    final mode = _viewMode == RefractionDiffViewMode.inline
        ? RefractionDiffViewMode.sideBySide
        : RefractionDiffViewMode.inline;
    setState(() => _viewMode = mode);
    widget.onViewModeChanged?.call(mode);
  }

  @override
  Widget build(BuildContext context) => RefractionTheme(
    data: widget.theme ?? RefractionTheme.of(context).data,
    child: Builder(builder: _viewer),
  );

  Widget _viewer(BuildContext context) {
    final look = _Look(
      RefractionTheme.of(context).data,
      RefractionComponentStyle.resolve(context, widget.style),
      longestNumber: _diff.lines.length,
      textScaler: MediaQuery.textScalerOf(context),
    );
    final files = widget.files;
    final file = _file;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.region,
      label: widget.semanticLabel,
      child: Container(
        decoration: BoxDecoration(
          color: look.background,
          borderRadius: look.borderRadius,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_showSidebar && files.isNotEmpty)
                    // The whole list comes before the tabs beside it.
                    FocusTraversalGroup(
                      child: _Sidebar(
                        look: look,
                        width: widget.sidebarWidth,
                        files: files,
                        activeIndex: _active,
                        onSelect: _select,
                      ),
                    ),
                  Expanded(
                    child: FocusTraversalGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.showTabs && file != null)
                            _Tabs(
                              look: look,
                              files: files,
                              activeIndex: _active,
                              onSelect: _select,
                            ),
                          Expanded(
                            // Another file starts at its first line.
                            child: _Code(
                              key: ValueKey(_active),
                              look: look,
                              diff: _diff,
                              viewMode: _viewMode,
                              padding: widget.padding,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.showStatusBar &&
                (files.isNotEmpty ||
                    widget.statusBarTitle != null ||
                    widget.statusBarStatus != null))
              _StatusBar(
                look: look,
                files: files,
                path: file?.path,
                title: widget.statusBarTitle,
                status: widget.statusBarStatus,
              ),
          ],
        ),
      ),
    );
  }
}

/// The lines of the active file. They run from left to right on every page.
class _Code extends StatefulWidget {
  final _Look look;
  final _Diff diff;
  final RefractionDiffViewMode viewMode;
  final EdgeInsetsGeometry? padding;

  const _Code({
    super.key,
    required this.look,
    required this.diff,
    required this.viewMode,
    required this.padding,
  });

  @override
  State<_Code> createState() => _CodeState();
}

class _CodeState extends State<_Code> {
  /// The columns of a tab, as the web's editor sets them.
  static const int _tabSize = 4;

  /// The strip at the end that marks where the changes are: a lane for what
  /// was deleted and one for what was added.
  static const double _overviewLane = 15;

  final ScrollController _scroll = ScrollController();
  final ScrollController _across = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    _across.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: KeyboardScrollRegion(
      vertical: _scroll,
      horizontal: _across,
      semanticLabel: 'Code',
      ringColor: widget.look.style.focusRingColor,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = math.max(0.0, constraints.maxWidth - 2 * _overviewLane);
          final sideBySide =
              widget.viewMode == RefractionDiffViewMode.sideBySide &&
              // Of the whole editor, the strip at its end included.
              constraints.maxWidth >= 560;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _sideways(width, sideBySide: sideBySide)),
              _Overview(
                look: widget.look,
                diff: widget.diff,
                sideBySide: sideBySide,
                lane: _overviewLane,
              ),
            ],
          );
        },
      ),
    ),
  );

  /// The lines, which keep their length and scroll sideways together.
  Widget _sideways(double width, {required bool sideBySide}) {
    final _Code(:look, :diff) = widget;
    final gutter = look.gutterWidth(inline: !sideBySide);
    final column = sideBySide ? width / 2 : width;
    final beyond = math.max(
      0.0,
      diff.longest(_tabSize) * look.characterWidth +
          gutter +
          look.data.spacingSm -
          column,
    );
    // The selection goes around what scrolls: inside it, it would take the
    // drag.
    return SelectableWords(
      child: Scrollable(
        controller: _across,
        axisDirection: AxisDirection.right,
        // The extent is told while laying out: told while building, the first
        // time, the drag would never be listened for.
        viewportBuilder: (context, across) => LayoutBuilder(
          builder: (context, _) {
            across
              ..applyViewportDimension(column)
              ..applyContentDimensions(0, beyond);
            return _lines(sideBySide: sideBySide);
          },
        ),
      ),
    );
  }

  Widget _lines({required bool sideBySide}) {
    final _Code(:look, :diff) = widget;
    return ListView.builder(
      controller: _scroll,
      padding:
          widget.padding ?? EdgeInsets.symmetric(vertical: look.data.spacingSm),
      itemCount: sideBySide ? diff.rows.length : diff.lines.length,
      itemBuilder: (context, index) {
        if (!sideBySide) {
          return SelectableLine(child: _line(diff.lines[index], inline: true));
        }
        final (before, after) = diff.rows[index];
        return SelectableLine(
          child: IntrinsicHeight(
            child: Row(
              // A tint is as high as the longer of the two sides.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      border: Border(right: look.divider),
                    ),
                    child: _line(before),
                  ),
                ),
                Expanded(child: _line(after, modified: true)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _line(_DiffLine? line, {bool inline = false, bool modified = false}) =>
      _Line(
        look: widget.look,
        diff: widget.diff,
        line: line,
        inline: inline,
        modified: modified,
        across: _across,
        tabSize: _tabSize,
      );
}

/// Where in the file the changes are, beside the code.
class _Overview extends StatelessWidget {
  final _Look look;
  final _Diff diff;
  final bool sideBySide;
  final double lane;

  const _Overview({
    required this.look,
    required this.diff,
    required this.sideBySide,
    required this.lane,
  });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 2 * lane,
      child: CustomPaint(
        painter: _OverviewPainter(
          marks: [
            if (sideBySide)
              for (final (index, (before, after)) in diff.rows.indexed) ...[
                if (before?.type == _DiffType.deleted)
                  (index, _DiffType.deleted),
                if (after?.type == _DiffType.added) (index, _DiffType.added),
              ]
            else
              for (final (index, line) in diff.lines.indexed)
                if (line.type != _DiffType.same) (index, line.type),
          ],
          count: sideBySide ? diff.rows.length : diff.lines.length,
          lineHeight: look.lineHeight(MediaQuery.textScalerOf(context)),
          padding: look.data.spacingSm,
          lane: lane,
          added: look.added.withValues(alpha: 0.6),
          deleted: look.deleted.withValues(alpha: 0.6),
          divider: look.divider,
        ),
      ),
    ),
  );
}

class _OverviewPainter extends CustomPainter {
  final List<(int, _DiffType)> marks;
  final int count;
  final double lineHeight;
  final double padding;
  final double lane;
  final Color added;
  final Color deleted;
  final BorderSide divider;

  const _OverviewPainter({
    required this.marks,
    required this.count,
    required this.lineHeight,
    required this.padding,
    required this.lane,
    required this.added,
    required this.deleted,
    required this.divider,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Level with its line while the file fits, to scale where it does not.
    final scale = math.min(
      1.0,
      size.height / (count * lineHeight + 2 * padding),
    );
    for (final (index, type) in marks) {
      final isAdded = type == _DiffType.added;
      canvas.drawRect(
        Rect.fromLTWH(
          isAdded ? lane : 0,
          (padding + index * lineHeight) * scale,
          lane,
          lineHeight * scale,
        ),
        Paint()..color = isAdded ? added : deleted,
      );
    }
    if (divider.width > 0) {
      canvas.drawLine(Offset.zero, Offset(0, size.height), divider.toPaint());
    }
  }

  @override
  bool shouldRepaint(_OverviewPainter old) =>
      !listEquals(old.marks, marks) ||
      old.count != count ||
      old.lineHeight != lineHeight ||
      old.added != added ||
      old.deleted != deleted ||
      old.divider != divider;
}

/// The diagonal lines where one side has no line to show.
class _HatchPainter extends CustomPainter {
  /// From one line to the next.
  static const double _step = 8;

  final Color color;

  const _HatchPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final line = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = -size.height; x < size.width; x += _step) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), line);
    }
  }

  @override
  bool shouldRepaint(_HatchPainter old) => old.color != color;
}

/// The style with every gap filled from the theme.
class _Look {
  final RefractionThemeData data;
  final RefractionDiffViewerStyle style;

  /// Wide enough for the longest line number.
  final double numberWidth;

  final TextScaler textScaler;

  _Look(
    this.data,
    RefractionDiffViewerStyle? style, {
    required int longestNumber,
    required this.textScaler,
  }) : style = style ?? const RefractionDiffViewerStyle(),
       numberWidth = _widthOf(
         '0' * math.max(2, '$longestNumber'.length),
         _codeStyle(data, style),
         textScaler,
       );

  static TextStyle _codeStyle(
    RefractionThemeData data,
    RefractionDiffViewerStyle? style,
  ) =>
      codeText(
            data,
            // 13 pixels, on lines of 20.
            data.resolvedTypography.label
                .apply(fontSizeFactor: 13 / 14)
                .copyWith(height: 20 / 13),
          )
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

  late final double characterWidth = _widthOf('0', code, textScaler);

  double lineHeight(TextScaler scaler) =>
      scaler.scale(code.fontSize!) * code.height!;

  /// The room of the line numbers and the sign in front of a line.
  double gutterWidth({required bool inline}) =>
      (inline ? 2 : 1) * (numberWidth + data.spacingSm) + data.spacingSm * 3;

  Color get background => style.background ?? data.colors.background;
  Color get foreground => style.foreground ?? data.colors.foreground;
  Color get muted => style.mutedForeground ?? data.colors.mutedForeground;
  Color get ring => style.focusRingColor ?? data.colors.ring;
  Color get indicator => style.indicatorColor ?? data.colors.primary;
  BorderRadius get borderRadius => style.borderRadius ?? BorderRadius.zero;

  BorderSide get divider {
    final width = style.borderWidth ?? data.lineWidth;
    return width > 0
        ? BorderSide(
            color: style.borderColor ?? data.colors.border,
            width: width,
          )
        : BorderSide.none;
  }

  Color get sidebarBackground =>
      style.sidebarBackground ?? data.colors.sidebarBackground;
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

  /// Over the words of a line that its other version does not have.
  Color? wordFill(_DiffType type) => switch (type) {
    _DiffType.added =>
      style.addedWordBackground ?? data.colors.success.withValues(alpha: 0.16),
    _DiffType.deleted =>
      style.deletedWordBackground ??
          data.colors.destructiveText.withValues(alpha: 0.14),
    _DiffType.same => null,
  };

  late final TextStyle code = _codeStyle(data, style);
  TextStyle get file => codeText(data, data.resolvedTypography.caption)
      .copyWith(color: muted, fontWeight: FontWeight.normal, height: 1.5)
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
  final _Diff diff;
  final _DiffLine? line;
  final bool inline;
  final bool modified;

  /// How far the code of all lines is scrolled sideways.
  final ScrollController across;
  final int tabSize;

  const _Line({
    required this.look,
    required this.diff,
    required this.line,
    required this.across,
    required this.tabSize,
    this.inline = false,
    this.modified = false,
  });

  /// The code in its colours, with a tint behind the words that changed.
  TextSpan _code(_DiffLine line) {
    final spans = <TextSpan>[];
    var at = 0;
    for (final (:text, :kind) in diff.tokens(line)) {
      final color = kind == null
          ? null
          : syntaxColor(kind, look.data.colors, look.style.syntaxColors);
      final end = at + text.length;
      void add(int from, int to, Color? fill) {
        if (from >= to) return;
        // Tabs are drawn out from the column the piece starts in.
        final before = expandTabs(line.text.substring(0, from), tabSize);
        final upTo = expandTabs(line.text.substring(0, to), tabSize);
        spans.add(
          TextSpan(
            text: upTo.substring(before.length),
            style: color == null && fill == null
                ? null
                : TextStyle(color: color, backgroundColor: fill),
          ),
        );
      }

      for (final change in line.changes) {
        add(at, math.min(change.start, end), null);
        at = math.max(at, math.min(change.start, end));
        add(at, math.min(change.end, end), look.wordFill(line.type));
        at = math.max(at, math.min(change.end, end));
      }
      add(at, end, null);
      at = end;
    }
    return TextSpan(children: spans);
  }

  @override
  Widget build(BuildContext context) {
    final line = this.line;
    if (line == null) {
      return ColoredBox(
        color: look.background,
        child: CustomPaint(
          painter: _HatchPainter(look.fill(null)!),
          child: SizedBox(
            height: look.lineHeight(MediaQuery.textScalerOf(context)),
          ),
        ),
      );
    }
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

    final sign = SizedBox(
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
    );

    var fill = look.fill(line.type) ?? Colors.transparent;
    // A line that is added or deleted as a whole is tinted like changed words.
    if (line.whole) fill = Color.alphaBlend(look.wordFill(line.type)!, fill);

    return ColoredBox(
      color: fill,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Who copies code wants the code alone.
          UnselectableWords(
            child: Row(
              children: [
                if (inline || !modified) number(line.oldNumber),
                if (inline || modified) number(line.newNumber),
                sign,
              ],
            ),
          ),
          Expanded(
            child: ClipRect(
              child: ListenableBuilder(
                listenable: across,
                builder: (context, code) => Transform.translate(
                  offset: Offset(
                    across.hasClients ? -across.position.pixels : 0,
                    0,
                  ),
                  child: code,
                ),
                child: Text.rich(
                  _code(line),
                  style: look.code,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                ),
              ),
            ),
          ),
          SizedBox(width: data.spacingSm),
        ],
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
                  data.spacingSm + 2,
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

  @override
  Widget build(BuildContext context) {
    final data = look.data;
    final slash = file.path.lastIndexOf('/');
    final name = file.path.substring(slash + 1);
    final folder = slash > 0 ? file.path.substring(0, slash) : null;
    final counts = look.file.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        selected: active,
        child: AnimatedContainer(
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
                  _StatusMark(look: look, status: file.status),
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
                  if (file.additions > 0 || file.deletions == 0) ...[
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
                    start: _StatusMark.size + data.spacingXs + 2,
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

/// The files above the code, which scroll sideways where they do not fit.
class _Tabs extends StatelessWidget {
  final _Look look;
  final List<RefractionDiffFile> files;
  final int activeIndex;
  final ValueChanged<int> onSelect;

  const _Tabs({
    required this.look,
    required this.files,
    required this.activeIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: look.sidebarBackground,
      border: Border(bottom: look.divider),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (index, file) in files.indexed)
            _Tab(
              look: look,
              file: file,
              active: index == activeIndex,
              onPressed: () => onSelect(index),
            ),
        ],
      ),
    ),
  );
}

class _Tab extends StatelessWidget {
  final _Look look;
  final RefractionDiffFile file;
  final bool active;
  final VoidCallback onPressed;

  const _Tab({
    required this.look,
    required this.file,
    required this.active,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final data = look.data;
    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        selected: active,
        child: AnimatedContainer(
          duration: motionOf(context),
          curve: data.motionCurve,
          constraints: BoxConstraints(minHeight: look.style.tabHeight ?? 36),
          padding: EdgeInsets.symmetric(horizontal: data.spacingMd),
          decoration: BoxDecoration(
            color: active
                ? look.background
                : hovered
                ? look.hoverBackground
                : look.hoverBackground.withValues(alpha: 0),
            border: BorderDirectional(end: look.divider),
          ),
          foregroundDecoration: BoxDecoration(
            border: focused
                ? Border.all(color: look.ring, width: data.focusRingWidth)
                : active
                ? Border(bottom: BorderSide(color: look.indicator, width: 2))
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: data.spacingXs + 2,
            children: [
              _StatusMark(look: look, status: file.status),
              Text(
                file.path.split('/').last,
                style: active || hovered
                    ? look.file.copyWith(color: look.foreground)
                    : look.file,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What changed in all files, below the code.
class _StatusBar extends StatelessWidget {
  final _Look look;
  final List<RefractionDiffFile> files;
  final String? path;
  final String? title;
  final String? status;

  const _StatusBar({
    required this.look,
    required this.files,
    required this.path,
    required this.title,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final data = look.data;
    final style = look.file.copyWith(
      color: look.style.statusBarForeground ?? data.colors.mutedForeground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final added = files.fold(0, (sum, file) => sum + file.additions);
    final deleted = files.fold(0, (sum, file) => sum + file.deletions);
    Widget text(String text) =>
        Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);

    final before = [?title];
    final after = [
      '+$added -$deleted',
      ?status,
      '${files.length} ${files.length == 1 ? 'file' : 'files'}',
    ];
    final scaler = MediaQuery.textScalerOf(context);
    // What all but the path needs, and the room between them all.
    final held = [...before, ...after].fold(
      data.spacingMd * (before.length + after.length),
      (width, words) => width + _Look._widthOf(words, style, scaler).ceil(),
    );

    return Container(
      constraints: BoxConstraints(minHeight: look.style.statusBarHeight ?? 28),
      alignment: AlignmentDirectional.centerStart,
      padding: EdgeInsets.symmetric(horizontal: data.spacingMd),
      decoration: BoxDecoration(
        color: look.style.statusBarBackground ?? data.colors.sidebarBackground,
        border: Border(top: look.divider),
      ),
      child: LayoutBuilder(
        // The path alone is cut short. Where even the rest does not fit, the
        // bar is cut off at its end.
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          child: SizedBox(
            width: math.max(constraints.maxWidth, held),
            child: SelectableWords(
              child: Row(
                spacing: data.spacingMd,
                children: [
                  for (final words in before) text(words),
                  Expanded(child: text(path ?? '')),
                  for (final words in after) text(words),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The status of a file as a small drawing that a screen reader reads out.
class _StatusMark extends StatelessWidget {
  final _Look look;
  final RefractionDiffFileStatus status;

  const _StatusMark({required this.look, required this.status});

  static const double size = 14;

  @override
  Widget build(BuildContext context) => Semantics(
    label: switch (status) {
      RefractionDiffFileStatus.added => 'Added',
      RefractionDiffFileStatus.modified => 'Modified',
      RefractionDiffFileStatus.deleted => 'Deleted',
      RefractionDiffFileStatus.renamed => 'Renamed',
    },
    child: CustomPaint(
      size: const Size.square(size),
      painter: _StatusPainter(status, look.status(status)),
    ),
  );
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

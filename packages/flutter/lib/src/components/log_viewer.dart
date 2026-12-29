import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/selectable_words.dart';
import '../internal/announce.dart';
import '../internal/code_text.dart';
import '../internal/focus_ring.dart';
import '../internal/keyboard_scroll_region.dart';
import '../internal/pressable.dart';
import '../internal/said_region.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_colors.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'icon_button.dart';
import '../internal/line_icons.dart';

/// How grave an entry is.
enum RefractionLogLevel { debug, info, warning, error }

/// One entry of a log, for a [RefractionLogViewer].
class RefractionLogEntry {
  /// Tells entries apart. Give each one if entries are ever taken away at the
  /// start, so that what an [RefractionLogViewer.itemBuilder] keeps stays with
  /// its entry.
  final String? id;

  final RefractionLogLevel level;
  final String message;

  /// When it was written.
  final DateTime timestamp;

  /// What else is known about it. It stands below the message.
  final Map<String, dynamic>? data;

  const RefractionLogEntry({
    this.id,
    required this.level,
    required this.message,
    required this.timestamp,
    this.data,
  });
}

/// The look of a [RefractionLogViewer]. What a field leaves out comes from the
/// theme's tokens.
///
/// ```dart
/// RefractionLogViewer(
///   logs: logs,
///   style: const RefractionLogViewerStyle(
///     levelColors: {RefractionLogLevel.info: Color(0xFF7C3AED)},
///   ),
/// )
/// ```
class RefractionLogViewerStyle
    extends RefractionComponentStyle<RefractionLogViewerStyle> {
  /// The fill.
  final Color? background;

  /// The outline, and the line below the toolbar.
  final Color? borderColor;

  /// The width of both.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadow. There is none by default.
  final List<BoxShadow>? shadow;

  /// The room around the entries. It scrolls with them.
  final EdgeInsetsGeometry? padding;

  /// The room between two entries.
  final double? rowSpacing;

  /// Every entry, on top of the theme's caption in its font for code.
  final TextStyle? textStyle;

  /// The time of an entry, on top of [textStyle].
  final TextStyle? timeStyle;

  /// The level of an entry, on top of [textStyle] in the level's color.
  final TextStyle? levelStyle;

  /// The data of an entry, on top of [textStyle].
  final TextStyle? dataStyle;

  /// The colors of the levels, as words on [background]. The dots of the
  /// filters have them too.
  final Map<RefractionLogLevel, Color> levelColors;

  /// The words shown when there is nothing to list.
  final TextStyle? emptyStyle;

  /// The room around the filters and the copy button.
  final EdgeInsetsGeometry? toolbarPadding;

  /// A filter that is on. One that is off has no fill.
  final Color? filterBackground;

  /// The outline of every filter.
  final Color? filterBorderColor;

  /// The corners of a filter.
  final BorderRadius? filterBorderRadius;

  /// The height of a filter. It grows with larger text.
  final double? filterHeight;

  /// The words of a filter that is on.
  final TextStyle? filterStyle;

  /// The words of a filter that is off, on top of [filterStyle].
  final TextStyle? filterOffStyle;

  /// The ring around a filter that has the keyboard's focus.
  final Color? focusRingColor;

  /// The button that copies the entries.
  final RefractionIconButtonStyle? copyButtonStyle;

  /// That button once the entries are copied.
  final Color? copiedColor;

  /// Creates a style. Everything is optional.
  const RefractionLogViewerStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.rowSpacing,
    this.textStyle,
    this.timeStyle,
    this.levelStyle,
    this.dataStyle,
    this.levelColors = const {},
    this.emptyStyle,
    this.toolbarPadding,
    this.filterBackground,
    this.filterBorderColor,
    this.filterBorderRadius,
    this.filterHeight,
    this.filterStyle,
    this.filterOffStyle,
    this.focusRingColor,
    this.copyButtonStyle,
    this.copiedColor,
  });

  @override
  RefractionLogViewerStyle merge(RefractionLogViewerStyle? other) {
    if (other == null) return this;
    return RefractionLogViewerStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      rowSpacing: rowSpacing ?? other.rowSpacing,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      timeStyle: other.timeStyle?.merge(timeStyle) ?? timeStyle,
      levelStyle: other.levelStyle?.merge(levelStyle) ?? levelStyle,
      dataStyle: other.dataStyle?.merge(dataStyle) ?? dataStyle,
      levelColors: {...other.levelColors, ...levelColors},
      emptyStyle: other.emptyStyle?.merge(emptyStyle) ?? emptyStyle,
      toolbarPadding: toolbarPadding ?? other.toolbarPadding,
      filterBackground: filterBackground ?? other.filterBackground,
      filterBorderColor: filterBorderColor ?? other.filterBorderColor,
      filterBorderRadius: filterBorderRadius ?? other.filterBorderRadius,
      filterHeight: filterHeight ?? other.filterHeight,
      filterStyle: other.filterStyle?.merge(filterStyle) ?? filterStyle,
      filterOffStyle:
          other.filterOffStyle?.merge(filterOffStyle) ?? filterOffStyle,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      copyButtonStyle:
          copyButtonStyle?.merge(other.copyButtonStyle) ??
          other.copyButtonStyle,
      copiedColor: copiedColor ?? other.copiedColor,
    );
  }
}

@Deprecated('Use RefractionLogViewerStyle')
typedef RefractionLoggerStyle = RefractionLogViewerStyle;

@Deprecated('Use RefractionLogViewer')
typedef RefractionLogger = RefractionLogViewer;

/// The entries of a log, for the people who look after an app.
///
/// Each has its time, its level, its message and whatever else is known about
/// it. The buttons above show or hide a level, and copy what is shown. Like a
/// terminal the entries run from left to right on every page.
///
/// ```dart
/// RefractionLogViewer(
///   logs: [
///     RefractionLogEntry(
///       level: RefractionLogLevel.warning,
///       message: 'The server was slow to answer',
///       timestamp: DateTime.now(),
///       data: {'ms': 1204},
///     ),
///   ],
/// )
/// ```
class RefractionLogViewer extends StatefulWidget {
  /// The entries, in the order they are shown.
  final List<RefractionLogEntry> logs;

  /// Whether a person can choose which levels are shown.
  final bool showFilters;

  /// Whether a button copies the entries that are shown.
  final bool showCopy;

  /// The height. 320 without it.
  final double? height;

  /// Draws an entry yourself. The filters and the copy button work as before.
  final Widget Function(BuildContext context, RefractionLogEntry entry)?
  itemBuilder;

  /// What a screen reader calls the entries, said when it takes the focus to be
  /// scrolled with the arrow keys. "Log" by default.
  final String semanticLabel;

  /// The look of this viewer. It comes before the theme's
  /// [RefractionLogViewerStyle].
  final RefractionLogViewerStyle? style;

  const RefractionLogViewer({
    super.key,
    required this.logs,
    this.showFilters = true,
    this.showCopy = true,
    this.height,
    this.itemBuilder,
    this.semanticLabel = 'Log',
    this.style,
  });

  @override
  State<RefractionLogViewer> createState() => _RefractionLogViewerState();
}

class _RefractionLogViewerState extends State<RefractionLogViewer> {
  final Set<RefractionLogLevel> _shownLevels = {...RefractionLogLevel.values};

  final ScrollController _scrollController = ScrollController();

  Timer? _reset;

  bool get _copied => _reset?.isActive ?? false;

  @override
  void dispose() {
    _reset?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleFilter(RefractionLogLevel level) {
    setState(() {
      if (!_shownLevels.remove(level)) _shownLevels.add(level);
    });
  }

  Future<void> _copy(List<RefractionLogEntry> logs) async {
    final text = StringBuffer();
    for (final log in logs) {
      text.writeln('${_time(log)} [${_name(log.level)}] ${log.message}');
      if (log.data != null) text.writeln('  Data: ${_data(log.data!)}');
    }
    try {
      await Clipboard.setData(ClipboardData(text: text.toString()));
    } on PlatformException catch (error, stack) {
      // Refused by the browser: nothing was copied, so nothing says it was.
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'refraction_ui',
          context: ErrorDescription('while copying a log'),
        ),
      );
      return;
    }
    if (!mounted) return;
    announce(context, _copiedWords);
    _reset?.cancel();
    setState(() {
      _reset = Timer(const Duration(seconds: 2), () => setState(() {}));
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final logs = [
      for (final log in widget.logs)
        if (_shownLevels.contains(log.level)) log,
    ];

    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusMd);
    final line = BorderSide(
      color: style?.borderColor ?? colors.border,
      width: style?.borderWidth ?? data.lineWidth,
    );

    return Container(
      height: widget.height ?? _height,
      decoration: BoxDecoration(
        color: style?.background ?? colors.card,
        borderRadius: radius,
        border: Border.fromBorderSide(line),
        boxShadow: style?.shadow,
      ),
      child: ClipRRect(
        // Inside the outline, so that entries scroll away under its edge.
        borderRadius: radius - BorderRadius.circular(line.width),
        // The filters come before the copy button, also where they wrap.
        child: FocusTraversalGroup(
          policy: WidgetOrderTraversalPolicy(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showFilters || widget.showCopy)
                _toolbar(context, style, line, logs),
              Expanded(
                child: logs.isEmpty
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(data.spacingLg),
                          child: Text(
                            'No logs to display',
                            textAlign: TextAlign.center,
                            style: data.resolvedTypography.body
                                .copyWith(color: colors.mutedForeground)
                                .merge(style?.emptyStyle),
                          ),
                        ),
                      )
                    : SelectableWords(child: _list(context, style, logs)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const double _height = 320;

  Widget _toolbar(
    BuildContext context,
    RefractionLogViewerStyle? style,
    BorderSide line,
    List<RefractionLogEntry> logs,
  ) {
    final data = RefractionTheme.of(context).data;
    return Container(
      padding:
          style?.toolbarPadding ??
          EdgeInsets.symmetric(
            horizontal: data.spacingMd,
            vertical: data.spacingSm,
          ),
      decoration: BoxDecoration(border: Border(bottom: line)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: data.spacingSm,
        children: [
          Expanded(
            child: Wrap(
              spacing: data.spacingSm,
              runSpacing: data.spacingSm,
              children: [
                if (widget.showFilters)
                  for (final level in RefractionLogLevel.values)
                    _LevelFilter(
                      level: level,
                      shown: _shownLevels.contains(level),
                      onPressed: () => _toggleFilter(level),
                      style: style,
                    ),
              ],
            ),
          ),
          if (widget.showCopy)
            SaidRegion(
              said: _copied ? _copiedWords : '',
              child: _copyButton(context, style, logs),
            ),
        ],
      ),
    );
  }

  Widget _copyButton(
    BuildContext context,
    RefractionLogViewerStyle? style,
    List<RefractionLogEntry> logs,
  ) {
    final colors = RefractionTheme.of(context).data.colors;
    final quiet = RefractionIconButtonStyle(
      button: RefractionButtonStyle(
        foreground: colors.mutedForeground,
        hoverForeground: colors.accentForeground,
      ),
    );
    final own = style?.copyButtonStyle?.merge(quiet) ?? quiet;
    final copied = style?.copiedColor ?? colors.successText;
    return RefractionIconButton(
      icon: RefractionIcon(
        _copied ? RefractionIcons.check : RefractionIcons.copy,
      ),
      label: 'Copy logs',
      showTooltip: false,
      size: RefractionIconButtonSize.sm,
      // As tall as the filters beside it.
      minTapTarget: 0,
      onPressed: logs.isEmpty ? null : () => _copy(logs),
      style: _copied
          ? RefractionIconButtonStyle(
              button: RefractionButtonStyle(
                foreground: copied,
                hoverForeground: copied,
                // The pointer is still over it; its fill would dull the color.
                hoverBackground: Colors.transparent,
              ),
            ).merge(own)
          : own,
    );
  }

  Widget _list(
    BuildContext context,
    RefractionLogViewerStyle? style,
    List<RefractionLogEntry> logs,
  ) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final text = codeText(
      data,
      data.resolvedTypography.caption,
    ).copyWith(color: colors.foreground).merge(style?.textStyle);
    final time = text
        .copyWith(color: colors.mutedForeground)
        .merge(style?.timeStyle);
    final level = text
        .copyWith(fontWeight: FontWeight.w600)
        .merge(style?.levelStyle);
    final look = _EntryLook(
      text: text,
      time: time,
      levels: {
        for (final value in RefractionLogLevel.values)
          value: level.copyWith(color: _levelColor(value, colors, style)),
      },
      data: text
          .copyWith(color: colors.mutedForeground)
          .merge(style?.dataStyle),
      timeWidth: _widest(context, ['[00:00:00]'], time),
      levelWidth: _widest(context, RefractionLogLevel.values.map(_name), level),
    );
    final padding = style?.padding ?? EdgeInsets.all(data.spacingMd);

    // By id, and by which one it is where two entries share an id: a key that
    // stood for two rows would break the list.
    final seen = <String, int>{};
    final keys = [
      for (final log in logs)
        if (log.id case final id?)
          ValueKey((id, seen.update(id, (n) => n + 1, ifAbsent: () => 0)))
        else
          null,
    ];
    final places = <Key, int>{
      for (final (index, key) in keys.indexed) ?key: index,
    };

    return KeyboardScrollRegion(
      vertical: _scrollController,
      semanticLabel: widget.semanticLabel,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ListView.builder(
          controller: _scrollController,
          padding: padding,
          itemCount: logs.length,
          // What a row keeps stays with its entry when others are hidden.
          findChildIndexCallback: (key) => places[key],
          itemBuilder: (context, index) {
            final log = logs[index];
            return Padding(
              key: keys[index],
              padding: EdgeInsets.only(
                top: index == 0 ? 0 : style?.rowSpacing ?? data.spacingXs,
              ),
              child: SelectableLine(
                child: Semantics(
                  container: true,
                  child:
                      widget.itemBuilder?.call(context, log) ??
                      _Entry(log: log, look: look),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// The width of the widest of [texts], as large as a person has scaled them,
  /// so that the columns of the entries line up.
  static double _widest(
    BuildContext context,
    Iterable<String> texts,
    TextStyle style,
  ) {
    var widest = 0.0;
    for (final text in texts) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    return widest.ceilToDouble();
  }
}

/// What is said once the entries are copied.
const _copiedWords = 'Logs copied to clipboard';

String _name(RefractionLogLevel level) => level.name.toUpperCase();

/// Data on one line, as `{user: 12, tags: [a, b]}`, with times in ISO 8601 and
/// whole numbers without a fraction, as they are written everywhere else.
String _data(Object? value, [Set<Object> around = const {}]) {
  if (value is DateTime) {
    return DateTime.fromMillisecondsSinceEpoch(
      value.millisecondsSinceEpoch,
      isUtc: true,
    ).toIso8601String();
  }
  if (value is double && value.isFinite && value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  if (value is! Map && value is! List) return '$value';
  if (around.contains(value)) return '…';
  final inside = {...around, value!};
  return value is Map
      ? '{${[for (final entry in value.entries) '${entry.key}: ${_data(entry.value, inside)}'].join(', ')}}'
      : '[${[for (final item in value as List) _data(item, inside)].join(', ')}]';
}

String _time(RefractionLogEntry log) {
  String two(int number) => number.toString().padLeft(2, '0');
  final time = log.timestamp.toLocal();
  return '[${two(time.hour)}:${two(time.minute)}:${two(time.second)}]';
}

Color _levelColor(
  RefractionLogLevel level,
  RefractionColors colors,
  RefractionLogViewerStyle? style,
) =>
    style?.levelColors[level] ??
    switch (level) {
      RefractionLogLevel.debug => colors.mutedForeground,
      RefractionLogLevel.info => colors.infoText,
      RefractionLogLevel.warning => colors.warningText,
      RefractionLogLevel.error => colors.destructiveText,
    };

/// A button that shows or hides the entries of one level.
class _LevelFilter extends StatelessWidget {
  final RefractionLogLevel level;
  final bool shown;
  final VoidCallback onPressed;
  final RefractionLogViewerStyle? style;

  const _LevelFilter({
    required this.level,
    required this.shown,
    required this.onPressed,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final radius =
        style?.filterBorderRadius ?? BorderRadius.circular(data.radiusSm);
    final on = data.resolvedTypography.caption
        .copyWith(color: colors.accentForeground, fontWeight: FontWeight.w500)
        .merge(style?.filterStyle);
    final off = on
        .copyWith(color: colors.mutedForeground)
        .merge(style?.filterOffStyle);
    final fill = style?.filterBackground ?? colors.accent;
    final color = _levelColor(level, colors, style);

    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        toggled: shown,
        child: AnimatedContainer(
          duration: motionOf(context),
          curve: data.motionCurve,
          constraints: BoxConstraints(
            minHeight: style?.filterHeight ?? data.controlHeightSm,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: data.spacingSm + 2,
            vertical: data.spacingXs,
          ),
          decoration: BoxDecoration(
            color: shown
                ? fill
                : fill.withValues(alpha: hovered ? fill.a / 2 : 0),
            borderRadius: radius,
            border: Border.all(
              color: style?.filterBorderColor ?? colors.border,
              width: style?.borderWidth ?? data.lineWidth,
            ),
          ),
          foregroundDecoration: focusRing(
            shown: focused,
            color: style?.focusRingColor ?? colors.ring,
            width: data.focusRingWidth,
            borderRadius: radius,
            // Flush against the button, as an outline of the web is.
            gap: 0,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              // Filled or hollow: on and off are told apart without color too.
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: shown ? color : null,
                  border: Border.all(color: color, width: _dotEdge(context)),
                ),
              ),
              Text(switch (level) {
                RefractionLogLevel.debug => 'Debug',
                RefractionLogLevel.info => 'Info',
                RefractionLogLevel.warning => 'Warn',
                RefractionLogLevel.error => 'Error',
              }, style: shown ? on : off),
            ],
          ),
        ),
      ),
    );
  }
}

/// A line of 1.5, in whole pixels of the screen, as a browser draws it.
double _dotEdge(BuildContext context) {
  final ratio = MediaQuery.devicePixelRatioOf(context);
  return (1.5 * ratio).floor() / ratio;
}

/// The text styles and column widths that all entries share.
class _EntryLook {
  final TextStyle text;
  final TextStyle time;
  final Map<RefractionLogLevel, TextStyle> levels;
  final TextStyle data;
  final double timeWidth;
  final double levelWidth;

  const _EntryLook({
    required this.text,
    required this.time,
    required this.levels,
    required this.data,
    required this.timeWidth,
    required this.levelWidth,
  });
}

class _Entry extends StatelessWidget {
  final RefractionLogEntry log;
  final _EntryLook look;

  const _Entry({required this.log, required this.look});

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final gap = data.spacingSm;
    // As the web's container query: below 29 letters' heights of the entries.
    final narrowest =
        29 * MediaQuery.textScalerOf(context).scale(look.text.fontSize!);

    final origin = [
      SizedBox(
        width: look.timeWidth,
        child: Text(_time(log), style: look.time, softWrap: false),
      ),
      SizedBox(
        width: look.levelWidth,
        child: Text(
          _name(log.level),
          style: look.levels[log.level],
          softWrap: false,
        ),
      ),
    ];
    final message = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(log.message, style: look.text),
        if (log.data != null) Text(_data(log.data!), style: look.data),
      ],
    );

    return LayoutBuilder(
      // On a phone, or with large text, a message goes below its time and
      // level.
      builder: (context, constraints) => constraints.maxWidth >= narrowest
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [
                ...origin,
                Expanded(child: message),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(spacing: gap, children: origin),
                message,
              ],
            ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/code_text.dart';
import '../internal/editor_parts.dart';
import '../internal/field_frame.dart';
import '../internal/field_text.dart';
import '../internal/inner_corners.dart';
import '../internal/markdown_marks.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import 'keycap.dart';
import '../internal/line_icons.dart';
import 'input.dart';

/// The look of a [RefractionRichEditor]. What a field leaves out comes from the
/// theme's tokens.
///
/// The buttons of its toolbar are [RefractionButton]s and follow the theme's
/// [RefractionButtonStyle].
class RefractionRichEditorStyle
    extends RefractionComponentStyle<RefractionRichEditorStyle> {
  /// The fill.
  final Color? background;

  /// The fill while the text can only be read.
  final Color? readOnlyBackground;

  /// The text.
  final Color? foreground;

  /// The placeholder.
  final Color? placeholderColor;

  /// The fill of code in the text. Defaults to a faint share of the theme's
  /// foreground.
  final Color? codeBackground;

  /// The outline.
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor], and without it to
  /// a darker one than at rest.
  final Color? hoverBorderColor;

  /// The width of the outline and of the lines inside.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The ring while the text has the focus.
  final Color? focusRingColor;

  /// The shadows.
  final List<BoxShadow>? shadow;

  /// The room around the text.
  final EdgeInsetsGeometry? padding;

  /// The least height of the text, with its room.
  final double? height;

  /// The text, on top of the theme's. Its color is [foreground].
  final TextStyle? textStyle;

  /// The fill of the toolbar. Defaults to that of the editor.
  final Color? toolbarBackground;

  /// The lines between the toolbar, the text and the count, and those between
  /// groups of buttons.
  final Color? dividerColor;

  /// The icon buttons of the toolbar. Defaults to [foreground], and without it
  /// to the theme's muted text.
  final Color? actionForeground;

  /// Those buttons under the pointer. Defaults to [actionForeground].
  final Color? actionHoverForeground;

  /// Their fill under the pointer.
  final Color? actionHoverBackground;

  /// The button of a format that the text at the caret has.
  final Color? actionActiveForeground;

  /// Its fill.
  final Color? actionActiveBackground;

  /// The corners of the buttons.
  final BorderRadius? actionBorderRadius;

  /// The count of characters and words, on top of the theme's caption.
  final TextStyle? countStyle;

  /// The old name of [actionForeground].
  @Deprecated('Use actionForeground')
  Color? get iconColor => actionForeground;

  /// Creates a style. Everything is optional.
  const RefractionRichEditorStyle({
    this.background,
    this.readOnlyBackground,
    this.foreground,
    this.placeholderColor,
    this.codeBackground,
    this.borderColor,
    this.hoverBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.focusRingColor,
    this.shadow,
    this.padding,
    this.height,
    this.textStyle,
    this.toolbarBackground,
    this.dividerColor,
    Color? actionForeground,
    this.actionHoverForeground,
    this.actionHoverBackground,
    this.actionActiveForeground,
    this.actionActiveBackground,
    this.actionBorderRadius,
    this.countStyle,
    @Deprecated('Use actionForeground') Color? iconColor,
  }) : actionForeground = actionForeground ?? iconColor;

  @override
  RefractionRichEditorStyle merge(RefractionRichEditorStyle? other) {
    if (other == null) return this;
    return RefractionRichEditorStyle(
      background: background ?? other.background,
      readOnlyBackground: readOnlyBackground ?? other.readOnlyBackground,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      codeBackground: codeBackground ?? other.codeBackground,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      height: height ?? other.height,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      toolbarBackground: toolbarBackground ?? other.toolbarBackground,
      dividerColor: dividerColor ?? other.dividerColor,
      actionForeground: actionForeground ?? other.actionForeground,
      actionHoverForeground:
          actionHoverForeground ??
          actionForeground ??
          other.actionHoverForeground,
      actionHoverBackground:
          actionHoverBackground ?? other.actionHoverBackground,
      actionActiveForeground:
          actionActiveForeground ?? other.actionActiveForeground,
      actionActiveBackground:
          actionActiveBackground ?? other.actionActiveBackground,
      actionBorderRadius: actionBorderRadius ?? other.actionBorderRadius,
      countStyle: other.countStyle?.merge(countStyle) ?? countStyle,
    );
  }
}

/// A text with formats, written in Markdown: bold and other marks, links, a
/// heading, a quote and lists, from a toolbar or the keys.
///
/// A button puts its format on what is selected, or takes it away again, and is
/// on while the text at the caret has it. Ctrl+B, or Command+B on an Apple
/// keyboard, makes the text bold, and I italic.
///
/// It is built over [TextField] and drawn from the theme's tokens, or from a
/// [RefractionRichEditorStyle].
class RefractionRichEditor extends StatefulWidget {
  /// Holds the text, when you keep it yourself.
  final TextEditingController? controller;

  /// The text it starts with, when it keeps the text itself.
  final String? initialValue;

  /// Shown while there is no text.
  final String? placeholder;

  /// Called with the whole text when a person changes it.
  final ValueChanged<String>? onChanged;

  /// The text can be read and copied, not changed. There is no toolbar.
  final bool readOnly;

  /// The most characters it takes.
  final int? maxLength;

  /// The row of formatting buttons.
  final bool showToolbar;

  /// Characters and words, below the text.
  final bool showCount;

  /// The least number of lines. Without it the text is at least 128 high, or
  /// what the `height` of the style says.
  final int? minLines;

  /// The most lines it grows to. More of them scroll.
  final int? maxLines;

  /// What a screen reader calls the text.
  final String semanticLabel;

  /// The look of this one editor, before the theme's own rich editor style.
  final RefractionRichEditorStyle? style;

  /// Creates a [RefractionRichEditor].
  const RefractionRichEditor({
    super.key,
    this.controller,
    this.initialValue,
    this.placeholder = 'Start typing...',
    this.onChanged,
    this.readOnly = false,
    this.maxLength,
    this.showToolbar = true,
    this.showCount = false,
    this.minLines,
    this.maxLines,
    this.semanticLabel = 'Rich text',
    this.style,
  }) : assert(
         controller == null || initialValue == null,
         'A controller has the text already.',
       );

  @override
  State<RefractionRichEditor> createState() => _RefractionRichEditorState();
}

class _RefractionRichEditorState extends State<RefractionRichEditor> {
  /// The groups of the toolbar that format: an icon, its name and its mark.
  static const List<List<(RefractionIconShape, String, MarkdownMark)>>
  _formats = [
    [
      (RefractionIcons.bold, 'Bold', MarkdownMark.bold),
      (RefractionIcons.italic, 'Italic', MarkdownMark.italic),
      (
        RefractionIcons.strikethrough,
        'Strikethrough',
        MarkdownMark.strikethrough,
      ),
      (RefractionIcons.code, 'Code', MarkdownMark.code),
      (RefractionIcons.link, 'Link', MarkdownMark.link),
    ],
    [
      (RefractionIcons.heading, 'Heading', MarkdownMark.heading),
      (RefractionIcons.blockquote, 'Quote', MarkdownMark.quote),
      (RefractionIcons.bulletList, 'Bullet List', MarkdownMark.bulletList),
      (RefractionIcons.orderedList, 'Numbered List', MarkdownMark.numberedList),
    ],
  ];

  /// The keys that the tooltips name, as the web writes them on every system.
  static const Map<MarkdownMark, String> _keys = {
    MarkdownMark.bold: 'Ctrl+B',
    MarkdownMark.italic: 'Ctrl+I',
  };

  static const double _height = 128;

  final _focusNode = FocusNode();
  final _history = UndoHistoryController();
  bool _focused = false;

  /// No format is on before the text has had the focus.
  bool _visited = false;

  /// The address of a link while it is typed.
  final _address = TextEditingController();
  final _addressFocus = FocusNode();
  TextSelection? _linking;
  bool _refused = false;

  /// The editor's own controller, while it is given none.
  TextEditingController? _own;

  TextEditingController get _controller => widget.controller ?? _own!;

  /// What the field shows: the same value, drawn with its formats.
  final _shown = _FormattedController();

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      final text = widget.initialValue ?? '';
      // With a caret from the start, a button pressed first can be undone.
      _own = TextEditingController.fromValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      );
    }
    _focusNode.addListener(_handleFocus);
    _shown.value = _controller.value;
    _shown.addListener(_fromShown);
    _controller.addListener(_toShown);
  }

  // A value that is the same tells nobody, so the two do not go round.
  void _fromShown() => _controller.value = _shown.value;

  void _toShown() => _shown.value = _controller.value;

  @override
  void didUpdateWidget(RefractionRichEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    (oldWidget.controller ?? _own)?.removeListener(_toShown);
    if (widget.controller == null) {
      // The text stays when its controller is taken away.
      _own ??= TextEditingController.fromValue(oldWidget.controller!.value);
    } else {
      _own?.dispose();
      _own = null;
    }
    _controller.addListener(_toShown);
    _toShown();
  }

  @override
  void dispose() {
    _controller.removeListener(_toShown);
    _shown.dispose();
    _own?.dispose();
    _focusNode.dispose();
    _history.dispose();
    _address.dispose();
    _addressFocus.dispose();
    super.dispose();
  }

  void _handleFocus() => setState(() {
    _focused = _focusNode.hasFocus;
    if (_focused) _visited = true;
  });

  /// Gives the text [mark], or takes it away.
  void _toggle(MarkdownMark mark) {
    final value = toggleMarkdownMark(_controller.value, mark);
    _focusNode.requestFocus();
    _set(value);
  }

  void _set(TextEditingValue value) {
    final most = widget.maxLength;
    final length = markdownPlainText(value.text).length;
    if (most != null &&
        length > most &&
        length > markdownPlainText(_controller.text).length) {
      return;
    }
    _controller.value = value;
    widget.onChanged?.call(value.text);
  }

  static final _links = RegExp(r'\[([^\]\n]*)\]\(([^)\n]*)\)');

  /// The link the caret or all that is selected lies in.
  RegExpMatch? _linkAt(TextSelection selection) => _links
      .allMatches(_controller.text)
      .where((it) => it.start <= selection.start && selection.end <= it.end)
      .firstOrNull;

  /// Opens the row for the address, or closes it.
  void _link() {
    if (_linking != null) return _closeLink();
    final text = _controller.text;
    final selection = _controller.selection.isValid
        ? _controller.selection
        : TextSelection.collapsed(offset: text.length);
    _address.text = _linkAt(selection)?.group(2) ?? '';
    setState(() {
      _linking = selection;
      _refused = false;
    });
    // The field is there from the next frame on.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _addressFocus.requestFocus();
    });
  }

  void _closeLink() {
    setState(() => _linking = null);
    _focusNode.requestFocus();
  }

  /// What was typed as an address, or null for one that would run a script or
  /// open a file.
  static String? _addressOf(String typed) {
    final address = typed.trim();
    final kept = RegExp(
      r'^(https?://|mailto:|tel:|[/#?.])',
      caseSensitive: false,
    );
    if (address.isEmpty || kept.hasMatch(address)) return address;
    // `example.com:8080` is a host with its port, and no scheme.
    if (RegExp(
      r'^[a-z][a-z\d+.-]*:(?!\d)',
      caseSensitive: false,
    ).hasMatch(address)) {
      return null;
    }
    return RegExp(r'^[^\s/@]+@[^\s/@]+$').hasMatch(address)
        ? 'mailto:$address'
        : 'https://$address';
  }

  void _applyLink() {
    final address = _addressOf(_address.text);
    if (address == null) return setState(() => _refused = true);
    _writeLink(address);
  }

  /// Links what was selected to [address]; an empty one takes the link away.
  void _writeLink(String address) {
    final selection = _linking!;
    final text = _controller.text;
    final old = _linkAt(selection);
    final (from, to) = old == null
        ? (selection.start, selection.end)
        : (old.start, old.end);
    var words = old?.group(1) ?? text.substring(from, to);
    if (words.isEmpty) words = address;
    final written = address.isEmpty ? words : '[$words]($address)';
    _closeLink();
    if (old == null && address.isEmpty) return;
    _set(
      TextEditingValue(
        text: text.replaceRange(from, to, written),
        selection: TextSelection.collapsed(offset: from + written.length),
      ),
    );
  }

  Widget _linkRow(RefractionThemeData data) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.enter): _applyLink,
      const SingleActivator(LogicalKeyboardKey.escape): _closeLink,
    },
    child: Padding(
      padding: EdgeInsets.all(data.spacingSm),
      child: Wrap(
        spacing: data.spacingSm,
        runSpacing: data.spacingSm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 240,
            child: Semantics(
              label: 'Link address',
              child: RefractionInput(
                controller: _address,
                focusNode: _addressFocus,
                size: RefractionInputSize.sm,
                placeholder: 'https://',
                keyboardType: TextInputType.url,
                autocorrect: false,
                validationState: _refused
                    ? RefractionInputValidationState.invalid
                    : null,
                onChanged: (_) {
                  if (_refused) setState(() => _refused = false);
                },
                onSubmitted: (_) => _applyLink(),
              ),
            ),
          ),
          RefractionButton(
            variant: RefractionButtonVariant.secondary,
            size: RefractionButtonSize.sm,
            onPressed: _applyLink,
            child: const Text('Apply'),
          ),
          if (_linkAt(_linking!) != null)
            RefractionButton(
              variant: RefractionButtonVariant.ghost,
              size: RefractionButtonSize.sm,
              onPressed: () => _writeLink(''),
              child: const Text('Remove'),
            ),
        ],
      ),
    ),
  );

  void _travel(VoidCallback inHistory) {
    _focusNode.requestFocus();
    inHistory();
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final width = style?.borderWidth ?? data.lineWidth;
    final divider = style?.dividerColor ?? colors.border;
    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusSm);
    final padding =
        style?.padding ??
        EdgeInsets.symmetric(horizontal: data.spacingMd, vertical: 10);
    final text = fieldText(
      data.resolvedTypography.body
          .copyWith(height: 1.625)
          .merge(style?.textStyle),
    ).copyWith(color: style?.foreground ?? colors.foreground);
    final readOnly = widget.readOnly;
    _shown.look(data, style?.codeBackground);

    return FieldFrame(
      focused: _focused,
      disabled: false,
      readOnly: readOnly,
      onTap: _focusNode.requestFocus,
      background: readOnly
          ? style?.readOnlyBackground ?? colors.surfaceSubtle
          : style?.background,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      focusRingColor: style?.focusRingColor,
      borderWidth: width,
      borderRadius: radius,
      shadow: style?.shadow ?? fieldShadow(data, readOnly: readOnly),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showToolbar && !readOnly) ...[
            _toolbar(context, style, radius, width, divider),
            Container(height: width, color: divider),
          ],
          if (_linking != null && !readOnly) ...[
            _linkRow(data),
            Container(height: width, color: divider),
          ],
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  style?.height ?? (widget.minLines == null ? _height : 0),
            ),
            child: Padding(
              padding: padding,
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: 1,
                child: _text(text, style?.placeholderColor),
              ),
            ),
          ),
          if (widget.showCount) ...[
            Container(height: width, color: divider),
            Padding(
              padding: padding
                  .resolve(Directionality.of(context))
                  .copyWith(top: 6, bottom: 6),
              child: _count(
                data.resolvedTypography.caption
                    .copyWith(
                      color: colors.mutedForeground,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )
                    .merge(style?.countStyle),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _text(TextStyle style, Color? placeholderColor) {
    final colors = RefractionTheme.of(context).data.colors;
    final apple = RefractionKeyPlatform.current == RefractionKeyPlatform.apple;
    SingleActivator keys(LogicalKeyboardKey key) =>
        SingleActivator(key, control: !apple, meta: apple);

    return CallbackShortcuts(
      bindings: {
        if (!widget.readOnly) ...{
          keys(LogicalKeyboardKey.keyB): () => _toggle(MarkdownMark.bold),
          keys(LogicalKeyboardKey.keyI): () => _toggle(MarkdownMark.italic),
        },
      },
      child: EditorTextTheme(
        child: ValueListenableBuilder(
          valueListenable: _controller,
          // The words of the empty text are a hint, not part of its name.
          builder: (context, value, field) => Semantics(
            label: widget.semanticLabel,
            hint: value.text.isEmpty ? widget.placeholder : null,
            child: field,
          ),
          child: TextField(
            onTap: () {
              if (_linking != null) setState(() => _linking = null);
            },
            controller: _shown,
            focusNode: _focusNode,
            undoController: _history,
            onChanged: widget.onChanged,
            readOnly: widget.readOnly,
            inputFormatters: [
              TextInputFormatter.withFunction(continueMarkdownLines),
              if (widget.maxLength case final most?)
                TextInputFormatter.withFunction(
                  (old, value) => _limit(old, value, most),
                ),
            ],
            minLines: widget.minLines ?? 1,
            maxLines: widget.maxLines,
            style: style,
            cursorColor: colors.primary,
            decoration:
                fieldPlaceholder(
                  widget.placeholder,
                  style.copyWith(color: placeholderColor ?? colors.placeholder),
                  maxLines: null,
                ).copyWith(
                  hintStyle: style.copyWith(
                    color: placeholderColor ?? colors.placeholder,
                  ),
                ),
          ),
        ),
      ),
    );
  }

  static TextEditingValue _limit(
    TextEditingValue old,
    TextEditingValue value,
    int most,
  ) {
    final length = markdownPlainText(value.text).length;
    if (length <= most || length <= markdownPlainText(old.text).length) {
      return value;
    }
    // Plain words are cut where they reach the limit, others are not taken.
    return length == value.text.length
        ? LengthLimitingTextInputFormatter(most).formatEditUpdate(old, value)
        : old;
  }

  Widget _toolbar(
    BuildContext context,
    RefractionRichEditorStyle? style,
    BorderRadius radius,
    double width,
    Color divider,
  ) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final action = style?.actionForeground ?? style?.foreground;
    final rest = RefractionButtonStyle(
      foreground: action ?? colors.mutedForeground,
      hoverForeground:
          style?.actionHoverForeground ?? action ?? colors.accentForeground,
      hoverBackground: style?.actionHoverBackground ?? colors.accent,
      focusRingColor: style?.focusRingColor,
      borderRadius:
          style?.actionBorderRadius ??
          BorderRadius.circular(math.max(0, data.radiusSm - 2)),
    );
    final activeForeground =
        style?.actionActiveForeground ?? colors.accentForeground;
    final activeBackground = style?.actionActiveBackground ?? colors.accent;
    final active = RefractionButtonStyle(
      foreground: activeForeground,
      hoverForeground: activeForeground,
      background: activeBackground,
      hoverBackground: activeBackground,
    ).merge(rest);

    final line = Container(
      width: width,
      height: data.spacingLg,
      color: divider,
      margin: EdgeInsets.symmetric(horizontal: data.spacingXs),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Formatting options',
      child: Container(
        padding: EdgeInsets.all(data.spacingXs),
        decoration: BoxDecoration(
          color: style?.toolbarBackground,
          borderRadius: innerCorners(
            radius,
            width,
          ).copyWith(bottomLeft: Radius.zero, bottomRight: Radius.zero),
        ),
        child: ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, _) {
            final marks = _visited
                ? markdownMarksAt(value)
                : const <MarkdownMark>{};
            return Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: data.spacingXs / 2,
              runSpacing: data.spacingXs / 2,
              children: [
                for (final group in _formats) ...[
                  for (final (icon, label, mark) in group)
                    EditorToolButton(
                      icon: icon,
                      label: label,
                      keys: _keys[mark],
                      small: true,
                      toggled: marks.contains(mark),
                      style: marks.contains(mark) ? active : rest,
                      onPressed: mark == MarkdownMark.link
                          ? _link
                          : () => _toggle(mark),
                    ),
                  line,
                ],
                EditorToolButton(
                  icon: RefractionIcons.undo,
                  label: 'Undo',
                  keys: 'Ctrl+Z',
                  small: true,
                  style: rest,
                  onPressed: () => _travel(_history.undo),
                ),
                EditorToolButton(
                  icon: RefractionIcons.redo,
                  label: 'Redo',
                  keys: 'Ctrl+Y',
                  small: true,
                  style: rest,
                  onPressed: () => _travel(_history.redo),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _count(TextStyle style) {
    String counted(int count, String unit) =>
        '$count $unit${count == 1 ? '' : 's'}';

    return ValueListenableBuilder(
      valueListenable: _controller,
      builder: (context, value, _) {
        final plain = markdownPlainText(value.text);
        final words = RegExp(r'\S+').allMatches(plain).length;
        return Wrap(
          alignment: WrapAlignment.end,
          spacing: 12,
          children: [
            Text(counted(plain.length, 'char'), style: style),
            Text(counted(words, 'word'), style: style),
          ],
        );
      },
    );
  }
}

/// Draws the Markdown of its text as the formats it stands for. The signs keep
/// their places in the value and take no room, so that the caret and what is
/// selected count the same as in the text.
class _FormattedController extends TextEditingController {
  late RefractionThemeData _data;

  Color? _codeBackground;

  void look(RefractionThemeData data, Color? codeBackground) {
    _data = data;
    _codeBackground = codeBackground;
  }

  static const _unseen = TextStyle(
    // token-check: allow hidden syntax marker keeps near-zero width so caret offsets match the source
    fontSize: 0.01,
    letterSpacing: 0,
    color: Colors.transparent,
  );

  static final _lineStart = RegExp(r'^( *)(#{1,6} |> ?|[-*+] )?');
  static final _inline = RegExp(
    r'\*\*(.+?)\*\*|~~(.+?)~~|`([^`\n]+)`|\[([^\]\n]*)\]\([^)\n]*\)|'
    r'(?<!\w)_([^_\n]+)_(?!\w)',
  );

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final base = style ?? const TextStyle();
    final spans = <InlineSpan>[];
    var fenced = false;
    for (final (index, line) in text.split('\n').indexed) {
      if (index > 0) spans.add(const TextSpan(text: '\n'));
      if (line.trimLeft().startsWith('```')) {
        fenced = !fenced;
        spans.add(TextSpan(text: line, style: _unseen));
        continue;
      }
      if (fenced) {
        spans.add(TextSpan(text: line, style: _code(base)));
        continue;
      }
      final start = _lineStart.firstMatch(line)!;
      final sign = start.group(2) ?? '';
      var look = const TextStyle();
      if (sign.startsWith('#')) {
        final level = sign.length - 1;
        look = TextStyle(
          fontWeight: FontWeight.w600,
          fontSize:
              (base.fontSize ?? 14) *
              (level == 1
                  ? 1.5
                  : level == 2
                  ? 1.25
                  : 1.125),
        );
      } else if (sign.startsWith('>')) {
        look = TextStyle(color: _data.colors.mutedForeground);
      }
      spans.add(TextSpan(text: start.group(1)));
      if (sign.startsWith('#') || sign.startsWith('>')) {
        spans.add(TextSpan(text: sign, style: _unseen));
      } else if (sign.isNotEmpty) {
        spans.add(
          TextSpan(
            text: '\u2022 ',
            style: TextStyle(color: _data.colors.mutedForeground),
          ),
        );
      }
      spans.add(
        TextSpan(
          style: look,
          children: _words(line.substring(start.end), base.merge(look)),
        ),
      );
    }
    return TextSpan(style: style, children: spans);
  }

  TextStyle _code(TextStyle base) => codeText(_data, base).copyWith(
    fontSize: (base.fontSize ?? 14) * 0.875,
    backgroundColor:
        _codeBackground ?? _data.colors.foreground.withValues(alpha: 0.07),
  );

  List<InlineSpan> _words(String line, TextStyle base) {
    final spans = <InlineSpan>[];
    var from = 0;
    for (final match in _inline.allMatches(line)) {
      spans.add(TextSpan(text: line.substring(from, match.start)));
      final (group, open, look) = switch (match) {
        _ when match[1] != null => (
          match[1]!,
          2,
          const TextStyle(fontWeight: FontWeight.w700),
        ),
        _ when match[2] != null => (
          match[2]!,
          2,
          const TextStyle(decoration: TextDecoration.lineThrough),
        ),
        _ when match[3] != null => (match[3]!, 1, _code(base)),
        _ when match[4] != null => (
          match[4]!,
          1,
          TextStyle(
            color: _data.colors.primaryText,
            decoration: TextDecoration.underline,
          ),
        ),
        _ => (match[5]!, 1, const TextStyle(fontStyle: FontStyle.italic)),
      };
      final end = match.start + open + group.length;
      spans.add(
        TextSpan(
          text: line.substring(match.start, match.start + open),
          style: _unseen,
        ),
      );
      spans.add(
        // Signs in code are part of it.
        match[3] != null
            ? TextSpan(text: group, style: look)
            : TextSpan(style: look, children: _words(group, base.merge(look))),
      );
      spans.add(TextSpan(text: line.substring(end, match.end), style: _unseen));
      from = match.end;
    }
    spans.add(TextSpan(text: line.substring(from)));
    return spans;
  }
}

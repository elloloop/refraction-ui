import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/editor_parts.dart';
import '../internal/field_frame.dart';
import '../internal/field_text.dart';
import '../internal/inner_corners.dart';
import '../internal/markdown_marks.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'keycap.dart';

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
    this.maxLines = 10,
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
  static const List<List<(IconData, String, MarkdownMark)>> _formats = [
    [
      (Icons.format_bold, 'Bold', MarkdownMark.bold),
      (Icons.format_italic, 'Italic', MarkdownMark.italic),
      (Icons.strikethrough_s, 'Strikethrough', MarkdownMark.strikethrough),
      (Icons.code, 'Code', MarkdownMark.code),
      (Icons.link, 'Link', MarkdownMark.link),
    ],
    [
      (Icons.title, 'Heading', MarkdownMark.heading),
      (Icons.format_quote, 'Quote', MarkdownMark.quote),
      (Icons.format_list_bulleted, 'Bullet List', MarkdownMark.bulletList),
      (Icons.format_list_numbered, 'Numbered List', MarkdownMark.numberedList),
    ],
  ];

  static const double _height = 128;

  final _focusNode = FocusNode();
  final _history = UndoHistoryController();
  bool _focused = false;

  /// The editor's own controller, while it is given none.
  TextEditingController? _own;

  TextEditingController get _controller => widget.controller ?? _own!;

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
  }

  @override
  void didUpdateWidget(RefractionRichEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == null) {
      // The text stays when its controller is taken away.
      _own ??= TextEditingController.fromValue(oldWidget.controller!.value);
    } else {
      _own?.dispose();
      _own = null;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    _focusNode.dispose();
    _history.dispose();
    super.dispose();
  }

  void _handleFocus() => setState(() => _focused = _focusNode.hasFocus);

  /// Gives the text [mark], or takes it away.
  void _toggle(MarkdownMark mark) {
    final value = toggleMarkdownMark(_controller.value, mark);
    _focusNode.requestFocus();
    final most = widget.maxLength;
    if (most != null &&
        value.text.characters.length > most &&
        value.text.length > _controller.text.length) {
      return;
    }
    _controller.value = value;
    widget.onChanged?.call(value.text);
  }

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
        child: Semantics(
          label: widget.semanticLabel,
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            undoController: _history,
            onChanged: widget.onChanged,
            readOnly: widget.readOnly,
            inputFormatters: [
              if (widget.maxLength case final most?)
                LengthLimitingTextInputFormatter(most),
            ],
            minLines: widget.minLines ?? 1,
            maxLines: widget.maxLines,
            style: style,
            cursorColor: colors.primary,
            decoration: InputDecoration.collapsed(
              hintText: widget.placeholder,
              hintStyle: style.copyWith(
                color: placeholderColor ?? colors.placeholder,
              ),
            ).copyWith(isDense: true),
          ),
        ),
      ),
    );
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
            final marks = markdownMarksAt(value);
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
                      small: true,
                      toggled: marks.contains(mark),
                      style: marks.contains(mark) ? active : rest,
                      onPressed: () => _toggle(mark),
                    ),
                  line,
                ],
                EditorToolButton(
                  icon: Icons.undo,
                  label: 'Undo',
                  small: true,
                  style: rest,
                  onPressed: () => _travel(_history.undo),
                ),
                EditorToolButton(
                  icon: Icons.redo,
                  label: 'Redo',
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
        final words = RegExp(r'\S+').allMatches(value.text).length;
        return Wrap(
          alignment: WrapAlignment.end,
          spacing: 12,
          children: [
            Text(counted(value.text.characters.length, 'char'), style: style),
            Text(counted(words, 'word'), style: style),
          ],
        );
      },
    );
  }
}

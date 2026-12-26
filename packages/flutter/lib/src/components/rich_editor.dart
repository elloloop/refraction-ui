import 'package:flutter/material.dart';

import '../internal/editor_parts.dart';
import '../internal/field_frame.dart';
import '../internal/field_text.dart';
import '../internal/inner_corners.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';

/// The look of a [RefractionRichEditor]. What a field leaves out comes from the
/// theme's tokens.
///
/// The buttons of its toolbar are [RefractionButton]s and follow the theme's
/// [RefractionButtonStyle].
class RefractionRichEditorStyle
    extends RefractionComponentStyle<RefractionRichEditorStyle> {
  /// The fill.
  final Color? background;

  /// The text.
  final Color? foreground;

  /// The placeholder.
  final Color? placeholderColor;

  /// The outline.
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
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

  /// The text, on top of the theme's. Its color is [foreground].
  final TextStyle? textStyle;

  /// The fill of the toolbar. Defaults to that of the editor.
  final Color? toolbarBackground;

  /// The line below the toolbar, and those between groups of buttons.
  final Color? dividerColor;

  /// The icons of the toolbar. Defaults to [foreground], or without it to those
  /// of a ghost button.
  final Color? iconColor;

  /// Creates a style. Everything is optional.
  const RefractionRichEditorStyle({
    this.background,
    this.foreground,
    this.placeholderColor,
    this.borderColor,
    this.hoverBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.focusRingColor,
    this.shadow,
    this.padding,
    this.textStyle,
    this.toolbarBackground,
    this.dividerColor,
    this.iconColor,
  });

  @override
  RefractionRichEditorStyle merge(RefractionRichEditorStyle? other) {
    if (other == null) return this;
    return RefractionRichEditorStyle(
      background: background ?? other.background,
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
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      toolbarBackground: toolbarBackground ?? other.toolbarBackground,
      dividerColor: dividerColor ?? other.dividerColor,
      iconColor: iconColor ?? other.iconColor,
    );
  }
}

/// A rich text editor that provides markdown-like formatting shortcuts.
///
/// RefractionRichEditor gives users a formatted text area to input and
/// style text. It displays a top toolbar with common rich-text formatting
/// options (bold, italic, strikethrough, code, links, lists).
///
/// It is built over [TextField] and drawn from the theme's tokens, or from a
/// [RefractionRichEditorStyle].
class RefractionRichEditor extends StatefulWidget {
  /// The optional text controller to use for the editor.
  /// If null, the editor creates its own.
  final TextEditingController? controller;

  /// Optional hint text shown when the editor is empty.
  final String? placeholder;

  /// Callback fired whenever the text changes.
  final ValueChanged<String>? onChanged;

  /// Minimum number of lines to display. Defaults to 3.
  final int? minLines;

  /// Maximum number of lines to display. Defaults to 10.
  final int? maxLines;

  /// The look of this one editor, before the theme's own rich editor style.
  final RefractionRichEditorStyle? style;

  /// Creates a [RefractionRichEditor].
  const RefractionRichEditor({
    super.key,
    this.controller,
    this.placeholder,
    this.onChanged,
    this.minLines = 3,
    this.maxLines = 10,
    this.style,
  });

  @override
  State<RefractionRichEditor> createState() => _RefractionRichEditorState();
}

class _RefractionRichEditorState extends State<RefractionRichEditor> {
  /// The groups of the toolbar: an icon, its name, and what goes before and
  /// after the selected text.
  static const List<List<(IconData, String, String, String)>> _actions = [
    [
      (Icons.format_bold, 'Bold', '**', '**'),
      (Icons.format_italic, 'Italic', '_', '_'),
      (Icons.strikethrough_s, 'Strikethrough', '~~', '~~'),
    ],
    [(Icons.code, 'Code', '`', '`'), (Icons.link, 'Link', '[', '](url)')],
    [
      (Icons.format_list_bulleted, 'Bullet List', '- ', ''),
      (Icons.format_list_numbered, 'Numbered List', '1. ', ''),
      (Icons.format_quote, 'Quote', '> ', ''),
    ],
  ];

  final _focusNode = FocusNode();
  bool _focused = false;

  /// The editor's own controller, while it is given none.
  TextEditingController? _own;

  TextEditingController get _controller => widget.controller ?? _own!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) _own = TextEditingController();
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
    super.dispose();
  }

  void _handleFocus() => setState(() => _focused = _focusNode.hasFocus);

  /// Puts markdown around the selected text, or around the caret.
  void _insertMarkdown(String prefix, String suffix) {
    final text = _controller.text;
    final selection = _controller.selection;
    // A text that never had the focus has no caret yet: it goes on at its end.
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final selected = text.substring(start, end);
    final caret =
        start +
        prefix.length +
        (selected.isEmpty ? 0 : selected.length + suffix.length);

    _controller.value = TextEditingValue(
      text: text.replaceRange(start, end, '$prefix$selected$suffix'),
      selection: TextSelection.collapsed(offset: caret),
    );
    _focusNode.requestFocus();
    widget.onChanged?.call(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final width = style?.borderWidth ?? data.borderWidth;
    final divider = style?.dividerColor ?? colors.border;
    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusSm);
    final text = fieldText(
      data.resolvedTypography.body.merge(style?.textStyle),
    ).copyWith(color: style?.foreground ?? colors.foreground);

    return FieldFrame(
      focused: _focused,
      disabled: false,
      onTap: _focusNode.requestFocus,
      background: style?.background,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      focusRingColor: style?.focusRingColor,
      borderWidth: width,
      borderRadius: radius,
      shadow: style?.shadow ?? data.elevationSm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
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
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: data.spacingXs / 2,
                children: [
                  for (final (i, group) in _actions.indexed) ...[
                    if (i > 0)
                      Container(
                        width: width,
                        height: data.spacingLg,
                        color: divider,
                        margin: EdgeInsets.symmetric(
                          horizontal: data.spacingXs,
                        ),
                      ),
                    for (final (icon, label, prefix, suffix) in group)
                      EditorToolButton(
                        icon: icon,
                        label: label,
                        color: style?.iconColor ?? style?.foreground,
                        onPressed: () => _insertMarkdown(prefix, suffix),
                      ),
                  ],
                ],
              ),
            ),
          ),
          Container(height: width, color: divider),
          Padding(
            padding:
                style?.padding ??
                EdgeInsets.symmetric(
                  horizontal: data.spacingMd,
                  vertical: data.spacingSm,
                ),
            child: EditorTextTheme(
              child: Semantics(
                label: 'Rich text',
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  onChanged: widget.onChanged,
                  minLines: widget.minLines,
                  maxLines: widget.maxLines,
                  style: text,
                  cursorColor: colors.primary,
                  decoration: InputDecoration.collapsed(
                    hintText: widget.placeholder,
                    hintStyle: text.copyWith(
                      color: style?.placeholderColor ?? colors.placeholder,
                    ),
                  ).copyWith(isDense: true),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

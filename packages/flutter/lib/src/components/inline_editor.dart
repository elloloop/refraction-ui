import 'package:flutter/material.dart';

import '../internal/editor_parts.dart';
import '../internal/field_frame.dart';
import '../internal/field_text.dart';
import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';

/// The look of a [RefractionInlineEditor]. What a field leaves out comes from
/// the theme's tokens.
///
/// Its Cancel and Save, and the icons of its toolbar, are [RefractionButton]s
/// and follow the theme's [RefractionButtonStyle].
class RefractionInlineEditorStyle
    extends RefractionComponentStyle<RefractionInlineEditorStyle> {
  /// The fill while editing.
  final Color? background;

  /// The fill under the pointer, while the text is only shown.
  final Color? hoverBackground;

  /// The text.
  final Color? foreground;

  /// What stands in for a text that is empty.
  final Color? placeholderColor;

  /// The outline. Without it, a text that is only shown has one under the
  /// pointer alone.
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The width of the outline and of the lines inside.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The ring while the text has the focus.
  final Color? focusRingColor;

  /// The shadows while editing.
  final List<BoxShadow>? shadow;

  /// The room around the text and its preview.
  final EdgeInsetsGeometry? padding;

  /// The text, on top of the theme's. Its color is [foreground].
  final TextStyle? textStyle;

  /// The lines between the toolbar, the text, its preview and the buttons.
  final Color? dividerColor;

  /// The fill of the preview.
  final Color? previewBackground;

  /// The icons of the toolbar. Defaults to [foreground], or without it to those
  /// of a ghost button.
  final Color? iconColor;

  /// Creates a style. Everything is optional.
  const RefractionInlineEditorStyle({
    this.background,
    this.hoverBackground,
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
    this.dividerColor,
    this.previewBackground,
    this.iconColor,
  });

  @override
  RefractionInlineEditorStyle merge(RefractionInlineEditorStyle? other) {
    if (other == null) return this;
    return RefractionInlineEditorStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? other.hoverBackground,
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
      dividerColor: dividerColor ?? other.dividerColor,
      previewBackground: previewBackground ?? other.previewBackground,
      iconColor: iconColor ?? other.iconColor,
    );
  }
}

/// A headless-style inline editor component.
///
/// In its view mode, it displays the [value] as plain text and enters edit mode
/// when tapped. In edit mode, it provides a toolbar with basic Markdown formatting
/// actions, a text area, a preview pane, and buttons to save or cancel.
class RefractionInlineEditor extends StatefulWidget {
  /// The initial value of the editor. A new one replaces the text that is
  /// shown.
  final String value;

  /// Called when the user saves their changes.
  final ValueChanged<String>? onSave;

  /// Called when the user cancels editing.
  final VoidCallback? onCancel;

  /// The look of this one editor, before the theme's own inline editor style.
  final RefractionInlineEditorStyle? style;

  const RefractionInlineEditor({
    super.key,
    required this.value,
    this.onSave,
    this.onCancel,
    this.style,
  });

  @override
  State<RefractionInlineEditor> createState() => _RefractionInlineEditorState();
}

class _RefractionInlineEditorState extends State<RefractionInlineEditor> {
  static const List<(IconData, String, String)> _actions = [
    (Icons.format_bold, 'Bold', '**'),
    (Icons.title, 'Heading', '# '),
    (Icons.format_list_bulleted, 'List', '- '),
    (Icons.link, 'Link', '[text](url)'),
  ];

  /// Under this width a pane goes below the other one.
  static const double _paneMinWidth = 224;

  final _controller = TextEditingController();
  final _viewFocus = FocusNode();
  final _textFocus = FocusNode();
  bool _isEditing = false;
  bool _textFocused = false;

  /// What is shown: the last text that was given or saved.
  late String _shown = widget.value;

  @override
  void initState() {
    super.initState();
    _textFocus.addListener(_handleTextFocus);
  }

  @override
  void didUpdateWidget(RefractionInlineEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _shown = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    _viewFocus.dispose();
    _textFocus.dispose();
    super.dispose();
  }

  void _handleTextFocus() => setState(() => _textFocused = _textFocus.hasFocus);

  void _startEditing() {
    _controller.value = TextEditingValue(
      text: _shown,
      selection: TextSelection.collapsed(offset: _shown.length),
    );
    setState(() => _isEditing = true);
    _textFocus.requestFocus();
  }

  void _stopEditing() {
    setState(() => _isEditing = false);
    // The button that was pressed is gone; the keyboard goes on from here.
    _viewFocus.requestFocus();
  }

  void _cancelEditing() {
    _stopEditing();
    widget.onCancel?.call();
  }

  void _saveEditing() {
    _shown = _controller.text;
    _stopEditing();
    widget.onSave?.call(_shown);
  }

  void _insertSyntax(String syntax) {
    // At the caret, before what is selected: nothing that was typed is lost.
    final text = _controller.text;
    final selection = _controller.selection;
    final at = selection.isValid ? selection.start : text.length;
    _controller.value = TextEditingValue(
      text: text.replaceRange(at, at, syntax),
      selection: TextSelection.collapsed(offset: at + syntax.length),
    );
    _textFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    return _isEditing ? _editing(context, style) : _viewing(context, style);
  }

  TextStyle _text(BuildContext context, RefractionInlineEditorStyle? style) {
    final data = RefractionTheme.of(context).data;
    return fieldText(
      data.resolvedTypography.body.merge(style?.textStyle),
    ).copyWith(color: style?.foreground ?? data.colors.foreground);
  }

  EdgeInsetsGeometry _padding(
    BuildContext context,
    RefractionInlineEditorStyle? style,
  ) {
    final data = RefractionTheme.of(context).data;
    return style?.padding ??
        EdgeInsets.symmetric(
          horizontal: data.spacingMd,
          vertical: data.spacingSm,
        );
  }

  Widget _viewing(BuildContext context, RefractionInlineEditorStyle? style) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusSm);
    final text = _text(context, style);

    return Pressable(
      onPressed: _startEditing,
      focusNode: _viewFocus,
      builder: (context, hovered, focused) => AnimatedContainer(
        duration: motionOf(context),
        curve: data.motionCurve,
        width: double.infinity,
        constraints: BoxConstraints(minHeight: data.controlHeightMd),
        padding: _padding(context, style),
        decoration: BoxDecoration(
          color: hovered
              ? style?.hoverBackground ?? colors.muted.withValues(alpha: 0.5)
              : style?.background ?? colors.muted.withValues(alpha: 0),
          borderRadius: radius,
          border: Border.all(
            color: hovered
                ? style?.hoverBorderColor ?? style?.borderColor ?? colors.input
                : style?.borderColor ?? colors.input.withValues(alpha: 0),
            width: style?.borderWidth ?? data.borderWidth,
          ),
        ),
        foregroundDecoration: focusRing(
          shown: focused,
          color: style?.focusRingColor ?? colors.ring,
          width: data.focusRingWidth,
          borderRadius: radius,
          gap: -data.focusRingWidth,
        ),
        child: Semantics(
          label: 'Click to edit',
          child: _shown.isEmpty
              ? ExcludeSemantics(
                  child: Text(
                    'Click to edit...',
                    style: text.copyWith(
                      color: style?.placeholderColor ?? colors.placeholder,
                    ),
                  ),
                )
              : Text(_shown, style: text),
        ),
      ),
    );
  }

  Widget _editing(BuildContext context, RefractionInlineEditorStyle? style) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final width = style?.borderWidth ?? data.borderWidth;
    final background = style?.background ?? colors.background;
    final divider = style?.dividerColor ?? colors.border;
    final text = _text(context, style);
    final padding = _padding(context, style);

    return FieldFrame(
      focused: _textFocused,
      disabled: false,
      onTap: _textFocus.requestFocus,
      background: background,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      focusRingColor: style?.focusRingColor,
      borderWidth: width,
      borderRadius: style?.borderRadius,
      shadow: style?.shadow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: 'Formatting toolbar',
            child: Padding(
              padding: EdgeInsets.all(data.spacingXs),
              child: Wrap(
                spacing: data.spacingXs / 2,
                children: [
                  for (final (icon, label, syntax) in _actions)
                    EditorToolButton(
                      icon: icon,
                      label: label,
                      color: style?.iconColor ?? style?.foreground,
                      onPressed: () => _insertSyntax(syntax),
                    ),
                ],
              ),
            ),
          ),
          ColoredBox(
            color: divider,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: width),
              child: EditorPanes(
                paneMinWidth: _paneMinWidth,
                gap: width,
                first: ColoredBox(
                  color: background,
                  child: Padding(
                    padding: padding,
                    child: EditorTextTheme(
                      child: Semantics(
                        label: 'Editor content',
                        child: TextField(
                          controller: _controller,
                          focusNode: _textFocus,
                          maxLines: null,
                          minLines: 4,
                          style: text,
                          cursorColor: colors.primary,
                          decoration: const InputDecoration.collapsed(
                            hintText: null,
                          ).copyWith(isDense: true),
                        ),
                      ),
                    ),
                  ),
                ),
                second: ColoredBox(
                  color: style?.previewBackground ?? colors.surfaceSubtle,
                  child: Padding(
                    padding: padding,
                    child: Semantics(
                      container: true,
                      label: 'Preview',
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _controller,
                        builder: (context, value, _) =>
                            Text(value.text, style: text),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(data.spacingSm),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: data.spacingSm,
              runSpacing: data.spacingSm,
              children: [
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  size: RefractionButtonSize.sm,
                  onPressed: _cancelEditing,
                  // It has no fill of its own, so its text lies on this one.
                  style: RefractionButtonStyle(foreground: style?.foreground),
                  child: const Text('Cancel'),
                ),
                RefractionButton(
                  variant: RefractionButtonVariant.primary,
                  size: RefractionButtonSize.sm,
                  onPressed: _saveEditing,
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

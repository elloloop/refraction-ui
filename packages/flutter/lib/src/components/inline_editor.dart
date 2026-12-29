import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/editor_parts.dart';
import '../internal/field_frame.dart';
import '../internal/field_text.dart';
import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'textarea/resize_grip.dart';
import '../internal/line_icons.dart';

/// The look of a [RefractionInlineEditor]. What a field leaves out comes from
/// the theme's tokens.
///
/// Its Cancel and Save are [RefractionButton]s and follow the theme's
/// [RefractionButtonStyle].
class RefractionInlineEditorStyle
    extends RefractionComponentStyle<RefractionInlineEditorStyle> {
  /// The fill.
  final Color? background;

  /// The fill under the pointer, while the text is only shown.
  final Color? hoverBackground;

  /// The text.
  final Color? foreground;

  /// What stands in for a text that is empty.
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

  /// The shadows while editing.
  final List<BoxShadow>? shadow;

  /// The room around the text and its preview.
  final EdgeInsetsGeometry? padding;

  /// The least height of the text while editing.
  final double? height;

  /// The text, on top of the theme's. Its color is [foreground].
  final TextStyle? textStyle;

  /// The lines between the toolbar, the text, its preview and the buttons.
  final Color? dividerColor;

  /// The fill of the preview.
  final Color? previewBackground;

  /// The icon buttons of the toolbar. Defaults to [foreground], and without it
  /// to the theme's muted text.
  final Color? actionForeground;

  /// Those buttons under the pointer. Defaults to [actionForeground].
  final Color? actionHoverForeground;

  /// Their fill under the pointer.
  final Color? actionHoverBackground;

  /// Their corners.
  final BorderRadius? actionBorderRadius;

  /// The old name of [actionForeground].
  @Deprecated('Use actionForeground')
  Color? get iconColor => actionForeground;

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
    this.height,
    this.textStyle,
    this.dividerColor,
    this.previewBackground,
    Color? actionForeground,
    this.actionHoverForeground,
    this.actionHoverBackground,
    this.actionBorderRadius,
    @Deprecated('Use actionForeground') Color? iconColor,
  }) : actionForeground = actionForeground ?? iconColor;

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
      height: height ?? other.height,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      dividerColor: dividerColor ?? other.dividerColor,
      previewBackground: previewBackground ?? other.previewBackground,
      actionForeground: actionForeground ?? other.actionForeground,
      actionHoverForeground:
          actionHoverForeground ??
          actionForeground ??
          other.actionHoverForeground,
      actionHoverBackground:
          actionHoverBackground ?? other.actionHoverBackground,
      actionBorderRadius: actionBorderRadius ?? other.actionBorderRadius,
    );
  }
}

/// The words of a [RefractionInlineEditor].
class RefractionInlineEditorLabels {
  /// What a press on the text does, for a screen reader.
  final String edit;

  /// The name of the toolbar.
  final String toolbar;

  /// The button that makes text bold, also as its tooltip.
  final String bold;

  /// The button that makes a heading, also as its tooltip.
  final String heading;

  /// The button that makes a list, also as its tooltip.
  final String list;

  /// The button that makes a link, also as its tooltip.
  final String link;

  /// The name of the field.
  final String text;

  /// The name of the preview.
  final String preview;

  /// The button that leaves the text as it was.
  final String cancel;

  /// The button that keeps the change.
  final String save;

  /// Creates the words of an editor, in English unless told otherwise.
  const RefractionInlineEditorLabels({
    this.edit = 'Click to edit',
    this.toolbar = 'Formatting toolbar',
    this.bold = 'Bold',
    this.heading = 'Heading',
    this.list = 'List',
    this.link = 'Link',
    this.text = 'Editor content',
    this.preview = 'Preview',
    this.cancel = 'Cancel',
    this.save = 'Save',
  });
}

/// Text that turns into an editor when somebody presses it, for notes and
/// descriptions that are read far more often than they are changed.
///
/// While editing it has a toolbar with basic Markdown, the text, a preview of
/// it, and buttons that save or cancel.
class RefractionInlineEditor extends StatefulWidget {
  /// The initial value of the editor. A new one replaces the text that is
  /// shown.
  final String value;

  /// Called when the user saves their changes.
  final ValueChanged<String>? onSave;

  /// Called when the user cancels editing.
  final VoidCallback? onCancel;

  /// Stands in for a text that is empty. Says what a press does unless told
  /// otherwise.
  final String? placeholder;

  /// The words, in English unless told otherwise.
  final RefractionInlineEditorLabels labels;

  /// The look of this one editor, before the theme's own inline editor style.
  final RefractionInlineEditorStyle? style;

  /// Creates an editor that shows [value] until somebody presses it.
  const RefractionInlineEditor({
    super.key,
    required this.value,
    this.onSave,
    this.onCancel,
    this.placeholder,
    this.labels = const RefractionInlineEditorLabels(),
    this.style,
  });

  @override
  State<RefractionInlineEditor> createState() => _RefractionInlineEditorState();
}

class _RefractionInlineEditorState extends State<RefractionInlineEditor> {
  List<(RefractionIconShape, String, String)> get _actions => [
    (RefractionIcons.bold, widget.labels.bold, '**'),
    (RefractionIcons.heading, widget.labels.heading, '# '),
    (RefractionIcons.bulletList, widget.labels.list, '- '),
    (RefractionIcons.link, widget.labels.link, '[text](url)'),
  ];

  /// Under this width a pane goes below the other one.
  static const double _paneMinWidth = 224;

  /// The least height of the text while editing.
  static const double _height = 112;

  /// The height of a line of the text, typed or shown, in multiples of its
  /// size: 24 pixels at the size of the body text, as on the web.
  static const double _line = 24 / 14;

  final _controller = TextEditingController();
  final _viewFocus = FocusNode();
  final _textFocus = FocusNode();
  bool _isEditing = false;
  bool _textFocused = false;

  /// The height of the text as it was dragged to, and as it was when the drag
  /// began.
  double? _draggedHeight;
  double _heightAtDrag = 0;
  final _textPane = GlobalKey();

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
    setState(() {
      _isEditing = true;
      // The field is a new one each time, as high as it is by itself.
      _draggedHeight = null;
    });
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
      data.resolvedTypography.body
          .copyWith(height: _line)
          .merge(style?.textStyle),
    ).copyWith(color: style?.foreground ?? data.colors.foreground);
  }

  EdgeInsetsGeometry _padding(
    BuildContext context,
    RefractionInlineEditorStyle? style,
  ) {
    final data = RefractionTheme.of(context).data;
    return style?.padding ??
        EdgeInsets.symmetric(horizontal: data.spacingMd, vertical: 10);
  }

  Widget _viewing(BuildContext context, RefractionInlineEditorStyle? style) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusSm);
    final shownText = _text(context, style);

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
              : style?.background ?? colors.background,
          borderRadius: radius,
          border: Border.all(
            color: hovered
                ? style?.hoverBorderColor ??
                      style?.borderColor ??
                      colors.foreground.withValues(alpha: 0.25)
                : style?.borderColor ?? colors.input,
            width: style?.borderWidth ?? data.lineWidth,
          ),
        ),
        foregroundDecoration: focusRing(
          shown: focused,
          color: style?.focusRingColor ?? colors.ring,
          width: data.focusRingWidth,
          borderRadius: radius,
          gap: fieldRingGap,
        ),
        // Named by what a press does, and described by the text.
        child: Semantics(
          label: widget.labels.edit,
          hint: _shown.isEmpty ? widget.placeholder : _shown,
          child: ExcludeSemantics(
            child: Text(
              _shown.isEmpty
                  ? widget.placeholder ?? '${widget.labels.edit}...'
                  : _shown,
              style: _shown.isEmpty
                  ? shownText.copyWith(
                      color: style?.placeholderColor ?? colors.placeholder,
                    )
                  : shownText,
            ),
          ),
        ),
      ),
    );
  }

  Widget _editing(BuildContext context, RefractionInlineEditorStyle? style) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final width = style?.borderWidth ?? data.lineWidth;
    final background = style?.background ?? colors.background;
    final divider = style?.dividerColor ?? colors.border;
    final text = _text(context, style);
    final padding = _padding(context, style);
    final shownText = _text(context, style);
    final least = style?.height ?? _height;
    final labels = widget.labels;
    final action = style?.actionForeground ?? style?.foreground;
    final actionStyle = RefractionButtonStyle(
      foreground: action ?? colors.mutedForeground,
      hoverForeground:
          style?.actionHoverForeground ?? action ?? colors.accentForeground,
      hoverBackground: style?.actionHoverBackground ?? colors.accent,
      focusRingColor: style?.focusRingColor,
      // The toolbar is flush with the frame, which clips.
      focusRingInside: true,
      borderRadius:
          style?.actionBorderRadius ??
          BorderRadius.circular(math.max(0, data.radiusSm - 2)),
    );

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
      shadow: style?.shadow ?? fieldShadow(data),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: labels.toolbar,
            child: Padding(
              padding: EdgeInsets.all(data.spacingXs),
              child: Wrap(
                spacing: data.spacingXs / 2,
                children: [
                  for (final (icon, label, syntax) in _actions)
                    EditorToolButton(
                      icon: icon,
                      label: label,
                      small: true,
                      style: actionStyle,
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
                  key: _textPane,
                  color: background,
                  child: Stack(
                    fit: StackFit.passthrough,
                    children: [
                      // As the web's field: it stays this high and scrolls,
                      // and is stretched to a preview beside it.
                      SizedBox(
                        height: _draggedHeight ?? least,
                        child: Padding(
                          padding: padding,
                          child: EditorTextTheme(
                            child: Semantics(
                              label: labels.text,
                              child: TextField(
                                controller: _controller,
                                focusNode: _textFocus,
                                maxLines: null,
                                expands: true,
                                textAlignVertical: TextAlignVertical.top,
                                style: text,
                                cursorColor: text.color,
                                decoration: const InputDecoration.collapsed(
                                  hintText: null,
                                ).copyWith(isDense: true),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (hasResizeGrip)
                        PositionedDirectional(
                          end: 0,
                          bottom: 0,
                          child: ResizeGrip(
                            color: colors.mutedForeground,
                            onStart: () => _heightAtDrag =
                                _textPane.currentContext!.size!.height,
                            onDrag: (by) => setState(
                              () => _draggedHeight = math.max(
                                least,
                                _heightAtDrag + by,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                second: ColoredBox(
                  color: style?.previewBackground ?? colors.surfaceSubtle,
                  child: Padding(
                    padding: padding,
                    child: Semantics(
                      container: true,
                      role: SemanticsRole.region,
                      label: labels.preview,
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _controller,
                        builder: (context, value, _) =>
                            Text(value.text, style: shownText),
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
                  variant: RefractionButtonVariant.ghost,
                  size: RefractionButtonSize.sm,
                  onPressed: _cancelEditing,
                  // It has no fill of its own, so its text lies on this one.
                  style: RefractionButtonStyle(foreground: style?.foreground),
                  child: Text(labels.cancel),
                ),
                RefractionButton(
                  variant: RefractionButtonVariant.primary,
                  size: RefractionButtonSize.sm,
                  onPressed: _saveEditing,
                  child: Text(labels.save),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

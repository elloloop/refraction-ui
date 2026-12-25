import 'package:flutter/material.dart';
import '../internal/code_text.dart';
import '../internal/field_frame.dart';
import '../internal/field_text.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';

/// An action button displayed in the header of a [RefractionCodeEditor].
class RefractionCodeEditorAction {
  /// The text label for the action.
  final String label;

  /// The callback invoked when the action is tapped.
  final VoidCallback onClick;

  /// Creates a new action with the given [label] and [onClick] handler.
  const RefractionCodeEditorAction({
    required this.label,
    required this.onClick,
  });
}

const Map<String, String> _languageLabels = {
  'js': 'JavaScript',
  'javascript': 'JavaScript',
  'ts': 'TypeScript',
  'typescript': 'TypeScript',
  'jsx': 'JSX',
  'tsx': 'TSX',
  'py': 'Python',
  'python': 'Python',
  'rb': 'Ruby',
  'ruby': 'Ruby',
  'go': 'Go',
  'rust': 'Rust',
  'rs': 'Rust',
  'java': 'Java',
  'cpp': 'C++',
  'c': 'C',
  'cs': 'C#',
  'csharp': 'C#',
  'html': 'HTML',
  'css': 'CSS',
  'json': 'JSON',
  'yaml': 'YAML',
  'yml': 'YAML',
  'md': 'Markdown',
  'markdown': 'Markdown',
  'sql': 'SQL',
  'sh': 'Shell',
  'bash': 'Bash',
  'zsh': 'Zsh',
  'xml': 'XML',
  'toml': 'TOML',
  'swift': 'Swift',
  'kotlin': 'Kotlin',
  'dart': 'Dart',
  'php': 'PHP',
  'lua': 'Lua',
  'r': 'R',
  'scala': 'Scala',
};

String _getLanguageLabel(String lang) {
  final lowerLang = lang.toLowerCase();
  if (_languageLabels.containsKey(lowerLang)) {
    return _languageLabels[lowerLang]!;
  }
  if (lang.isEmpty) return '';
  return lang[0].toUpperCase() + lang.substring(1);
}

/// The look of a [RefractionCodeEditor], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
///
/// ```dart
/// RefractionCodeEditor(
///   style: const RefractionCodeEditorStyle(
///     borderRadius: BorderRadius.zero,
///     minHeight: 320,
///   ),
///   controller: controller,
/// )
/// ```
class RefractionCodeEditorStyle
    extends RefractionComponentStyle<RefractionCodeEditorStyle> {
  /// The fill.
  final Color? background;

  /// The fill of a read-only editor.
  final Color? readOnlyBackground;

  /// The placeholder.
  final Color? placeholderColor;

  /// The outline.
  final Color? borderColor;

  /// The outline under the pointer.
  final Color? hoverBorderColor;

  /// The width of the outline and of the line under the header.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The focus ring of the code and of an action.
  final Color? focusRingColor;

  /// The shadow. There is none by default.
  final List<BoxShadow>? shadow;

  /// The least height of the code, its [padding] included.
  final double? minHeight;

  /// The room around the code.
  final EdgeInsetsGeometry? padding;

  /// The code, on top of the theme's body in its font for code.
  final TextStyle? codeStyle;

  /// The fill of the header.
  final Color? headerBackground;

  /// The line under the header.
  final Color? headerBorderColor;

  /// The least height of the header.
  final double? headerHeight;

  /// The room at both ends of the header.
  final EdgeInsetsGeometry? headerPadding;

  /// The language, on top of the theme's caption.
  final TextStyle? headerStyle;

  /// An action, on top of the theme's caption.
  final TextStyle? actionStyle;

  /// The text of an action under the pointer.
  final Color? actionHoverForeground;

  /// The fill of an action under the pointer.
  final Color? actionHoverBackground;

  /// The corners of an action.
  final BorderRadius? actionBorderRadius;

  /// Creates a style. Everything is optional.
  const RefractionCodeEditorStyle({
    this.background,
    this.readOnlyBackground,
    this.placeholderColor,
    this.borderColor,
    this.hoverBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.focusRingColor,
    this.shadow,
    this.minHeight,
    this.padding,
    this.codeStyle,
    this.headerBackground,
    this.headerBorderColor,
    this.headerHeight,
    this.headerPadding,
    this.headerStyle,
    this.actionStyle,
    this.actionHoverForeground,
    this.actionHoverBackground,
    this.actionBorderRadius,
  });

  @override
  RefractionCodeEditorStyle merge(RefractionCodeEditorStyle? other) {
    if (other == null) return this;
    return RefractionCodeEditorStyle(
      background: background ?? other.background,
      readOnlyBackground: readOnlyBackground ?? other.readOnlyBackground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor: hoverBorderColor ?? other.hoverBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      shadow: shadow ?? other.shadow,
      minHeight: minHeight ?? other.minHeight,
      padding: padding ?? other.padding,
      codeStyle: other.codeStyle?.merge(codeStyle) ?? codeStyle,
      headerBackground: headerBackground ?? other.headerBackground,
      headerBorderColor: headerBorderColor ?? other.headerBorderColor,
      headerHeight: headerHeight ?? other.headerHeight,
      headerPadding: headerPadding ?? other.headerPadding,
      headerStyle: other.headerStyle?.merge(headerStyle) ?? headerStyle,
      actionStyle: other.actionStyle?.merge(actionStyle) ?? actionStyle,
      actionHoverForeground:
          actionHoverForeground ?? other.actionHoverForeground,
      actionHoverBackground:
          actionHoverBackground ?? other.actionHoverBackground,
      actionBorderRadius: actionBorderRadius ?? other.actionBorderRadius,
    );
  }
}

/// A field for code: plain text in the theme's font for code, under a header
/// with the language and your actions (e.g. for copying).
///
/// Mirrors the core `@refraction-ui/code-editor` component from the web.
class RefractionCodeEditor extends StatefulWidget {
  /// Optional externally-managed controller.
  final TextEditingController? controller;

  /// Hint text shown when the field is empty.
  final String? placeholder;

  /// The programming language identifier (e.g., 'ts', 'python', 'dart').
  final String language;

  /// When true, the field is read-only.
  final bool readOnly;

  /// Optional list of actions rendered in the top-right header area.
  final List<RefractionCodeEditorAction>? actions;

  /// Called on every keystroke with the current text.
  final ValueChanged<String>? onChanged;

  /// The look of this editor. It comes before the theme's
  /// [RefractionCodeEditorStyle].
  final RefractionCodeEditorStyle? style;

  /// Creates a [RefractionCodeEditor].
  const RefractionCodeEditor({
    super.key,
    this.controller,
    this.placeholder,
    this.language = 'plaintext',
    this.readOnly = false,
    this.actions,
    this.onChanged,
    this.style,
  });

  @override
  State<RefractionCodeEditor> createState() => _RefractionCodeEditorState();
}

class _RefractionCodeEditorState extends State<RefractionCodeEditor> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _focusNode.addListener(_onFocus);
  }

  void _onFocus() => setState(() {});

  @override
  void didUpdateWidget(RefractionCodeEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller == null) _controller.dispose();
      _controller = widget.controller ?? TextEditingController();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    final style = RefractionComponentStyle.resolve(context, widget.style);

    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusSm);
    final borderWidth = style?.borderWidth ?? data.borderWidth;
    final code = codeText(
      data,
      type.body,
    ).copyWith(color: colors.foreground).merge(style?.codeStyle);
    final actions = widget.actions ?? const [];

    return FieldFrame(
      focused: _focusNode.hasFocus,
      disabled: false,
      onTap: _focusNode.requestFocus,
      background: widget.readOnly
          ? style?.readOnlyBackground ?? colors.surfaceSubtle
          : style?.background,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      focusRingColor: style?.focusRingColor,
      borderWidth: borderWidth,
      borderRadius: radius,
      shadow: style?.shadow,
      child: ClipRRect(
        // Inside the outline, so that the header follows its inner edge.
        borderRadius: radius - BorderRadius.circular(borderWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            MouseRegion(
              cursor: SystemMouseCursors.basic,
              child: Container(
                constraints: BoxConstraints(
                  minHeight: style?.headerHeight ?? data.controlHeightSm,
                ),
                padding:
                    style?.headerPadding ??
                    EdgeInsetsDirectional.only(
                      start: data.spacingMd,
                      // An action's fill reaches past the edge of the code,
                      // its text does not.
                      end: actions.isEmpty ? data.spacingMd : data.spacingXs,
                    ),
                decoration: BoxDecoration(
                  color: style?.headerBackground ?? colors.surfaceSubtle,
                  border: Border(
                    bottom: BorderSide(
                      color: style?.headerBorderColor ?? colors.border,
                      width: borderWidth,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _getLanguageLabel(widget.language),
                        style: type.caption
                            .copyWith(color: colors.mutedForeground)
                            .merge(style?.headerStyle),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final action in actions) _action(data, style, action),
                  ],
                ),
              ),
            ),
            Container(
              constraints: BoxConstraints(
                minHeight: style?.minHeight ?? data.controlHeightMd * 5,
              ),
              padding: style?.padding ?? EdgeInsets.all(data.spacingMd),
              child: TextSelectionTheme(
                data: TextSelectionThemeData(
                  cursorColor: colors.primary,
                  selectionColor: colors.primary.withValues(alpha: 0.2),
                  selectionHandleColor: colors.primary,
                ),
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  style: fieldText(code),
                  cursorColor: colors.primary,
                  readOnly: widget.readOnly,
                  onChanged: widget.onChanged,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  autocorrect: false,
                  enableSuggestions: false,
                  smartDashesType: SmartDashesType.disabled,
                  smartQuotesType: SmartQuotesType.disabled,
                  decoration: InputDecoration.collapsed(
                    hintText: widget.placeholder,
                    hintStyle: fieldText(code).copyWith(
                      color:
                          style?.placeholderColor ??
                          (widget.readOnly
                              ? colors.mutedForeground
                              : colors.placeholder),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _action(
    RefractionThemeData data,
    RefractionCodeEditorStyle? style,
    RefractionCodeEditorAction action,
  ) {
    final colors = data.colors;
    final own = style?.actionStyle?.color;
    return RefractionButton(
      variant: RefractionButtonVariant.ghost,
      size: RefractionButtonSize.sm,
      onPressed: action.onClick,
      style: RefractionButtonStyle(
        hoverBackground:
            style?.actionHoverBackground ??
            colors.foreground.withValues(alpha: 0.07),
        foreground: own ?? colors.mutedForeground,
        hoverForeground: style?.actionHoverForeground ?? colors.foreground,
        focusRingColor: style?.focusRingColor,
        borderRadius:
            style?.actionBorderRadius ?? BorderRadius.circular(data.radiusSm),
        // Low, to stay within the bar: as high as its text and this room.
        height: 0,
        padding: EdgeInsets.symmetric(
          horizontal: data.spacingSm,
          vertical: data.spacingXs,
        ),
        textStyle: style?.actionStyle,
      ),
      child: Text(action.label),
    );
  }
}

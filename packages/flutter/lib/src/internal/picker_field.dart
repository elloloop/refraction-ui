import 'package:flutter/material.dart';

import '../components/field.dart';
import '../theme/refraction_theme.dart';
import 'anchored_panel.dart';
import 'field_frame.dart';
import 'field_status.dart';
import 'field_text.dart';
import 'field_text_state.dart';

/// Writes [text] with the cursor behind it. The same text keeps its cursor.
void setFieldText(TextEditingController field, String text) {
  if (field.text == text) return;
  field.value = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );
}

/// The state of a field that reads what is typed as a value of type [V], and
/// opens a panel to choose one from.
///
/// It holds the value when the app does not, writes it into the field, and keeps
/// an entry that was refused for the reason [R].
mixin PickerFieldState<
  W extends StatefulWidget,
  V extends Object,
  R extends Object
>
    on State<W>, FieldTextState<W> {
  final panel = OverlayPortalController();

  /// What the field showed for the value, to tell what is typed.
  String shown = '';

  /// Why the entry in the field was refused.
  R? invalid;

  V? _own;

  /// What the app was just asked to take, until it had the time to.
  ({V? value})? _asked;

  /// The value that [widget] was given.
  V? givenValue(W widget);

  /// The value at first, when the field keeps it.
  V? get initialValue;

  /// Whether the value can be changed now.
  bool get canChange;

  /// Takes the language and all else that says how a value is written.
  void readForm();

  /// A value as the field shows it.
  String write(V value);

  /// Tells the app about a new value, null for none.
  void tellValue(V? value);

  /// Tells the app that an entry was refused, or null when all is fine again.
  void tellInvalid(R? reason);

  V? get value => _asked == null ? givenValue(widget) ?? _own : _asked!.value;

  @override
  TextEditingController? givenController(W widget) => null;

  @override
  void initState() {
    super.initState();
    _own = givenValue(widget) ?? initialValue;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    readForm();
    _refresh();
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    final given = givenValue(widget);
    final changed = given != givenValue(oldWidget);
    // What was given and is then taken away leaves nothing behind.
    if (changed) _own = given;
    _asked = null;
    readForm();
    _refresh(changed: changed);
    // Hiding marks the overlay for a rebuild, which cannot be done here.
    if (!canChange && panel.isShowing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) close();
      });
    }
  }

  /// Writes the value again when it is another text now.
  void _refresh({bool changed = false}) {
    final value = this.value;
    if (!changed && (value == null ? '' : write(value)) == shown) return;
    writeValue();
    if (invalid == null) return;
    invalid = null;
    // The app may be building right now.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && invalid == null) tellInvalid(null);
    });
  }

  /// Writes the value into the field, over what is typed there.
  @mustCallSuper
  void writeValue() {
    final value = this.value;
    shown = value == null ? '' : write(value);
    setFieldText(controller, shown);
  }

  /// Goes back to the value, and to being fine.
  void revert() {
    writeValue();
    setInvalid(null);
  }

  void setInvalid(R? reason) {
    if (reason == invalid) return;
    setState(() => invalid = reason);
    tellInvalid(reason);
  }

  /// Takes a new value, and writes it into the field.
  void choose(V? next) {
    if (next != value) {
      setState(() {
        _own = next;
        _asked = (value: next);
      });
      tellValue(next);
      // One that the app did not take is gone again.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _asked == null) return;
        setState(() => _asked = null);
        _refresh();
      });
    }
    revert();
  }

  void close() {
    if (panel.isShowing) setState(panel.hide);
  }
}

/// How a [PickerField] looks. What is left out comes from the theme.
class PickerFieldLook {
  final Color? background;
  final Color? readOnlyBackground;
  final Color? foreground;
  final Color? placeholderColor;
  final Color? readOnlyPlaceholderColor;
  final Color? borderColor;
  final Color? hoverBorderColor;
  final Color? invalidColor;
  final Color? focusRingColor;
  final double? borderWidth;
  final BorderRadius? borderRadius;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle;
  final List<BoxShadow>? shadow;
  final TextStyle? messageStyle;
  final double? disabledOpacity;

  const PickerFieldLook({
    required this.background,
    required this.readOnlyBackground,
    required this.foreground,
    required this.placeholderColor,
    required this.readOnlyPlaceholderColor,
    required this.borderColor,
    required this.hoverBorderColor,
    required this.invalidColor,
    required this.focusRingColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.height,
    required this.padding,
    required this.textStyle,
    required this.shadow,
    required this.messageStyle,
    required this.disabledOpacity,
  });

  /// The typed text, whose figures are all as wide.
  TextStyle textOf(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    return fieldText(
      data.resolvedTypography.body
          .copyWith(fontFeatures: const [FontFeature.tabularFigures()])
          .merge(textStyle)
          .copyWith(color: foreground ?? data.colors.foreground),
    );
  }
}

/// A text field in its frame, the panel that opens beside it, and the message
/// for an entry that was refused.
///
/// For the package's own pickers. The panel is a part of the field: a press in it
/// is not one outside, and its keys reach [onKey].
class PickerField extends StatelessWidget {
  final OverlayPortalController panel;
  final WidgetBuilder panelBuilder;

  /// The width of the panel. By default that of the field.
  final double? panelWidth;
  final double panelMinWidth;
  final double panelHeight;
  final TextEditingController controller;
  final FocusNode focusNode;
  final KeyEventResult Function(FocusNode node, KeyEvent event) onKey;

  /// What a press on the field does.
  final VoidCallback onTap;
  final ValueChanged<String> onChanged;

  /// What the Enter key of a keyboard on the screen does.
  final VoidCallback onSubmit;

  /// The focus went on to something else.
  final VoidCallback onLeave;

  /// Something else was pressed, with the panel open or closed.
  final VoidCallback onPressOutside;
  final bool enabled;
  final bool readOnly;

  /// Whether the frame shows that it is in use while its text has no focus.
  final bool active;
  final bool invalid;
  final TextInputType keyboardType;

  /// The name for a screen reader, when no field around it has one.
  final String label;
  final String? placeholder;

  /// Why the entry was refused, in words. Empty for none.
  final String message;

  /// What stands at the end of the field.
  final Widget trailing;
  final PickerFieldLook look;

  const PickerField({
    super.key,
    required this.panel,
    required this.panelBuilder,
    this.panelWidth,
    this.panelMinWidth = 0,
    required this.panelHeight,
    required this.controller,
    required this.focusNode,
    required this.onKey,
    required this.onTap,
    required this.onChanged,
    required this.onSubmit,
    required this.onLeave,
    required this.onPressOutside,
    required this.enabled,
    required this.readOnly,
    this.active = false,
    required this.invalid,
    this.keyboardType = TextInputType.text,
    required this.label,
    required this.placeholder,
    required this.message,
    required this.trailing,
    required this.look,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: onKey,
      onFocusChange: (inside) {
        if (!inside) onLeave();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TapRegion(
            groupId: panel,
            // Also with the panel closed: a press on "Save" must not take the
            // value from before an entry that nobody has read.
            onTapOutside: (_) => onPressOutside(),
            child: AnchoredPanel(
              controller: panel,
              width: panelWidth,
              minWidth: panelMinWidth,
              maxHeight: panelHeight,
              panelBuilder: (context) => TextFieldTapRegion(
                child: TapRegion(groupId: panel, child: panelBuilder(context)),
              ),
              child: _frame(context),
            ),
          ),
          if (message.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: data.spacingSm * 0.75),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  style: data.resolvedTypography.caption
                      .copyWith(
                        color: look.invalidColor ?? data.colors.destructiveText,
                      )
                      .merge(look.messageStyle),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _frame(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final text = look.textOf(context);
    final readOnly = this.readOnly && enabled;
    return FieldFrame(
      focused: focusNode.hasFocus || active,
      disabled: !enabled,
      disabledOpacity: look.disabledOpacity,
      readOnly: readOnly,
      onTap: onTap,
      stateColor: invalid || FieldStatus.invalidOf(context)
          ? look.invalidColor ?? colors.destructiveText
          : null,
      background: readOnly
          ? look.readOnlyBackground ?? look.background
          : look.background,
      borderColor: look.borderColor,
      hoverBorderColor: look.hoverBorderColor,
      focusRingColor: look.focusRingColor,
      borderWidth: look.borderWidth,
      borderRadius: look.borderRadius,
      minHeight: look.height ?? data.controlHeightMd,
      padding:
          look.padding ??
          EdgeInsets.symmetric(
            horizontal: data.spacingMd,
            vertical: data.spacingXs,
          ),
      shadow: look.shadow ?? fieldShadow(data, readOnly: readOnly),
      child: Row(
        spacing: data.spacingSm,
        children: [
          Expanded(
            child: FieldTextSelection(
              child: RefractionFieldControl(
                label: label,
                invalid: invalid,
                child: Semantics(
                  expanded: panel.isShowing,
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    enabled: enabled,
                    readOnly: readOnly,
                    autocorrect: false,
                    enableSuggestions: false,
                    keyboardType: keyboardType,
                    style: text,
                    cursorColor: colors.primary,
                    decoration: InputDecoration.collapsed(
                      hintText: placeholder,
                      hintMaxLines: 1,
                      hintStyle: text.copyWith(
                        color: readOnly
                            ? look.readOnlyPlaceholderColor ??
                                  look.placeholderColor ??
                                  colors.mutedForeground
                            : look.placeholderColor ?? colors.placeholder,
                      ),
                      // Or it says it is 48 high to who asks before the layout.
                    ).copyWith(isDense: true),
                    onTap: onTap,
                    onChanged: onChanged,
                    // A keyboard on screen has no Enter key to read.
                    onEditingComplete: onSubmit,
                  ),
                ),
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

/// Marks the text that is selected in a field in the theme's primary color.
class FieldTextSelection extends StatelessWidget {
  final Widget child;

  const FieldTextSelection({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final color = RefractionTheme.of(context).data.colors.primary;
    return TextSelectionTheme(
      data: TextSelectionThemeData(
        cursorColor: color,
        selectionColor: color.withValues(alpha: 0.2),
        selectionHandleColor: color,
      ),
      child: child,
    );
  }
}

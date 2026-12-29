import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../internal/field_status.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';
import '../internal/line_icons.dart';

/// The message under a [RefractionForm] whose submission failed, down to the
/// pixel. What a form leaves out comes from the theme's tokens.
class RefractionFormStyle
    extends RefractionComponentStyle<RefractionFormStyle> {
  /// The text and the icon.
  final Color? errorColor;

  /// The fill.
  final Color? errorBackground;

  /// The outline.
  final Color? errorBorderColor;

  /// The outline's width.
  final double? errorBorderWidth;

  /// The corners.
  final BorderRadius? errorBorderRadius;

  /// The room around the text and the icon.
  final EdgeInsetsGeometry? errorPadding;

  /// The room between the form and the message.
  final double? errorGap;

  /// The text, on top of the theme's. Its color is [errorColor].
  final TextStyle? errorTextStyle;

  /// The look of the labels, hints and errors of the fields of a form, under
  /// what a field says itself.
  final RefractionFieldStyle? fieldStyle;

  /// Creates a style. Everything is optional.
  const RefractionFormStyle({
    this.fieldStyle,
    this.errorColor,
    this.errorBackground,
    this.errorBorderColor,
    double? errorBorderWidth,
    BorderRadius? errorBorderRadius,
    EdgeInsetsGeometry? errorPadding,
    double? errorGap,
    TextStyle? errorTextStyle,
    @Deprecated('Use errorBorderWidth') double? borderWidth,
    @Deprecated('Use errorBorderRadius') BorderRadius? borderRadius,
    @Deprecated('Use errorPadding') EdgeInsetsGeometry? padding,
    @Deprecated('Use errorGap') double? gap,
    @Deprecated('Use errorTextStyle') TextStyle? textStyle,
  }) : errorBorderWidth = errorBorderWidth ?? borderWidth,
       errorBorderRadius = errorBorderRadius ?? borderRadius,
       errorPadding = errorPadding ?? padding,
       errorGap = errorGap ?? gap,
       errorTextStyle = errorTextStyle ?? textStyle;

  /// The old name of [errorBorderWidth].
  @Deprecated('Use errorBorderWidth')
  double? get borderWidth => errorBorderWidth;

  /// The old name of [errorBorderRadius].
  @Deprecated('Use errorBorderRadius')
  BorderRadius? get borderRadius => errorBorderRadius;

  /// The old name of [errorPadding].
  @Deprecated('Use errorPadding')
  EdgeInsetsGeometry? get padding => errorPadding;

  /// The old name of [errorGap].
  @Deprecated('Use errorGap')
  double? get gap => errorGap;

  /// The old name of [errorTextStyle].
  @Deprecated('Use errorTextStyle')
  TextStyle? get textStyle => errorTextStyle;

  @override
  RefractionFormStyle merge(RefractionFormStyle? other) {
    if (other == null) return this;
    return RefractionFormStyle(
      fieldStyle: fieldStyle?.merge(other.fieldStyle) ?? other.fieldStyle,
      errorColor: errorColor ?? other.errorColor,
      errorBackground: errorBackground ?? other.errorBackground,
      errorBorderColor: errorBorderColor ?? other.errorBorderColor,
      errorBorderWidth: errorBorderWidth ?? other.errorBorderWidth,
      errorBorderRadius: errorBorderRadius ?? other.errorBorderRadius,
      errorPadding: errorPadding ?? other.errorPadding,
      errorGap: errorGap ?? other.errorGap,
      errorTextStyle:
          other.errorTextStyle?.merge(errorTextStyle) ?? errorTextStyle,
    );
  }
}

/// An inherited widget that exposes the form state down the widget tree.
class RefractionFormScope extends InheritedWidget {
  /// The state of the closest [RefractionForm].
  final RefractionFormState formState;

  /// Whether the form is currently submitting.
  final bool isLoading;

  /// The current error message displayed by the form, if any.
  final String? errorMessage;

  /// Creates a [RefractionFormScope].
  const RefractionFormScope({
    super.key,
    required this.formState,
    required this.isLoading,
    this.errorMessage,
    required super.child,
  });

  @override
  bool updateShouldNotify(RefractionFormScope oldWidget) {
    return isLoading != oldWidget.isLoading ||
        errorMessage != oldWidget.errorMessage;
  }
}

/// A form wrapper component that manages form state, validation, submission
/// loading states, and error handling for multiple inputs.
///
/// Use [RefractionForm] to group inputs and provide a unified submission process.
/// It automatically catches errors thrown by [onSubmit], displays them using
/// [RefractionTheme], and exposes [isLoading] to children (e.g. for buttons).
///
/// Its fields are a [RefractionTextFormField] for text and a
/// [RefractionFormField] for any other value.
class RefractionForm extends StatefulWidget {
  /// The future to execute when the form is submitted and valid.
  final Future<void> Function()? onSubmit;

  /// The widget below this widget in the tree.
  final Widget child;

  /// Used to enable/disable form field auto validation and update their error text.
  final AutovalidateMode autovalidateMode;

  /// Optional callback invoked when [onSubmit] throws an exception.
  /// If provided, it overrides the default error display.
  final void Function(Object error)? onError;

  /// Optional callback invoked when [onSubmit] completes successfully.
  final VoidCallback? onSuccess;

  /// Whether to display error messages automatically below the form.
  final bool showErrorMessage;

  /// An optional key to use for the underlying [Form].
  final GlobalKey<FormState>? formKey;

  /// The look of this one form's error message, before the theme's own style.
  final RefractionFormStyle? style;

  /// Creates a [RefractionForm].
  const RefractionForm({
    super.key,
    required this.child,
    this.onSubmit,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.onError,
    this.onSuccess,
    this.showErrorMessage = true,
    this.formKey,
    this.style,
  });

  /// The state from the closest instance of this class that encloses the given
  /// context.
  static RefractionFormState? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<RefractionFormScope>()
        ?.formState;
  }

  /// Returns true if the closest [RefractionForm] is currently submitting.
  static bool isLoading(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<RefractionFormScope>()
            ?.isLoading ??
        false;
  }

  @override
  State<RefractionForm> createState() => RefractionFormState();
}

/// The state of a [RefractionForm]: it validates, submits and holds the error.
class RefractionFormState extends State<RefractionForm> {
  late final GlobalKey<FormState> _formKey;
  bool _isLoading = false;
  String? _errorMessage;
  bool _submitted = false;

  /// Whether the form is currently executing [onSubmit].
  bool get isLoading => _isLoading;

  /// The current error message displayed by the form, if any.
  String? get errorMessage => _errorMessage;

  @override
  void initState() {
    super.initState();
    _formKey = widget.formKey ?? GlobalKey<FormState>();
  }

  /// Manually sets the error message.
  void setErrorMessage(String? message) {
    if (!mounted) return;
    setState(() {
      _errorMessage = message;
    });
  }

  /// Clears the current error message.
  void clearError() {
    if (!mounted) return;
    setState(() {
      _errorMessage = null;
    });
  }

  /// Moves the focus to the control in [field], and scrolls to it once its
  /// error is there.
  void _focus(FormFieldState<Object?> field) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!field.mounted) return;
      for (final policy in const [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        Scrollable.ensureVisible(field.context, alignmentPolicy: policy);
      }
    });

    bool isInside(BuildContext? context) {
      var inside = false;
      context?.visitAncestorElements((element) {
        inside = element is StatefulElement && element.state == field;
        return !inside;
      });
      return inside;
    }

    final scope = FocusScope.of(context, createDependency: false);
    for (final node in scope.traversalDescendants) {
      if (isInside(node.context)) return node.requestFocus();
    }
  }

  /// Validates the form and triggers the [onSubmit] callback. Where a value is
  /// not valid, the focus moves to the first such field instead.
  ///
  /// This method sets [isLoading] to true, executes the submission future,
  /// catches exceptions, and resets the loading state when done.
  Future<void> submit() async {
    if (_isLoading) return;

    // Check validation
    final form = _formKey.currentState;
    if (form == null) return;
    // What went wrong last time is not said of this try.
    clearError();
    // From now on a field is checked as it changes, so that what is put right
    // stops being wrong.
    _submitted = true;
    if (form.validateGranularly().firstOrNull case final wrong?) {
      return _focus(wrong);
    }
    final onSubmit = widget.onSubmit;
    if (onSubmit == null) return;

    form.save();

    setState(() => _isLoading = true);

    try {
      await onSubmit();
      if (mounted && widget.onSuccess != null) {
        widget.onSuccess!();
      }
    } catch (e) {
      if (mounted) {
        if (widget.onError != null) {
          widget.onError!(e);
        } else {
          setErrorMessage(e.toString());
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = Form(
      key: _formKey,
      autovalidateMode: widget.autovalidateMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          widget.child,
          if (widget.showErrorMessage && _errorMessage != null)
            _FormError(
              message: _errorMessage!.replaceFirst(RegExp(r'^Exception: '), ''),
              style: widget.style,
            ),
        ],
      ),
    );

    return RefractionFormScope(
      formState: this,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      child: form,
    );
  }
}

/// A [RefractionField] in a [Form]: it holds a value, validates and saves it with
/// the form, and shows what [validator] says under the control.
///
/// It fits every control that shows a value and tells a new one, such as a
/// [RefractionSelect] or a [RefractionCheckbox]. Text goes in a
/// [RefractionTextFormField].
///
/// ```dart
/// RefractionFormField<String>(
///   label: 'Country',
///   required: true,
///   validator: (country) => country == null ? 'Choose a country.' : null,
///   onSaved: (country) => address.country = country!,
///   builder: (field) => RefractionSelect<String>(
///     value: field.value,
///     items: countries,
///     onChanged: field.didChange,
///   ),
/// )
///
/// RefractionFormField<bool>(
///   label: 'I agree to the terms',
///   layout: RefractionFieldLayout.inline,
///   initialValue: false,
///   validator: (agreed) => agreed! ? null : 'Agree to the terms to go on.',
///   builder: (field) => RefractionCheckbox(
///     value: field.value!,
///     onChanged: field.didChange,
///   ),
/// )
/// ```
class RefractionFormField<T> extends FormField<T> {
  /// The name of the control.
  final String label;

  /// A few words of help. An error takes their place.
  final String? hint;

  /// Whether the label says that a value is needed. The [validator] checks it.
  final bool required;

  /// Whether the label says that no value is needed.
  final bool optional;

  /// The words that mark an [optional] field.
  final String optionalLabel;

  /// Where the label is.
  final RefractionFieldLayout layout;

  /// How the label looks.
  final RefractionFieldLabelTone labelTone;

  /// The look of this one field, before the theme's own style.
  final RefractionFieldStyle? style;

  /// Creates a field whose [builder] shows `field.value` and hands a new one to
  /// `field.didChange`.
  RefractionFormField({
    super.key,
    required this.label,
    required FormFieldBuilder<T> builder,
    this.hint,
    this.required = false,
    this.optional = false,
    this.optionalLabel = '(optional)',
    this.layout = RefractionFieldLayout.stacked,
    this.labelTone = RefractionFieldLabelTone.standard,
    this.style,
    super.initialValue,
    super.validator,
    super.onSaved,
    super.onReset,
    super.forceErrorText,
    super.enabled,
    super.autovalidateMode,
  }) : super(
         builder: (field) {
           final form = field.context
               .dependOnInheritedWidgetOfExactType<RefractionFormScope>();
           final ofForm = RefractionComponentStyle.resolve(
             field.context,
             form?.formState.widget.style,
           )?.fieldStyle;
           final look = style?.merge(ofForm) ?? ofForm;
           return RefractionField(
             label: label,
             hint: hint,
             hintStaysWithError: true,
             error: field.errorText,
             required: required,
             optional: optional,
             optionalLabel: optionalLabel,
             layout: layout,
             labelTone: labelTone,
             // As the label after a disabled control of a form on the web. The
             // theme's own style comes before this.
             style:
                 RefractionComponentStyle.resolve(
                   field.context,
                   look,
                 )?.merge(_formFieldDefaults) ??
                 _formFieldDefaults,
             child: builder(field),
           );
         },
       );

  @override
  FormFieldState<T> createState() => _RefractionFormFieldState<T>();
}

class _RefractionFormFieldState<T> extends FormFieldState<T> {
  String? _said;

  @override
  bool validate() {
    final valid = super.validate();
    // A form that validates its fields says the first error by itself, and not
    // the others: a person hears those on the way through the fields.
    if (Form.maybeOf(context) != null) _said = errorText;
    return valid;
  }

  @override
  void didChange(T? value) {
    super.didChange(value);
    final form = context
        .getInheritedWidgetOfExactType<RefractionFormScope>()
        ?.formState;
    // Not [validate], which holds that the form says the error.
    if (form != null && form._submitted) super.validate();
  }

  @override
  Widget build(BuildContext context) {
    if (!hasError) _said = null;
    return FieldErrorIsSaid(error: _said, child: super.build(context));
  }
}

/// A [RefractionFormField] for text, in a [RefractionInput], a
/// [RefractionTextarea] or a [RefractionPasswordInput].
///
/// The value is the text of the controller that the [builder] is given.
///
/// ```dart
/// RefractionTextFormField(
///   label: 'Work email',
///   required: true,
///   validator: (text) =>
///       text!.contains('@') ? null : 'Enter an address such as ada@example.com.',
///   onSaved: (text) => account.email = text!,
///   builder: (context, controller) => RefractionInput(
///     controller: controller,
///     keyboardType: TextInputType.emailAddress,
///     onSubmitted: (_) => RefractionForm.of(context)?.submit(),
///   ),
/// )
/// ```
class RefractionTextFormField extends RefractionFormField<String> {
  /// Holds the text, to read or change it from outside. Its text at the start is
  /// the one that a reset brings back.
  final TextEditingController? controller;

  /// Creates a field whose [builder] puts the controller in a text control. The
  /// [initialValue] is for a field without a [controller].
  RefractionTextFormField({
    super.key,
    required super.label,
    required Widget Function(
      BuildContext context,
      TextEditingController controller,
    )
    builder,
    this.controller,
    String? initialValue,
    super.hint,
    super.required,
    super.optional,
    super.optionalLabel,
    super.layout,
    super.labelTone,
    super.style,
    super.validator,
    super.onSaved,
    super.onReset,
    super.forceErrorText,
    super.enabled,
    super.autovalidateMode,
  }) : assert(controller == null || initialValue == null),
       super(
         initialValue: controller?.text ?? initialValue ?? '',
         builder: (field) => builder(
           field.context,
           (field as _RefractionTextFormFieldState)._controller,
         ),
       );

  @override
  FormFieldState<String> createState() => _RefractionTextFormFieldState();
}

class _RefractionTextFormFieldState extends _RefractionFormFieldState<String> {
  late final String _first;
  TextEditingController? _own;

  TextEditingController get _controller =>
      (widget as RefractionTextFormField).controller ?? _own!;

  @override
  void initState() {
    super.initState();
    _first = widget.initialValue!;
    if ((widget as RefractionTextFormField).controller == null) {
      _own = TextEditingController(text: _first);
    }
    _controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(RefractionTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = (widget as RefractionTextFormField).controller;
    if (controller == oldWidget.controller) return;
    final old = oldWidget.controller ?? _own!;
    old.removeListener(_onText);
    _own?.dispose();
    _own = controller == null ? TextEditingController(text: old.text) : null;
    _controller.addListener(_onText);
    setValue(_controller.text);
  }

  @override
  void dispose() {
    (widget as RefractionTextFormField).controller?.removeListener(_onText);
    _own?.dispose();
    super.dispose();
  }

  void _onText() {
    // Also told of a move of the cursor.
    if (_controller.text != value) didChange(_controller.text);
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (_controller.text != value) _controller.text = value ?? '';
  }

  @override
  void reset() {
    _controller.text = _first;
    super.reset();
    setValue(_first);
  }
}

/// What went wrong, right under the form.
class _FormError extends StatelessWidget {
  final String message;
  final RefractionFormStyle? style;

  const _FormError({required this.message, required this.style});

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final color = style?.errorColor ?? colors.destructiveText;
    final text = data.resolvedTypography.body
        .copyWith(
          fontWeight: FontWeight.w500,
          height: _errorLine / data.resolvedTypography.body.fontSize!,
        )
        .merge(style?.errorTextStyle)
        .copyWith(color: color);
    final line =
        MediaQuery.textScalerOf(context).scale(text.fontSize!) *
        (text.height ?? 1);

    return Padding(
      padding: EdgeInsets.only(top: style?.errorGap ?? data.spacingLg),
      // A screen reader says it as soon as it is there.
      // In a browser it is an alert, which is live by itself and may not be told
      // it is a second time.
      child: Semantics(
        container: true,
        liveRegion: !kIsWeb,
        role: kIsWeb ? SemanticsRole.alert : null,
        child: Container(
          padding: style?.errorPadding ?? EdgeInsets.all(data.spacingMd),
          decoration: BoxDecoration(
            color:
                style?.errorBackground ??
                colors.destructiveText.withValues(alpha: 0.1),
            borderRadius:
                style?.errorBorderRadius ??
                BorderRadius.circular(data.radiusSm),
            border: Border.all(
              color:
                  style?.errorBorderColor ??
                  colors.destructiveText.withValues(alpha: 0.2),
              width: style?.errorBorderWidth ?? data.borderWidth,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: data.spacingSm,
            children: [
              // In the middle of the first line.
              SizedBox(
                height: line,
                child: RefractionIcon(
                  RefractionIcons.alertCircle,
                  size: _iconSize,
                  color: color,
                ),
              ),
              Expanded(child: Text(message, style: text)),
            ],
          ),
        ),
      ),
    );
  }
}

const _formFieldDefaults = RefractionFieldStyle(labelDisabledOpacity: 0.7);

const double _iconSize = 16;

const double _errorLine = 20;

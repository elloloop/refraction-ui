import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import '../internal/card_surface.dart';
import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../internal/choice_mark.dart';
import '../internal/focus_ring.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'alert.dart';
import 'button.dart';
import 'radio.dart';
import 'separator.dart';

/// The look of a [RefractionPayment], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionPaymentStyle
    extends RefractionComponentStyle<RefractionPaymentStyle> {
  /// The headings, on top of the theme's title style.
  final TextStyle? headingStyle;

  /// What is bought and what it costs, on top of the theme's body style.
  final TextStyle? itemStyle;

  /// What is said about an item or a payment method, on top of the theme's
  /// caption style.
  final TextStyle? descriptionStyle;

  /// The subtotal, the tax and the shipping, on top of the theme's body style.
  final TextStyle? summaryStyle;

  /// The names in front of those amounts, on top of [summaryStyle].
  final TextStyle? summaryLabelStyle;

  /// The total, on top of the theme's title style.
  final TextStyle? totalStyle;

  /// The lines around the sums.
  final RefractionSeparatorStyle? separator;

  /// The room between the summary, the methods and the button.
  final double? sectionSpacing;

  /// The fill of a payment method.
  final Color? methodBackground;

  /// The fill of a method under the pointer. Defaults to [methodBackground].
  final Color? methodHoverBackground;

  /// The fill of the chosen method.
  final Color? methodSelectedBackground;

  /// The outline of a method.
  final Color? methodBorderColor;

  /// The outline of a method under the pointer. Defaults to
  /// [methodBorderColor].
  final Color? methodHoverBorderColor;

  /// The outline of the chosen method.
  final Color? methodSelectedBorderColor;

  /// The width of the outline of a method.
  final double? methodBorderWidth;

  /// The width of the outline of the chosen method. It takes no room.
  final double? methodSelectedBorderWidth;

  /// The corners of a method.
  final BorderRadius? methodBorderRadius;

  /// The room inside a method.
  final EdgeInsetsGeometry? methodPadding;

  /// The room between two methods.
  final double? methodSpacing;

  /// The shadows around a method.
  final List<BoxShadow>? methodShadow;

  /// The names of the methods, on top of the theme's body style.
  final TextStyle? methodStyle;

  /// The icons of the methods.
  final Color? methodIconColor;

  /// The ring around the method that has the keyboard's focus.
  final Color? focusRingColor;

  /// The circles, on top of the theme's own [RefractionRadioStyle].
  final RefractionRadioStyle? radio;

  /// The message that a payment failed, on top of the theme's own
  /// [RefractionAlertStyle].
  final RefractionAlertStyle? error;

  /// The button that pays, on top of the theme's own [RefractionButtonStyle].
  final RefractionButtonStyle? button;

  /// Creates a style. Everything is optional.
  const RefractionPaymentStyle({
    this.headingStyle,
    this.itemStyle,
    this.descriptionStyle,
    this.summaryStyle,
    this.summaryLabelStyle,
    this.totalStyle,
    this.separator,
    this.sectionSpacing,
    this.methodBackground,
    this.methodHoverBackground,
    this.methodSelectedBackground,
    this.methodBorderColor,
    this.methodHoverBorderColor,
    this.methodSelectedBorderColor,
    this.methodBorderWidth,
    this.methodSelectedBorderWidth,
    this.methodBorderRadius,
    this.methodPadding,
    this.methodSpacing,
    this.methodShadow,
    this.methodStyle,
    this.methodIconColor,
    this.focusRingColor,
    this.radio,
    this.error,
    this.button,
  });

  @override
  RefractionPaymentStyle merge(RefractionPaymentStyle? other) {
    if (other == null) return this;
    TextStyle? text(TextStyle? mine, TextStyle? theirs) =>
        theirs?.merge(mine) ?? mine;
    return RefractionPaymentStyle(
      headingStyle: text(headingStyle, other.headingStyle),
      itemStyle: text(itemStyle, other.itemStyle),
      descriptionStyle: text(descriptionStyle, other.descriptionStyle),
      summaryStyle: text(summaryStyle, other.summaryStyle),
      summaryLabelStyle: text(summaryLabelStyle, other.summaryLabelStyle),
      totalStyle: text(totalStyle, other.totalStyle),
      separator: separator?.merge(other.separator) ?? other.separator,
      sectionSpacing: sectionSpacing ?? other.sectionSpacing,
      methodBackground: methodBackground ?? other.methodBackground,
      methodHoverBackground:
          methodHoverBackground ??
          methodBackground ??
          other.methodHoverBackground,
      methodSelectedBackground:
          methodSelectedBackground ?? other.methodSelectedBackground,
      methodBorderColor: methodBorderColor ?? other.methodBorderColor,
      methodHoverBorderColor:
          methodHoverBorderColor ??
          methodBorderColor ??
          other.methodHoverBorderColor,
      methodSelectedBorderColor:
          methodSelectedBorderColor ?? other.methodSelectedBorderColor,
      methodBorderWidth: methodBorderWidth ?? other.methodBorderWidth,
      methodSelectedBorderWidth:
          methodSelectedBorderWidth ?? other.methodSelectedBorderWidth,
      methodBorderRadius: methodBorderRadius ?? other.methodBorderRadius,
      methodPadding: methodPadding ?? other.methodPadding,
      methodSpacing: methodSpacing ?? other.methodSpacing,
      methodShadow: methodShadow ?? other.methodShadow,
      methodStyle: text(methodStyle, other.methodStyle),
      methodIconColor: methodIconColor ?? other.methodIconColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      radio: radio?.merge(other.radio) ?? other.radio,
      error: error?.merge(other.error) ?? other.error,
      button: button?.merge(other.button) ?? other.button,
    );
  }
}

/// Represents a single item in the payment summary.
class RefractionPaymentItem {
  final String id;
  final String name;
  final String? description;
  final double price;
  final int quantity;

  const RefractionPaymentItem({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.quantity = 1,
  });

  double get total => price * quantity;
}

/// Represents a payment method option.
class RefractionPaymentMethod {
  final String id;
  final String title;
  final String? description;
  final Widget? icon;

  const RefractionPaymentMethod({
    required this.id,
    required this.title,
    this.description,
    this.icon,
  });
}

/// A checkout: what is bought and what it costs, how to pay, and the button
/// that pays.
///
/// Tab stops at the payment methods once, at the chosen one; the arrow keys,
/// Home and End choose another.
class RefractionPayment extends StatefulWidget {
  final List<RefractionPaymentItem> items;
  final double taxAmount;
  final double shippingAmount;
  final String currency;
  final String currencySymbol;

  final List<RefractionPaymentMethod> paymentMethods;
  final String? initialPaymentMethodId;
  final ValueChanged<String>? onPaymentMethodChanged;

  final VoidCallback? onSubmit;
  final String submitButtonText;
  final bool isProcessing;
  final String? errorText;

  /// The look of this one payment, before the theme's own payment style.
  final RefractionPaymentStyle? style;

  const RefractionPayment({
    super.key,
    required this.items,
    this.taxAmount = 0.0,
    this.shippingAmount = 0.0,
    this.currency = 'USD',
    this.currencySymbol = '\$',
    this.paymentMethods = const [],
    this.initialPaymentMethodId,
    this.onPaymentMethodChanged,
    this.onSubmit,
    this.submitButtonText = 'Pay',
    this.isProcessing = false,
    this.errorText,
    this.style,
  });

  @override
  State<RefractionPayment> createState() => _RefractionPaymentState();
}

class _RefractionPaymentState extends State<RefractionPayment> {
  final _keys = ChoiceKeys();
  String? _selectedMethodId;

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _selectedMethodId = widget.initialPaymentMethodId;
    if (_selectedMethodId == null && widget.paymentMethods.isNotEmpty) {
      _selectedMethodId = widget.paymentMethods.first.id;
    }
  }

  @override
  void didUpdateWidget(RefractionPayment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.paymentMethods != oldWidget.paymentMethods) {
      if (!widget.paymentMethods.any((m) => m.id == _selectedMethodId)) {
        setState(() {
          _selectedMethodId = widget.paymentMethods.isNotEmpty
              ? widget.paymentMethods.first.id
              : null;
        });
      }
    }
  }

  void _handleMethodChanged(String id) {
    if (id != _selectedMethodId) {
      setState(() {
        _selectedMethodId = id;
      });
      widget.onPaymentMethodChanged?.call(id);
    }
  }

  double get _subtotal => widget.items.fold(0, (sum, item) => sum + item.total);
  double get _total => _subtotal + widget.taxAmount + widget.shippingAmount;

  String _formatCurrency(double amount) {
    return '${widget.currencySymbol}${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final headingStyle = data.resolvedTypography.title
        .copyWith(color: data.colors.foreground)
        .merge(style?.headingStyle);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: style?.sectionSpacing ?? data.spacingXl,
      children: [
        if (widget.items.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: data.spacingLg,
            children: [
              _Heading('Order Summary', style: headingStyle),
              _buildSummary(data, style),
            ],
          ),
        if (widget.paymentMethods.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: data.spacingMd,
            children: [
              _Heading('Payment Method', style: headingStyle),
              _buildMethods(data, style),
            ],
          ),
        if (widget.errorText case final error?)
          RefractionAlert(
            variant: RefractionAlertVariant.destructive,
            icon: const Icon(Icons.error_outline),
            title: error,
            style: style?.error,
          ),
        RefractionButton(
          onPressed: widget.isProcessing ? null : widget.onSubmit,
          isLoading: widget.isProcessing,
          style: style?.button,
          child: Text(
            '${widget.submitButtonText} - ${_formatCurrency(_total)}',
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(
    RefractionThemeData data,
    RefractionPaymentStyle? style,
  ) {
    final colors = data.colors;
    final type = data.resolvedTypography;
    // Figures of one width, so that the amounts line up under each other.
    const figures = [FontFeature.tabularFigures()];
    final itemStyle = type.body
        .copyWith(
          color: colors.foreground,
          fontWeight: type.label.fontWeight,
          fontFeatures: figures,
        )
        .merge(style?.itemStyle);
    final descriptionStyle = type.caption
        .copyWith(color: colors.mutedForeground, fontFeatures: figures)
        .merge(style?.descriptionStyle);
    final summaryStyle = type.body
        .copyWith(color: colors.foreground, fontFeatures: figures)
        .merge(style?.summaryStyle);
    final summaryLabelStyle = summaryStyle
        .copyWith(color: colors.mutedForeground)
        .merge(style?.summaryLabelStyle);
    final totalStyle = type.title
        .copyWith(color: colors.foreground, fontFeatures: figures)
        .merge(style?.totalStyle);
    final separator = RefractionSeparator(style: style?.separator);

    Widget sum(String label, double amount) => _Line(
      amount: Text(_formatCurrency(amount), style: summaryStyle),
      child: Text(label, style: summaryLabelStyle),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: data.spacingLg,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: data.spacingMd,
          children: [
            for (final item in widget.items)
              _Line(
                amount: Text(_formatCurrency(item.total), style: itemStyle),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: itemStyle),
                    if (item.description case final description?)
                      Text(description, style: descriptionStyle),
                    if (item.quantity > 1)
                      Text(
                        '${item.quantity} × ${_formatCurrency(item.price)}',
                        style: descriptionStyle,
                      ),
                  ],
                ),
              ),
          ],
        ),
        separator,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: data.spacingSm,
          children: [
            sum('Subtotal', _subtotal),
            if (widget.taxAmount > 0) sum('Tax', widget.taxAmount),
            if (widget.shippingAmount > 0)
              sum('Shipping', widget.shippingAmount),
          ],
        ),
        separator,
        _Line(
          amount: Text(_formatCurrency(_total), style: totalStyle),
          child: Text('Total', style: totalStyle),
        ),
      ],
    );
  }

  Widget _buildMethods(
    RefractionThemeData data,
    RefractionPaymentStyle? style,
  ) {
    final methods = widget.paymentMethods;
    _keys.update(
      count: methods.length,
      chosen: methods.indexWhere((method) => method.id == _selectedMethodId),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      child: ChoiceKeyListener(
        onKeyEvent: (_, event) => _keys.onKey(
          event,
          direction: Directionality.of(context),
          onMove: (index) => _handleMethodChanged(methods[index].id),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: style?.methodSpacing ?? data.spacingSm,
          children: [
            for (final (index, method) in methods.indexed)
              _buildMethod(
                data,
                style,
                method,
                focusNode: _keys[index],
                chosen: method.id == _selectedMethodId,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethod(
    RefractionThemeData data,
    RefractionPaymentStyle? style,
    RefractionPaymentMethod method, {
    required FocusNode focusNode,
    required bool chosen,
  }) {
    final colors = data.colors;
    final type = data.resolvedTypography;
    final radius =
        style?.methodBorderRadius ?? BorderRadius.circular(data.radiusLg);
    final background = style?.methodBackground ?? colors.background;
    final nameStyle = type.body
        .copyWith(color: colors.foreground, fontWeight: type.label.fontWeight)
        .merge(style?.methodStyle);
    final descriptionStyle = type.caption
        .copyWith(color: colors.mutedForeground)
        .merge(style?.descriptionStyle);

    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: chosen,
        enabled: true,
        child: ChoiceArea(
          focusNode: focusNode,
          onPressed: () => _handleMethodChanged(method.id),
          builder: (context, hovered, focused) => DecoratedBox(
            position: DecorationPosition.foreground,
            decoration:
                focusRing(
                  shown: focused,
                  color: style?.focusRingColor ?? colors.ring,
                  width: data.focusRingWidth,
                  borderRadius: radius,
                ) ??
                const BoxDecoration(),
            child: AnimatedContainer(
              duration: motionOf(context),
              curve: data.motionCurve,
              padding: style?.methodPadding ?? EdgeInsets.all(data.spacingLg),
              decoration: cardSurface(
                data,
                background: chosen
                    ? style?.methodSelectedBackground ??
                          Color.alphaBlend(
                            colors.primary.withValues(alpha: 0.05),
                            background,
                          )
                    : hovered
                    ? style?.methodHoverBackground ??
                          style?.methodBackground ??
                          cardHover(data, background)
                    : background,
                borderColor: hovered
                    ? style?.methodHoverBorderColor ?? style?.methodBorderColor
                    : style?.methodBorderColor,
                // The outline says where a method can be pressed, also in a
                // theme that draws none.
                borderWidth:
                    style?.methodBorderWidth ?? math.max(1, data.borderWidth),
                borderRadius: radius,
                shadow: style?.methodShadow ?? const [],
              ),
              foregroundDecoration: chosen
                  ? cardRing(
                      data,
                      color: style?.methodSelectedBorderColor ?? colors.primary,
                      width: style?.methodSelectedBorderWidth,
                      borderRadius: radius,
                    )
                  : null,
              child: Row(
                spacing: data.spacingMd,
                children: [
                  if (method.icon case final icon?)
                    IconTheme.merge(
                      data: IconThemeData(
                        size: 20,
                        color: style?.methodIconColor ?? colors.mutedForeground,
                      ),
                      child: icon,
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(method.title, style: nameStyle),
                        if (method.description case final description?)
                          Text(description, style: descriptionStyle),
                      ],
                    ),
                  ),
                  RadioMark(
                    chosen: chosen,
                    hovered: hovered,
                    // The ring goes around the whole method.
                    focused: false,
                    style: RefractionComponentStyle.resolve(
                      context,
                      style?.radio,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;
  final TextStyle style;

  const _Heading(this.text, {required this.style});

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(text, style: style));
}

/// What something costs, at the end of its line. Read out as one.
class _Line extends StatelessWidget {
  final Widget child;
  final Widget amount;

  const _Line({required this.child, required this.amount});

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: RefractionTheme.of(context).data.spacingLg,
      children: [
        Expanded(child: child),
        amount,
      ],
    ),
  );
}

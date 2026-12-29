import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/card_surface.dart';
import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../internal/choice_mark.dart';
import '../internal/focus_ring.dart';
import '../internal/theme_measures.dart';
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
  /// The fill of a [RefractionPaymentCard].
  final Color? background;

  /// The text of the card.
  final Color? foreground;

  /// The outline of the card.
  final Color? borderColor;

  /// The width of that outline.
  final double? borderWidth;

  /// The corners of the card.
  final BorderRadius? borderRadius;

  /// The shadows around the card.
  final List<BoxShadow>? shadow;

  /// The room inside the card.
  final EdgeInsetsGeometry? padding;

  /// The width that the card grows to. 448 by default.
  final double? width;

  /// The room under the header of the card and above its footer.
  final double? gap;

  /// The room between the title of the card and its description.
  final double? headerGap;

  /// The room between two fields of the card.
  final double? contentGap;

  /// The room between what stands in the footer of the card.
  final double? footerGap;

  /// The description of the card, on top of the theme's body style.
  final TextStyle? cardDescriptionStyle;

  /// How much is left of a card that is not enabled.
  final double? disabledOpacity;

  /// The title of the card and the headings, on top of the theme's title
  /// style.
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

  /// The room between two items of the summary.
  final double? itemSpacing;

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
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.width,
    this.gap,
    this.headerGap,
    this.contentGap,
    this.footerGap,
    this.cardDescriptionStyle,
    this.disabledOpacity,
    this.headingStyle,
    this.itemStyle,
    this.descriptionStyle,
    this.summaryStyle,
    this.summaryLabelStyle,
    this.totalStyle,
    this.separator,
    this.sectionSpacing,
    this.itemSpacing,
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
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      width: width ?? other.width,
      gap: gap ?? other.gap,
      headerGap: headerGap ?? other.headerGap,
      contentGap: contentGap ?? other.contentGap,
      footerGap: footerGap ?? other.footerGap,
      cardDescriptionStyle: text(
        cardDescriptionStyle,
        other.cardDescriptionStyle,
      ),
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      headingStyle: text(headingStyle, other.headingStyle),
      itemStyle: text(itemStyle, other.itemStyle),
      descriptionStyle: text(descriptionStyle, other.descriptionStyle),
      summaryStyle: text(summaryStyle, other.summaryStyle),
      summaryLabelStyle: text(summaryLabelStyle, other.summaryLabelStyle),
      totalStyle: text(totalStyle, other.totalStyle),
      separator: separator?.merge(other.separator) ?? other.separator,
      sectionSpacing: sectionSpacing ?? other.sectionSpacing,
      itemSpacing: itemSpacing ?? other.itemSpacing,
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

/// The web's line height of the words of a payment.
const _lineHeight = 1.5;

/// The web's line height of what is said under an item or a method.
const _detailHeight = 1.375;

/// The signs of the currencies that have one in American English, which is
/// how the web writes amounts unless it is told otherwise.
const _currencySigns = {
  'USD': r'$',
  'EUR': '€',
  'GBP': '£',
  'JPY': '¥',
  'CNY': 'CN¥',
  'INR': '₹',
  'KRW': '₩',
  'CAD': r'CA$',
  'AUD': r'A$',
  'NZD': r'NZ$',
  'HKD': r'HK$',
  'MXN': r'MX$',
  'BRL': r'R$',
  'ILS': '₪',
  'TWD': r'NT$',
  'PHP': '₱',
  'VND': '₫',
};

/// Currencies without hundredths.
const _wholeCurrencies = {
  'BIF',
  'CLP',
  'DJF',
  'GNF',
  'ISK',
  'JPY',
  'KMF',
  'KRW',
  'PYG',
  'RWF',
  'UGX',
  'VND',
  'VUV',
  'XAF',
  'XOF',
  'XPF',
};

/// Currencies with three decimals.
const _thousandthCurrencies = {'BHD', 'JOD', 'KWD', 'LYD', 'OMR', 'TND'};

/// The card of a checkout: a title, the fields, and a footer with the button
/// that pays. The fields are yours, or a [RefractionPayment] with the summary
/// and the payment methods.
///
/// ```dart
/// RefractionPaymentCard(
///   title: 'Payment details',
///   description: 'Enter your card to complete the purchase.',
///   enabled: !paying,
///   footer: [
///     RefractionButton(onPressed: pay, child: const Text(r'Pay $49.00')),
///   ],
///   children: const [
///     RefractionField(label: 'Card number', child: RefractionInput()),
///   ],
/// )
/// ```
class RefractionPaymentCard extends StatelessWidget {
  /// The title of the card, a heading to a screen reader.
  final String? title;

  /// A sentence under the title.
  final String? description;

  /// The fields, under each other.
  final List<Widget> children;

  /// What stands at the end, each as wide as the card.
  final List<Widget> footer;

  /// Whether the card can be used. Turn it off while the payment is on its
  /// way: the card dims, and neither a finger nor the keyboard can pay a
  /// second time.
  final bool enabled;

  /// The look of this one card, before the theme's own payment style.
  final RefractionPaymentStyle? style;

  /// Creates a card.
  const RefractionPaymentCard({
    super.key,
    this.title,
    this.description,
    this.children = const [],
    this.footer = const [],
    this.enabled = true,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final type = data.resolvedTypography;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final foreground = style?.foreground ?? data.colors.cardForeground;

    Widget column(double gap, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: children,
    );

    final card = Container(
      padding: style?.padding ?? EdgeInsets.all(data.cardPadding),
      decoration: cardSurface(
        data,
        background: style?.background,
        borderColor: style?.borderColor,
        borderWidth: style?.borderWidth,
        borderRadius: style?.borderRadius,
        shadow: style?.shadow,
      ),
      child: DefaultTextStyle.merge(
        style: type.body.copyWith(color: foreground, height: _lineHeight),
        child: column(style?.gap ?? data.spacingXl, [
          if (title != null || description != null)
            column(style?.headerGap ?? _headerGap, [
              if (title case final title?)
                _Heading(
                  title,
                  style: type.title
                      .copyWith(color: foreground)
                      .merge(style?.headingStyle),
                ),
              if (description case final description?)
                Text(
                  description,
                  style: type.body
                      .copyWith(
                        color: data.colors.mutedForeground,
                        height: _lineHeight,
                      )
                      .merge(style?.cardDescriptionStyle),
                ),
            ]),
          if (children.isNotEmpty)
            column(style?.contentGap ?? data.spacingLg, children),
          if (footer.isNotEmpty)
            column(style?.footerGap ?? data.spacingMd, footer),
        ]),
      ),
    );

    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: style?.width ?? _width),
        child: ExcludeFocus(
          excluding: !enabled,
          child: IgnorePointer(
            ignoring: !enabled,
            child: AnimatedOpacity(
              duration: motionOf(context),
              opacity: enabled
                  ? 1
                  : style?.disabledOpacity ?? data.disabledOpacity,
              // As the web's inert card: a screen reader does not find
              // what cannot be used.
              child: ExcludeSemantics(excluding: !enabled, child: card),
            ),
          ),
        ),
      ),
    );
  }

  static const _width = 448.0;
  static const _headerGap = 6.0;
}

/// The words of a [RefractionPayment].
class RefractionPaymentLabels {
  final String orderSummary;
  final String paymentMethod;
  final String subtotal;
  final String tax;
  final String shipping;
  final String total;

  /// Creates the words. What is left out is in English.
  const RefractionPaymentLabels({
    this.orderSummary = 'Order Summary',
    this.paymentMethod = 'Payment Method',
    this.subtotal = 'Subtotal',
    this.tax = 'Tax',
    this.shipping = 'Shipping',
    this.total = 'Total',
  });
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

  /// The code of the currency, such as `EUR`. Amounts are written with its
  /// sign, or with the code where it has none.
  final String currency;

  /// What stands in front of an amount, in place of the sign of [currency].
  final String? currencySymbol;

  /// Writes an amount in your own way, such as in the form of a language, in
  /// place of the sign, the grouped thousands and the decimals.
  final String Function(double amount)? formatAmount;

  /// The words of the summary and the headings.
  final RefractionPaymentLabels labels;

  final List<RefractionPaymentMethod> paymentMethods;
  final String? initialPaymentMethodId;

  /// The chosen method, when your code keeps track of it. A press then only
  /// asks, through [onPaymentMethodChanged].
  final String? paymentMethodId;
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
    this.currencySymbol,
    this.formatAmount,
    this.labels = const RefractionPaymentLabels(),
    this.paymentMethods = const [],
    this.initialPaymentMethodId,
    this.paymentMethodId,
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

  /// The given method, or the one the person chose while it is offered, or
  /// the first. The choice is kept while the methods are not there.
  String? get _current {
    final given = widget.paymentMethodId;
    if (given != null) return given;
    final methods = widget.paymentMethods;
    return methods.any((method) => method.id == _selectedMethodId)
        ? _selectedMethodId
        : methods.firstOrNull?.id;
  }

  @override
  void initState() {
    super.initState();
    _selectedMethodId = widget.initialPaymentMethodId;
  }

  void _handleMethodChanged(String id) {
    if (id == _current) return;
    if (widget.paymentMethodId == null) setState(() => _selectedMethodId = id);
    widget.onPaymentMethodChanged?.call(id);
  }

  double get _subtotal => widget.items.fold(0, (sum, item) => sum + item.total);
  double get _total => _subtotal + widget.taxAmount + widget.shippingAmount;

  String _formatCurrency(double amount) =>
      widget.formatAmount?.call(amount) ?? _written(amount);

  /// As `$1,349.60`.
  String _written(double amount) {
    final code = widget.currency.toUpperCase();
    final sign = widget.currencySymbol ?? _currencySigns[code] ?? '$code\u00a0';
    final decimals = _wholeCurrencies.contains(code)
        ? 0
        : _thousandthCurrencies.contains(code)
        ? 3
        : 2;
    final digits = amount.abs().toStringAsFixed(decimals);
    final point = digits.indexOf('.');
    final whole = point < 0 ? digits : digits.substring(0, point);
    final grouped = whole.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => ',',
    );
    final minus = amount < 0 && digits.contains(RegExp('[1-9]')) ? '-' : '';
    return '$minus$sign$grouped${digits.substring(whole.length)}';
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
          Semantics(
            container: true,
            explicitChildNodes: true,
            role: SemanticsRole.region,
            label: widget.labels.orderSummary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: data.spacingLg,
              children: [
                _Heading(widget.labels.orderSummary, style: headingStyle),
                _buildSummary(data, style),
              ],
            ),
          ),
        if (widget.paymentMethods.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: data.spacingMd,
            children: [
              _Heading(widget.labels.paymentMethod, style: headingStyle),
              _buildMethods(data, style),
            ],
          ),
        if (widget.errorText case final error?)
          RefractionAlert(
            variant: RefractionAlertVariant.destructive,
            title: error,
            style: style?.error,
          ),
        RefractionButton(
          onPressed: widget.isProcessing ? null : widget.onSubmit,
          isLoading: widget.isProcessing,
          style: style?.button,
          child: Text(
            '${widget.submitButtonText} - ${_formatCurrency(_total)}',
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
            ),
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
          height: _lineHeight,
        )
        .merge(style?.itemStyle);
    final descriptionStyle = type.caption
        .copyWith(
          color: colors.mutedForeground,
          fontFeatures: figures,
          height: _detailHeight,
        )
        .merge(style?.descriptionStyle);
    final summaryStyle = type.body
        .copyWith(
          color: colors.foreground,
          fontFeatures: figures,
          height: _lineHeight,
        )
        .merge(style?.summaryStyle);
    final summaryLabelStyle = summaryStyle
        .copyWith(color: colors.mutedForeground)
        .merge(style?.summaryLabelStyle);
    final totalStyle = type.title
        .copyWith(color: colors.foreground, fontFeatures: figures)
        .merge(style?.totalStyle);
    final separator = RefractionSeparator(style: style?.separator);

    Widget lines(double spacing, List<Widget> children) => Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.list,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: children,
      ),
    );

    Widget sum(String label, double amount) => _Line(
      listed: true,
      amount: Text(_formatCurrency(amount), style: summaryStyle),
      child: Text(label, style: summaryLabelStyle),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: data.spacingLg,
      children: [
        lines(style?.itemSpacing ?? data.spacingMd, [
          for (final item in widget.items)
            _Line(
              listed: true,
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
        ]),
        separator,
        lines(data.spacingMd, [
          sum(widget.labels.subtotal, _subtotal),
          if (widget.taxAmount > 0) sum(widget.labels.tax, widget.taxAmount),
          if (widget.shippingAmount > 0)
            sum(widget.labels.shipping, widget.shippingAmount),
        ]),
        separator,
        _Line(
          amount: Text(_formatCurrency(_total), style: totalStyle),
          child: Text(widget.labels.total, style: totalStyle),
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
      chosen: methods.indexWhere((method) => method.id == _current),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      label: widget.labels.paymentMethod,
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
                chosen: method.id == _current,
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
        .copyWith(color: colors.mutedForeground, height: _detailHeight)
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
                borderWidth: style?.methodBorderWidth ?? data.lineWidth,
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
                    // The whole method answers the pointer, not its circle.
                    hovered: false,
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
      Semantics(header: true, headingLevel: 3, child: Text(text, style: style));
}

/// What something costs, at the end of its line. Read out as one.
class _Line extends StatelessWidget {
  final Widget child;
  final Widget amount;

  /// Whether it is one entry of a list.
  final bool listed;

  const _Line({required this.child, required this.amount, this.listed = false});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    role: listed ? SemanticsRole.listItem : SemanticsRole.none,
    child: MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: RefractionTheme.of(context).data.spacingLg,
        children: [
          Expanded(child: child),
          amount,
        ],
      ),
    ),
  );
}

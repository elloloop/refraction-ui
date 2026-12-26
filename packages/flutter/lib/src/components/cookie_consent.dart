import 'package:flutter/material.dart';

import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../internal/rise_in.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'badge.dart';
import 'button.dart';
import 'switch.dart';

/// A category of cookies for user consent.
class CookieCategory {
  final String id;
  final String label;
  final String? description;
  final bool required;

  const CookieCategory({
    required this.id,
    required this.label,
    this.description,
    this.required = false,
  });
}

/// The state model for the cookie consent UI.
class CookieConsentState {
  final bool consented;
  final bool open;
  final Map<String, bool> preferences;
  final List<CookieCategory> categories;

  const CookieConsentState({
    required this.consented,
    required this.open,
    required this.preferences,
    required this.categories,
  });

  CookieConsentState copyWith({
    bool? consented,
    bool? open,
    Map<String, bool>? preferences,
    List<CookieCategory>? categories,
  }) {
    return CookieConsentState(
      consented: consented ?? this.consented,
      open: open ?? this.open,
      preferences: preferences ?? this.preferences,
      categories: categories ?? this.categories,
    );
  }
}

/// Headless controller managing the cookie consent logic.
class CookieConsentController extends ValueNotifier<CookieConsentState> {
  static const List<CookieCategory> defaultCategories = [
    CookieCategory(
      id: 'necessary',
      label: 'Strictly necessary',
      description: 'Required for the site to function. Always on.',
      required: true,
    ),
    CookieCategory(
      id: 'preferences',
      label: 'Preferences',
      description: 'Remembers your settings and choices.',
    ),
    CookieCategory(
      id: 'analytics',
      label: 'Analytics',
      description: 'Helps us understand how the site is used.',
    ),
    CookieCategory(
      id: 'marketing',
      label: 'Marketing',
      description: 'Used to personalize ads and measure campaigns.',
    ),
  ];

  CookieConsentController({
    List<CookieCategory>? categories,
    Map<String, bool>? initialPreferences,
    bool initialConsented = false,
    bool initialOpen = true,
  }) : super(
         CookieConsentState(
           consented: initialConsented,
           open: initialConsented ? false : initialOpen,
           preferences:
               initialPreferences ?? _baseline(categories ?? defaultCategories),
           categories: categories ?? defaultCategories,
         ),
       );

  static Map<String, bool> _baseline(List<CookieCategory> categories) {
    final prefs = <String, bool>{};
    for (final cat in categories) {
      prefs[cat.id] = cat.required;
    }
    return prefs;
  }

  void acceptAll() {
    final prefs = <String, bool>{};
    for (final cat in value.categories) {
      prefs[cat.id] = true;
    }
    savePreferences(prefs);
  }

  void rejectAll() {
    savePreferences(_baseline(value.categories));
  }

  void savePreferences(Map<String, bool> prefs) {
    final merged = Map<String, bool>.from(_baseline(value.categories))
      ..addAll(prefs);
    for (final cat in value.categories) {
      if (cat.required) {
        merged[cat.id] = true;
      }
    }
    value = value.copyWith(preferences: merged, consented: true, open: false);
  }

  void setPreference(String id, bool val) {
    final cat = value.categories.firstWhere(
      (c) => c.id == id,
      orElse: () => const CookieCategory(id: '', label: ''),
    );
    if (cat.id.isEmpty || cat.required) return;

    final newPrefs = Map<String, bool>.from(value.preferences);
    newPrefs[id] = val;
    value = value.copyWith(preferences: newPrefs);
  }

  void reset() {
    value = value.copyWith(
      preferences: _baseline(value.categories),
      consented: false,
      open: true,
    );
  }

  void openSettings() {
    if (value.open) return;
    value = value.copyWith(open: true);
  }

  void close() {
    if (!value.open) return;
    value = value.copyWith(open: false);
  }
}

/// Where the cookie consent banner is anchored.
enum RefractionCookieConsentPosition { bottom, top }

/// The look of a [RefractionCookieConsent], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. Its buttons, switches
/// and badge follow the theme's own styles for those.
class RefractionCookieConsentStyle
    extends RefractionComponentStyle<RefractionCookieConsentStyle> {
  /// The fill.
  final Color? background;

  /// The titles and labels.
  final Color? foreground;

  /// The text under a title or a label.
  final Color? descriptionColor;

  /// The link to the policy. Defaults to [foreground].
  final Color? linkColor;

  /// The outline, and the lines between the categories.
  final Color? borderColor;

  /// The width of the outline.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadow.
  final List<BoxShadow>? shadow;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The room between the icon, the text and the buttons.
  final double? gap;

  /// The most it is wide.
  final double? maxWidth;

  /// The room between the banner and the edges of the screen.
  final EdgeInsetsGeometry? margin;

  /// The titles, on top of the theme's body text. Their color is [foreground].
  final TextStyle? titleStyle;

  /// The name of a category, on top of the theme's body text. Its color is
  /// [foreground].
  final TextStyle? labelStyle;

  /// The banner's text, on top of the theme's body text. Its color is
  /// [descriptionColor].
  final TextStyle? descriptionStyle;

  /// The small lines in the settings, on top of the theme's caption. Their
  /// color is [descriptionColor].
  final TextStyle? captionStyle;

  /// The fill of the chip around the cookie.
  final Color? iconBackground;

  /// The width and height of that chip.
  final double? iconSize;

  /// The corners of that chip. It is a circle by default.
  final BorderRadius? iconRadius;

  /// Creates a style. Everything is optional.
  const RefractionCookieConsentStyle({
    this.background,
    this.foreground,
    this.descriptionColor,
    this.linkColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.gap,
    this.maxWidth,
    this.margin,
    this.titleStyle,
    this.labelStyle,
    this.descriptionStyle,
    this.captionStyle,
    this.iconBackground,
    this.iconSize,
    this.iconRadius,
  });

  @override
  RefractionCookieConsentStyle merge(RefractionCookieConsentStyle? other) {
    if (other == null) return this;
    return RefractionCookieConsentStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      descriptionColor: descriptionColor ?? other.descriptionColor,
      linkColor: linkColor ?? other.linkColor,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      maxWidth: maxWidth ?? other.maxWidth,
      margin: margin ?? other.margin,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      captionStyle: other.captionStyle?.merge(captionStyle) ?? captionStyle,
      iconBackground: iconBackground ?? other.iconBackground,
      iconSize: iconSize ?? other.iconSize,
      iconRadius: iconRadius ?? other.iconRadius,
    );
  }
}

/// A battery-included cookie consent banner/dialog.
///
/// Renders a responsive prompt to collect cookie consent preferences.
/// Powered by [CookieConsentController]. Can be placed in a `Stack`,
/// or will naturally size itself within a flex container.
class RefractionCookieConsent extends StatefulWidget {
  final CookieConsentController controller;
  final RefractionCookieConsentPosition position;
  final String title;
  final String description;
  final String? policyUrl;
  final String? policyLabel;
  final VoidCallback? onPolicyTap;

  /// The look of this one banner, before the theme's own cookie consent style.
  final RefractionCookieConsentStyle? style;

  const RefractionCookieConsent({
    super.key,
    required this.controller,
    this.position = RefractionCookieConsentPosition.bottom,
    this.title = 'We use cookies',
    this.description =
        'We use cookies to run the site, remember your preferences, and measure traffic. Choose which to allow.',
    this.policyUrl,
    this.policyLabel = 'Cookie policy',
    this.onPolicyTap,
    this.style,
  });

  @override
  State<RefractionCookieConsent> createState() =>
      _RefractionCookieConsentState();
}

class _RefractionCookieConsentState extends State<RefractionCookieConsent> {
  bool _settingsOpen = false;

  /// Around both views. A person on the keyboard stays inside the banner when
  /// one takes the place of the other.
  final FocusNode _views = FocusNode(skipTraversal: true);

  @override
  void dispose() {
    _views.dispose();
    super.dispose();
  }

  void _showSettings(bool shown) {
    final keyboardInside = _views.hasFocus;
    setState(() => _settingsOpen = shown);
    if (keyboardInside) _views.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<CookieConsentState>(
      valueListenable: widget.controller,
      builder: (context, state, child) {
        if (!state.open) return const SizedBox.shrink();

        final theme = RefractionTheme.of(context).data;
        final look = _Look(
          theme,
          RefractionComponentStyle.resolve(context, widget.style),
        );
        final style = look.style;
        final outline = style?.borderWidth ?? theme.borderWidth;
        final atBottom =
            widget.position == RefractionCookieConsentPosition.bottom;

        return SafeArea(
          child: Align(
            alignment: atBottom ? Alignment.bottomCenter : Alignment.topCenter,
            child: Padding(
              padding: style?.margin ?? EdgeInsets.all(theme.spacingLg),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: style?.maxWidth ?? 704),
                child: RiseIn(
                  from: atBottom ? 16 : -16,
                  child: Material(
                    type: MaterialType.transparency,
                    child: Semantics(
                      container: true,
                      explicitChildNodes: true,
                      child: Container(
                        decoration: BoxDecoration(
                          color: style?.background ?? theme.colors.popover,
                          borderRadius:
                              style?.borderRadius ??
                              BorderRadius.circular(theme.radiusLg),
                          border: outline > 0
                              ? Border.all(color: look.line, width: outline)
                              : null,
                          boxShadow: style?.shadow ?? theme.elevationLg,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: SingleChildScrollView(
                          child: Focus(
                            focusNode: _views,
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final padding =
                                    (style?.padding ?? const EdgeInsets.all(20))
                                        .resolve(Directionality.of(context));
                                // Large text needs more of the width.
                                final width =
                                    (constraints.maxWidth -
                                        padding.horizontal) /
                                    MediaQuery.textScalerOf(context).scale(1);
                                return _settingsOpen
                                    ? _settings(state, look, padding, width)
                                    : _prompt(look, padding, width);
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// [padding] around something that ends in a quiet button: that brings empty
  /// room of its own, below it or, [atStart] of a row, before it.
  EdgeInsets _aroundQuiet(EdgeInsets padding, {bool atStart = false}) {
    final own = atStart
        ? const EdgeInsetsDirectional.only(start: 16)
        : const EdgeInsetsDirectional.only(bottom: 8);
    return (padding - own.resolve(Directionality.of(context))).clamp(
          EdgeInsets.zero,
          EdgeInsetsGeometry.infinity,
        )
        as EdgeInsets;
  }

  /// The first view: the text, with the buttons beside it or, where that is
  /// too narrow, below.
  Widget _prompt(_Look look, EdgeInsets padding, double width) {
    final customize = RefractionButton(
      variant: RefractionButtonVariant.ghost,
      onPressed: () => _showSettings(true),
      child: const Text('Customize'),
    );
    final reject = RefractionButton(
      variant: RefractionButtonVariant.outline,
      onPressed: widget.controller.rejectAll,
      child: const Text('Reject all'),
    );
    final accept = RefractionButton(
      onPressed: widget.controller.acceptAll,
      child: const Text('Accept all'),
    );
    final gap = SizedBox.square(dimension: look.theme.spacingSm);
    final wide = width >= 560;

    final text = Row(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        _Cookie(look),
        SizedBox(width: look.gap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Semantics(
                header: true,
                child: Text(widget.title, style: look.title),
              ),
              _description(look),
            ],
          ),
        ),
      ],
    );

    if (wide) {
      return Padding(
        padding: padding,
        child: Row(
          children: [
            Expanded(child: text),
            SizedBox(width: look.gap),
            customize,
            gap,
            reject,
            gap,
            accept,
          ],
        ),
      );
    }
    return Padding(
      padding: _aroundQuiet(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: look.theme.spacingSm,
        children: [
          text,
          Padding(
            padding: EdgeInsets.only(top: look.theme.spacingSm),
            child: Row(
              children: [
                Expanded(child: reject),
                gap,
                Expanded(child: accept),
              ],
            ),
          ),
          customize,
        ],
      ),
    );
  }

  /// The text of the first view, with the link to the policy at its end.
  Widget _description(_Look look) {
    if (widget.policyUrl == null && widget.onPolicyTap == null) {
      return Text(widget.description, style: look.description);
    }
    final color = look.style?.linkColor ?? look.foreground;
    return Text.rich(
      TextSpan(
        text: '${widget.description} ',
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Pressable(
              link: true,
              onPressed: widget.onPolicyTap,
              builder: (context, hovered, focused) => DecoratedBox(
                position: DecorationPosition.foreground,
                decoration:
                    focusRing(
                      shown: focused,
                      color: look.theme.colors.ring,
                      width: look.theme.focusRingWidth,
                      borderRadius: BorderRadius.circular(look.theme.radiusSm),
                    ) ??
                    const BoxDecoration(),
                child: Text(
                  widget.policyLabel ?? '',
                  // The span around it has already scaled the text.
                  textScaler: TextScaler.noScaling,
                  style: look.description.copyWith(
                    color: color,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                    decorationColor: hovered
                        ? color
                        : color.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      style: look.description,
    );
  }

  /// The second view: a switch for each category.
  Widget _settings(
    CookieConsentState state,
    _Look look,
    EdgeInsets padding,
    double width,
  ) {
    final back = RefractionButton(
      variant: RefractionButtonVariant.ghost,
      onPressed: () => _showSettings(false),
      child: const Text('← Back'),
    );
    final accept = RefractionButton(
      variant: RefractionButtonVariant.outline,
      onPressed: widget.controller.acceptAll,
      child: const Text('Accept all'),
    );
    final save = RefractionButton(
      onPressed: () => widget.controller.savePreferences(state.preferences),
      child: const Text('Save preferences'),
    );
    final gap = SizedBox.square(dimension: look.theme.spacingSm);

    final wide = width >= 400;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: padding.copyWith(bottom: look.theme.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _Cookie(look),
                  SizedBox(width: look.gap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text('Cookie preferences', style: look.title),
                        ),
                        Text(
                          'Toggle the categories you want to allow.',
                          style: look.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: look.theme.spacingMd),
              for (final (index, category) in state.categories.indexed)
                _category(category, state.preferences, look, first: index == 0),
            ],
          ),
        ),
        Padding(
          padding: _aroundQuiet(padding, atStart: wide).copyWith(top: 0),
          child: wide
              ? Row(children: [back, const Spacer(), accept, gap, save])
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: look.theme.spacingSm,
                  children: [
                    if (width >= 280)
                      Row(
                        children: [
                          Expanded(flex: 2, child: accept),
                          gap,
                          Expanded(flex: 3, child: save),
                        ],
                      )
                    else ...[
                      save,
                      accept,
                    ],
                    back,
                  ],
                ),
        ),
      ],
    );
  }

  Widget _category(
    CookieCategory category,
    Map<String, bool> preferences,
    _Look look, {
    required bool first,
  }) {
    final description = category.description;
    return MergeSemantics(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: look.theme.spacingMd),
        decoration: BoxDecoration(
          border: first ? null : Border(top: BorderSide(color: look.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category.label, style: look.label),
                  if (description != null)
                    Text(description, style: look.caption),
                ],
              ),
            ),
            SizedBox(width: look.gap),
            category.required
                // Its outline keeps it a badge on any fill.
                ? const RefractionBadge(
                    variant: RefractionBadgeVariant.outline,
                    child: Text('Always on'),
                  )
                : RefractionSwitch(
                    value: preferences[category.id] ?? false,
                    onChanged: (value) =>
                        widget.controller.setPreference(category.id, value),
                  ),
          ],
        ),
      ),
    );
  }
}

/// What the parts of one banner are drawn with.
class _Look {
  _Look(this.theme, this.style);

  final RefractionThemeData theme;
  final RefractionCookieConsentStyle? style;

  Color get foreground => style?.foreground ?? theme.colors.popoverForeground;
  Color get line => style?.borderColor ?? theme.colors.border;
  double get gap => style?.gap ?? theme.spacingLg;

  late final TextStyle _body = theme.resolvedTypography.body;
  late final Color _muted =
      style?.descriptionColor ?? theme.colors.mutedForeground;

  late final TextStyle title = _body
      .copyWith(fontWeight: FontWeight.w600)
      .merge(style?.titleStyle)
      .copyWith(color: foreground);
  late final TextStyle label = _body
      .copyWith(fontWeight: FontWeight.w500)
      .merge(style?.labelStyle)
      .copyWith(color: foreground);
  late final TextStyle description = _body
      .merge(style?.descriptionStyle)
      .copyWith(color: _muted);
  late final TextStyle caption = theme.resolvedTypography.caption
      .merge(style?.captionStyle)
      .copyWith(color: _muted);
}

/// The cookie in its chip.
class _Cookie extends StatelessWidget {
  const _Cookie(this.look);

  final _Look look;

  @override
  Widget build(BuildContext context) {
    final _Look(:theme, :style) = look;
    final size = style?.iconSize ?? 40;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: style?.iconBackground ?? theme.colors.accent,
          borderRadius:
              style?.iconRadius ?? BorderRadius.circular(theme.radiusPill),
        ),
        child: Text(
          '🍪',
          textScaler: TextScaler.noScaling,
          style: theme.resolvedTypography.title.copyWith(
            fontSize: size / 2,
            height: 1,
          ),
        ),
      ),
    );
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/action_row.dart';
import '../internal/button_parts.dart';
import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
import '../internal/pressable.dart';
import '../internal/rise_in.dart';
import '../internal/theme_measures.dart';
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

/// Where an answer is kept between two visits: in the preferences of the
/// device, a file, or a service of your own.
///
/// The package brings none. Read what you keep before you make the
/// [CookieConsentController], so that [get] can answer at once.
abstract interface class CookieStorage {
  /// What is kept under [key], or null.
  String? get(String key);

  /// Keeps [value] under [key].
  void set(String key, String value);

  /// Forgets what is kept under [key].
  void remove(String key);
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

  /// Where the answer is kept between two visits. Without one it is forgotten
  /// with the controller.
  final CookieStorage? storage;

  /// The name the answer is kept under in [storage].
  final String storageKey;

  /// The version of your policy. A new one asks everybody again.
  final String? version;

  /// Called with the choices each time they are saved.
  final ValueChanged<Map<String, bool>>? onChanged;

  /// Starts from the answer in [storage]. Where there is none for this
  /// [version], it starts from the initial values.
  CookieConsentController({
    List<CookieCategory>? categories,
    Map<String, bool>? initialPreferences,
    bool initialConsented = false,
    bool initialOpen = true,
    this.storage,
    this.storageKey = 'rfr-cookie-consent',
    this.version,
    this.onChanged,
  }) : super(
         _start(
           categories ?? defaultCategories,
           _read(storage?.get(storageKey), version),
           initialPreferences,
           initialConsented,
           initialOpen,
         ),
       );

  static CookieConsentState _start(
    List<CookieCategory> categories,
    Map<String, bool>? kept,
    Map<String, bool>? initialPreferences,
    bool initialConsented,
    bool initialOpen,
  ) {
    final consented = kept != null || initialConsented;
    return CookieConsentState(
      consented: consented,
      open: !consented && initialOpen,
      preferences: _complete(categories, kept ?? initialPreferences),
      categories: categories,
    );
  }

  /// The choices in [text], as the web's cookie consent writes them too. Null
  /// without an answer to this [version].
  static Map<String, bool>? _read(String? text, String? version) {
    if (text == null) return null;
    final Object? kept;
    try {
      kept = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (kept is! Map || kept['version'] != version) return null;
    final preferences = kept['preferences'];
    if (preferences is! Map) return null;
    return {
      for (final MapEntry(:key, :value) in preferences.entries)
        '$key': value == true,
    };
  }

  /// [chosen] with every category in it: what it leaves out is off, and what
  /// is required is on.
  static Map<String, bool> _complete(
    List<CookieCategory> categories, [
    Map<String, bool>? chosen,
  ]) => {
    for (final category in categories) category.id: false,
    ...?chosen,
    for (final category in categories)
      if (category.required) category.id: true,
  };

  void acceptAll() {
    final prefs = <String, bool>{};
    for (final cat in value.categories) {
      prefs[cat.id] = true;
    }
    savePreferences(prefs);
  }

  void rejectAll() {
    savePreferences(const {});
  }

  void savePreferences(Map<String, bool> prefs) {
    final preferences = _complete(value.categories, prefs);
    storage?.set(
      storageKey,
      jsonEncode({
        if (version != null) 'version': version,
        'preferences': preferences,
      }),
    );
    value = value.copyWith(
      preferences: preferences,
      consented: true,
      open: false,
    );
    onChanged?.call(Map.of(preferences));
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

  /// Forgets the answer, also in [storage], and asks again.
  void reset() {
    storage?.remove(storageKey);
    value = value.copyWith(
      preferences: _complete(value.categories),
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

/// The words of a [RefractionCookieConsent] beside its title and text.
class RefractionCookieConsentLabels {
  /// What a screen reader calls the banner.
  final String banner;

  /// The button that opens the settings.
  final String customize;

  /// The button that allows only what is required.
  final String rejectAll;

  /// The button that allows everything.
  final String acceptAll;

  /// The heading of the settings.
  final String settingsTitle;

  /// The line under that heading.
  final String settingsDescription;

  /// Beside a required category, in the place of a switch.
  final String alwaysOn;

  /// The button that leads back from the settings.
  final String back;

  /// The button that saves what the switches say.
  final String save;

  /// Creates a set of words, English unless said otherwise.
  const RefractionCookieConsentLabels({
    this.banner = 'Cookie consent',
    this.customize = 'Customize',
    this.rejectAll = 'Reject all',
    this.acceptAll = 'Accept all',
    this.settingsTitle = 'Cookie preferences',
    this.settingsDescription = 'Toggle the categories you want to allow.',
    this.alwaysOn = 'Always on',
    this.back = '← Back',
    this.save = 'Save preferences',
  });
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

  /// The least room between the banner and the edges of the screen. Where the
  /// device needs more, as for a home bar, it is that.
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

  /// How long the banner takes to come in. Defaults to 250 ms.
  final Duration? duration;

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
    this.duration,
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
      duration: duration ?? other.duration,
    );
  }
}

/// A battery-included cookie consent banner/dialog.
///
/// Renders a responsive prompt to collect cookie consent preferences.
/// Powered by [CookieConsentController]. Can be placed in a `Stack`,
/// or will naturally size itself within a flex container.
///
/// ```dart
/// final consent = CookieConsentController(
///   version: '2026-01', // a new one asks everybody again
///   storage: myStorage, // a CookieStorage over what your app keeps things in
///   onChanged: (preferences) {
///     if (preferences['analytics']!) loadAnalytics();
///   },
/// );
///
/// Stack(
///   children: [
///     page,
///     RefractionCookieConsent(controller: consent, onPolicyTap: openPolicy),
///   ],
/// )
/// ```
///
/// Let people change their mind: a button in your settings that calls
/// [CookieConsentController.openSettings] shows the banner again with their
/// choice.
class RefractionCookieConsent extends StatefulWidget {
  /// The choices, and what can be done with them.
  final CookieConsentController controller;

  /// The edge of the screen the banner sits at.
  final RefractionCookieConsentPosition position;

  /// The heading.
  final String title;

  /// The text below it.
  final String description;

  /// Address of the full policy. In a web page a press on the link opens it in
  /// a new tab. A phone or desktop app cannot open it by itself and shows the
  /// link only with an [onPolicyTap].
  final String? policyUrl;

  /// The text of the link to the policy.
  final String? policyLabel;

  /// Opens the full policy, in place of following [policyUrl].
  final VoidCallback? onPolicyTap;

  /// The other words of the banner.
  final RefractionCookieConsentLabels labels;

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
    this.labels = const RefractionCookieConsentLabels(),
    this.style,
  });

  @override
  State<RefractionCookieConsent> createState() =>
      _RefractionCookieConsentState();
}

class _RefractionCookieConsentState extends State<RefractionCookieConsent> {
  bool _settingsOpen = false;

  /// Around both views.
  final FocusNode _views = FocusNode(
    skipTraversal: true,
    canRequestFocus: false,
  );
  final FocusNode _settingsTitle = FocusNode(skipTraversal: true);

  /// Around the button that opens the settings.
  final FocusNode _customize = FocusNode(
    skipTraversal: true,
    canRequestFocus: false,
  );

  @override
  void dispose() {
    _views.dispose();
    _settingsTitle.dispose();
    _customize.dispose();
    super.dispose();
  }

  /// The pressed button goes away with its view, so the focus of a keyboard or
  /// a screen reader moves into the other one.
  void _showSettings(bool shown) {
    final moves = _views.hasFocus || MediaQuery.accessibleNavigationOf(context);
    setState(() => _settingsOpen = shown);
    if (!moves) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final next = shown
          ? _settingsTitle
          : _customize.traversalDescendants.firstOrNull;
      next?.requestFocus();
    });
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
        final outline = style?.borderWidth ?? theme.lineWidth;
        final atBottom =
            widget.position == RefractionCookieConsentPosition.bottom;

        return SafeArea(
          minimum: (style?.margin ?? EdgeInsets.all(theme.spacingLg)).resolve(
            Directionality.of(context),
          ),
          child: Align(
            alignment: atBottom ? Alignment.bottomCenter : Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: style?.maxWidth ?? 704),
              child: RiseIn(
                from: atBottom ? 8 : -8,
                curve: Curves.easeOut,
                duration: style?.duration ?? const Duration(milliseconds: 250),
                child: Material(
                  type: MaterialType.transparency,
                  child: Semantics(
                    role: SemanticsRole.dialog,
                    container: true,
                    explicitChildNodes: true,
                    // Flutter web names a dialog only by a label that names
                    // the route.
                    namesRoute: true,
                    label: widget.labels.banner,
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
                          includeSemantics: false,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final padding =
                                  (style?.padding ?? const EdgeInsets.all(20))
                                      .resolve(Directionality.of(context));
                              // Large text needs more of the width.
                              final width =
                                  (constraints.maxWidth - padding.horizontal) /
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
        );
      },
    );
  }

  /// From this width of the content on, the buttons stand side by side at its
  /// end instead of sharing its width.
  static const double _wide = 568;

  /// The quiet button: narrower at its sides than the others.
  RefractionButton _quiet(
    _Look look, {
    required VoidCallback onPressed,
    required String label,
  }) => RefractionButton(
    variant: RefractionButtonVariant.ghost,
    style: RefractionButtonStyle(
      padding: EdgeInsets.symmetric(horizontal: look.theme.spacingMd),
      foreground: look.style?.foreground,
    ),
    onPressed: onPressed,
    child: Text(label),
  );

  /// Tab goes through [child] in the order its parts say with [_at]: that of
  /// the web page, where a narrow view shows the quiet button last.
  Widget _tabbedAs(Widget child) =>
      FocusTraversalGroup(policy: OrderedTraversalPolicy(), child: child);

  static Widget _at(int order, Widget child) => FocusTraversalOrder(
    order: NumericFocusOrder(order.toDouble()),
    child: child,
  );

  /// [padding] around something that ends in a quiet button: that brings empty
  /// room of its own, below it or, [atStart] of a row, before it.
  EdgeInsets _aroundQuiet(
    _Look look,
    EdgeInsets padding, {
    bool atStart = false,
  }) {
    final own = atStart
        ? EdgeInsetsDirectional.only(start: look.theme.spacingMd)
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
    final labels = widget.labels;
    final customize = Focus(
      focusNode: _customize,
      includeSemantics: false,
      child: _quiet(
        look,
        onPressed: () => _showSettings(true),
        label: labels.customize,
      ),
    );
    final reject = RefractionButton(
      variant: RefractionButtonVariant.outline,
      onPressed: widget.controller.rejectAll,
      child: Text(labels.rejectAll),
    );
    final accept = RefractionButton(
      onPressed: widget.controller.acceptAll,
      child: Text(labels.acceptAll),
    );
    final gap = SizedBox.square(dimension: look.theme.spacingSm);
    final wide = width >= _wide;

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
      padding: _aroundQuiet(look, padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          text,
          SizedBox(height: look.gap),
          _tabbedAs(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: look.theme.spacingSm,
              children: [
                ActionRow(
                  gap: look.theme.spacingSm,
                  fill: true,
                  children: [_at(1, reject), _at(2, accept)],
                ),
                _at(0, customize),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The text of the first view, with the link to the policy at its end.
  Widget _description(_Look look) {
    final address = linkAddress(widget.policyUrl);
    final browser = linkBrowser;
    final open =
        widget.onPolicyTap ??
        (browser == null || address == null
            ? null
            : () => browser.follow(address, newTab: true));
    if (open == null) {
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
              linkUrl: address,
              onPressed: open,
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
                child: LinkUnderline(
                  color: color,
                  thickness: hovered ? 2 : 1,
                  child: Text(
                    widget.policyLabel ?? '',
                    // The span around it has already scaled the text.
                    textScaler: TextScaler.noScaling,
                    softWrap: false,
                    style: look.description.copyWith(
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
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
    final labels = widget.labels;
    final back = _quiet(
      look,
      onPressed: () => _showSettings(false),
      label: labels.back,
    );
    final accept = RefractionButton(
      variant: RefractionButtonVariant.outline,
      onPressed: widget.controller.acceptAll,
      child: Text(labels.acceptAll),
    );
    final save = RefractionButton(
      onPressed: () => widget.controller.savePreferences(state.preferences),
      child: Text(labels.save),
    );
    final gap = SizedBox.square(dimension: look.theme.spacingSm);

    final wide = width >= _wide;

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
                      spacing: 2,
                      children: [
                        Focus(
                          focusNode: _settingsTitle,
                          child: Semantics(
                            header: true,
                            child: Text(
                              labels.settingsTitle,
                              style: look.title,
                            ),
                          ),
                        ),
                        Text(labels.settingsDescription, style: look.caption),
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
          padding: _aroundQuiet(look, padding, atStart: wide).copyWith(top: 0),
          child: wide
              ? Row(children: [back, const Spacer(), accept, gap, save])
              : _tabbedAs(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: look.theme.spacingSm,
                    children: [
                      ActionRow(
                        gap: look.theme.spacingSm,
                        fill: true,
                        children: [_at(1, accept), _at(2, save)],
                      ),
                      _at(0, back),
                    ],
                  ),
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
    return Container(
      padding: EdgeInsets.symmetric(vertical: look.theme.spacingMd),
      decoration: BoxDecoration(
        border: first ? null : Border(top: BorderSide(color: look.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(category.label, style: look.label),
                if (description != null) Text(description, style: look.caption),
              ],
            ),
          ),
          SizedBox(width: look.gap),
          category.required
              // Its own fill keeps it readable on any other.
              ? RefractionBadge(
                  variant: RefractionBadgeVariant.secondary,
                  child: Text(widget.labels.alwaysOn),
                )
              // Named by its category; what that does is said after it.
              : MergeSemantics(
                  child: Semantics(
                    label: category.label,
                    hint: description,
                    child: RefractionSwitch(
                      value: preferences[category.id] ?? false,
                      onChanged: (value) =>
                          widget.controller.setPreference(category.id, value),
                    ),
                  ),
                ),
        ],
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

  /// The lines are as high as on the web page, whatever the theme's text.
  static const _lineHeight = 1.5;

  late final TextStyle _body = theme.resolvedTypography.body.copyWith(
    height: _lineHeight,
  );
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
      .copyWith(height: _lineHeight)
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

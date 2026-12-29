import 'package:flutter/material.dart';

import 'refraction_theme.dart';
import 'refraction_theme_data.dart';

/// Shows an app in one of two themes: the one that the person chose, or the one
/// that goes with their device.
///
/// It gives [child] a [RefractionTheme] with [light] or [dark] in it, and a new
/// one as soon as the choice or the device's own setting changes. A
/// `RefractionThemeToggle` in it changes the choice, and so does any widget that
/// asks [of] for it.
///
/// Put it above the `MaterialApp`, whose own `themeMode` can follow it. The
/// choice is gone when the app closes, unless the app keeps what
/// [onModeChanged] tells it and gives it back as [initialMode].
///
/// ```dart
/// RefractionThemeProvider(
///   light: RefractionThemeData.light(),
///   dark: RefractionThemeData.dark(),
///   initialMode: savedMode,
///   onModeChanged: saveMode,
///   child: Builder(
///     builder: (context) => MaterialApp(
///       themeMode: RefractionThemeProvider.of(context).mode,
///       darkTheme: ThemeData.dark(),
///       home: const HomePage(),
///     ),
///   ),
/// )
/// ```
///
/// See also:
///
///  * [RefractionTheme], for an app or a part of one that has a single theme.
class RefractionThemeProvider extends StatefulWidget {
  /// The theme while it is light.
  final RefractionThemeData light;

  /// The theme while it is dark.
  final RefractionThemeData dark;

  /// What holds until the person chooses something else. [ThemeMode.system]
  /// follows the device.
  final ThemeMode initialMode;

  /// Called with each new choice, to keep it for the next time.
  final ValueChanged<ThemeMode>? onModeChanged;

  /// What the theme is for.
  final Widget child;

  /// Shows [child] in [light] or in [dark].
  const RefractionThemeProvider({
    super.key,
    required this.light,
    required this.dark,
    this.initialMode = ThemeMode.system,
    this.onModeChanged,
    required this.child,
  });

  /// The choice of the nearest provider around [context], or `null` where there
  /// is none.
  static RefractionThemeChoice? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ChoiceScope>()?.choice;

  /// The choice of the nearest provider around [context]. Throws a
  /// [FlutterError] where there is none, in every build.
  static RefractionThemeChoice of(BuildContext context) {
    final choice = maybeOf(context);
    if (choice == null) {
      throw FlutterError('No RefractionThemeProvider found in context');
    }
    return choice;
  }

  @override
  State<RefractionThemeProvider> createState() =>
      _RefractionThemeProviderState();
}

class _RefractionThemeProviderState extends State<RefractionThemeProvider> {
  late ThemeMode _mode = widget.initialMode;

  void _setMode(ThemeMode mode) {
    if (!mounted || mode == _mode) return;
    setState(() => _mode = mode);
    widget.onModeChanged?.call(mode);
  }

  @override
  Widget build(BuildContext context) {
    final resolved = switch (_mode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system =>
        MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light,
    };
    return _ChoiceScope(
      choice: RefractionThemeChoice._(_mode, resolved, _setMode),
      child: RefractionTheme(
        data: switch (resolved) {
          Brightness.light => widget.light,
          Brightness.dark => widget.dark,
        },
        child: widget.child,
      ),
    );
  }
}

/// Which of its two themes a [RefractionThemeProvider] shows, and why.
@immutable
class RefractionThemeChoice {
  /// What the person chose. [ThemeMode.system] is what their device says.
  final ThemeMode mode;

  /// What is shown for it now.
  final Brightness resolved;

  /// Chooses another mode.
  final ValueChanged<ThemeMode> setMode;

  const RefractionThemeChoice._(this.mode, this.resolved, this.setMode);
}

/// Hands the choice down, also to a route or a menu that is opened from here.
class _ChoiceScope extends InheritedTheme {
  final RefractionThemeChoice choice;

  const _ChoiceScope({required this.choice, required super.child});

  @override
  bool updateShouldNotify(_ChoiceScope oldWidget) =>
      choice.mode != oldWidget.choice.mode ||
      choice.resolved != oldWidget.choice.resolved;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _ChoiceScope(choice: choice, child: child);
}

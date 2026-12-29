import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _window(String url, [RefractionBrowserChromeStatus? status]) =>
    RefractionBrowserChromeMock(
      url: url,
      status: status,
      child: const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Welcome back, Ada.'),
      ),
    );

Widget _box(Widget child) => SizedBox(width: 340, child: child);

final Map<String, WidgetBuilder> examples = {
  'plain': (_) => _box(_window('app.example/home')),
  'live': (_) => _box(
    _window(
      'https://app.example/room?id=7',
      RefractionBrowserChromeStatus.live,
    ),
  ),
  'rec': (_) => _box(_window('app.example', RefractionBrowserChromeStatus.rec)),
  'long': (_) => _box(
    _window(
      'https://workspace.analytical-engines.example/projects/difference/notes/42',
      RefractionBrowserChromeStatus.rec,
    ),
  ),
  'wide': (_) =>
      _window('app.example/home', RefractionBrowserChromeStatus.live),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _box(
      _window('app.example/home', RefractionBrowserChromeStatus.live),
    ),
  ),
};

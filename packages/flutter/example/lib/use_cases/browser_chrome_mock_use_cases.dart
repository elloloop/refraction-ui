import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

Widget _video(BuildContext context, String title) => Container(
  height: 200,
  color: context.refractionColors.muted,
  alignment: Alignment.center,
  child: Text(title, style: context.refractionTheme.textStyle),
);

@widgetbook.UseCase(name: 'Default', type: RefractionBrowserChromeMock)
Widget browserChromeMockDefaultUseCase(BuildContext context) {
  return RefractionBrowserChromeMock(
    url: 'app.example.com/dashboard/analytics',
    child: Container(
      height: 200,
      alignment: Alignment.center,
      child: Text('Dashboard', style: context.refractionTheme.textStyle),
    ),
  );
}

@widgetbook.UseCase(name: 'Live Stream', type: RefractionBrowserChromeMock)
Widget browserChromeMockLiveUseCase(BuildContext context) {
  return RefractionBrowserChromeMock(
    url: 'app.example.com/live-demo',
    status: RefractionBrowserChromeStatus.live,
    semanticLabel: 'A live demo',
    child: _video(context, 'Planning the spring release'),
  );
}

@widgetbook.UseCase(name: 'Recording', type: RefractionBrowserChromeMock)
Widget browserChromeMockRecUseCase(BuildContext context) {
  return RefractionBrowserChromeMock(
    url: 'app.example.com/recording/session_123',
    status: RefractionBrowserChromeStatus.rec,
    child: _video(context, 'A walk through the dashboard'),
  );
}

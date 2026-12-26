import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionInstallPrompt)
Widget installPrompt(BuildContext context) => const Align(
  alignment: Alignment.bottomCenter,
  child: RefractionInstallPrompt(delay: Duration.zero),
);

@widgetbook.UseCase(name: 'With a brand', type: RefractionInstallPrompt)
Widget brandedInstallPrompt(BuildContext context) {
  final colors = RefractionTheme.of(context).data.colors;
  return Align(
    alignment: Alignment.bottomCenter,
    child: RefractionInstallPrompt(
      delay: Duration.zero,
      message: 'Install Northwind to read your maps without a connection',
      installLabel: 'Get the app',
      dismissLabel: 'Not now',
      style: RefractionInstallPromptStyle(
        background: colors.primarySoft,
        foreground: colors.primarySoftForeground,
        borderWidth: 0,
        maxWidth: 768,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      ),
    ),
  );
}
